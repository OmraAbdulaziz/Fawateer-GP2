package sa.edu.imsiu.fawateer.backend.dto;

import java.util.UUID;

import sa.edu.imsiu.fawateer.backend.entity.User;

/** Never includes the password hash. */
public record UserResponse(
        UUID id,
        String email,
        String fullName,
        String preferredLanguage,
        boolean cardLinked,
        boolean consentAccepted,
        boolean notifyNewReceipts,
        boolean notifyDeadlines) {

    public static UserResponse from(User user) {
        return new UserResponse(
                user.getId(),
                user.getEmail(),
                user.getFullName(),
                user.getPreferredLanguage(),
                user.isCardLinked(),
                user.getConsentAcceptedAt() != null,
                user.isNotifyNewReceipts(),
                user.isNotifyDeadlines());
    }
}
