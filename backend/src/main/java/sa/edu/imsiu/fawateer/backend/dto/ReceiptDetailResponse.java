package sa.edu.imsiu.fawateer.backend.dto;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;

import sa.edu.imsiu.fawateer.backend.config.AppConfig;
import sa.edu.imsiu.fawateer.backend.entity.Category;
import sa.edu.imsiu.fawateer.backend.entity.Receipt;
import sa.edu.imsiu.fawateer.backend.entity.ReceiptItem;
import sa.edu.imsiu.fawateer.backend.entity.ReceiptSource;
import sa.edu.imsiu.fawateer.backend.entity.Warranty;

public record ReceiptDetailResponse(
        Long id,
        ReceiptSource source,
        String invoiceNumber,
        String merchantName,
        String merchantVatNumber,
        String branch,
        OffsetDateTime issuedAt,
        BigDecimal subtotal,
        BigDecimal vatAmount,
        BigDecimal total,
        String currency,
        String paymentMethod,
        Category category,
        String returnPolicyText,
        boolean hasImage,
        List<ReceiptItemResponse> items,
        List<DeadlineResponse> deadlines) {

    public static ReceiptDetailResponse from(Receipt receipt, List<Warranty> warranties, LocalDate today) {
        List<ReceiptItemResponse> items = new ArrayList<>();
        for (ReceiptItem item : receipt.getItems()) {
            items.add(ReceiptItemResponse.from(item));
        }

        List<DeadlineResponse> deadlines = new ArrayList<>();
        for (Warranty warranty : warranties) {
            deadlines.add(DeadlineResponse.from(warranty, today));
        }

        return new ReceiptDetailResponse(
                receipt.getId(),
                receipt.getSource(),
                receipt.getInvoiceNumber(),
                receipt.getMerchantName(),
                receipt.getMerchantVatNumber(),
                receipt.getBranch(),
                AppConfig.inRiyadh(receipt.getIssuedAt()),
                receipt.getSubtotal(),
                receipt.getVatAmount(),
                receipt.getTotal(),
                receipt.getCurrency(),
                receipt.getPaymentMethod(),
                receipt.getCategory(),
                receipt.getReturnPolicyText(),
                receipt.getImagePath() != null,
                items,
                deadlines);
    }
}
