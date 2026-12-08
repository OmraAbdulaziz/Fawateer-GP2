package sa.edu.imsiu.fawateer.hub.dto;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

import com.fasterxml.jackson.annotation.JsonInclude;

/**
 * The JSON the Hub sends to Fawateer: no PAR, customer name, phone or card (data minimization).
 * The Hub keeps its own copy because the two organizations share only the JSON format, not code.
 */
@JsonInclude(JsonInclude.Include.NON_NULL)
public record ReceiptPayload(
        UUID hubReference,
        UUID fawateerUserId,
        String merchantName,
        String merchantVatNumber,
        String branch,
        String invoiceNumber,
        String issuedAt,          // ISO-8601 in Saudi time, e.g. 2026-10-12T14:30:05+03:00
        BigDecimal subtotal,
        BigDecimal vatAmount,
        BigDecimal total,
        String currency,
        String paymentMethod,
        String returnPolicyText,
        List<ReceiptPayloadItem> items) {
}
