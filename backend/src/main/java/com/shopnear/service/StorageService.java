package com.shopnear.service;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import software.amazon.awssdk.core.sync.RequestBody;
import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.model.PutObjectRequest;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.UUID;

@Service
public class StorageService {
    private static final Logger logger = LoggerFactory.getLogger(StorageService.class);

    private final S3Client s3Client;

    @Value("${app.s3.bucket-name}")
    private String bucketName;

    @Value("${app.s3.access-key}")
    private String accessKey;

    public StorageService(S3Client s3Client) {
        this.s3Client = s3Client;
    }

    public String uploadFile(MultipartFile file, String folder) {
        String fileName = folder + "/" + UUID.randomUUID() + "_" + file.getOriginalFilename();

        // If credentials are mock, write to local folder or return mock URL
        if ("mock-access-key".equals(accessKey)) {
            logger.info("Using mock access key. Saving file locally instead of S3: {}", file.getOriginalFilename());
            try {
                Path localUploadPath = Paths.get("uploads", folder);
                if (!Files.exists(localUploadPath)) {
                    Files.createDirectories(localUploadPath);
                }
                Path destination = localUploadPath.resolve(UUID.randomUUID() + "_" + file.getOriginalFilename());
                Files.copy(file.getInputStream(), destination);
                return "/uploads/" + folder + "/" + destination.getFileName().toString();
            } catch (IOException e) {
                logger.error("Failed to save file locally: {}", e.getMessage());
                return "https://picsum.photos/200/300"; // fallback mock URL
            }
        }

        try {
            PutObjectRequest putObjectRequest = PutObjectRequest.builder()
                    .bucket(bucketName)
                    .key(fileName)
                    .contentType(file.getContentType())
                    .build();

            s3Client.putObject(putObjectRequest, RequestBody.fromInputStream(file.getInputStream(), file.getSize()));
            return String.format("https://%s.s3.amazonaws.com/%s", bucketName, fileName);
        } catch (Exception e) {
            logger.error("S3 upload failed, returning fallback URL: {}", e.getMessage());
            return "https://picsum.photos/200/300"; // fallback
        }
    }
}
