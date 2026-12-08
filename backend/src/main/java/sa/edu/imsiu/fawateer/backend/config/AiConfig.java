package sa.edu.imsiu.fawateer.backend.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.env.Environment;

import com.google.genai.Client;
import com.google.genai.types.HttpOptions;
import com.google.genai.types.HttpRetryOptions;

/** The Gemini client behind Spring AI's ChatModel, created here only to set a timeout and retries. */
// proxyBeanMethods = false: Spring AI needs this bean before Spring can proxy configuration classes.
@Configuration(proxyBeanMethods = false)
public class AiConfig {

    // Read from Environment, not @Value, because placeholders are not resolved this early.
    @Bean
    public Client googleGenAiClient(Environment environment) {
        String apiKey = environment.getRequiredProperty("spring.ai.google.genai.api-key");
        int timeoutSeconds = environment.getRequiredProperty("fawateer.ai-timeout-seconds", Integer.class);

        HttpOptions options = HttpOptions.builder()
                .timeout(timeoutSeconds * 1000) // covers the whole call, including retries
                // Retries when Gemini is busy (503 or 429): 3 tries in total.
                .retryOptions(HttpRetryOptions.builder().attempts(3).build())
                .build();
        return Client.builder().apiKey(apiKey).httpOptions(options).build();
    }
}
