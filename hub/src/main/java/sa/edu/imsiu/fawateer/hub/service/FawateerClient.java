package sa.edu.imsiu.fawateer.hub.service;

import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.time.Duration;
import java.util.HexFormat;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.web.client.HttpStatusCodeException;
import org.springframework.web.client.RestClient;

import sa.edu.imsiu.fawateer.hub.dto.FawateerAnswer;

/** Signs a receipt with the shared secret (HMAC-SHA256) and sends it to Fawateer's ingest endpoint. */
@Service
public class FawateerClient {

    private final RestClient restClient;
    private final String ingestUrl;
    private final byte[] secret;

    public FawateerClient(@Value("${hub.fawateer-ingest-url}") String ingestUrl,
                          @Value("${hub.ingest-secret}") String secret) {
        SimpleClientHttpRequestFactory timeouts = new SimpleClientHttpRequestFactory();
        timeouts.setConnectTimeout(Duration.ofSeconds(3)); // a stopped backend is noticed quickly
        timeouts.setReadTimeout(Duration.ofSeconds(90));   // the AI may take a while to answer
        this.restClient = RestClient.builder().requestFactory(timeouts).build();
        this.ingestUrl = ingestUrl;
        this.secret = secret.getBytes(StandardCharsets.UTF_8);
    }

    /** Returns Fawateer's answer even for 4xx/5xx; throws RestClientException if Fawateer cannot be reached. */
    public FawateerAnswer send(byte[] json) {
        try {
            ResponseEntity<String> response = restClient.post()
                    .uri(ingestUrl)
                    .contentType(MediaType.APPLICATION_JSON)
                    .header("X-Hub-Signature", sign(json))
                    .body(json)
                    .retrieve()
                    .toEntity(String.class);
            return new FawateerAnswer(response.getStatusCode().value(), response.getBody());
        } catch (HttpStatusCodeException e) {
            return new FawateerAnswer(e.getStatusCode().value(), e.getResponseBodyAsString(StandardCharsets.UTF_8));
        }
    }

    /** HMAC-SHA256 of the exact body bytes, as lowercase hex; Fawateer recalculates it to check the sender. */
    private String sign(byte[] json) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(secret, "HmacSHA256"));
            return HexFormat.of().formatHex(mac.doFinal(json));
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException("HmacSHA256 is not available.", e);
        }
    }
}
