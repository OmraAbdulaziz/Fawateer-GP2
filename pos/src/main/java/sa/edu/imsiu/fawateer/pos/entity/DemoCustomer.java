package sa.edu.imsiu.fawateer.pos.entity;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/**
 * A demo customer (table "demo_customers"). The cashier picks one instead of a real card payment,
 * where the payment terminal would give the POS the Card Token (PAR).
 */
@Entity
@Table(name = "demo_customers")
public class DemoCustomer {

    @Id
    private Integer id;

    private String displayName;
    private String phone;
    private String maskedCard;  // e.g. 4847 **** **** 1029; the full card number is never stored
    private String par;         // Payment Account Reference: 29 characters

    protected DemoCustomer() {
        // for JPA
    }

    /** Used by the tests. */
    public DemoCustomer(Integer id, String displayName, String phone, String maskedCard, String par) {
        this.id = id;
        this.displayName = displayName;
        this.phone = phone;
        this.maskedCard = maskedCard;
        this.par = par;
    }

    public Integer getId() { return id; }
    public String getDisplayName() { return displayName; }
    public String getPhone() { return phone; }
    public String getMaskedCard() { return maskedCard; }
    public String getPar() { return par; }
}
