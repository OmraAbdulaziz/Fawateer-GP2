package sa.edu.imsiu.fawateer.pos.entity;

import java.math.BigDecimal;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/** A product of a shop (table "products"). The price is before VAT. */
@Entity
@Table(name = "products")
public class Product {

    @Id
    private Integer id;

    private Integer shopId;
    private String nameAr;
    private String nameEn;
    private BigDecimal unitPrice;
    private boolean sensitive;        // e.g. underwear or personal-care products: encrypted by the Hub later
    private String generalCategory;   // the shop's category for a sensitive product, e.g. PERSONAL_CARE
    private String warrantyText;      // e.g. 'ضمان سنتين / 2-year warranty'

    protected Product() {
        // for JPA
    }

    /** Used by the tests. */
    public Product(Integer id, Integer shopId, String nameAr, String nameEn, BigDecimal unitPrice,
                   boolean sensitive, String generalCategory, String warrantyText) {
        this.id = id;
        this.shopId = shopId;
        this.nameAr = nameAr;
        this.nameEn = nameEn;
        this.unitPrice = unitPrice;
        this.sensitive = sensitive;
        this.generalCategory = generalCategory;
        this.warrantyText = warrantyText;
    }

    public Integer getId() { return id; }
    public Integer getShopId() { return shopId; }
    public String getNameAr() { return nameAr; }
    public String getNameEn() { return nameEn; }
    public BigDecimal getUnitPrice() { return unitPrice; }
    public boolean isSensitive() { return sensitive; }
    public String getGeneralCategory() { return generalCategory; }
    public String getWarrantyText() { return warrantyText; }
}
