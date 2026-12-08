package sa.edu.imsiu.fawateer.backend.service;

import java.time.Clock;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import sa.edu.imsiu.fawateer.backend.entity.User;
import sa.edu.imsiu.fawateer.backend.entity.Warranty;
import sa.edu.imsiu.fawateer.backend.repository.UserRepository;
import sa.edu.imsiu.fawateer.backend.repository.WarrantyRepository;

/**
 * UC9: reminds the user before a warranty or return period ends.
 * Runs daily at 09:00 Riyadh time, or every 30 seconds with the "demo" profile.
 */
@Service
public class ReminderService {

    private static final Logger log = LoggerFactory.getLogger(ReminderService.class);

    static final int DAYS_BEFORE = 3;

    private final WarrantyRepository warrantyRepository;
    private final UserRepository userRepository;
    private final NotificationService notificationService;
    private final Clock clock;

    public ReminderService(WarrantyRepository warrantyRepository, UserRepository userRepository,
                           NotificationService notificationService, Clock clock) {
        this.warrantyRepository = warrantyRepository;
        this.userRepository = userRepository;
        this.notificationService = notificationService;
        this.clock = clock;
    }

    @Scheduled(cron = "${fawateer.reminder-cron}", zone = "Asia/Riyadh")
    @Transactional
    public void sendDueReminders() {
        LocalDate today = LocalDate.now(clock);
        List<Warranty> due = warrantyRepository.findDueForReminder(today, today.plusDays(DAYS_BEFORE));

        for (Warranty deadline : due) {
            User user = userRepository.findById(deadline.getReceipt().getUserId()).orElseThrow();
            if (!user.isNotifyDeadlines()) {
                continue;
            }
            boolean pushed = notificationService.notifyDeadline(user, deadline);
            // Marked in the same transaction, so each deadline is reminded only once.
            deadline.setReminderSentAt(OffsetDateTime.now(clock));
            log.info("Reminder for receipt {} ({} ends {}): push {}.", deadline.getReceipt().getInvoiceNumber(),
                    deadline.getType(), deadline.getEndDate(), pushed ? "sent" : "not sent (no token or push off)");
        }
    }
}
