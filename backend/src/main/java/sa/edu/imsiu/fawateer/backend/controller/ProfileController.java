package sa.edu.imsiu.fawateer.backend.controller;

import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import jakarta.validation.Valid;
import sa.edu.imsiu.fawateer.backend.dto.FcmTokenRequest;
import sa.edu.imsiu.fawateer.backend.dto.SettingsRequest;
import sa.edu.imsiu.fawateer.backend.dto.UserResponse;
import sa.edu.imsiu.fawateer.backend.service.ProfileService;

/** The user id always comes from the token, never the request, so nobody can change another user's data. */
@RestController
@RequestMapping("/api/me")
public class ProfileController {

    private final ProfileService profileService;

    public ProfileController(ProfileService profileService) {
        this.profileService = profileService;
    }

    @GetMapping
    public UserResponse me(@AuthenticationPrincipal Jwt jwt) {
        return profileService.getProfile(userId(jwt));
    }

    @PostMapping("/consent")
    public UserResponse acceptConsent(@AuthenticationPrincipal Jwt jwt) {
        return profileService.acceptConsent(userId(jwt));
    }

    @PutMapping("/fcm-token")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void saveFcmToken(@AuthenticationPrincipal Jwt jwt, @Valid @RequestBody FcmTokenRequest request) {
        profileService.saveFcmToken(userId(jwt), request.token());
    }

    @PutMapping("/settings")
    public UserResponse updateSettings(@AuthenticationPrincipal Jwt jwt, @Valid @RequestBody SettingsRequest request) {
        return profileService.updateSettings(userId(jwt), request);
    }

    private static UUID userId(Jwt jwt) {
        return UUID.fromString(jwt.getSubject());
    }
}
