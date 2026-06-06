package com.shopnear.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.PositiveOrZero;
import lombok.Data;

@Data
public class ProductRequest {
    @NotBlank(message = "Product name is required")
    private String name;

    @JsonProperty("shop_id")
    private String shopId;

    private String description;

    @JsonProperty("image_url")
    private String imageUrl;

    @PositiveOrZero(message = "Price must be positive or zero")
    private double price;

    @JsonProperty("stock_quantity")
    private int stockQuantity = 0;

    @JsonProperty("category_id")
    @NotBlank(message = "Category id is required")
    private String categoryId;

    private String unit = "piece";

    @JsonProperty("is_available")
    private boolean isAvailable = true;
}
