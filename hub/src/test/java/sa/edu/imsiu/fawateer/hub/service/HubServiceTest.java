package sa.edu.imsiu.fawateer.hub.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.time.OffsetDateTime;
import java.util.Base64;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

import sa.edu.imsiu.fawateer.hub.dto.FawateerAnswer;
import sa.edu.imsiu.fawateer.hub.dto.PosInvoice;
import sa.edu.imsiu.fawateer.hub.dto.PosInvoiceItem;
import sa.edu.imsiu.fawateer.hub.entity.HubInvoice;
import sa.edu.imsiu.fawateer.hub.entity.PartnerShop;
import sa.edu.imsiu.fawateer.hub.entity.RegisteredCard;
import sa.edu.imsiu.fawateer.hub.repository.HubInvoiceRepository;
import sa.edu.imsiu.fawateer.hub.repository.PartnerShopRepository;
import sa.edu.imsiu.fawateer.hub.repository.PosInvoiceRepository;
import sa.edu.imsiu.fawateer.hub.repository.RegisteredCardRepository;

/** The Hub's filter and data minimization. The databases and Fawateer are faked; the encryption is real. */
class HubServiceTest {

    private static final String SHIFA_VAT = "300555123400003";
    private static final String OMAR_PAR = "V0010ADAC97EOZDKO99OE8U1H8IFV";
    private static final String FAHAD_PAR = "V001CZ7QFOUMDGX17C4LV0K44MFYF";
    private static final UUID OMAR_ID = UUID.fromString("11111111-1111-1111-1111-111111111111");
    private static final String OMAR_KEY = Base64.getEncoder().encodeToString(new byte[32]); // a test key

    private final PosInvoiceRepository posInvoiceRepository = mock(PosInvoiceRepository.class);
    private final PartnerShopRepository partnerShopRepository = mock(PartnerShopRepository.class);
    private final RegisteredCardRepository registeredCardRepository = mock(RegisteredCardRepository.class);
    private final HubInvoiceRepository hubInvoiceRepository = mock(HubInvoiceRepository.class);
    private final FawateerClient fawateerClient = mock(FawateerClient.class);
    private final EncryptionService encryptionService = new EncryptionService();
    private final ObjectMapper objectMapper = new ObjectMapper();
    private final HubService hubService = new HubService(posInvoiceRepository, partnerShopRepository,
            registeredCardRepository, hubInvoiceRepository, encryptionService, fawateerClient, objectMapper);

    @BeforeEach
    void fakeTheDatabases() {
        when(partnerShopRepository.findByVatNumber(SHIFA_VAT))
                .thenReturn(Optional.of(new PartnerShop(3, SHIFA_VAT, "Al Shifa Pharmacy", true)));
        when(registeredCardRepository.findByPar(OMAR_PAR))
                .thenReturn(Optional.of(new RegisteredCard(1, OMAR_PAR, OMAR_ID, OMAR_KEY, OffsetDateTime.now(), true)));
        when(registeredCardRepository.findByPar(FAHAD_PAR)).thenReturn(Optional.empty()); // not registered
        when(posInvoiceRepository.findItems(1L)).thenReturn(List.of(
                new PosInvoiceItem(1L, "بنادول أدفانس 24 قرص", "Panadol Advance 24 Tablets", 2,
                        new BigDecimal("9.50"), new BigDecimal("15.00"), new BigDecimal("19.00"), false, null, null),
                new PosInvoiceItem(2L, "ميتفورمين 500 ملغ 30 قرص", "Metformin 500mg 30 Tablets", 1,
                        new BigDecimal("14.00"), new BigDecimal("15.00"), new BigDecimal("14.00"), true, "HEALTHCARE", null)));
    }

    @Test
    void unregisteredCardIsRejectedAndNothingIsSent() throws Exception {
        hubService.processInvoice(invoice(FAHAD_PAR, "Fahad Alotaibi", "0533344455", "4103 **** **** 7781"));

        verify(fawateerClient, never()).send(any()); // nothing leaves the Hub
        HubInvoice logRecord = savedLogRecord();
        assertThat(logRecord.getStatus()).isEqualTo(HubInvoice.Status.REJECTED);
        assertThat(logRecord.getReason()).isEqualTo("The card is not registered for Fawateer");
        verify(posInvoiceRepository).markSent(1L); // the shop still sees SENT (it must not learn who uses Fawateer)
    }

    @Test
    void forwardedReceiptHasNoPersonalDataAndOnlyEncryptedSensitiveNames() throws Exception {
        when(fawateerClient.send(any())).thenReturn(new FawateerAnswer(201, "{\"receiptId\": 60, \"category\": \"HEALTHCARE\"}"));

        hubService.processInvoice(invoice(OMAR_PAR, "Omar Alsalamah", "0501234567", "4847 **** **** 1029"));

        // The exact bytes that left the Hub.
        ArgumentCaptor<byte[]> sent = ArgumentCaptor.forClass(byte[].class);
        verify(fawateerClient).send(sent.capture());
        String json = new String(sent.getValue(), StandardCharsets.UTF_8);

        assertThat(json).contains(OMAR_ID.toString());           // the Fawateer user id instead of the PAR
        assertThat(json).doesNotContain(OMAR_PAR)
                .doesNotContain("Omar Alsalamah")
                .doesNotContain("0501234567")
                .doesNotContain("4847 **** **** 1029");           // no personal data at all
        assertThat(json).contains("بنادول أدفانس");               // a normal item stays readable (for the AI)
        assertThat(json).doesNotContain("ميتفورمين");              // a sensitive name is not readable

        // ...but the customer's key opens it.
        JsonNode sensitiveItem = objectMapper.readTree(json).path("items").get(1);
        assertThat(sensitiveItem.path("generalCategory").asText()).isEqualTo("HEALTHCARE");
        assertThat(encryptionService.decrypt(sensitiveItem.path("encryptedNameAr").asText(), OMAR_KEY))
                .isEqualTo("ميتفورمين 500 ملغ 30 قرص");

        HubInvoice logRecord = savedLogRecord();
        assertThat(logRecord.getStatus()).isEqualTo(HubInvoice.Status.FORWARDED);
        assertThat(logRecord.getFawateerReceiptId()).isEqualTo(60L);
        verify(posInvoiceRepository).markSent(1L);
    }

    private HubInvoice savedLogRecord() {
        ArgumentCaptor<HubInvoice> saved = ArgumentCaptor.forClass(HubInvoice.class);
        verify(hubInvoiceRepository).save(saved.capture());
        return saved.getValue();
    }

    private static PosInvoice invoice(String par, String customerName, String phone, String maskedCard) {
        return new PosInvoice(1L, "SHIFA-00001", "Al Shifa Pharmacy", SHIFA_VAT, "Riyadh - Al Nakheel", null,
                OffsetDateTime.parse("2026-10-12T14:30:05+03:00"), new BigDecimal("37.00"), new BigDecimal("5.55"),
                new BigDecimal("42.55"), "SAR", "CARD", customerName, phone, maskedCard, par, "NEW");
    }
}
