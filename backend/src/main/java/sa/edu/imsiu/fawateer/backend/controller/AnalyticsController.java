package sa.edu.imsiu.fawateer.backend.controller;

import java.time.LocalDate;
import java.util.UUID;

import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import sa.edu.imsiu.fawateer.backend.dto.AnalyticsPeriod;
import sa.edu.imsiu.fawateer.backend.dto.AnalyticsResponse;
import sa.edu.imsiu.fawateer.backend.dto.DashboardResponse;
import sa.edu.imsiu.fawateer.backend.service.AnalyticsService;

/** UC7: the Home dashboard and the analytics screen. */
@RestController
public class AnalyticsController {

    private final AnalyticsService analyticsService;

    public AnalyticsController(AnalyticsService analyticsService) {
        this.analyticsService = analyticsService;
    }

    @GetMapping("/api/dashboard")
    public DashboardResponse dashboard(@AuthenticationPrincipal Jwt jwt) {
        return analyticsService.getDashboard(userId(jwt));
    }

    @GetMapping("/api/analytics")
    public AnalyticsResponse analytics(@AuthenticationPrincipal Jwt jwt,
                                       @RequestParam(required = false) AnalyticsPeriod period,
                                       @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date) {
        return analyticsService.getAnalytics(userId(jwt), period, date);
    }

    private static UUID userId(Jwt jwt) {
        return UUID.fromString(jwt.getSubject());
    }
}
