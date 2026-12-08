package sa.edu.imsiu.fawateer.hub.dto;

import java.math.BigDecimal;
import java.time.OffsetDateTime;

/** A full invoice as read from pos_db, personal data included; HubService.buildPayload decides what leaves. */
public record PosInvoice(
        Long id,
        String invoiceNumber,
        String merchantName,
        String merchantVatNumber,
        String branch,
        String returnPolicyText,
        OffsetDateTime issueDatetime,
        BigDecimal subtotal,
        BigDecimal vatAmount,
        BigDecimal total,
        String currency,
        String paymentMethod,
        String customerName,   // personal data: never sent to Fawateer
        String customerPhone,  // personal data: never sent to Fawateer
        String maskedCard,     // personal data: never sent to Fawateer
        String par,            // the Card Token: used to find the customer, never sent to Fawateer
        String status) {
}
