package sa.edu.imsiu.fawateer.backend.dto;

import java.time.OffsetDateTime;

import sa.edu.imsiu.fawateer.backend.config.AppConfig;
import sa.edu.imsiu.fawateer.backend.entity.Notification;

public record NotificationResponse(
        Long id,
        Notification.Type type,
        String title,
        String body,
        Long receiptId,
        OffsetDateTime createdAt) {

    public static NotificationResponse from(Notification n) {
        return new NotificationResponse(n.getId(), n.getType(), n.getTitle(), n.getBody(),
                n.getReceiptId(), AppConfig.inRiyadh(n.getCreatedAt()));
    }
}
