package sa.edu.imsiu.fawateer.hub.dto;

import java.math.BigDecimal;

import com.fasterxml.jackson.annotation.JsonInclude;

/** One receipt line. A sensitive item carries only its encrypted names and the shop's general category. */
@JsonInclude(JsonInclude.Include.NON_NULL)
public record ReceiptPayloadItem(
        String nameAr,
        String nameEn,
        String encryptedNameAr,
        String encryptedNameEn,
        boolean sensitive,
        String generalCategory,
        int quantity,
        BigDecimal unitPrice,
        BigDecimal vatRate,
        BigDecimal lineTotal,
        String warrantyText) {
}
