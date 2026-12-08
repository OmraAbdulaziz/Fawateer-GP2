package sa.edu.imsiu.fawateer.backend.service;

import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.ai.chat.messages.UserMessage;
import org.springframework.ai.chat.model.ChatModel;
import org.springframework.ai.content.Media;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.core.io.ClassPathResource;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.util.MimeType;
import org.springframework.web.server.ResponseStatusException;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

import sa.edu.imsiu.fawateer.backend.config.AppConfig;
import sa.edu.imsiu.fawateer.backend.dto.ReceiptForm;
import sa.edu.imsiu.fawateer.backend.dto.ReceiptFormItem;
import sa.edu.imsiu.fawateer.backend.entity.Category;
import sa.edu.imsiu.fawateer.backend.entity.Receipt;
import sa.edu.imsiu.fawateer.backend.entity.ReceiptItem;
import sa.edu.imsiu.fawateer.backend.entity.Warranty;

/**
 * UC3, UC4, UC5: categorizes receipts, reads warranty and return periods, and reads receipt photos.
 * If the AI fails, the receipt is still saved as "Uncategorized" with no deadlines.
 */
@Service
public class AiService {

    private static final Logger log = LoggerFactory.getLogger(AiService.class);

    private final ChatModel chatModel;
    private final ObjectMapper objectMapper;
    private final String categorizePrompt = readPrompt("categorize-receipt.txt");
    private final String warrantyPrompt = readPrompt("extract-warranty.txt");
    private final String photoPrompt = readPrompt("read-receipt-photo.txt");

    public AiService(ChatModel chatModel, ObjectMapper objectMapper) {
        this.chatModel = chatModel;
        this.objectMapper = objectMapper;
    }

    /** UC5: fills the "add receipt" form from a photo. Nothing is saved; the user reviews the form first. */
    public ReceiptForm readReceiptPhoto(byte[] photo, MimeType photoType) {
        UserMessage message = UserMessage.builder()
                .text(photoPrompt)
                .media(new Media(photoType, new ByteArrayResource(photo)))
                .build();

        String answer;
        try {
            long start = System.currentTimeMillis();
            answer = chatModel.call(message);
            log.info("AI photo reading answered in {} ms", System.currentTimeMillis() - start);
        } catch (Exception e) {
            log.warn("AI photo reading failed: {}", e.getMessage());
            throw new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE,
                    "The AI service is busy right now. Try again in a minute, or type the receipt by hand.");
        }

        JsonNode json;
        try {
            json = readJson(answer);
        } catch (Exception e) {
            json = null; // treated as "not a receipt" below
        }
        if (json == null || !json.path("isReceipt").asBoolean(false)) {
            log.warn("AI could not read a receipt in the photo. Answer: {}", answer);
            throw new ResponseStatusException(HttpStatus.UNPROCESSABLE_ENTITY,
                    "We couldn't read a receipt in this photo. Try again in better light.");
        }

        List<ReceiptFormItem> items = new ArrayList<>();
        for (JsonNode itemNode : json.path("items")) {
            String name = getText(itemNode, "name");
            if (name == null) {
                continue;
            }
            int quantity = Math.max(1, itemNode.path("quantity").asInt(1));
            items.add(new ReceiptFormItem(name, quantity, readAmount(itemNode.path("unitPrice")),
                    getText(itemNode, "warrantyText")));
        }

