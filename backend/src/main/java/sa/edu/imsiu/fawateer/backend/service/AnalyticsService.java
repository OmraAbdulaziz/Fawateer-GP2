package sa.edu.imsiu.fawateer.backend.service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Clock;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import sa.edu.imsiu.fawateer.backend.config.AppConfig;
import sa.edu.imsiu.fawateer.backend.dto.AnalyticsPeriod;
import sa.edu.imsiu.fawateer.backend.dto.AnalyticsResponse;
import sa.edu.imsiu.fawateer.backend.dto.CategoryAmount;
import sa.edu.imsiu.fawateer.backend.dto.DashboardResponse;
import sa.edu.imsiu.fawateer.backend.dto.DeadlineResponse;
import sa.edu.imsiu.fawateer.backend.dto.MerchantTotal;
import sa.edu.imsiu.fawateer.backend.dto.ReceiptSummaryResponse;
import sa.edu.imsiu.fawateer.backend.dto.TrendPoint;
import sa.edu.imsiu.fawateer.backend.entity.Category;
import sa.edu.imsiu.fawateer.backend.entity.Receipt;
import sa.edu.imsiu.fawateer.backend.entity.Warranty;
import sa.edu.imsiu.fawateer.backend.repository.ReceiptRepository;
import sa.edu.imsiu.fawateer.backend.repository.WarrantyRepository;

/**
 * UC7: the numbers for the Home and analytics screens.
 * Amounts include VAT, because that is what the customer really paid.
 */
@Service
public class AnalyticsService {

    private static final int UPCOMING_DAYS = 30;
    private static final int TOP_MERCHANTS = 5;
    private static final int MONTHLY_VIEW_TREND_MONTHS = 6;

    private final ReceiptRepository receiptRepository;
    private final WarrantyRepository warrantyRepository;
    private final Clock clock;

