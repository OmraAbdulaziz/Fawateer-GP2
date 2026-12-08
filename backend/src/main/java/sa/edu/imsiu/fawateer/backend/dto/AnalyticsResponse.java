package sa.edu.imsiu.fawateer.backend.dto;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

/** previousTotal covers the same length of time just before; changePercent is null when it was zero. */
public record AnalyticsResponse(
        AnalyticsPeriod period,
        LocalDate from,
        LocalDate to,     // last day, inclusive
        BigDecimal total,
        BigDecimal previousTotal,
        BigDecimal changePercent,
        int receiptCount,
        List<CategoryAmount> byCategory,
        List<TrendPoint> trend,
        List<MerchantTotal> topMerchants) {
}
