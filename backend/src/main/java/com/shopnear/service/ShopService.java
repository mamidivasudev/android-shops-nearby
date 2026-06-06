package com.shopnear.service;

import com.shopnear.dto.ShopResponse;
import com.shopnear.entity.Category;
import com.shopnear.entity.Shop;
import com.shopnear.entity.User;
import com.shopnear.exception.BadRequestException;
import com.shopnear.exception.ResourceNotFoundException;
import com.shopnear.repository.CategoryRepository;
import com.shopnear.repository.ShopRepository;
import com.shopnear.repository.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.*;
import java.util.stream.Collectors;

@Service
public class ShopService {

    private final ShopRepository shopRepository;
    private final UserRepository userRepository;
    private final CategoryRepository categoryRepository;

    public ShopService(ShopRepository shopRepository, UserRepository userRepository, CategoryRepository categoryRepository) {
        this.shopRepository = shopRepository;
        this.userRepository = userRepository;
        this.categoryRepository = categoryRepository;
    }

    @Transactional(readOnly = true)
    public List<ShopResponse> getNearbyShops(double lat, double lng, double radiusKm) {
        List<Shop> shops = shopRepository.findNearbyShops(lat, lng, radiusKm);
        return shops.stream()
                .map(shop -> {
                    double dist = calculateDistance(lat, lng, shop.getLatitude(), shop.getLongitude());
                    ShopResponse res = mapToShopResponse(shop);
                    res.setDistanceKm(dist);
                    return res;
                })
                .sorted(Comparator.comparing(ShopResponse::getDistanceKm))
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public ShopResponse getShopById(String shopId) {
        Shop shop = shopRepository.findById(shopId)
                .orElseThrow(() -> new ResourceNotFoundException("Shop not found"));
        return mapToShopResponse(shop);
    }

    @Transactional(readOnly = true)
    public ShopResponse getOwnerShop(String ownerId) {
        Shop shop = shopRepository.findByOwnerId(ownerId)
                .orElseThrow(() -> new ResourceNotFoundException("Shop not found for this owner"));
        return mapToShopResponse(shop);
    }

    @Transactional
    public ShopResponse registerShop(String ownerId, Map<String, Object> data) {
        if (shopRepository.findByOwnerId(ownerId).isPresent()) {
            throw new BadRequestException("Owner already has a shop registered");
        }

        User owner = userRepository.findById(ownerId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        if (owner.getRole() != User.UserRole.SHOP_OWNER) {
            throw new BadRequestException("User role is not SHOP_OWNER");
        }

        Shop shop = Shop.builder()
                .name((String) data.get("name"))
                .description((String) data.get("description"))
                .address((String) data.get("address"))
                .imageUrl((String) data.get("image_url"))
                .latitude(Double.parseDouble(data.get("latitude").toString()))
                .longitude(Double.parseDouble(data.get("longitude").toString()))
                .owner(owner)
                .open(true)
                .approved(false) // requires admin approval initially
                .categories(resolveCategories(data.get("category_ids")))
                .build();

        Shop saved = shopRepository.save(shop);
        return mapToShopResponse(saved);
    }

    @Transactional
    public ShopResponse updateShop(String shopId, Map<String, Object> data) {
        Shop shop = shopRepository.findById(shopId)
                .orElseThrow(() -> new ResourceNotFoundException("Shop not found"));

        if (data.containsKey("name")) shop.setName((String) data.get("name"));
        if (data.containsKey("description")) shop.setDescription((String) data.get("description"));
        if (data.containsKey("address")) shop.setAddress((String) data.get("address"));
        if (data.containsKey("image_url")) shop.setImageUrl((String) data.get("image_url"));
        if (data.containsKey("latitude")) shop.setLatitude(Double.parseDouble(data.get("latitude").toString()));
        if (data.containsKey("longitude")) shop.setLongitude(Double.parseDouble(data.get("longitude").toString()));
        if (data.containsKey("is_open")) shop.setOpen(Boolean.parseBoolean(data.get("is_open").toString()));
        if (data.containsKey("category_ids")) shop.setCategories(resolveCategories(data.get("category_ids")));

        Shop saved = shopRepository.save(shop);
        return mapToShopResponse(saved);
    }

    @Transactional
    public ShopResponse setApprovalStatus(String shopId, boolean approved) {
        Shop shop = shopRepository.findById(shopId)
                .orElseThrow(() -> new ResourceNotFoundException("Shop not found"));
        shop.setApproved(approved);
        return mapToShopResponse(shopRepository.save(shop));
    }

    @Transactional(readOnly = true)
    public List<ShopResponse> getAllShops() {
        return shopRepository.findAll().stream()
                .map(this::mapToShopResponse)
                .collect(Collectors.toList());
    }

    @SuppressWarnings("unchecked")
    private Set<Category> resolveCategories(Object categoryIdsObj) {
        if (categoryIdsObj == null) return Collections.emptySet();
        List<String> ids;
        if (categoryIdsObj instanceof List) {
            ids = (List<String>) categoryIdsObj;
        } else {
            ids = Arrays.asList(categoryIdsObj.toString().split(","));
        }
        return new HashSet<>(categoryRepository.findAllById(ids));
    }

    private double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
        double theta = lon1 - lon2;
        double dist = Math.sin(Math.toRadians(lat1)) * Math.sin(Math.toRadians(lat2))
                + Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2)) * Math.cos(Math.toRadians(theta));
        dist = Math.acos(dist);
        dist = Math.toDegrees(dist);
        dist = dist * 60 * 1.1515 * 1.609344; // to Kilometers
        return Math.round(dist * 100.0) / 100.0;
    }

    public ShopResponse mapToShopResponse(Shop shop) {
        List<String> categoryIds = shop.getCategories() != null
                ? shop.getCategories().stream().map(Category::getId).collect(Collectors.toList())
                : Collections.emptyList();

        return ShopResponse.builder()
                .id(shop.getId())
                .name(shop.getName())
                .description(shop.getDescription())
                .address(shop.getAddress())
                .ownerId(shop.getOwner().getId())
                .photoUrl(shop.getImageUrl())
                .latitude(shop.getLatitude())
                .longitude(shop.getLongitude())
                .open(shop.isOpen())
                .active(shop.isApproved()) // Shop active = approved
                .homeDeliveryEnabled(true)
                .deliveryCharge(40.0)
                .rating(4.5) // mock rating
                .reviewCount(12) // mock review count
                .phone(shop.getOwner().getMobile())
                .categoryIds(categoryIds)
                .openTime("09:00 AM")
                .closeTime("09:00 PM")
                .build();
    }
}
