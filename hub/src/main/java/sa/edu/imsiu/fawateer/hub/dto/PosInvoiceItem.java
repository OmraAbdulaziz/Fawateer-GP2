package sa.edu.imsiu.fawateer.hub.dto;

import java.math.BigDecimal;

/** One line of a POS invoice, as the Hub reads it from pos_db. */
public record PosInvoiceItem(
        Long id,
        String nameAr,
        String nameEn,
        int quantity,
        BigDecimal unitPrice,
        BigDecimal vatRate,
        BigDecimal lineTotal,
        boolean sensitive,
        String generalCategory,
        String warrantyText) {
}
