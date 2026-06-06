package com.shopnear.controller;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.model.PutObjectRequest;
import software.amazon.awssdk.services.s3.presigner.S3Presigner;
import software.amazon.awssdk.services.s3.presigner.model.PresignedPutObjectRequest;
import software.amazon.awssdk.services.s3.presigner.model.PutObjectPresignRequest;
import jakarta.servlet.http.HttpServletRequest;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.Duration;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/upload")
public class UploadController {
    private static final Logger logger = LoggerFactory.getLogger(UploadController.class);

    @Value("${app.s3.bucket-name}")
    private String bucketName;

    @Value("${app.s3.access-key}")
    private String accessKey;

    @Value("${app.s3.region}")
    private String region;

    @PostMapping("/presigned-url")
    public ResponseEntity<Map<String, String>> getPresignedUrl(@RequestBody Map<String, String> payload) {
        String folder = payload.getOrDefault("folder", "general");
        String filename = payload.getOrDefault("filename", "image.jpg");
        String contentType = payload.getOrDefault("content_type", "image/jpeg");

        String uniqueFilename = UUID.randomUUID() + "_" + filename;
        String key = folder + "/" + uniqueFilename;

        Map<String, String> response = new HashMap<>();

        if ("mock-access-key".equals(accessKey)) {
            logger.info("Using mock presigned URL for local file uploads.");
            // Return local endpoints for mockup/testing
            String localPutUrl = "http://10.0.2.2:8080/api/upload/local?key=" + key;
            String finalUrl = "http://10.0.2.2:8080/api/upload/files/" + key;

            response.put("presigned_url", localPutUrl);
            response.put("final_url", finalUrl);
            return ResponseEntity.ok(response);
        }

        try {
            // Generate standard AWS S3 presigned URL
            try (S3Presigner presigner = S3Presigner.builder()
                    .region(software.amazon.awssdk.regions.Region.of(region))
                    .credentialsProvider(software.amazon.awssdk.auth.credentials.StaticCredentialsProvider.create(
                            software.amazon.awssdk.auth.credentials.AwsBasicCredentials.create(accessKey, "mock-secret-key")
                    ))
                    .build()) {

                PutObjectRequest objectRequest = PutObjectRequest.builder()
                        .bucket(bucketName)
                        .key(key)
                        .contentType(contentType)
                        .build();

                PutObjectPresignRequest presignRequest = PutObjectPresignRequest.builder()
                        .signatureDuration(Duration.ofMinutes(15))
                        .putObjectRequest(objectRequest)
                        .build();

                PresignedPutObjectRequest presignedRequest = presigner.presignPutObject(presignRequest);
                String presignedUrl = presignedRequest.url().toString();
                String finalUrl = String.format("https://%s.s3.amazonaws.com/%s", bucketName, key);

                response.put("presigned_url", presignedUrl);
                response.put("final_url", finalUrl);
            }
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            logger.error("Failed to generate presigned S3 URL: {}", e.getMessage());
            // Fallback to local upload
            String localPutUrl = "http://10.0.2.2:8080/api/upload/local?key=" + key;
            String finalUrl = "http://10.0.2.2:8080/api/upload/files/" + key;
            response.put("presigned_url", localPutUrl);
            response.put("final_url", finalUrl);
            return ResponseEntity.ok(response);
        }
    }

    // Handles the PUT upload directly when testing locally
    @PutMapping("/local")
    public ResponseEntity<Void> uploadLocalFile(
            @RequestParam String key,
            HttpServletRequest request) {
        try {
            Path path = Paths.get("uploads", key);
            Files.createDirectories(path.getParent());

            try (InputStream is = request.getInputStream();
                 FileOutputStream fos = new FileOutputStream(path.toFile())) {
                byte[] buffer = new byte[4096];
                int bytesRead;
                while ((bytesRead = is.read(buffer)) != -1) {
                    fos.write(buffer, 0, bytesRead);
                }
            }
            logger.info("Successfully uploaded file locally to: {}", path.toAbsolutePath());
            return ResponseEntity.ok().build();
        } catch (Exception e) {
            logger.error("Failed to save local upload file: {}", e.getMessage());
            return ResponseEntity.internalServerError().build();
        }
    }

    // Serves the locally uploaded files
    @GetMapping("/files/{folder}/{filename}")
    public ResponseEntity<byte[]> getFile(
            @PathVariable String folder,
            @PathVariable String filename) {
        try {
            Path path = Paths.get("uploads", folder, filename);
            if (Files.exists(path)) {
                byte[] data = Files.readAllBytes(path);
                String contentType = Files.probeContentType(path);
                if (contentType == null) contentType = "image/jpeg";
                return ResponseEntity.ok()
                        .header("Content-Type", contentType)
                        .body(data);
            }
        } catch (Exception e) {
            logger.error("Failed to serve file: {}", e.getMessage());
        }
        return ResponseEntity.notFound().build();
    }
}
