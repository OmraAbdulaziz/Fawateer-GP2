package sa.edu.imsiu.fawateer.backend.dto;

public enum AnalyticsPeriod {

    WEEK(0),         // Sunday to Saturday
    MONTH(1),
    THREE_MONTHS(3),
    SIX_MONTHS(6),
    YEAR(12);

    /** Calendar months in the period (0 for a week). */
    private final int months;

    AnalyticsPeriod(int months) {
        this.months = months;
    }

    public int getMonths() {
        return months;
    }
}
