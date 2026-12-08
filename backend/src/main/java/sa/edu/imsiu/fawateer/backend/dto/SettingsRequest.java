package sa.edu.imsiu.fawateer.backend.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;

public record SettingsRequest(
        @NotNull @Pattern(regexp = "ar|en") String preferredLanguage,
        @NotNull Boolean notifyNewReceipts,
        @NotNull Boolean notifyDeadlines) {
}
