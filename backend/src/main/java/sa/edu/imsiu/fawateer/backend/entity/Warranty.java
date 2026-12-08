package sa.edu.imsiu.fawateer.backend.entity;

import java.time.LocalDate;
import java.time.OffsetDateTime;

import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

/** A deadline: the warranty of one item, or the return period of a whole receipt. */
@Entity
@Table(name = "warranties")
public class Warranty {

    public enum Type { WARRANTY, RETURN }

    public enum PeriodUnit { DAY, MONTH, YEAR }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "receipt_id")
    private Receipt receipt;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "receipt_item_id")
    private ReceiptItem receiptItem; // null for a RETURN period

    @Enumerated(EnumType.STRING)
    private Type type;

    private int periodValue;

    @Enumerated(EnumType.STRING)
    private PeriodUnit periodUnit;

    private LocalDate endDate;
    private OffsetDateTime reminderSentAt;

    public Long getId() { return id; }

    public Receipt getReceipt() { return receipt; }
    public void setReceipt(Receipt receipt) { this.receipt = receipt; }

    public ReceiptItem getReceiptItem() { return receiptItem; }
    public void setReceiptItem(ReceiptItem receiptItem) { this.receiptItem = receiptItem; }

    public Type getType() { return type; }
    public void setType(Type type) { this.type = type; }

    public int getPeriodValue() { return periodValue; }
    public void setPeriodValue(int periodValue) { this.periodValue = periodValue; }

    public PeriodUnit getPeriodUnit() { return periodUnit; }
    public void setPeriodUnit(PeriodUnit periodUnit) { this.periodUnit = periodUnit; }

    public LocalDate getEndDate() { return endDate; }
    public void setEndDate(LocalDate endDate) { this.endDate = endDate; }

    public OffsetDateTime getReminderSentAt() { return reminderSentAt; }
    public void setReminderSentAt(OffsetDateTime reminderSentAt) { this.reminderSentAt = reminderSentAt; }
}
