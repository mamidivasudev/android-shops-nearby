package com.shopnear.service;

import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.Message;
import com.google.firebase.messaging.Notification;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

@Service
public class FCMService {
    private static final Logger logger = LoggerFactory.getLogger(FCMService.class);

    public void sendPushNotification(String fcmToken, String title, String body) {
        if (fcmToken == null || fcmToken.trim().isEmpty()) {
            logger.warn("FCM token is empty, skipping push notification: {} - {}", title, body);
            return;
        }

        logger.info("Sending push notification to token {}: [{}] {}", fcmToken, title, body);

        try {
            Message message = Message.builder()
                    .setToken(fcmToken)
                    .setNotification(Notification.builder()
                            .setTitle(title)
                            .setBody(body)
                            .build())
                    .build();

            String response = FirebaseMessaging.getInstance().send(message);
            logger.info("Successfully sent message: {}", response);
        } catch (Exception e) {
            logger.error("Failed to send Firebase push notification: {}", e.getMessage());
        }
    }
}
