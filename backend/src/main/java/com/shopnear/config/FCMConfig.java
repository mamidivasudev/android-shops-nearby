package com.shopnear.config;

import com.google.auth.oauth2.GoogleCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.io.Resource;
import org.springframework.core.io.ResourceLoader;
import java.io.InputStream;

@Configuration
public class FCMConfig {
    private static final Logger logger = LoggerFactory.getLogger(FCMConfig.class);

    private final ResourceLoader resourceLoader;

    @Value("${app.firebase.config-path}")
    private String firebaseConfigPath;

    public FCMConfig(ResourceLoader resourceLoader) {
        this.resourceLoader = resourceLoader;
    }

    @Bean
    public FirebaseApp firebaseApp() {
        try {
            Resource resource = resourceLoader.getResource(firebaseConfigPath);
            if (resource.exists()) {
                InputStream serviceAccount = resource.getInputStream();
                FirebaseOptions options = FirebaseOptions.builder()
                        .setCredentials(GoogleCredentials.fromStream(serviceAccount))
                        .build();

                if (FirebaseApp.getApps().isEmpty()) {
                    return FirebaseApp.initializeApp(options);
                } else {
                    return FirebaseApp.getInstance();
                }
            } else {
                logger.warn("Firebase credentials file not found at: {}. FCM service will operate in mock mode.", firebaseConfigPath);
            }
        } catch (Exception e) {
            logger.error("Error initializing Firebase App, running in mock mode: {}", e.getMessage());
        }
        return null;
    }
}
