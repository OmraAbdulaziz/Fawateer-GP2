package sa.edu.imsiu.fawateer.hub.config;

import javax.sql.DataSource;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.jdbc.DataSourceBuilder;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.jdbc.core.simple.JdbcClient;

/** Second connection, to the shops' pos_db, which the Hub reads with plain SQL like an outside system. */
@Configuration
public class PosDatabaseConfig {

    @Bean
    public JdbcClient posJdbcClient(@Value("${hub.pos-db-url}") String url,
                                    @Value("${spring.datasource.username}") String username,
                                    @Value("${spring.datasource.password}") String password) {
        // Not exposed as a DataSource bean, so Spring Boot keeps hub_db as the main database.
        DataSource posDataSource = DataSourceBuilder.create()
                .url(url)
                .username(username)
                .password(password)
                .build();
        return JdbcClient.create(posDataSource);
    }
}
