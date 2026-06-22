package com.simon.examplus.config;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.context.annotation.Configuration;

@Data
@Configuration
@ConfigurationProperties(prefix = "ai")
public class AiConfig {
    private String baseUrl = "https://api.deepseek.com/v1";
    private String apiKey = "your-api-key-here";
    private String model = "deepseek-chat";
    private boolean enabled = true;
    private int timeout = 60;
}
