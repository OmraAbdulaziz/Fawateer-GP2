package sa.edu.imsiu.fawateer.backend.controller;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.isNull;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.jwt;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.nio.charset.StandardCharsets;
import java.util.HexFormat;
import java.util.UUID;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import sa.edu.imsiu.fawateer.backend.config.SecurityConfig;
import sa.edu.imsiu.fawateer.backend.entity.Category;
import sa.edu.imsiu.fawateer.backend.entity.Receipt;
import sa.edu.imsiu.fawateer.backend.entity.ReceiptSource;
import sa.edu.imsiu.fawateer.backend.repository.ReceiptRepository;
import sa.edu.imsiu.fawateer.backend.repository.UserRepository;
import sa.edu.imsiu.fawateer.backend.service.IngestService;
import sa.edu.imsiu.fawateer.backend.service.NotificationService;
import sa.edu.imsiu.fawateer.backend.service.ReceiptService;

/** UC2: the real endpoint and IngestService run; the database and the AI are mocked. */
@WebMvcTest(IngestController.class)
@Import({SecurityConfig.class, IngestService.class})
@TestPropertySource(properties = {
        "fawateer.jwt-secret=test-secret-that-is-at-least-32-characters-long",
        "fawateer.hub-ingest-secret=test-hub-secret"})
class IngestControllerTest {

    private static final String HUB_SECRET = "test-hub-secret";
    private static final UUID OMAR = UUID.fromString("11111111-1111-1111-1111-111111111111");

    // One normal item and one sensitive item with only an encrypted name.
    private static final String RECEIPT = """
            {
              "hubReference": "0f8fad5b-d9cb-469f-a165-70867728950e",
              "fawateerUserId": "11111111-1111-1111-1111-111111111111",
              "merchantName": "Noor Electronics",
              "merchantVatNumber": "310245678900003",
              "branch": "Riyadh - Al Olaya",
              "invoiceNumber": "NOOR-00001",
              "issuedAt": "2026-10-12T13:43:13+03:00",
              "subtotal": 1217.00,
              "vatAmount": 182.55,
              "total": 1399.55,
              "currency": "SAR",
              "paymentMethod": "CARD",
              "returnPolicyText": "Returns within 7 days",
              "items": [
                { "nameAr": "سماعات سوني لاسلكية", "nameEn": "Sony Wireless Headphones", "sensitive": false,
                  "quantity": 1, "unitPrice": 1199.00, "vatRate": 15.00, "lineTotal": 1199.00,
                  "warrantyText": "ضمان سنة / 1-year warranty" },
                { "sensitive": true, "encryptedNameAr": "q8FzVx2kR0aM9w==", "encryptedNameEn": "pL3tYb8nWc1Q4e==",
                  "generalCategory": "PERSONAL_CARE", "quantity": 1, "unitPrice": 18.00, "vatRate": 15.00, "lineTotal": 18.00 }
              ]
            }
            """;

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private ReceiptService receiptService;

    @MockitoBean
    private ReceiptRepository receiptRepository;

    @MockitoBean
    private UserRepository userRepository;

    @MockitoBean
    private NotificationService notificationService;

    @Test
    void signedReceiptIsSavedAsZeroTouchWithArabicNamesAndACategory() throws Exception {
        when(userRepository.existsById(OMAR)).thenReturn(true);
        when(receiptService.saveWithAi(any(), isNull())).thenAnswer(call -> {
            Receipt receipt = call.getArgument(0);
            receipt.setCategory(Category.ELECTRONICS);
            return receipt;
        });

        mockMvc.perform(post("/api/ingest/receipts")
                        .contentType(MediaType.APPLICATION_JSON)
                        .header("X-Hub-Signature", sign(RECEIPT))
                        .content(RECEIPT))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.category").value("ELECTRONICS"));

        ArgumentCaptor<Receipt> saved = ArgumentCaptor.forClass(Receipt.class);
        verify(receiptService).saveWithAi(saved.capture(), isNull());
        Receipt receipt = saved.getValue();
        assertThat(receipt.getSource()).isEqualTo(ReceiptSource.ZERO_TOUCH);
        assertThat(receipt.getUserId()).isEqualTo(OMAR);
        assertThat(receipt.getItems().get(0).getNameAr()).isEqualTo("سماعات سوني لاسلكية");
        // The sensitive item keeps only its encrypted name and the shop's category.
        assertThat(receipt.getItems().get(1).getNameAr()).isNull();
        assertThat(receipt.getItems().get(1).getEncryptedNameAr()).isEqualTo("q8FzVx2kR0aM9w==");
        assertThat(receipt.getItems().get(1).getGeneralCategory()).isEqualTo(Category.PERSONAL_CARE);
    }

    @Test
    void wrongOrMissingSignatureGives401EvenWithALoginToken() throws Exception {
        // The total was changed after signing.
        String changed = RECEIPT.replace("1399.55", "1.00");
        mockMvc.perform(post("/api/ingest/receipts")
                        .contentType(MediaType.APPLICATION_JSON)
                        .header("X-Hub-Signature", sign(RECEIPT))
                        .content(changed))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.message").value("Invalid Hub signature."));

        // A valid app JWT does not replace the Hub signature.
        mockMvc.perform(post("/api/ingest/receipts")
                        .with(jwt())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(RECEIPT))
                .andExpect(status().isUnauthorized());

        verify(receiptService, never()).saveWithAi(any(), any());
    }

    @Test
    void invalidReceiptGives400WithTheBadFields() throws Exception {
        String invalid = """
                { "hubReference": "", "fawateerUserId": "11111111-1111-1111-1111-111111111111",
                  "merchantVatNumber": "12345", "items": [] }
                """;

        mockMvc.perform(post("/api/ingest/receipts")
                        .contentType(MediaType.APPLICATION_JSON)
                        .header("X-Hub-Signature", sign(invalid))
                        .content(invalid))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.status").value(400))
                .andExpect(jsonPath("$.message").value("Some fields are not valid."))
                .andExpect(jsonPath("$.fieldErrors.merchantName").exists())
                .andExpect(jsonPath("$.fieldErrors.merchantVatNumber").exists())
                .andExpect(jsonPath("$.fieldErrors.items").exists());

        verify(receiptService, never()).saveWithAi(any(), any());
    }

    /** Signs like the Hub: HMAC-SHA256 with the shared secret, as lowercase hex. */
    private static String sign(String body) throws Exception {
        Mac mac = Mac.getInstance("HmacSHA256");
        mac.init(new SecretKeySpec(HUB_SECRET.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
        return HexFormat.of().formatHex(mac.doFinal(body.getBytes(StandardCharsets.UTF_8)));
    }
}
