package sa.edu.imsiu.fawateer.backend.repository;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import sa.edu.imsiu.fawateer.backend.entity.Warranty;

public interface WarrantyRepository extends JpaRepository<Warranty, Long> {

    List<Warranty> findByReceiptIdOrderByEndDateAsc(Long receiptId);

    @Query("""
            SELECT w FROM Warranty w
            JOIN FETCH w.receipt r
            LEFT JOIN FETCH w.receiptItem
            WHERE r.userId = :userId AND w.endDate BETWEEN :from AND :to
            ORDER BY w.endDate
            """)
    List<Warranty> findUpcoming(UUID userId, LocalDate from, LocalDate to);

    @Query("""
            SELECT w FROM Warranty w
            JOIN FETCH w.receipt
            LEFT JOIN FETCH w.receiptItem
            WHERE w.reminderSentAt IS NULL AND w.endDate BETWEEN :from AND :to
            ORDER BY w.endDate
            """)
    List<Warranty> findDueForReminder(LocalDate from, LocalDate to);
}
