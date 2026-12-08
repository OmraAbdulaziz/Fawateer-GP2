package sa.edu.imsiu.fawateer.backend.service;

import java.time.Clock;
import java.time.OffsetDateTime;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import sa.edu.imsiu.fawateer.backend.dto.SettingsRequest;
import sa.edu.imsiu.fawateer.backend.dto.UserResponse;
import sa.edu.imsiu.fawateer.backend.entity.User;
import sa.edu.imsiu.fawateer.backend.repository.UserRepository;

/** The logged-in user's own data: profile, consent, phone token and settings. */
@Service
public class ProfileService {

    private final UserRepository userRepository;
    private final Clock clock;

    public ProfileService(UserRepository userRepository, Clock clock) {
        this.userRepository = userRepository;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public UserResponse getProfile(UUID userId) {
        return UserResponse.from(findUser(userId));
    }

    /** Records the PDPL consent once. Accepting again keeps the first time. */
    @Transactional
    public UserResponse acceptConsent(UUID userId) {
        User user = findUser(userId);
        if (user.getConsentAcceptedAt() == null) {
            user.setConsentAcceptedAt(OffsetDateTime.now(clock));
        }
        return UserResponse.from(user);
    }

    @Transactional
    public void saveFcmToken(UUID userId, String token) {
        findUser(userId).setFcmToken(token);
    }

    @Transactional
    public UserResponse updateSettings(UUID userId, SettingsRequest request) {
        User user = findUser(userId);
        user.setPreferredLanguage(request.preferredLanguage());
        user.setNotifyNewReceipts(request.notifyNewReceipts());
        user.setNotifyDeadlines(request.notifyDeadlines());
        return UserResponse.from(user);
    }

    private User findUser(UUID userId) {
        return userRepository.findById(userId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Please log in again."));
    }
}
