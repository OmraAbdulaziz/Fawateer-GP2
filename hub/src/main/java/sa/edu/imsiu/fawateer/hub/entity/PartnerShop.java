package sa.edu.imsiu.fawateer.hub.entity;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/** A shop that shares its invoices through the Hub (table "partner_shops"), known by its VAT number. */
@Entity
@Table(name = "partner_shops")
public class PartnerShop {

    @Id
    private Integer id;

    private String vatNumber;
    private String name;
    private boolean active;

    protected PartnerShop() {
        // for JPA
    }

    /** Used by the tests. */
    public PartnerShop(Integer id, String vatNumber, String name, boolean active) {
        this.id = id;
        this.vatNumber = vatNumber;
        this.name = name;
        this.active = active;
    }

    public Integer getId() { return id; }
    public String getVatNumber() { return vatNumber; }
    public String getName() { return name; }
    public boolean isActive() { return active; }
}
