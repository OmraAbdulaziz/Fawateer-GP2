package sa.edu.imsiu.fawateer.pos.entity;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.List;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.OneToMany;
import jakarta.persistence.OrderBy;
import jakarta.persistence.Table;

/**
 * An invoice with the ZATCA simplified invoice fields (table "invoices").
 * Shop and customer details are copied onto it, because an invoice keeps them as they were at the sale.
 */
@Entity
@Table(name = "invoices")
public class Invoice {

    /** NEW: waiting for the Hub. SENT: the Hub picked it up (forwarded or rejected; the shop cannot tell which). */
    public enum Status { NEW, SENT }

    public static final ZoneId RIYADH = ZoneId.of("Asia/Riyadh");

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String invoiceNumber;
    private Integer shopId;
    private String merchantName;
    private String merchantVatNumber;
    private String branch;
    private String returnPolicyText;
    private OffsetDateTime issueDatetime;
    private BigDecimal subtotal;     // before VAT
    private BigDecimal vatAmount;
    private BigDecimal total;
    private String currency = "SAR";
    private String paymentMethod = "CARD";
    private String customerName;     // personal data: the Hub removes it
    private String customerPhone;    // personal data: the Hub removes it
    private String maskedCard;       // personal data: the Hub removes it
    private String par;              // the Card Token (PAR) from the payment terminal

    @Enumerated(EnumType.STRING)
    private Status status = Status.NEW;

    // Cascade: saving the invoice also saves its items.
    @OneToMany(mappedBy = "invoice", cascade = CascadeType.ALL)
    @OrderBy("id")
    private List<InvoiceItem> items = new ArrayList<>();

    public Long getId() { return id; }

    public String getInvoiceNumber() { return invoiceNumber; }
    public void setInvoiceNumber(String invoiceNumber) { this.invoiceNumber = invoiceNumber; }

    public Integer getShopId() { return shopId; }
    public void setShopId(Integer shopId) { this.shopId = shopId; }

    public String getMerchantName() { return merchantName; }
    public void setMerchantName(String merchantName) { this.merchantName = merchantName; }

    public String getMerchantVatNumber() { return merchantVatNumber; }
    public void setMerchantVatNumber(String merchantVatNumber) { this.merchantVatNumber = merchantVatNumber; }

    public String getBranch() { return branch; }
    public void setBranch(String branch) { this.branch = branch; }

    public String getReturnPolicyText() { return returnPolicyText; }
    public void setReturnPolicyText(String returnPolicyText) { this.returnPolicyText = returnPolicyText; }

    public OffsetDateTime getIssueDatetime() { return issueDatetime; }
    public void setIssueDatetime(OffsetDateTime issueDatetime) { this.issueDatetime = issueDatetime; }

    /** Saudi time for the page (PostgreSQL returns timestamptz in UTC). */
    public OffsetDateTime getIssueDatetimeInRiyadh() {
        return issueDatetime.atZoneSameInstant(RIYADH).toOffsetDateTime();
    }

    public BigDecimal getSubtotal() { return subtotal; }
    public void setSubtotal(BigDecimal subtotal) { this.subtotal = subtotal; }

    public BigDecimal getVatAmount() { return vatAmount; }
    public void setVatAmount(BigDecimal vatAmount) { this.vatAmount = vatAmount; }

    public BigDecimal getTotal() { return total; }
    public void setTotal(BigDecimal total) { this.total = total; }

    public String getCurrency() { return currency; }

    public String getPaymentMethod() { return paymentMethod; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerPhone() { return customerPhone; }
    public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }

    public String getMaskedCard() { return maskedCard; }
    public void setMaskedCard(String maskedCard) { this.maskedCard = maskedCard; }

    public String getPar() { return par; }
    public void setPar(String par) { this.par = par; }

    public Status getStatus() { return status; }

    public List<InvoiceItem> getItems() { return items; }
}
