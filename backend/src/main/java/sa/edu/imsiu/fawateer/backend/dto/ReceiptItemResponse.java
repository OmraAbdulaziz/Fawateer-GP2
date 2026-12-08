package sa.edu.imsiu.fawateer.backend.dto;

import java.math.BigDecimal;

import sa.edu.imsiu.fawateer.backend.entity.Category;
import sa.edu.imsiu.fawateer.backend.entity.ReceiptItem;

/** Sensitive items have only encrypted names; the app decrypts them with the key on the phone. */
public record ReceiptItemResponse(
        Long id,
        String nameAr,
        String nameEn,
        String encryptedNameAr,
        String encryptedNameEn,
        boolean sensitive,
        Category generalCategory,
        int quantity,
        BigDecimal unitPrice,
        BigDecimal lineTotal,
        String warrantyText) {

    public static ReceiptItemResponse from(ReceiptItem item) {
        return new ReceiptItemResponse(
                item.getId(),
                item.getNameAr(),
                item.getNameEn(),
                item.getEncryptedNameAr(),
                item.getEncryptedNameEn(),
                item.isSensitive(),
                item.getGeneralCategory(),
                item.getQuantity(),
                item.getUnitPrice(),
                item.getLineTotal(),
                item.getWarrantyText());
    }
}
