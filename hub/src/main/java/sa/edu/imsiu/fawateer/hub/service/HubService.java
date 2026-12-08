package sa.edu.imsiu.fawateer.hub.service;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.domain.Sort;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClientException;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

import sa.edu.imsiu.fawateer.hub.dto.FawateerAnswer;
import sa.edu.imsiu.fawateer.hub.dto.PosInvoice;
import sa.edu.imsiu.fawateer.hub.dto.PosInvoiceItem;
import sa.edu.imsiu.fawateer.hub.dto.ReceiptPayload;
import sa.edu.imsiu.fawateer.hub.dto.ReceiptPayloadItem;
import sa.edu.imsiu.fawateer.hub.entity.HubInvoice;
import sa.edu.imsiu.fawateer.hub.entity.PartnerShop;
import sa.edu.imsiu.fawateer.hub.entity.RegisteredCard;
import sa.edu.imsiu.fawateer.hub.repository.HubInvoiceRepository;
import sa.edu.imsiu.fawateer.hub.repository.PartnerShopRepository;
import sa.edu.imsiu.fawateer.hub.repository.PosInvoiceRepository;
import sa.edu.imsiu.fawateer.hub.repository.RegisteredCardRepository;

/**
 * Polls the Mock POS for NEW invoices, rejects those that fail the partner/card/consent checks,
 * forwards the rest without personal data, and records every result in the delivery log.
 */
@Service
public class HubService {

    private static final Logger log = LoggerFactory.getLogger(HubService.class);
    private static final ZoneId RIYADH = ZoneId.of("Asia/Riyadh");

    private final PosInvoiceRepository posInvoiceRepository;
    private final PartnerShopRepository partnerShopRepository;
    private final RegisteredCardRepository registeredCardRepository;
    private final HubInvoiceRepository hubInvoiceRepository;
    private final EncryptionService encryptionService;
    private final FawateerClient fawateerClient;
    private final ObjectMapper objectMapper;

    public HubService(PosInvoiceRepository posInvoiceRepository, PartnerShopRepository partnerShopRepository,
                      RegisteredCardRepository registeredCardRepository, HubInvoiceRepository hubInvoiceRepository,
                      EncryptionService encryptionService, FawateerClient fawateerClient, ObjectMapper objectMapper) {
        this.posInvoiceRepository = posInvoiceRepository;
        this.partnerShopRepository = partnerShopRepository;
        this.registeredCardRepository = registeredCardRepository;
        this.hubInvoiceRepository = hubInvoiceRepository;
        this.encryptionService = encryptionService;
        this.fawateerClient = fawateerClient;
        this.objectMapper = objectMapper;
    }

    /** fixedDelay: each round starts 2 seconds after the previous one has finished. */
    @Scheduled(fixedDelayString = "${hub.poll-interval-ms}")
    public void processNewInvoices() {
        for (PosInvoice invoice : posInvoiceRepository.findNewInvoices()) {
            try {
                processInvoice(invoice);
            } catch (RestClientException e) {
                // Nothing was saved, so the invoice stays NEW and is tried again in the next round.
                log.warn("Fawateer cannot be reached; invoice {} stays NEW and will be tried again.", invoice.invoiceNumber());
                return; // the next invoices would fail too
            } catch (Exception e) {
                log.error("Invoice {} could not be handled.", invoice.invoiceNumber(), e);
                saveRejected(invoice, "The Hub could not handle it: " + e.getMessage());
            }
        }
    }

    public void processInvoice(PosInvoice invoice) throws IOException {
        long start = System.currentTimeMillis();

        // Logged earlier but not marked SENT (the Hub stopped in between): only mark it now.
        if (hubInvoiceRepository.existsByPosInvoiceId(invoice.id())) {
            posInvoiceRepository.markSent(invoice.id());
            return;
        }

        log.info("Invoice {} picked up from the POS", invoice.invoiceNumber());

        String reason = findRejectionReason(invoice);
        if (reason != null) {
            saveRejected(invoice, reason);
            return;
        }
        RegisteredCard card = registeredCardRepository.findByPar(invoice.par()).orElseThrow();

        // Serialized once, so the exact bytes that are signed are also the ones sent and logged.
        // Pretty-printed for the status page; the signature covers the line breaks too.
        ReceiptPayload payload = buildPayload(invoice, posInvoiceRepository.findItems(invoice.id()), card);
        byte[] json = objectMapper.writerWithDefaultPrettyPrinter().writeValueAsBytes(payload);

        FawateerAnswer answer = fawateerClient.send(json);

        HubInvoice record = newLogRecord(invoice);
        record.setHubReference(payload.hubReference());
        record.setSentPayload(new String(json, StandardCharsets.UTF_8));
        if (answer.status() == 201) {
            record.setStatus(HubInvoice.Status.FORWARDED);
            record.setFawateerReceiptId(readJson(answer.body()).path("receiptId").asLong());
        } else {
            record.setStatus(HubInvoice.Status.REJECTED);
            record.setReason("Fawateer refused it (" + answer.status() + "): "
                    + readJson(answer.body()).path("message").asText("no message"));
        }
        hubInvoiceRepository.save(record);
        posInvoiceRepository.markSent(invoice.id());

        log.info("Invoice {} {} (Fawateer receipt #{}) in {} ms", invoice.invoiceNumber(), record.getStatus(),
                record.getFawateerReceiptId(), System.currentTimeMillis() - start);
    }

