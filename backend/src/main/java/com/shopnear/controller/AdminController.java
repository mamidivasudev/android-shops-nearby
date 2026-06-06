package com.shopnear.controller;

import com.shopnear.dto.ShopResponse;
import com.shopnear.dto.UserResponse;
import com.shopnear.entity.Order;
import com.shopnear.entity.Shop;
import com.shopnear.entity.User;
import com.shopnear.exception.ResourceNotFoundException;
import com.shopnear.repository.OrderRepository;
import com.shopnear.repository.ShopRepository;
import com.shopnear.repository.UserRepository;
import com.shopnear.service.ShopService;
import com.shopnear.service.AuthService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/admin")
public class AdminController {

    private final ShopRepository shopRepository;
    private final UserRepository userRepository;
    private final OrderRepository orderRepository;
    private final ShopService shopService;
    private final AuthService authService;

    public AdminController(ShopRepository shopRepository, UserRepository userRepository,
                           OrderRepository orderRepository, ShopService shopService,
                           AuthService authService) {
        this.shopRepository = shopRepository;
        this.userRepository = userRepository;
        this.orderRepository = orderRepository;
        this.shopService = shopService;
        this.authService = authService;
    }

    @GetMapping("/stats")
    public ResponseEntity<Map<String, Object>> getStats() {
        long totalShops = shopRepository.count();
        long totalCustomers = userRepository.count(); // total user count
        long totalOrders = orderRepository.count();

        double totalRevenue = orderRepository.findAll().stream()
                .filter(o -> o.getStatus() == Order.OrderStatus.DELIVERED)
                .mapToDouble(Order::getTotalAmount)
                .sum();

        Map<String, Object> stats = new HashMap<>();
        stats.put("totalShops", totalShops);
        stats.put("totalCustomers", totalCustomers);
        stats.put("totalOrders", totalOrders);
        stats.put("totalRevenue", totalRevenue);

        return ResponseEntity.ok(stats);
    }

    // Shop management
    @GetMapping("/shops")
    public ResponseEntity<List<ShopResponse>> getAllShops() {
        return ResponseEntity.ok(shopService.getAllShops());
    }

    @PutMapping("/shops/{id}/approve")
    public ResponseEntity<ShopResponse> approveShop(@PathVariable String id) {
        return ResponseEntity.ok(shopService.setApprovalStatus(id, true));
    }

    @PutMapping("/shops/{id}/toggle-status")
    public ResponseEntity<ShopResponse> toggleShopStatus(@PathVariable String id) {
        Shop shop = shopRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Shop not found"));
        shop.setOpen(!shop.isOpen());
        return ResponseEntity.ok(shopService.mapToShopResponse(shopRepository.save(shop)));
    }

    // User management
    @GetMapping("/users")
    public ResponseEntity<List<UserResponse>> getAllUsers() {
        return ResponseEntity.ok(userRepository.findAll().stream()
                .map(authService::mapToUserResponse)
                .collect(Collectors.toList()));
    }

    @PutMapping("/users/{id}/toggle-status")
    public ResponseEntity<UserResponse> toggleUserStatus(@PathVariable String id) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        user.setActive(!user.isActive());
        return ResponseEntity.ok(authService.mapToUserResponse(userRepository.save(user)));
    }
}
