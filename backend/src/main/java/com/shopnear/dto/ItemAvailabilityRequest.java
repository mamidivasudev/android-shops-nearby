package com.shopnear.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class ItemAvailabilityRequest {
    @JsonProperty("order_item_id")
    @NotBlank(message = "Order item ID is required")
    private String orderItemId;

    @JsonProperty("is_available")
    private boolean available;

    @JsonProperty("confirmed_quantity")
    private int confirmedQuantity;

    @JsonProperty("confirmed_price")
    private double confirmedPrice;
}
