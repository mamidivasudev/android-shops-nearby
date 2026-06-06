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
public class ProductResponse {
    private String id;

    @JsonProperty("shop_id")
    private String shopId;

    @JsonProperty("category_id")
    private String categoryId;

    private String name;
    private String description;
    private double price;

    @JsonProperty("stock_quantity")
    private int stockQuantity;

    @JsonProperty("image_url")
    private String imageUrl;

    @JsonProperty("is_available")
    private boolean isAvailable;

    private String unit;
}
