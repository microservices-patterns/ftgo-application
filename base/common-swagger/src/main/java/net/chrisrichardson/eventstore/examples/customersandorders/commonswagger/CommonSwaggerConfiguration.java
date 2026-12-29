package net.chrisrichardson.eventstore.examples.customersandorders.commonswagger;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class CommonSwaggerConfiguration {

    @Bean
    public OpenAPI openApi(@Value("${spring.application.name:ftgo}") String applicationName) {
        return new OpenAPI().info(new Info().title(applicationName).version("1.0"));
    }

}
