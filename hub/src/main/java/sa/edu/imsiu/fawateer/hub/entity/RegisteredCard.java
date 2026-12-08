package sa.edu.imsiu.fawateer.hub.entity;

import java.time.OffsetDateTime;
import java.util.UUID;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/**
 * A card linked to Fawateer (table "registered_cards"); the bank gave the Hub its Card Token (PAR) (UC1, assumed).
 * Only the Hub knows which PAR belongs to which Fawateer user.
 */
@Entity
@Table(name = "registered_cards")
public class RegisteredCard {

    @Id
    private Integer id;

    private String par;
    private UUID fawateerUserId;
    private String customerEncryptionKey;   // AES-256 key, Base64, made by the customer's phone; never in Fawateer
    private OffsetDateTime consentGivenAt;  // null = no consent: nothing is forwarded
    private boolean active;

    protected RegisteredCard() {
        // for JPA
    }

    /** Used by the tests. */
    public RegisteredCard(Integer id, String par, UUID fawateerUserId, String customerEncryptionKey,
                          OffsetDateTime consentGivenAt, boolean active) {
        this.id = id;
        this.par = par;
        this.fawateerUserId = fawateerUserId;
        this.customerEncryptionKey = customerEncryptionKey;
        this.consentGivenAt = consentGivenAt;
        this.active = active;
    }

    public Integer getId() { return id; }
    public String getPar() { return par; }
    public UUID getFawateerUserId() { return fawateerUserId; }
    public String getCustomerEncryptionKey() { return customerEncryptionKey; }
    public void setCustomerEncryptionKey(String customerEncryptionKey) { this.customerEncryptionKey = customerEncryptionKey; }
    public OffsetDateTime getConsentGivenAt() { return consentGivenAt; }
    public boolean isActive() { return active; }
}
