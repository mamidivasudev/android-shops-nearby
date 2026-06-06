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
public class ShopResponse {
    private String id;

    @JsonProperty("owner_id")
    private String ownerId;

    private String name;
    private String description;
    private String address;
    private double latitude;
    private double longitude;

    @JsonProperty("photo_url")
    private String photoUrl;

    private double rating;

    @JsonProperty("review_count")
    private int reviewCount;

    @JsonProperty("is_open")
    private boolean open;

    @JsonProperty("is_active")
    private boolean active;

    @JsonProperty("home_delivery_enabled")
    private boolean homeDeliveryEnabled;

    @JsonProperty("delivery_charge")
    private double deliveryCharge;

    @JsonProperty("distance_km")
    private Double distanceKm;

    @JsonProperty("category_ids")
    private List<String> categoryIds;

    private String phone;

    @JsonProperty("open_time")
    private String openTime;

    @JsonProperty("close_time")
    private String closeTime;
}
