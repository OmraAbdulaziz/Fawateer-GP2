package sa.edu.imsiu.fawateer.pos.entity;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/** A shop that uses the Mock POS page (table "shops"). The shops are only read, never changed here. */
@Entity
@Table(name = "shops")
public class Shop {

    @Id
    private Integer id;

    private String code;          // short name used in invoice numbers, e.g. NOOR
    private String name;
    private String vatNumber;     // ZATCA VAT number (15 digits)
    private String branch;
    private String returnPolicy;  // null = no returns

    protected Shop() {
        // for JPA
    }

    /** Used by the tests. */
    public Shop(Integer id, String code, String name, String vatNumber, String branch, String returnPolicy) {
        this.id = id;
        this.code = code;
        this.name = name;
        this.vatNumber = vatNumber;
        this.branch = branch;
        this.returnPolicy = returnPolicy;
    }

    public Integer getId() { return id; }
    public String getCode() { return code; }
    public String getName() { return name; }
    public String getVatNumber() { return vatNumber; }
    public String getBranch() { return branch; }
    public String getReturnPolicy() { return returnPolicy; }
}
