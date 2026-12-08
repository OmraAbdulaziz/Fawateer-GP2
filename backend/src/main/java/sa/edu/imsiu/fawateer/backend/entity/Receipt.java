package sa.edu.imsiu.fawateer.backend.entity;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.OneToMany;
import jakarta.persistence.OrderBy;
import jakarta.persistence.Table;

@Entity
@Table(name = "receipts")
public class Receipt {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private UUID userId;

    @Enumerated(EnumType.STRING)
    private ReceiptSource source;

    private String hubReference;
    private String invoiceNumber;
    private String merchantName;
    private String merchantVatNumber;
    private String branch;
    private OffsetDateTime issuedAt;
    private BigDecimal subtotal;
    private BigDecimal vatAmount;
    private BigDecimal total;

    @JdbcTypeCode(SqlTypes.CHAR) // the column is CHAR(3)
    @Column(length = 3)
    private String currency = "SAR";

    private String paymentMethod;
    private String returnPolicyText;

    @Enumerated(EnumType.STRING)
    private Category category = Category.UNCATEGORIZED;

    private String imagePath;

    @Column(insertable = false, updatable = false) // filled by the database
    private OffsetDateTime createdAt;

    // orphanRemoval: an item removed from this list (when editing) is deleted from the database.
    @OneToMany(mappedBy = "receipt", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("id")
    private List<ReceiptItem> items = new ArrayList<>();

    public Long getId() { return id; }

    public UUID getUserId() { return userId; }
    public void setUserId(UUID userId) { this.userId = userId; }

    public ReceiptSource getSource() { return source; }
    public void setSource(ReceiptSource source) { this.source = source; }

    public String getHubReference() { return hubReference; }
    public void setHubReference(String hubReference) { this.hubReference = hubReference; }

    public String getInvoiceNumber() { return invoiceNumber; }
    public void setInvoiceNumber(String invoiceNumber) { this.invoiceNumber = invoiceNumber; }

    public String getMerchantName() { return merchantName; }
    public void setMerchantName(String merchantName) { this.merchantName = merchantName; }

    public String getMerchantVatNumber() { return merchantVatNumber; }
    public void setMerchantVatNumber(String merchantVatNumber) { this.merchantVatNumber = merchantVatNumber; }

    public String getBranch() { return branch; }
    public void setBranch(String branch) { this.branch = branch; }

    public OffsetDateTime getIssuedAt() { return issuedAt; }
    public void setIssuedAt(OffsetDateTime issuedAt) { this.issuedAt = issuedAt; }

    public BigDecimal getSubtotal() { return subtotal; }
    public void setSubtotal(BigDecimal subtotal) { this.subtotal = subtotal; }

    public BigDecimal getVatAmount() { return vatAmount; }
    public void setVatAmount(BigDecimal vatAmount) { this.vatAmount = vatAmount; }

    public BigDecimal getTotal() { return total; }
    public void setTotal(BigDecimal total) { this.total = total; }

    public String getCurrency() { return currency; }
    public void setCurrency(String currency) { this.currency = currency; }

    public String getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }

    public String getReturnPolicyText() { return returnPolicyText; }
    public void setReturnPolicyText(String returnPolicyText) { this.returnPolicyText = returnPolicyText; }

    public Category getCategory() { return category; }
    public void setCategory(Category category) { this.category = category; }

    public String getImagePath() { return imagePath; }
    public void setImagePath(String imagePath) { this.imagePath = imagePath; }

    public OffsetDateTime getCreatedAt() { return createdAt; }

    public List<ReceiptItem> getItems() { return items; }
}
