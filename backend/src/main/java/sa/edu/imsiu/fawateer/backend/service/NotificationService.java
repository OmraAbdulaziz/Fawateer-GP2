package sa.edu.imsiu.fawateer.backend.service;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import sa.edu.imsiu.fawateer.backend.dto.NotificationResponse;
import sa.edu.imsiu.fawateer.backend.entity.Notification;
import sa.edu.imsiu.fawateer.backend.entity.Receipt;
import sa.edu.imsiu.fawateer.backend.entity.ReceiptItem;
import sa.edu.imsiu.fawateer.backend.entity.User;
import sa.edu.imsiu.fawateer.backend.entity.Warranty;
import sa.edu.imsiu.fawateer.backend.repository.NotificationRepository;
import sa.edu.imsiu.fawateer.backend.repository.ReceiptRepository;
import sa.edu.imsiu.fawateer.backend.repository.UserRepository;

/**
 * UC8, UC9: saves in-app notifications and also sends them as push when the phone has an FCM token.
 * Texts never contain the name of a sensitive item.
 */
@Service
public class NotificationService {

    private static final Logger log = LoggerFactory.getLogger(NotificationService.class);

    private final NotificationRepository notificationRepository;
    private final ReceiptRepository receiptRepository;
    private final UserRepository userRepository;
    private final PushService pushService;

    public NotificationService(NotificationRepository notificationRepository, ReceiptRepository receiptRepository,
                               UserRepository userRepository, PushService pushService) {
        this.notificationRepository = notificationRepository;
        this.receiptRepository = receiptRepository;
        this.userRepository = userRepository;
        this.pushService = pushService;
    }

    @Transactional(readOnly = true)
    public List<NotificationResponse> getNotifications(UUID userId) {
        List<NotificationResponse> result = new ArrayList<>();
        for (Notification notification : notificationRepository.findByUserIdOrderByCreatedAtDesc(userId)) {
            result.add(NotificationResponse.from(notification));
        }
        return result;
    }

    /** Called after the receipt is committed, so it is already there when the phone asks for it. */
    public void notifyNewReceipt(Long receiptId) {
        Receipt receipt = receiptRepository.findById(receiptId).orElseThrow();
        User user = userRepository.findById(receipt.getUserId()).orElseThrow();

        if (!user.isNotifyNewReceipts()) {
            log.info("Receipt {}: no notification, the user turned new-receipt notifications off.", receipt.getInvoiceNumber());
            return;
        }

        boolean arabic = "ar".equals(user.getPreferredLanguage());
        String amount = formatAmount(receipt.getTotal());
        String title = arabic ? "فاتورة جديدة" : "New receipt";
        String body = arabic
                ? "وصلت فاتورة من " + receipt.getMerchantName() + " بمبلغ " + amount + " ر.س"
                : "A receipt from " + receipt.getMerchantName() + " for SAR " + amount + " has arrived";

        boolean pushed = saveAndPush(user, receipt.getId(), Notification.Type.NEW_RECEIPT, title, body);
        log.info("Receipt {}: notification saved, push {}.", receipt.getInvoiceNumber(), pushed ? "sent" : "not sent (no token or push off)");
    }

    /** The caller checks the user's reminder switch. Sensitive items never have a warranty, so names are safe here. */
    public boolean notifyDeadline(User user, Warranty deadline) {
        boolean arabic = "ar".equals(user.getPreferredLanguage());
        Receipt receipt = deadline.getReceipt();
        String merchant = receipt.getMerchantName();
        String date = deadline.getEndDate().toString();
        String title;
        String body;

        if (deadline.getType() == Warranty.Type.WARRANTY && deadline.getReceiptItem() != null) {
            ReceiptItem item = deadline.getReceiptItem();
            String itemName = arabic ? firstNonNull(item.getNameAr(), item.getNameEn()) : firstNonNull(item.getNameEn(), item.getNameAr());
            title = arabic ? "الضمان ينتهي قريبًا" : "Warranty ending soon";
            body = arabic
                    ? "ينتهي ضمان " + itemName + " من " + merchant + " بتاريخ " + date
                    : "The warranty for " + itemName + " from " + merchant + " ends on " + date;
        } else {
            title = arabic ? "مهلة الاسترجاع تقترب" : "Return period ending soon";
            body = arabic
                    ? "تنتهي مهلة الاسترجاع لمشترياتك من " + merchant + " بتاريخ " + date
                    : "The return period for your purchase from " + merchant + " ends on " + date;
        }
        return saveAndPush(user, receipt.getId(), Notification.Type.DEADLINE, title, body);
    }

    /** Returns true if the push was sent. */
    private boolean saveAndPush(User user, Long receiptId, Notification.Type type, String title, String body) {
        Notification notification = new Notification();
        notification.setUserId(user.getId());
        notification.setReceiptId(receiptId);
        notification.setType(type);
        notification.setTitle(title);
        notification.setBody(body);
        notificationRepository.save(notification);

        // The app reads "receiptId" to open the receipt when the notification is tapped.
        Map<String, String> data = Map.of("receiptId", String.valueOf(receiptId), "type", type.name());
        return pushService.send(user.getFcmToken(), title, body, data);
    }

    private static String firstNonNull(String first, String second) {
        return first != null ? first : second;
    }

    private static String formatAmount(BigDecimal amount) {
        return String.format(Locale.US, "%,.2f", amount);
    }
}
