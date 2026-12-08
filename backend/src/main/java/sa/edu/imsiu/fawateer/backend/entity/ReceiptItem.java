package sa.edu.imsiu.fawateer.backend.entity;

import java.math.BigDecimal;

import jakarta.persistence.Column;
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

@Entity
@Table(name = "receipt_items")
public class ReceiptItem {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "receipt_id")
    private Receipt receipt;

    private String nameAr;
    private String nameEn;

    @Column(columnDefinition = "text")
    private String encryptedNameAr; // AES-256-GCM, Base64; only the phone has the key

    @Column(columnDefinition = "text")
    private String encryptedNameEn;

    private boolean sensitive;

    @Enumerated(EnumType.STRING)
    private Category generalCategory; // the shop's category for a sensitive item

    private int quantity;
    private BigDecimal unitPrice;     // before VAT
    private BigDecimal vatRate;       // percent
    private BigDecimal lineTotal;     // quantity x unit price, before VAT
    private String warrantyText;

    public Long getId() { return id; }

    public Receipt getReceipt() { return receipt; }
    public void setReceipt(Receipt receipt) { this.receipt = receipt; }

    public String getNameAr() { return nameAr; }
    public void setNameAr(String nameAr) { this.nameAr = nameAr; }

    public String getNameEn() { return nameEn; }
    public void setNameEn(String nameEn) { this.nameEn = nameEn; }

    public String getEncryptedNameAr() { return encryptedNameAr; }
    public void setEncryptedNameAr(String encryptedNameAr) { this.encryptedNameAr = encryptedNameAr; }

    public String getEncryptedNameEn() { return encryptedNameEn; }
    public void setEncryptedNameEn(String encryptedNameEn) { this.encryptedNameEn = encryptedNameEn; }

    public boolean isSensitive() { return sensitive; }
    public void setSensitive(boolean sensitive) { this.sensitive = sensitive; }

    public Category getGeneralCategory() { return generalCategory; }
    public void setGeneralCategory(Category generalCategory) { this.generalCategory = generalCategory; }

    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }

    public BigDecimal getUnitPrice() { return unitPrice; }
    public void setUnitPrice(BigDecimal unitPrice) { this.unitPrice = unitPrice; }

    public BigDecimal getVatRate() { return vatRate; }
    public void setVatRate(BigDecimal vatRate) { this.vatRate = vatRate; }

    public BigDecimal getLineTotal() { return lineTotal; }
    public void setLineTotal(BigDecimal lineTotal) { this.lineTotal = lineTotal; }

    public String getWarrantyText() { return warrantyText; }
    public void setWarrantyText(String warrantyText) { this.warrantyText = warrantyText; }
}
