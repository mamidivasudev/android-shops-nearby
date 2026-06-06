package com.shopnear.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotBlank;
import lombok.Data;
import java.util.List;

@Data
public class OrderRequest {
    @JsonProperty("shop_id")
    @NotBlank(message = "Shop ID is required")
    private String shopId;

    @NotEmpty(message = "Order items cannot be empty")
    private List<OrderItemRequest> items;

    @JsonProperty("customer_note")
    private String customerNote;

    @JsonProperty("ocr_image_url")
    private String ocrImageUrl;
}
