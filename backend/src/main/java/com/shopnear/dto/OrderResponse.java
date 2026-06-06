package com.shopnear.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class OrderResponse {
    private String id;

    @JsonProperty("customer_id")
    private String customerId;

    @JsonProperty("shop_id")
    private String shopId;

    @JsonProperty("shop_name")
    private String shopName;

    private List<OrderItemResponse> items;
    private String status;

    @JsonProperty("delivery_type")
    private String deliveryType;

    @JsonProperty("delivery_address")
    private String deliveryAddress;

    @JsonProperty("total_amount")
    private Double totalAmount;

    @JsonProperty("delivery_charge")
    private Double deliveryCharge;

    @JsonProperty("customer_note")
    private String customerNote;

    @JsonProperty("ocr_image_url")
    private String ocrImageUrl;

    @JsonProperty("created_at")
    private String createdAt;

    @JsonProperty("updated_at")
    private String updatedAt;
}
