package com.shopnear.dto;

import jakarta.validation.constraints.NotEmpty;
import lombok.Data;
import java.util.List;

@Data
public class OrderAvailabilityUpdateRequest {
    @NotEmpty(message = "Items list cannot be empty")
    private List<ItemAvailabilityRequest> items;
}
