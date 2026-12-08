package sa.edu.imsiu.fawateer.hub.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

import sa.edu.imsiu.fawateer.hub.dto.PosInvoice;
import sa.edu.imsiu.fawateer.hub.dto.PosInvoiceItem;

/** Reads the shops' database (pos_db) with plain SQL, like an outside system. */
@Repository
public class PosInvoiceRepository {

    private static final String INVOICE_COLUMNS = """
            id, invoice_number, merchant_name, merchant_vat_number, branch, return_policy_text,
            issue_datetime, subtotal, vat_amount, total, currency, payment_method,
            customer_name, customer_phone, masked_card, par, status
            """;

    private final JdbcClient pos;

    public PosInvoiceRepository(JdbcClient posJdbcClient) {
        this.pos = posJdbcClient;
    }

    public List<PosInvoice> findNewInvoices() {
        return pos.sql("SELECT " + INVOICE_COLUMNS + " FROM invoices WHERE status = 'NEW' ORDER BY id LIMIT 20")
                .query(PosInvoice.class) // snake_case columns fill the record's camelCase fields
                .list();
    }

    public Optional<PosInvoice> findInvoice(long invoiceId) {
        return pos.sql("SELECT " + INVOICE_COLUMNS + " FROM invoices WHERE id = :id")
                .param("id", invoiceId)
                .query(PosInvoice.class)
                .optional();
    }

    public List<PosInvoiceItem> findItems(long invoiceId) {
        return pos.sql("""
                        SELECT id, name_ar, name_en, quantity, unit_price, vat_rate, line_total,
                               sensitive, general_category, warranty_text
                        FROM invoice_items WHERE invoice_id = :id ORDER BY id
                        """)
                .param("id", invoiceId)
                .query(PosInvoiceItem.class)
                .list();
    }

    /** Demo shortcut: a real Hub would not write to the shops' database. */
    public void markSent(long invoiceId) {
        pos.sql("UPDATE invoices SET status = 'SENT' WHERE id = :id")
                .param("id", invoiceId)
                .update();
    }
}
