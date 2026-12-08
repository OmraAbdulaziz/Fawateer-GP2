package sa.edu.imsiu.fawateer.backend.controller;

import java.util.List;
import java.util.UUID;

import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import sa.edu.imsiu.fawateer.backend.dto.NotificationResponse;
import sa.edu.imsiu.fawateer.backend.service.NotificationService;

/** The in-app notification list (UC8 new receipts, UC9 deadlines). */
@RestController
public class NotificationController {

    private final NotificationService notificationService;

    public NotificationController(NotificationService notificationService) {
        this.notificationService = notificationService;
    }

    @GetMapping("/api/notifications")
    public List<NotificationResponse> list(@AuthenticationPrincipal Jwt jwt) {
        return notificationService.getNotifications(UUID.fromString(jwt.getSubject()));
    }
}
