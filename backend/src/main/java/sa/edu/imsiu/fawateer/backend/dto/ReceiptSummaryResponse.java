package sa.edu.imsiu.fawateer.backend.dto;

import java.math.BigDecimal;
import java.time.OffsetDateTime;

import sa.edu.imsiu.fawateer.backend.config.AppConfig;
import sa.edu.imsiu.fawateer.backend.entity.Category;
import sa.edu.imsiu.fawateer.backend.entity.Receipt;
import sa.edu.imsiu.fawateer.backend.entity.ReceiptSource;

/** Without items, to keep the receipt list fast. */
public record ReceiptSummaryResponse(
        Long id,
        String merchantName,
        OffsetDateTime issuedAt,
        BigDecimal total,
        String currency,
        Category category,
        ReceiptSource source) {

    public static ReceiptSummaryResponse from(Receipt receipt) {
        return new ReceiptSummaryResponse(
                receipt.getId(),
                receipt.getMerchantName(),
                AppConfig.inRiyadh(receipt.getIssuedAt()),
                receipt.getTotal(),
                receipt.getCurrency(),
                receipt.getCategory(),
                receipt.getSource());
    }
}
