package sa.edu.imsiu.fawateer.backend.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.util.List;

import org.junit.jupiter.api.Test;
import org.springframework.ai.chat.model.ChatModel;

import com.fasterxml.jackson.databind.ObjectMapper;

import sa.edu.imsiu.fawateer.backend.entity.Category;
import sa.edu.imsiu.fawateer.backend.entity.Receipt;
import sa.edu.imsiu.fawateer.backend.entity.ReceiptItem;
import sa.edu.imsiu.fawateer.backend.entity.Warranty;

/** UC3 and UC4 with a mocked AI model, so each test chooses the answer. */
class AiServiceTest {

    private final ChatModel chatModel = mock(ChatModel.class);
    private final AiService aiService = new AiService(chatModel, new ObjectMapper());

    @Test
    void badAnswersGiveUncategorized() {
        Receipt receipt = receipt("Noor Electronics", item("سماعات سوني", "Sony Headphones", null));

        // A good answer inside ```json marks is still read.
        when(chatModel.call(anyString())).thenReturn("```json\n{\"category\": \"ELECTRONICS\"}\n```");
        assertThat(aiService.categorize(receipt)).isEqualTo(Category.ELECTRONICS);

        when(chatModel.call(anyString())).thenReturn("{\"category\": \"GADGETS\"}");
        assertThat(aiService.categorize(receipt)).isEqualTo(Category.UNCATEGORIZED);

        when(chatModel.call(anyString())).thenReturn("Sorry, I cannot help with that.");
        assertThat(aiService.categorize(receipt)).isEqualTo(Category.UNCATEGORIZED);

        when(chatModel.call(anyString())).thenThrow(new RuntimeException("503 Service Unavailable"));
        assertThat(aiService.categorize(receipt)).isEqualTo(Category.UNCATEGORIZED);
    }

    @Test
    void endDatesAreCalculatedInJavaFromThePurchaseDate() {
        Receipt receipt = receipt("Noor Electronics", item("لابتوب لينوفو", "Lenovo Laptop", "ضمان سنتين / 2-year warranty"));
        receipt.setReturnPolicyText("الاسترجاع خلال 7 أيام / Returns within 7 days");
        when(chatModel.call(anyString())).thenReturn(
                "{\"warranties\": [{\"item\": 1, \"value\": 2, \"unit\": \"YEAR\"}],"
                + " \"returnPeriod\": {\"value\": 7, \"unit\": \"DAY\"}}");

        List<Warranty> deadlines = aiService.findDeadlines(receipt);

        // Bought on 2026-10-04: 2 years -> 2028-10-04, 7 days -> 2026-10-11.
        assertThat(deadlines).hasSize(2);
        assertThat(deadlines.get(0).getType()).isEqualTo(Warranty.Type.WARRANTY);
        assertThat(deadlines.get(0).getReceiptItem()).isSameAs(receipt.getItems().get(0));
        assertThat(deadlines.get(0).getEndDate()).isEqualTo(LocalDate.of(2028, 10, 4));
        assertThat(deadlines.get(1).getType()).isEqualTo(Warranty.Type.RETURN);
        assertThat(deadlines.get(1).getEndDate()).isEqualTo(LocalDate.of(2026, 10, 11));
    }

    @Test
    void sensitiveItemsAreNeverSentToTheAi() {
        ReceiptItem sensitiveItem = new ReceiptItem();
        sensitiveItem.setSensitive(true);
        sensitiveItem.setEncryptedNameAr("bXlzZWNyZXQ=");
        sensitiveItem.setGeneralCategory(Category.PERSONAL_CARE);
        Receipt receipt = receipt("Al Shifa Pharmacy", sensitiveItem);

        assertThat(aiService.categorize(receipt)).isEqualTo(Category.PERSONAL_CARE);
        assertThat(aiService.findDeadlines(receipt)).isEmpty();
        verifyNoInteractions(chatModel);
    }

    private static Receipt receipt(String merchant, ReceiptItem item) {
        Receipt receipt = new Receipt();
        receipt.setMerchantName(merchant);
        receipt.setIssuedAt(OffsetDateTime.parse("2026-10-04T21:30:00+03:00"));
        receipt.getItems().add(item);
        item.setReceipt(receipt);
        return receipt;
    }

    private static ReceiptItem item(String nameAr, String nameEn, String warrantyText) {
        ReceiptItem item = new ReceiptItem();
        item.setNameAr(nameAr);
        item.setNameEn(nameEn);
        item.setQuantity(1);
        item.setLineTotal(new BigDecimal("100.00"));
        item.setWarrantyText(warrantyText);
        return item;
    }
}
