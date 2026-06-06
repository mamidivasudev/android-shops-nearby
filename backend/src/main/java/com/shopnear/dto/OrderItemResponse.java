package com.shopnear.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class OrderItemResponse {
    private String id;

    @JsonProperty("product_id")
    private String productId;

    @JsonProperty("product_name")
    private String productName;

    @JsonProperty("requested_price")
    private double requestedPrice;

    @JsonProperty("confirmed_price")
    private Double confirmedPrice;

    @JsonProperty("requested_quantity")
    private int requestedQuantity;

    @JsonProperty("confirmed_quantity")
    private Integer confirmedQuantity;

    @JsonProperty("is_available")
    private Boolean available;

    @JsonProperty("image_url")
    private String imageUrl;
}
