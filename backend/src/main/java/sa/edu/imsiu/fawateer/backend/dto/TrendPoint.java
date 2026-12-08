package sa.edu.imsiu.fawateer.backend.dto;

import java.math.BigDecimal;
import java.time.LocalDate;

/** One bar of the trend chart: a day, or a month (date = the first day of that month). */
public record TrendPoint(LocalDate date, BigDecimal total) {
}