        // Fields the AI could not read stay empty for the user to fill in.
        return new ReceiptForm(
                getText(json, "merchantName"),
                readDate(getText(json, "date")),
                readTime(getText(json, "time")),
                readAmount(json.path("total")),
                items,
                null,  // category is chosen on save
                getText(json, "merchantVatNumber"),
                getText(json, "returnPolicyText"),
                null); // photo id is added by ScanService
    }

    public Category categorize(Receipt receipt) {
        List<ReceiptItem> normalItems = getNormalItems(receipt);

        // Privacy: sensitive items are never sent to the AI; they keep the shop's general category.
        if (normalItems.isEmpty()) {
            return getShopCategory(receipt);
        }

        StringBuilder itemLines = new StringBuilder();
        for (ReceiptItem item : normalItems) {
            itemLines.append("- ").append(getItemName(item))
                    .append(" (quantity ").append(item.getQuantity())
                    .append(", ").append(item.getLineTotal()).append(" SAR)\n");
        }
        String prompt = categorizePrompt
                .replace("{merchant}", receipt.getMerchantName())
                .replace("{items}", itemLines.toString());

        try {
            JsonNode answer = readJson(askAi("category", prompt));
            return toCategory(answer.path("category").asText());
        } catch (Exception e) {
            log.warn("AI category failed for '{}': {}", receipt.getMerchantName(), e.getMessage());
            return Category.UNCATEGORIZED;
        }
    }

    /** Returns the warranty and return deadlines without saving them; the caller saves them with the receipt. */
    public List<Warranty> findDeadlines(Receipt receipt) {
        List<ReceiptItem> itemsWithWarranty = new ArrayList<>();
        for (ReceiptItem item : getNormalItems(receipt)) {
            if (hasText(item.getWarrantyText())) {
                itemsWithWarranty.add(item);
            }
        }
        boolean hasReturnPolicy = hasText(receipt.getReturnPolicyText());

        // Most receipts have no warranty or return text, so the AI call is skipped.
        List<Warranty> deadlines = new ArrayList<>();
        if (itemsWithWarranty.isEmpty() && !hasReturnPolicy) {
            return deadlines;
        }

        // Numbered, so the AI can say which item each warranty belongs to.
        StringBuilder itemLines = new StringBuilder();
        for (int i = 0; i < itemsWithWarranty.size(); i++) {
            ReceiptItem item = itemsWithWarranty.get(i);
            itemLines.append(i + 1).append(". ").append(getItemName(item))
                    .append(": \"").append(item.getWarrantyText()).append("\"\n");
        }
        if (itemsWithWarranty.isEmpty()) {
            itemLines.append("(none)");
        }
        String returnPolicy = hasReturnPolicy ? "\"" + receipt.getReturnPolicyText() + "\"" : "(none)";
        String prompt = warrantyPrompt
                .replace("{items}", itemLines.toString())
                .replace("{returnPolicy}", returnPolicy);

        try {
            JsonNode answer = readJson(askAi("warranty", prompt));
            LocalDate purchaseDate = AppConfig.riyadhDate(receipt.getIssuedAt());

            for (JsonNode period : answer.path("warranties")) {
                int itemNumber = period.path("item").asInt();
                if (itemNumber < 1 || itemNumber > itemsWithWarranty.size()) {
                    continue;
                }
                Warranty warranty = toDeadline(receipt, Warranty.Type.WARRANTY, period, purchaseDate);
                if (warranty != null) {
                    warranty.setReceiptItem(itemsWithWarranty.get(itemNumber - 1));
                    deadlines.add(warranty);
                }
            }

            // Only trust a return period if the receipt really has a return policy.
            if (hasReturnPolicy) {
                Warranty returnPeriod = toDeadline(receipt, Warranty.Type.RETURN, answer.path("returnPeriod"), purchaseDate);
                if (returnPeriod != null) {
                    deadlines.add(returnPeriod);
                }
            }
        } catch (Exception e) {
            log.warn("AI warranty reading failed for '{}': {}", receipt.getMerchantName(), e.getMessage());
            return new ArrayList<>();
        }
        return deadlines;
    }

    /** Done in Java, not by the AI, because models make arithmetic mistakes. */
    public static LocalDate calculateEndDate(LocalDate purchaseDate, int value, Warranty.PeriodUnit unit) {
        return switch (unit) {
            case DAY -> purchaseDate.plusDays(value);
            case MONTH -> purchaseDate.plusMonths(value);
            case YEAR -> purchaseDate.plusYears(value);
        };
    }

    private String askAi(String task, String prompt) {
        long start = System.currentTimeMillis();
        String answer = chatModel.call(prompt);
        log.info("AI {} answered in {} ms", task, System.currentTimeMillis() - start);
        return answer;
    }

    /** Models sometimes wrap the JSON in text or ```json marks, so only the first "{" to the last "}" is parsed. */
    private JsonNode readJson(String answer) throws JsonProcessingException {
        if (answer == null) {
            throw new IllegalArgumentException("The AI gave an empty answer.");
        }
        int start = answer.indexOf('{');
        int end = answer.lastIndexOf('}');
        if (start < 0 || end < start) {
            throw new IllegalArgumentException("No JSON in the AI answer: " + answer);
        }
        return objectMapper.readTree(answer.substring(start, end + 1));
    }

    /** {"value": 2, "unit": "YEAR"} becomes a deadline; null if the period is missing or invalid. */
    private static Warranty toDeadline(Receipt receipt, Warranty.Type type, JsonNode period, LocalDate purchaseDate) {
        int value = period.path("value").asInt();
        if (value <= 0) {
            return null;
        }
        Warranty.PeriodUnit unit;
        try {
            unit = Warranty.PeriodUnit.valueOf(period.path("unit").asText().toUpperCase(Locale.ROOT));
        } catch (IllegalArgumentException e) {
            return null;
        }

        Warranty deadline = new Warranty();
        deadline.setReceipt(receipt);
        deadline.setType(type);
        deadline.setPeriodValue(value);
        deadline.setPeriodUnit(unit);
        deadline.setEndDate(calculateEndDate(purchaseDate, value, unit));
        return deadline;
    }

    /** Unknown names from the AI (e.g. "FURNITURE") become UNCATEGORIZED. */
    private static Category toCategory(String name) {
        try {
            return Category.valueOf(name.trim().toUpperCase(Locale.ROOT));
        } catch (IllegalArgumentException e) {
            return Category.UNCATEGORIZED;
        }
    }

    private static List<ReceiptItem> getNormalItems(Receipt receipt) {
        List<ReceiptItem> normalItems = new ArrayList<>();
        for (ReceiptItem item : receipt.getItems()) {
            if (!item.isSensitive()) {
                normalItems.add(item);
            }
        }
        return normalItems;
    }

    private static Category getShopCategory(Receipt receipt) {
        for (ReceiptItem item : receipt.getItems()) {
            if (item.getGeneralCategory() != null) {
                return item.getGeneralCategory();
            }
        }
        return Category.UNCATEGORIZED;
    }

    private static String getItemName(ReceiptItem item) {
        if (hasText(item.getNameAr()) && hasText(item.getNameEn())) {
            return item.getNameAr() + " / " + item.getNameEn();
        }
        if (hasText(item.getNameAr())) {
            return item.getNameAr();
        }
        return item.getNameEn();
    }

    private static boolean hasText(String text) {
        return text != null && !text.isBlank();
    }

    /** The trimmed text of a JSON field, or null if it is missing or empty. */
    private static String getText(JsonNode json, String field) {
        String text = json.path(field).textValue();
        return hasText(text) ? text.trim() : null;
    }

    /** The AI may return 12.5 or "12.50"; null if it gave no number. */
    private static BigDecimal readAmount(JsonNode node) {
        try {
            if (node.isNumber()) {
                return node.decimalValue().setScale(2, RoundingMode.HALF_UP);
            }
            if (node.isTextual()) {
                return new BigDecimal(node.textValue().replace(",", "").trim()).setScale(2, RoundingMode.HALF_UP);
            }
        } catch (NumberFormatException e) {
            // not a number: the user types it
        }
        return null;
    }

    private static LocalDate readDate(String text) {
        try {
            return text == null ? null : LocalDate.parse(text);
        } catch (DateTimeParseException e) {
            return null;
        }
    }

    private static LocalTime readTime(String text) {
        try {
            return text == null ? null : LocalTime.parse(text);
        } catch (DateTimeParseException e) {
            return null;
        }
    }

    private static String readPrompt(String fileName) {
        try {
            return new ClassPathResource("prompts/" + fileName).getContentAsString(StandardCharsets.UTF_8);
        } catch (IOException e) {
            throw new IllegalStateException("Prompt file not found: " + fileName, e);
        }
    }
}
