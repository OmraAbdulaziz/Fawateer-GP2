package sa.edu.imsiu.fawateer.backend.service;

import static org.assertj.core.api.Assertions.assertThat;

import java.io.IOException;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Objects;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfSystemProperty;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.core.io.ClassPathResource;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

import sa.edu.imsiu.fawateer.backend.config.AppConfig;
import sa.edu.imsiu.fawateer.backend.entity.Category;
import sa.edu.imsiu.fawateer.backend.entity.Receipt;
import sa.edu.imsiu.fawateer.backend.entity.ReceiptItem;
import sa.edu.imsiu.fawateer.backend.entity.Warranty;

/**
 * Checks the real Gemini model on 20 bilingual sample receipts; the results are written to target/ai-accuracy.md.
 * Needs the database. Run with: .\mvnw test -Dtest=AiAccuracyTest -Dai.eval=true
 */
@SpringBootTest
@EnabledIfSystemProperty(named = "ai.eval", matches = "true")
class AiAccuracyTest {

    private static final int PAUSE_SECONDS = 5;

    @Autowired
    private AiService aiService;

    @Autowired
    private ObjectMapper objectMapper;

    @Value("${spring.ai.google.genai.chat.options.model}")
    private String modelName;

    @Test
    void categoriesAndPeriodsAreMostlyCorrect() throws IOException {
        JsonNode samples = objectMapper.readTree(new ClassPathResource("ai-eval/receipts.json").getInputStream());

        int correctCategories = 0;
        int periodsChecked = 0;
        int correctPeriods = 0;
        long totalMillis = 0;
        StringBuilder rows = new StringBuilder();

        for (int i = 0; i < samples.size(); i++) {
            JsonNode sample = samples.get(i);
            Receipt receipt = toReceipt(sample);

            long start = System.currentTimeMillis();
            Category category = aiService.categorize(receipt);
            List<Warranty> deadlines = aiService.findDeadlines(receipt);
            long millis = System.currentTimeMillis() - start;
            totalMillis += millis;

            String expectedCategory = sample.path("expectedCategory").asText();
            boolean categoryCorrect = expectedCategory.equals(category.name());
            if (categoryCorrect) {
                correctCategories++;
            }

            List<String> expectedPeriods = new ArrayList<>();
            List<String> aiPeriods = new ArrayList<>();
            boolean periodsCorrect = true;
            for (int j = 0; j < receipt.getItems().size(); j++) {
                ReceiptItem item = receipt.getItems().get(j);
                if (item.getWarrantyText() == null) {
                    continue;
                }
                String expected = sample.path("items").get(j).path("expectedWarranty").textValue();
                String found = findPeriod(deadlines, Warranty.Type.WARRANTY, item);
                expectedPeriods.add("W " + show(expected));
                aiPeriods.add("W " + show(found));
                periodsChecked++;
                if (Objects.equals(expected, found)) {
                    correctPeriods++;
                } else {
                    periodsCorrect = false;
                }
            }
            if (receipt.getReturnPolicyText() != null) {
                String expected = sample.path("expectedReturn").textValue();
                String found = findPeriod(deadlines, Warranty.Type.RETURN, null);
                expectedPeriods.add("R " + show(expected));
                aiPeriods.add("R " + show(found));
                periodsChecked++;
                if (Objects.equals(expected, found)) {
                    correctPeriods++;
                } else {
                    periodsCorrect = false;
                }
            }

            rows.append("| ").append(i + 1)
                    .append(" | ").append(receipt.getMerchantName())
                    .append(" | ").append(expectedCategory)
                    .append(" | ").append(category).append(categoryCorrect ? " ✅" : " ❌")
                    .append(" | ").append(expectedPeriods.isEmpty() ? "–" : String.join(", ", expectedPeriods))
                    .append(" | ").append(aiPeriods.isEmpty() ? "–" : String.join(", ", aiPeriods))
                    .append(expectedPeriods.isEmpty() ? "" : (periodsCorrect ? " ✅" : " ❌"))
                    .append(" | ").append(String.format(Locale.ROOT, "%.1f s", millis / 1000.0))
                    .append(" |\n");

            // The free tier allows about 15 requests a minute.
            pause(PAUSE_SECONDS);
        }

        double categoryPercent = correctCategories * 100.0 / samples.size();
        double periodPercent = correctPeriods * 100.0 / periodsChecked;

        String report = "# AI Accuracy Test\n\n"
                + "Generated by `AiAccuracyTest` on " + LocalDate.now(AppConfig.RIYADH)
                + " with the model `" + modelName + "`.\n\n"
                + "Run it again from the `backend` folder, with the database running:\n\n"
                + "```\n.\\mvnw test -Dtest=AiAccuracyTest -Dai.eval=true\n```\n\n"
                + "## Summary\n\n"
                + "| Measure | Result | Target |\n|---|---|---|\n"
                + "| Correct categories | " + correctCategories + " / " + samples.size()
                + String.format(Locale.ROOT, " (%.0f%%)", categoryPercent) + " | at least 85% |\n"
                + "| Correct warranty and return periods | " + correctPeriods + " / " + periodsChecked
                + String.format(Locale.ROOT, " (%.0f%%)", periodPercent) + " | at least 90% |\n"
                + "| Average AI time per receipt | " + String.format(Locale.ROOT, "%.1f s", totalMillis / 1000.0 / samples.size())
                + " | about 3 s |\n\n"
                + "## Details\n\n"
                + "W = warranty of an item, R = return period of the receipt, \"none\" = no clear period in the text.\n\n"
                + "| # | Merchant | Expected category | AI category | Expected periods | AI periods | Time |\n"
                + "|---|---|---|---|---|---|---|\n"
                + rows;

        Path file = Path.of("target", "ai-accuracy.md");
        Files.createDirectories(file.getParent());
        Files.writeString(file, report, StandardCharsets.UTF_8);
        System.out.println(report);

        assertThat(categoryPercent).isGreaterThanOrEqualTo(85.0);
        assertThat(periodPercent).isGreaterThanOrEqualTo(90.0);
    }

    private static Receipt toReceipt(JsonNode sample) {
        Receipt receipt = new Receipt();
        receipt.setMerchantName(sample.path("merchant").asText());
        receipt.setIssuedAt(OffsetDateTime.parse("2026-10-04T18:00:00+03:00"));
        receipt.setReturnPolicyText(sample.path("returnPolicy").textValue());

        for (JsonNode itemNode : sample.path("items")) {
            ReceiptItem item = new ReceiptItem();
            item.setNameAr(itemNode.path("nameAr").textValue());
            item.setNameEn(itemNode.path("nameEn").textValue());
            item.setQuantity(itemNode.path("quantity").asInt());
            BigDecimal price = itemNode.path("price").decimalValue();
            item.setUnitPrice(price);
            item.setLineTotal(price.multiply(BigDecimal.valueOf(item.getQuantity())));
            item.setWarrantyText(itemNode.path("warranty").textValue());
            item.setReceipt(receipt);
            receipt.getItems().add(item);
        }
        return receipt;
    }

    /** E.g. "2 YEAR", or null if none. item is null for the return period. */
    private static String findPeriod(List<Warranty> deadlines, Warranty.Type type, ReceiptItem item) {
        for (Warranty deadline : deadlines) {
            if (deadline.getType() == type && deadline.getReceiptItem() == item) {
                return deadline.getPeriodValue() + " " + deadline.getPeriodUnit();
            }
        }
        return null;
    }

    private static String show(String period) {
        return period == null ? "none" : period;
    }

    private static void pause(int seconds) {
        try {
            Thread.sleep(seconds * 1000L);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
}
