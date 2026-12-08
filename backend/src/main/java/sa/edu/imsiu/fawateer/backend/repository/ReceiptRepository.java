package sa.edu.imsiu.fawateer.backend.repository;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import sa.edu.imsiu.fawateer.backend.entity.Category;
import sa.edu.imsiu.fawateer.backend.entity.Receipt;
import sa.edu.imsiu.fawateer.backend.entity.ReceiptSource;

public interface ReceiptRepository extends JpaRepository<Receipt, Long> {

    /** Filters by owner, so nobody can open someone else's receipt. */
    Optional<Receipt> findByIdAndUserId(Long id, UUID userId);

    List<Receipt> findTop5ByUserIdOrderByIssuedAtDesc(UUID userId);

    boolean existsByHubReference(String hubReference);

    @Query("""
            SELECT r FROM Receipt r
            WHERE r.userId = :userId AND r.issuedAt >= :from AND r.issuedAt < :to
            ORDER BY r.issuedAt DESC
            """)
    List<Receipt> findInPeriod(UUID userId, OffsetDateTime from, OffsetDateTime to);

    /** category and source may be null; dates and search never are, because PostgreSQL cannot type a null date. */
    @Query("""
            SELECT DISTINCT r FROM Receipt r LEFT JOIN r.items i
            WHERE r.userId = :userId
              AND (:category IS NULL OR r.category = :category)
              AND (:source IS NULL OR r.source = :source)
              AND r.issuedAt >= :from AND r.issuedAt < :to
              AND (LOWER(r.merchantName) LIKE :search
                   OR LOWER(i.nameAr) LIKE :search
                   OR LOWER(i.nameEn) LIKE :search)
            ORDER BY r.issuedAt DESC
            """)
    List<Receipt> search(UUID userId, Category category, ReceiptSource source,
                         OffsetDateTime from, OffsetDateTime to, String search);
}