    /** Why an invoice must not leave the Hub, or null if it may be forwarded. */
    private String findRejectionReason(PosInvoice invoice) {
        Optional<PartnerShop> shop = partnerShopRepository.findByVatNumber(invoice.merchantVatNumber());
        if (shop.isEmpty() || !shop.get().isActive()) {
            return "The shop is not a Hub partner";
        }
        Optional<RegisteredCard> card = registeredCardRepository.findByPar(invoice.par());
        if (card.isEmpty()) {
            return "The card is not registered for Fawateer";
        }
        if (!card.get().isActive()) {
            return "The card is not active";
        }
        if (card.get().getConsentGivenAt() == null) {
            return "The customer has not given consent";
        }
        return null;
    }

    /**
     * Decides what leaves the Hub (data minimization): the PAR becomes the Fawateer user id, the customer's
     * name, phone, card and the POS ids are dropped, and sensitive item names are encrypted with the customer's key.
     */
    public ReceiptPayload buildPayload(PosInvoice invoice, List<PosInvoiceItem> items, RegisteredCard card) {
        String key = card.getCustomerEncryptionKey();
        List<ReceiptPayloadItem> payloadItems = new ArrayList<>();
        for (PosInvoiceItem item : items) {
            if (item.sensitive()) {
                payloadItems.add(new ReceiptPayloadItem(
                        null, null,
                        encryptionService.encrypt(item.nameAr(), key),
                        encryptionService.encrypt(item.nameEn(), key),
                        true, item.generalCategory(),
                        item.quantity(), item.unitPrice(), item.vatRate(), item.lineTotal(),
                        null)); // no warranty text: it could reveal what the item is
            } else {
                payloadItems.add(new ReceiptPayloadItem(
                        item.nameAr(), item.nameEn(),
                        null, null,
                        false, null,
                        item.quantity(), item.unitPrice(), item.vatRate(), item.lineTotal(),
                        item.warrantyText()));
            }
        }

        String issuedAt = DateTimeFormatter.ISO_OFFSET_DATE_TIME.format(
                invoice.issueDatetime().atZoneSameInstant(RIYADH).toOffsetDateTime().truncatedTo(ChronoUnit.SECONDS));

        return new ReceiptPayload(
                UUID.randomUUID(),              // hubReference for this delivery
                card.getFawateerUserId(),       // instead of the PAR
                invoice.merchantName(),
                invoice.merchantVatNumber(),
                invoice.branch(),
                invoice.invoiceNumber(),
                issuedAt,
                invoice.subtotal(),
                invoice.vatAmount(),
                invoice.total(),
                invoice.currency(),
                invoice.paymentMethod(),
                invoice.returnPolicyText(),
                payloadItems);
    }

    private void saveRejected(PosInvoice invoice, String reason) {
        HubInvoice record = newLogRecord(invoice);
        record.setStatus(HubInvoice.Status.REJECTED);
        record.setReason(reason);
        hubInvoiceRepository.save(record);
        posInvoiceRepository.markSent(invoice.id()); // SENT here too, so the shop cannot tell who uses Fawateer
        log.info("Invoice {} REJECTED: {}", invoice.invoiceNumber(), reason);
    }

    private static HubInvoice newLogRecord(PosInvoice invoice) {
        HubInvoice record = new HubInvoice();
        record.setPosInvoiceId(invoice.id());
        record.setInvoiceNumber(invoice.invoiceNumber());
        record.setMerchantName(invoice.merchantName());
        record.setTotal(invoice.total());
        record.setPar(invoice.par());
        return record;
    }

    /** Fawateer's JSON answer; an empty object if it is missing or not JSON. */
    private JsonNode readJson(String body) {
        try {
            return body == null ? objectMapper.createObjectNode() : objectMapper.readTree(body);
        } catch (IOException e) {
            return objectMapper.createObjectNode();
        }
    }

    // ---------- data for the status page ----------

    public List<HubInvoice> getRecentDeliveries() {
        return hubInvoiceRepository.findTop20ByOrderByIdDesc();
    }

    public Optional<HubInvoice> getDelivery(long id) {
        return hubInvoiceRepository.findById(id);
    }

    public Optional<PosInvoice> getPosInvoice(long posInvoiceId) {
        return posInvoiceRepository.findInvoice(posInvoiceId);
    }

    public List<PosInvoiceItem> getPosItems(long posInvoiceId) {
        return posInvoiceRepository.findItems(posInvoiceId);
    }

    public List<RegisteredCard> getRegisteredCards() {
        return registeredCardRepository.findAll(Sort.by("id"));
    }

    /**
     * Adds a left-to-right mark after " / " so "ضمان سنتين / 2-year warranty" is not shown as "year warranty-2".
     * Only the page changes; the stored JSON stays exactly as it was sent.
     */
    public String jsonForDisplay(String json) {
        return json == null ? null : json.replace(" / ", " / \u200E");
    }
}
