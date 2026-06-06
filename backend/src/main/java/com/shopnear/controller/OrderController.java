package com.shopnear.controller;

import com.shopnear.dto.OrderAvailabilityUpdateRequest;
import com.shopnear.dto.OrderRequest;
import com.shopnear.dto.OrderResponse;
import com.shopnear.security.UserPrincipal;
import com.shopnear.service.OrderService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class OrderController {

    private final OrderService orderService;

    public OrderController(OrderService orderService) {
        this.orderService = orderService;
    }

    // Customer Endpoints
    @PostMapping("/orders")
    public ResponseEntity<OrderResponse> placeOrder(
            @AuthenticationPrincipal UserPrincipal principal,
            @Valid @RequestBody OrderRequest request) {
        return ResponseEntity.ok(orderService.placeOrder(principal.getUser().getId(), request));
    }

    @GetMapping("/orders")
    public ResponseEntity<List<OrderResponse>> getCustomerOrders(@AuthenticationPrincipal UserPrincipal principal) {
        return ResponseEntity.ok(orderService.getCustomerOrders(principal.getUser().getId()));
    }

    @GetMapping("/orders/{id}")
    public ResponseEntity<OrderResponse> getOrderById(@PathVariable String id) {
        return ResponseEntity.ok(orderService.getOrderById(id));
    }

    @PutMapping("/orders/{id}/confirm")
    public ResponseEntity<OrderResponse> confirmAvailability(
            @PathVariable String id,
            @AuthenticationPrincipal UserPrincipal principal,
            @RequestBody Map<String, Boolean> payload) {
        boolean accept = payload.getOrDefault("accept", true);
        return ResponseEntity.ok(orderService.confirmAvailability(id, accept, principal.getUser().getId()));
    }

    @PutMapping("/orders/{id}/delivery")
    public ResponseEntity<OrderResponse> setDeliveryType(
            @PathVariable String id,
            @AuthenticationPrincipal UserPrincipal principal,
            @RequestBody Map<String, String> payload) {
        String deliveryType = payload.get("delivery_type");
        String deliveryAddress = payload.get("delivery_address");
        return ResponseEntity.ok(orderService.setDeliveryType(id, deliveryType, deliveryAddress, principal.getUser().getId()));
    }

    // Owner Endpoints
    @GetMapping("/owner/orders")
    public ResponseEntity<List<OrderResponse>> getOwnerOrders(
            @AuthenticationPrincipal UserPrincipal principal,
            @RequestParam(required = false) String status) {
        return ResponseEntity.ok(orderService.getOwnerOrders(principal.getUser().getId(), status));
    }

    @PutMapping("/owner/orders/{id}/availability")
    public ResponseEntity<OrderResponse> updateItemAvailability(
            @PathVariable String id,
            @Valid @RequestBody OrderAvailabilityUpdateRequest request) {
        return ResponseEntity.ok(orderService.updateItemAvailability(id, request.getItems()));
    }

    @PostMapping("/owner/orders/{id}/confirm")
    public ResponseEntity<OrderResponse> sendAvailabilityConfirmation(@PathVariable String id) {
        return ResponseEntity.ok(orderService.sendAvailabilityConfirmation(id));
    }

    @PutMapping("/owner/orders/{id}/status")
    public ResponseEntity<OrderResponse> updateOrderStatus(
            @PathVariable String id,
            @RequestBody Map<String, String> payload) {
        String status = payload.get("status");
        return ResponseEntity.ok(orderService.updateOrderStatus(id, status));
    }
}
