package sa.edu.imsiu.fawateer.backend.dto;

import java.math.BigDecimal;

import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;

import sa.edu.imsiu.fawateer.backend.entity.Category;

/** A sensitive item has only encrypted names and the shop's general category, so it never goes to the AI. */
public record IngestReceiptItem(
        @Size(max = 200) String nameAr,
        @Size(max = 200) String nameEn,
        String encryptedNameAr,      // AES-256-GCM, Base64 (sensitive items only)
        String encryptedNameEn,
        boolean sensitive,
        Category generalCategory,    // sensitive items only
        @Min(1) @Max(9999) int quantity,
        @NotNull @PositiveOrZero @Digits(integer = 10, fraction = 2) BigDecimal unitPrice, // before VAT
        @NotNull @PositiveOrZero BigDecimal vatRate,                                      // percent
        @NotNull @PositiveOrZero @Digits(integer = 10, fraction = 2) BigDecimal lineTotal,
        @Size(max = 255) String warrantyText) {
}
