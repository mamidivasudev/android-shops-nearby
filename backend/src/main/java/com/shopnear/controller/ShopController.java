package com.shopnear.controller;

import com.shopnear.dto.CategoryResponse;
import com.shopnear.dto.ProductResponse;
import com.shopnear.dto.ShopResponse;
import com.shopnear.security.UserPrincipal;
import com.shopnear.service.ProductService;
import com.shopnear.service.ShopService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class ShopController {

    private final ShopService shopService;
    private final ProductService productService;

    public ShopController(ShopService shopService, ProductService productService) {
        this.shopService = shopService;
        this.productService = productService;
    }

    // Public / Customer endpoints
    @GetMapping("/shops/nearby")
    public ResponseEntity<List<ShopResponse>> getNearbyShops(
            @RequestParam double lat,
            @RequestParam double lng,
            @RequestParam(defaultValue = "5.0") double radius) {
        return ResponseEntity.ok(shopService.getNearbyShops(lat, lng, radius));
    }

    @GetMapping("/shops/{id}")
    public ResponseEntity<ShopResponse> getShopById(@PathVariable String id) {
        return ResponseEntity.ok(shopService.getShopById(id));
    }

    @GetMapping("/shops/{id}/categories")
    public ResponseEntity<List<CategoryResponse>> getShopCategories(@PathVariable String id) {
        return ResponseEntity.ok(productService.getShopCategories(id));
    }

    @GetMapping("/shops/{id}/products")
    public ResponseEntity<List<ProductResponse>> getShopProducts(
            @PathVariable String id,
            @RequestParam(required = false) String categoryId,
            @RequestParam(required = false) String search) {
        return ResponseEntity.ok(productService.getShopProducts(id, categoryId, search));
    }

    // Owner endpoints
    @GetMapping("/owner/shop")
    public ResponseEntity<ShopResponse> getOwnerShop(@AuthenticationPrincipal UserPrincipal principal) {
        return ResponseEntity.ok(shopService.getOwnerShop(principal.getUser().getId()));
    }

    @PostMapping("/owner/shop")
    public ResponseEntity<ShopResponse> registerShop(
            @AuthenticationPrincipal UserPrincipal principal,
            @RequestBody Map<String, Object> payload) {
        return ResponseEntity.ok(shopService.registerShop(principal.getUser().getId(), payload));
    }

    @PutMapping("/owner/shop/{shopId}")
    public ResponseEntity<ShopResponse> updateShop(
            @PathVariable String shopId,
            @RequestBody Map<String, Object> payload) {
        return ResponseEntity.ok(shopService.updateShop(shopId, payload));
    }
}
