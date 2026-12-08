package sa.edu.imsiu.fawateer.hub;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

/**
 * The Mock Hub: the neutral party between the shops and Fawateer (port 8082). It forwards only invoices
 * of consenting customers, without personal data and with sensitive item names encrypted.
 */
@SpringBootApplication
@EnableScheduling // needed for the polling job in HubService
public class HubApplication {

    public static void main(String[] args) {
        SpringApplication.run(HubApplication.class, args);
    }
}
