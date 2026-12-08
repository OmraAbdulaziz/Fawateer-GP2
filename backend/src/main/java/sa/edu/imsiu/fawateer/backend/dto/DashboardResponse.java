package sa.edu.imsiu.fawateer.backend.dto;

import java.math.BigDecimal;
import java.util.List;

/** changePercent is null when last month had no spending. */
public record DashboardResponse(
        BigDecimal thisMonthTotal,
        BigDecimal lastMonthTotal,
        BigDecimal changePercent,
        List<CategoryAmount> byCategory,
        List<ReceiptSummaryResponse> recentReceipts,
        List<DeadlineResponse> upcomingDeadlines) {
}
