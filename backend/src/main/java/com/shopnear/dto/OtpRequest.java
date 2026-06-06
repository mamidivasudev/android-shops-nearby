package com.shopnear.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class OtpRequest {
    @NotBlank(message = "Mobile is required")
    private String mobile;

    private String otp;

    private String verificationId;
}