    public AnalyticsService(ReceiptRepository receiptRepository, WarrantyRepository warrantyRepository, Clock clock) {
        this.receiptRepository = receiptRepository;
        this.warrantyRepository = warrantyRepository;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public DashboardResponse getDashboard(UUID userId) {
        LocalDate today = LocalDate.now(clock);
        LocalDate thisMonthStart = today.withDayOfMonth(1);
        LocalDate nextMonthStart = thisMonthStart.plusMonths(1);
        LocalDate lastMonthStart = thisMonthStart.minusMonths(1);

        List<Receipt> thisMonthReceipts = getReceipts(userId, thisMonthStart, nextMonthStart);
        BigDecimal thisMonthTotal = sumTotals(thisMonthReceipts);
        BigDecimal lastMonthTotal = sumTotals(getReceipts(userId, lastMonthStart, thisMonthStart));

        List<ReceiptSummaryResponse> recentReceipts = new ArrayList<>();
        for (Receipt receipt : receiptRepository.findTop5ByUserIdOrderByIssuedAtDesc(userId)) {
            recentReceipts.add(ReceiptSummaryResponse.from(receipt));
        }

        List<DeadlineResponse> upcomingDeadlines = new ArrayList<>();
        for (Warranty warranty : warrantyRepository.findUpcoming(userId, today, today.plusDays(UPCOMING_DAYS))) {
            upcomingDeadlines.add(DeadlineResponse.from(warranty, today));
        }

        return new DashboardResponse(
                thisMonthTotal,
                lastMonthTotal,
                percentChange(thisMonthTotal, lastMonthTotal),
                totalsByCategory(thisMonthReceipts),
                recentReceipts,
                upcomingDeadlines);
    }

    /** "date" is any day in the wanted week, month or year, or in the LAST month of a 3- or 6-month period. */
    @Transactional(readOnly = true)
    public AnalyticsResponse getAnalytics(UUID userId, AnalyticsPeriod period, LocalDate date) {
        if (period == null) {
            period = AnalyticsPeriod.MONTH;
        }
        if (date == null) {
            date = LocalDate.now(clock);
        }

        LocalDate from;
        LocalDate end;
        LocalDate previousFrom;
        if (period == AnalyticsPeriod.WEEK) {
            from = date.with(TemporalAdjusters.previousOrSame(DayOfWeek.SUNDAY)); // the Saudi week starts on Sunday
            end = from.plusWeeks(1);
            previousFrom = from.minusWeeks(1);
        } else if (period == AnalyticsPeriod.YEAR) {
            from = LocalDate.of(date.getYear(), 1, 1);
            end = from.plusYears(1);
            previousFrom = from.minusYears(1);
        } else {
            YearMonth lastMonth = YearMonth.from(date);
            from = lastMonth.minusMonths(period.getMonths() - 1).atDay(1);
            end = lastMonth.plusMonths(1).atDay(1);
            previousFrom = from.minusMonths(period.getMonths());
        }

        List<Receipt> receipts = getReceipts(userId, from, end);
        BigDecimal total = sumTotals(receipts);
        BigDecimal previousTotal = sumTotals(getReceipts(userId, previousFrom, from));

        List<TrendPoint> trend;
        if (period == AnalyticsPeriod.WEEK) {
            trend = dailyTrend(receipts, from);
        } else if (period == AnalyticsPeriod.MONTH) {
            // The month view still shows a 6-month trend, ending with the selected month.
            LocalDate trendFrom = YearMonth.from(date).minusMonths(MONTHLY_VIEW_TREND_MONTHS - 1).atDay(1);
            trend = monthlyTrend(getReceipts(userId, trendFrom, end), trendFrom, MONTHLY_VIEW_TREND_MONTHS);
        } else {
            trend = monthlyTrend(receipts, from, period.getMonths());
        }

        return new AnalyticsResponse(
                period,
                from,
                end.minusDays(1),
                total,
                previousTotal,
                percentChange(total, previousTotal),
                receipts.size(),
                totalsByCategory(receipts),
                trend,
                topMerchants(receipts));
    }

    /** Receipts from "from" up to, but not including, "end" (days in Saudi time). */
    private List<Receipt> getReceipts(UUID userId, LocalDate from, LocalDate end) {
        return receiptRepository.findInPeriod(userId, AppConfig.startOfDay(from), AppConfig.startOfDay(end));
    }

    private List<TrendPoint> dailyTrend(List<Receipt> receipts, LocalDate firstDay) {
        List<TrendPoint> points = new ArrayList<>();
        for (int i = 0; i < 7; i++) {
            LocalDate day = firstDay.plusDays(i);
            BigDecimal dayTotal = BigDecimal.ZERO;
            for (Receipt receipt : receipts) {
                // Saudi time, so a receipt at 00:30 belongs to the new day.
                if (AppConfig.riyadhDate(receipt.getIssuedAt()).equals(day)) {
                    dayTotal = dayTotal.add(receipt.getTotal());
                }
            }
            points.add(new TrendPoint(day, dayTotal));
        }
        return points;
    }

    private List<TrendPoint> monthlyTrend(List<Receipt> receipts, LocalDate firstDay, int months) {
        List<TrendPoint> points = new ArrayList<>();
        for (int i = 0; i < months; i++) {
            YearMonth month = YearMonth.from(firstDay).plusMonths(i);
            BigDecimal monthTotal = BigDecimal.ZERO;
            for (Receipt receipt : receipts) {
                if (YearMonth.from(AppConfig.riyadhDate(receipt.getIssuedAt())).equals(month)) {
                    monthTotal = monthTotal.add(receipt.getTotal());
                }
            }
            points.add(new TrendPoint(month.atDay(1), monthTotal));
        }
        return points;
    }

    private BigDecimal sumTotals(List<Receipt> receipts) {
        BigDecimal sum = BigDecimal.ZERO;
        for (Receipt receipt : receipts) {
            sum = sum.add(receipt.getTotal());
        }
        return sum;
    }

    /** +25.0 means 25% more than before. Null when there is nothing to compare with. */
    private BigDecimal percentChange(BigDecimal current, BigDecimal previous) {
        if (previous.compareTo(BigDecimal.ZERO) == 0) {
            return null;
        }
        return current.subtract(previous)
                .multiply(BigDecimal.valueOf(100))
                .divide(previous, 1, RoundingMode.HALF_UP);
    }

    private BigDecimal percentOf(BigDecimal part, BigDecimal total) {
        if (total.compareTo(BigDecimal.ZERO) == 0) {
            return BigDecimal.ZERO;
        }
        return part.multiply(BigDecimal.valueOf(100)).divide(total, 1, RoundingMode.HALF_UP);
    }

    private List<CategoryAmount> totalsByCategory(List<Receipt> receipts) {
        Map<Category, BigDecimal> amounts = new HashMap<>();
        for (Receipt receipt : receipts) {
            BigDecimal current = amounts.getOrDefault(receipt.getCategory(), BigDecimal.ZERO);
            amounts.put(receipt.getCategory(), current.add(receipt.getTotal()));
        }

        BigDecimal total = sumTotals(receipts);
        List<CategoryAmount> result = new ArrayList<>();
        for (Map.Entry<Category, BigDecimal> entry : amounts.entrySet()) {
            result.add(new CategoryAmount(entry.getKey(), entry.getValue(), percentOf(entry.getValue(), total)));
        }
        result.sort((a, b) -> b.amount().compareTo(a.amount()));
        return result;
    }

    private List<MerchantTotal> topMerchants(List<Receipt> receipts) {
        Map<String, BigDecimal> totals = new HashMap<>();
        Map<String, Integer> counts = new HashMap<>();
        for (Receipt receipt : receipts) {
            String merchant = receipt.getMerchantName();
            totals.put(merchant, totals.getOrDefault(merchant, BigDecimal.ZERO).add(receipt.getTotal()));
            counts.put(merchant, counts.getOrDefault(merchant, 0) + 1);
        }

        List<MerchantTotal> result = new ArrayList<>();
        for (String merchant : totals.keySet()) {
            result.add(new MerchantTotal(merchant, totals.get(merchant), counts.get(merchant)));
        }
        result.sort((a, b) -> b.total().compareTo(a.total()));
        if (result.size() > TOP_MERCHANTS) {
            return result.subList(0, TOP_MERCHANTS);
        }
        return result;
    }
}
