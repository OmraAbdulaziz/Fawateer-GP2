package sa.edu.imsiu.fawateer.backend.dto;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;

/** UC2: a Zero-Touch receipt from the Hub, which has already removed the PAR and the customer's personal data. */
public record IngestReceiptRequest(
        @NotBlank @Size(max = 50) String hubReference,          // the Hub's id for this delivery
        @NotNull UUID fawateerUserId,
        @NotBlank @Size(max = 150) String merchantName,
        @NotBlank @Pattern(regexp = "\\d{15}") String merchantVatNumber,
        @Size(max = 100) String branch,
        @NotBlank @Size(max = 50) String invoiceNumber,
        @NotNull OffsetDateTime issuedAt,
        @NotNull @PositiveOrZero @Digits(integer = 10, fraction = 2) BigDecimal subtotal,
        @NotNull @PositiveOrZero @Digits(integer = 10, fraction = 2) BigDecimal vatAmount,
        @NotNull @Positive @Digits(integer = 10, fraction = 2) BigDecimal total,
        @NotBlank @Pattern(regexp = "[A-Z]{3}") String currency,
        @Size(max = 20) String paymentMethod,
        @Size(max = 255) String returnPolicyText,
        @NotEmpty @Valid List<IngestReceiptItem> items) {
}
