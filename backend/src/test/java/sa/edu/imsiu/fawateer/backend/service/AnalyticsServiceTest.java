package sa.edu.imsiu.fawateer.backend.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import java.math.BigDecimal;
import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;

import org.junit.jupiter.api.Test;

import sa.edu.imsiu.fawateer.backend.config.AppConfig;
import sa.edu.imsiu.fawateer.backend.dto.AnalyticsPeriod;
import sa.edu.imsiu.fawateer.backend.dto.AnalyticsResponse;
import sa.edu.imsiu.fawateer.backend.entity.Category;
import sa.edu.imsiu.fawateer.backend.entity.Receipt;
import sa.edu.imsiu.fawateer.backend.repository.ReceiptRepository;
import sa.edu.imsiu.fawateer.backend.repository.WarrantyRepository;

/** UC7: totals by category, the dates of each period, and days counted in Saudi time. */
class AnalyticsServiceTest {

    private static final UUID OMAR = UUID.fromString("11111111-1111-1111-1111-111111111111");

    private final ReceiptRepository receiptRepository = mock(ReceiptRepository.class);
    private final AnalyticsService analyticsService = new AnalyticsService(receiptRepository,
            mock(WarrantyRepository.class), Clock.fixed(Instant.parse("2026-10-10T09:00:00Z"), AppConfig.RIYADH));

    @Test
    void monthlyTotalsAndCategoryPercentages() {
        when(receiptRepository.findInPeriod(any(), any(), any())).thenReturn(List.of(
                receipt("2026-10-02T19:00:00+03:00", "60.00", Category.GROCERIES),
                receipt("2026-10-05T20:00:00+03:00", "15.00", Category.GROCERIES),
                receipt("2026-10-07T09:00:00+03:00", "25.00", Category.FOOD)));

        AnalyticsResponse result = analyticsService.getAnalytics(OMAR, AnalyticsPeriod.MONTH, LocalDate.of(2026, 10, 10));

        assertThat(result.total()).isEqualByComparingTo("100.00");
        assertThat(result.byCategory().get(0).category()).isEqualTo(Category.GROCERIES);
        assertThat(result.byCategory().get(0).percent()).isEqualByComparingTo("75.0");
        assertThat(result.byCategory().get(1).percent()).isEqualByComparingTo("25.0");
        assertThat(result.trend()).hasSize(6);
    }

    @Test
    void threeMonthsCoverWholeMonthsAndTheYearRunsFromJanuaryToDecember() {
        when(receiptRepository.findInPeriod(any(), any(), any())).thenReturn(List.of());

        AnalyticsResponse threeMonths =
                analyticsService.getAnalytics(OMAR, AnalyticsPeriod.THREE_MONTHS, LocalDate.of(2026, 10, 10));
        AnalyticsResponse year = analyticsService.getAnalytics(OMAR, AnalyticsPeriod.YEAR, LocalDate.of(2026, 10, 10));

        assertThat(threeMonths.from()).isEqualTo(LocalDate.of(2026, 8, 1));
        assertThat(threeMonths.to()).isEqualTo(LocalDate.of(2026, 10, 31));
        assertThat(threeMonths.trend()).hasSize(3);
        // The year report is the calendar year 2026, not the last 12 months.
        assertThat(year.from()).isEqualTo(LocalDate.of(2026, 1, 1));
        assertThat(year.to()).isEqualTo(LocalDate.of(2026, 12, 31));
        assertThat(year.trend()).hasSize(12);
        assertThat(year.trend().get(0).date()).isEqualTo(LocalDate.of(2026, 1, 1));
    }

    @Test
    void receiptAfterMidnightInRiyadhCountsOnTheNewDay() {
        // 00:30 Sunday in Riyadh is 21:30 Saturday in UTC; it must count on Sunday.
        when(receiptRepository.findInPeriod(any(), any(), any())).thenReturn(List.of(
                receipt("2026-10-04T00:30:00+03:00", "50.00", Category.FOOD)));

        AnalyticsResponse week = analyticsService.getAnalytics(OMAR, AnalyticsPeriod.WEEK, LocalDate.of(2026, 10, 4));

        assertThat(week.from()).isEqualTo(LocalDate.of(2026, 10, 4)); // a Sunday
        assertThat(week.trend().get(0).date()).isEqualTo(LocalDate.of(2026, 10, 4));
        assertThat(week.trend().get(0).total()).isEqualByComparingTo("50.00");
    }

    private static Receipt receipt(String issuedAt, String total, Category category) {
        Receipt receipt = new Receipt();
        receipt.setUserId(OMAR);
        receipt.setMerchantName("Test Shop");
        // In UTC, like the database returns it.
        receipt.setIssuedAt(OffsetDateTime.parse(issuedAt).withOffsetSameInstant(ZoneOffset.UTC));
        receipt.setTotal(new BigDecimal(total));
        receipt.setCategory(category);
        return receipt;
    }
}
