package sa.edu.imsiu.fawateer.backend.config;

import java.time.Clock;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneId;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class AppConfig {

    /** Saudi time (UTC+3), used for every date and every "this month". */
    public static final ZoneId RIYADH = ZoneId.of("Asia/Riyadh");

    /** One clock for the whole app, so tests can replace it with a fixed time. */
    @Bean
    public Clock clock() {
        return Clock.system(RIYADH);
    }

    public static OffsetDateTime inRiyadh(OffsetDateTime time) {
        return time == null ? null : time.atZoneSameInstant(RIYADH).toOffsetDateTime();
    }

    public static OffsetDateTime startOfDay(LocalDate date) {
        return date.atStartOfDay(RIYADH).toOffsetDateTime();
    }

    public static LocalDate riyadhDate(OffsetDateTime time) {
        return time.atZoneSameInstant(RIYADH).toLocalDate();
    }
}
