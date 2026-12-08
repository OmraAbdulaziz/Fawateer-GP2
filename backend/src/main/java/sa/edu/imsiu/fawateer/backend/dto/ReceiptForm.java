package sa.edu.imsiu.fawateer.backend.dto;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;

import sa.edu.imsiu.fawateer.backend.entity.Category;

/**
 * UC5: the "add receipt" form. The scan fills it, the user checks it, and the app sends it back to save.
 * The validation annotations run only when the form is saved.
 */
public record ReceiptForm(
        @NotBlank @Size(max = 150) String merchantName,
        @NotNull LocalDate date,
        LocalTime time,                     // optional: 12:00 if missing
        @NotNull @Positive @Digits(integer = 10, fraction = 2) BigDecimal total, // VAT included
        @NotEmpty @Size(max = 100) @Valid List<ReceiptFormItem> items,
        Category category,                  // null: the AI chooses it when saving
        String merchantVatNumber,
        String returnPolicyText,
        String imageId) {                   // null = typed by hand

    public ReceiptForm withImageId(String newImageId) {
        return new ReceiptForm(merchantName, date, time, total, items, category,
                merchantVatNumber, returnPolicyText, newImageId);
    }
}
