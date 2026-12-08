package sa.edu.imsiu.fawateer.hub.entity;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.util.UUID;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/** One row of the Hub's delivery log (table "hub_invoices"): a POS invoice the Hub handled. */
@Entity
@Table(name = "hub_invoices")
public class HubInvoice {

    public enum Status { FORWARDED, REJECTED }

    private static final ZoneId RIYADH = ZoneId.of("Asia/Riyadh");

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private Long posInvoiceId;
    private String invoiceNumber;
    private String merchantName;
    private BigDecimal total;
    private String par;                 // the Hub keeps the PAR; Fawateer never receives it

    @Enumerated(EnumType.STRING)
    private Status status;

    private String reason;              // REJECTED only
    private UUID hubReference;
    private Long fawateerReceiptId;

    @Column(columnDefinition = "text")
    private String sentPayload;         // exactly what left the Hub

    @Column(insertable = false, updatable = false) // filled by the database
    private OffsetDateTime handledAt;

    public Long getId() { return id; }

    public Long getPosInvoiceId() { return posInvoiceId; }
    public void setPosInvoiceId(Long posInvoiceId) { this.posInvoiceId = posInvoiceId; }

    public String getInvoiceNumber() { return invoiceNumber; }
    public void setInvoiceNumber(String invoiceNumber) { this.invoiceNumber = invoiceNumber; }

    public String getMerchantName() { return merchantName; }
    public void setMerchantName(String merchantName) { this.merchantName = merchantName; }

    public BigDecimal getTotal() { return total; }
    public void setTotal(BigDecimal total) { this.total = total; }

    public String getPar() { return par; }
    public void setPar(String par) { this.par = par; }

    public Status getStatus() { return status; }
    public void setStatus(Status status) { this.status = status; }

    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }

    public UUID getHubReference() { return hubReference; }
    public void setHubReference(UUID hubReference) { this.hubReference = hubReference; }

    public Long getFawateerReceiptId() { return fawateerReceiptId; }
    public void setFawateerReceiptId(Long fawateerReceiptId) { this.fawateerReceiptId = fawateerReceiptId; }

    public String getSentPayload() { return sentPayload; }
    public void setSentPayload(String sentPayload) { this.sentPayload = sentPayload; }

    public OffsetDateTime getHandledAt() { return handledAt; }

    /** Saudi time for the status page (PostgreSQL returns timestamptz in UTC). */
    public OffsetDateTime getHandledAtInRiyadh() {
        return handledAt == null ? null : handledAt.atZoneSameInstant(RIYADH).toOffsetDateTime();
    }
}
