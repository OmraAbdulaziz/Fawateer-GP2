package sa.edu.imsiu.fawateer.backend.service;

import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import com.google.auth.oauth2.GoogleCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.messaging.AndroidConfig;
import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.FirebaseMessagingException;
import com.google.firebase.messaging.Message;
import com.google.firebase.messaging.Notification;

/**
 * Sends push notifications through Firebase Cloud Messaging (FCM).
 * Without the service-account file (FIREBASE_CREDENTIALS_PATH), push is off but everything else works.
 */
@Service
public class PushService {

    private static final Logger log = LoggerFactory.getLogger(PushService.class);

    private FirebaseMessaging messaging; // null = push is off

    public PushService(@Value("${fawateer.firebase-credentials-path:}") String credentialsPath) {
        if (credentialsPath.isBlank() || !Files.exists(Path.of(credentialsPath))) {
            log.warn("Push notifications are off: the Firebase service-account file was not found ({}).", credentialsPath);
            return;
        }
        try (InputStream file = new FileInputStream(credentialsPath)) {
            FirebaseOptions options = FirebaseOptions.builder()
                    .setCredentials(GoogleCredentials.fromStream(file))
                    .build();
            // Firebase allows only one app with the default name; tests may start the backend more than once.
            FirebaseApp app = FirebaseApp.getApps().isEmpty() ? FirebaseApp.initializeApp(options) : FirebaseApp.getInstance();
            messaging = FirebaseMessaging.getInstance(app);
            log.info("Push notifications are on.");
        } catch (IOException e) {
            log.error("Push notifications are off: the Firebase service-account file could not be read.", e);
        }
    }

    /** Returns true if Firebase accepted it. Never throws, so a failed push cannot lose a receipt or a reminder. */
    public boolean send(String fcmToken, String title, String body, Map<String, String> data) {
        if (messaging == null || fcmToken == null || fcmToken.isBlank()) {
            return false;
        }
        Message message = Message.builder()
                .setToken(fcmToken)
                .setNotification(Notification.builder().setTitle(title).setBody(body).build())
                .putAllData(data)
                // High priority, so it arrives at once even when the phone is idle.
                .setAndroidConfig(AndroidConfig.builder().setPriority(AndroidConfig.Priority.HIGH).build())
                .build();
        try {
            messaging.send(message);
            return true;
        } catch (FirebaseMessagingException e) {
            log.warn("Push could not be sent: {}", e.getMessagingErrorCode());
            return false;
        }
    }
}
