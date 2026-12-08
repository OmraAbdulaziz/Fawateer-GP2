package sa.edu.imsiu.fawateer.backend.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import java.time.Clock;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.util.Optional;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.web.server.ResponseStatusException;

import sa.edu.imsiu.fawateer.backend.config.AppConfig;
import sa.edu.imsiu.fawateer.backend.dto.LoginRequest;
import sa.edu.imsiu.fawateer.backend.entity.User;
import sa.edu.imsiu.fawateer.backend.repository.UserRepository;

/** Security requirement: lock the account after 5 failed login attempts. */
class AuthServiceTest {

    private final Clock fixedClock = Clock.fixed(Instant.parse("2026-10-04T09:00:00Z"), AppConfig.RIYADH);
    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder(4); // low cost = fast test
    private final UserRepository userRepository = mock(UserRepository.class);
    private final AuthService authService =
            new AuthService(userRepository, passwordEncoder, mock(JwtEncoder.class), fixedClock, 24);

    private User omar;

    @BeforeEach
    void setUp() {
        omar = new User();
        omar.setEmail("omar@example.com");
        omar.setPasswordHash(passwordEncoder.encode("Demo@1234"));
        when(userRepository.findByEmail("omar@example.com")).thenReturn(Optional.of(omar));
    }

    @Test
    void fifthWrongPasswordLocksTheAccountFor15Minutes() {
        for (int attempt = 1; attempt <= 4; attempt++) {
            assertThat(statusOfLogin("wrong-password")).isEqualTo(HttpStatus.UNAUTHORIZED);
        }

        assertThat(statusOfLogin("wrong-password")).isEqualTo(HttpStatus.LOCKED);
        assertThat(omar.getLockedUntil()).isEqualTo(OffsetDateTime.now(fixedClock).plusMinutes(15));
    }

    @Test
    void correctPasswordIsRefusedWhileTheAccountIsLocked() {
        omar.setLockedUntil(OffsetDateTime.now(fixedClock).plusMinutes(10));

        assertThat(statusOfLogin("Demo@1234")).isEqualTo(HttpStatus.LOCKED);
    }

    private HttpStatus statusOfLogin(String password) {
        try {
            authService.login(new LoginRequest("omar@example.com", password));
            return HttpStatus.OK;
        } catch (ResponseStatusException e) {
            return HttpStatus.valueOf(e.getStatusCode().value());
        }
    }

    @Test
    void wrongEmailGivesTheSameMessageAsWrongPassword() {
        assertThatThrownBy(() -> authService.login(new LoginRequest("nobody@example.com", "x")))
                .isInstanceOf(ResponseStatusException.class)
                .hasMessageContaining("Email or password is incorrect.");
    }
}
