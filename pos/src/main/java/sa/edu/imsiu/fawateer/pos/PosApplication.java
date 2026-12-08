package sa.edu.imsiu.fawateer.pos;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/** The Mock POS page: a simple cash register that creates invoices in pos_db (http://localhost:8081). */
@SpringBootApplication
public class PosApplication {

    public static void main(String[] args) {
        SpringApplication.run(PosApplication.class, args);
    }
}
