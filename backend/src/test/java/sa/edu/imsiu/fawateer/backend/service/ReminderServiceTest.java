package sa.edu.imsiu.fawateer.backend.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.junit.jupiter.api.Test;

import sa.edu.imsiu.fawateer.backend.config.AppConfig;
import sa.edu.imsiu.fawateer.backend.entity.Receipt;
import sa.edu.imsiu.fawateer.backend.entity.User;
import sa.edu.imsiu.fawateer.backend.entity.Warranty;
import sa.edu.imsiu.fawateer.backend.repository.UserRepository;
import sa.edu.imsiu.fawateer.backend.repository.WarrantyRepository;

/** UC9: warranty and return reminders, with mocked repositories; "today" is 15 November 2026 in Riyadh. */
class ReminderServiceTest {

    private static final UUID OMAR = UUID.fromString("11111111-1111-1111-1111-111111111111");
    private static final LocalDate TODAY = LocalDate.of(2026, 11, 15);

    private final WarrantyRepository warrantyRepository = mock(WarrantyRepository.class);
    private final UserRepository userRepository = mock(UserRepository.class);
    private final NotificationService notificationService = mock(NotificationService.class);
    private final ReminderService reminderService = new ReminderService(warrantyRepository, userRepository,
            notificationService, Clock.fixed(Instant.parse("2026-11-15T06:00:00Z"), AppConfig.RIYADH));

    @Test
    void deadlineIn3DaysGivesExactlyOneReminderEvenWhenTheJobRunsTwice() {
        User omar = new User();
        Warranty deadline = givenADeadline(TODAY.plusDays(3), omar);

        reminderService.sendDueReminders();
        reminderService.sendDueReminders();

        verify(notificationService, times(1)).notifyDeadline(omar, deadline);
        assertThat(deadline.getReminderSentAt()).isNotNull();
    }

    @Test
    void deadlineAlertsSwitchOffSendsNothing() {
        User omar = new User();
        omar.setNotifyDeadlines(false);
        givenADeadline(TODAY.plusDays(2), omar);

        reminderService.sendDueReminders();

        verify(notificationService, never()).notifyDeadline(any(), any());
    }

    /** Like the real query, the mock returns the deadline only until it has been reminded. */
    private Warranty givenADeadline(LocalDate endDate, User owner) {
        Receipt receipt = new Receipt();
        receipt.setUserId(OMAR);
        receipt.setInvoiceNumber("NOOR-00001");
        Warranty deadline = new Warranty();
        deadline.setReceipt(receipt);
        deadline.setType(Warranty.Type.RETURN);
        deadline.setEndDate(endDate);

        when(warrantyRepository.findDueForReminder(TODAY, TODAY.plusDays(3))).thenAnswer(call ->
                deadline.getReminderSentAt() == null ? List.of(deadline) : List.of());
        when(userRepository.findById(OMAR)).thenReturn(Optional.of(owner));
        return deadline;
    }
}
