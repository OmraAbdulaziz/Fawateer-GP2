package sa.edu.imsiu.fawateer.backend.entity;

import java.time.OffsetDateTime;
import java.util.UUID;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "users")
public class User {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    private String email;
    private String passwordHash;          // BCrypt hash, never the plain password
    private String fullName;
    private String preferredLanguage = "ar";
    private boolean cardLinked;           // UC1 is assumed: the bank already linked the card
    private OffsetDateTime consentAcceptedAt;
    private String fcmToken;
    private boolean notifyNewReceipts = true;
    private boolean notifyDeadlines = true;
    private int failedLoginAttempts;
    private OffsetDateTime lockedUntil;

    @Column(insertable = false, updatable = false) // filled by the database
    private OffsetDateTime createdAt;

    public UUID getId() { return id; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPasswordHash() { return passwordHash; }
    public void setPasswordHash(String passwordHash) { this.passwordHash = passwordHash; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public String getPreferredLanguage() { return preferredLanguage; }
    public void setPreferredLanguage(String preferredLanguage) { this.preferredLanguage = preferredLanguage; }

    public boolean isCardLinked() { return cardLinked; }

    public OffsetDateTime getConsentAcceptedAt() { return consentAcceptedAt; }
    public void setConsentAcceptedAt(OffsetDateTime consentAcceptedAt) { this.consentAcceptedAt = consentAcceptedAt; }

    public String getFcmToken() { return fcmToken; }
    public void setFcmToken(String fcmToken) { this.fcmToken = fcmToken; }

    public boolean isNotifyNewReceipts() { return notifyNewReceipts; }
    public void setNotifyNewReceipts(boolean notifyNewReceipts) { this.notifyNewReceipts = notifyNewReceipts; }

    public boolean isNotifyDeadlines() { return notifyDeadlines; }
    public void setNotifyDeadlines(boolean notifyDeadlines) { this.notifyDeadlines = notifyDeadlines; }

    public int getFailedLoginAttempts() { return failedLoginAttempts; }
    public void setFailedLoginAttempts(int failedLoginAttempts) { this.failedLoginAttempts = failedLoginAttempts; }

    public OffsetDateTime getLockedUntil() { return lockedUntil; }
    public void setLockedUntil(OffsetDateTime lockedUntil) { this.lockedUntil = lockedUntil; }

    public OffsetDateTime getCreatedAt() { return createdAt; }
}
