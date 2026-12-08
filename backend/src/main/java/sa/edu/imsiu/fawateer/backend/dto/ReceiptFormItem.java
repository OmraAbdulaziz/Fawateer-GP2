package sa.edu.imsiu.fawateer.backend.dto;

import java.math.BigDecimal;

import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;

public record ReceiptFormItem(
        @NotBlank @Size(max = 200) String name,
        @Min(1) @Max(9999) int quantity,
        @NotNull @PositiveOrZero @Digits(integer = 10, fraction = 2) BigDecimal unitPrice,
        String warrantyText) { // e.g. "ضمان سنتين"; the AI turns it into a deadline
}
