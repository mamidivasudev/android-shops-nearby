package com.shopnear.service;

import com.shopnear.dto.*;
import com.shopnear.entity.*;
import com.shopnear.exception.BadRequestException;
import com.shopnear.exception.ResourceNotFoundException;
import com.shopnear.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class OrderService {

    private final OrderRepository orderRepository;
    private final ShopRepository shopRepository;
    private final ProductRepository productRepository;
    private final UserRepository userRepository;
    private final FCMService fcmService;

    public OrderService(OrderRepository orderRepository, ShopRepository shopRepository,
                        ProductRepository productRepository, UserRepository userRepository,
                        FCMService fcmService) {
        this.orderRepository = orderRepository;
        this.shopRepository = shopRepository;
        this.productRepository = productRepository;
        this.userRepository = userRepository;
        this.fcmService = fcmService;
    }

    @Transactional
    public OrderResponse placeOrder(String customerId, OrderRequest request) {
        User customer = userRepository.findById(customerId)
                .orElseThrow(() -> new ResourceNotFoundException("Customer not found"));

        Shop shop = shopRepository.findById(request.getShopId())
                .orElseThrow(() -> new ResourceNotFoundException("Shop not found"));

        Order order = Order.builder()
                .customer(customer)
                .shop(shop)
                .status(Order.OrderStatus.REQUEST_SENT)
                .deliveryType(Order.DeliveryType.SELF_PICKUP)
                .customerNote(request.getCustomerNote())
                .ocrImageUrl(request.getOcrImageUrl())
                .items(new ArrayList<>())
                .build();

        List<OrderItem> items = request.getItems().stream().map(itemReq -> {
            Product product = productRepository.findById(itemReq.getProductId())
                    .orElseThrow(() -> new ResourceNotFoundException("Product not found: " + itemReq.getProductId()));

            return OrderItem.builder()
                    .order(order)
                    .productId(product.getId())
                    .productName(product.getName())
                    .requestedPrice(product.getPrice())
                    .requestedQuantity(itemReq.getQuantity())
                    .imageUrl(product.getImageUrl())
                    .build();
        }).collect(Collectors.toList());

        order.setItems(items);
        Order saved = orderRepository.save(order);

        // Notify Shop Owner
        if (shop.getOwner().getFcmToken() != null) {
            fcmService.sendPushNotification(
                    shop.getOwner().getFcmToken(),
                    "New Request Received",
                    "A customer has requested items from your shop. Review availability now!"
            );
        }

        return mapToOrderResponse(saved);
    }

    @Transactional(readOnly = true)
    public List<OrderResponse> getCustomerOrders(String customerId) {
        return orderRepository.findByCustomerIdOrderByCreatedAtDesc(customerId).stream()
                .map(this::mapToOrderResponse)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public OrderResponse getOrderById(String orderId) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));
        return mapToOrderResponse(order);
    }

    @Transactional
    public OrderResponse confirmAvailability(String orderId, boolean accept, String customerId) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));

        if (!order.getCustomer().getId().equals(customerId)) {
            throw new BadRequestException("Only the customer of this order can confirm it");
        }

        if (order.getStatus() != Order.OrderStatus.SHOP_REVIEWING && order.getStatus() != Order.OrderStatus.REQUEST_SENT) {
            // Extensible transition guard
        }

        if (accept) {
            order.setStatus(Order.OrderStatus.ACCEPTED);
            // Calculate totals
            double subtotal = 0.0;
            for (OrderItem item : order.getItems()) {
                if (Boolean.TRUE.equals(item.getAvailable())) {
                    double price = item.getConfirmedPrice() != null ? item.getConfirmedPrice() : item.getRequestedPrice();
                    int qty = item.getConfirmedQuantity() != null ? item.getConfirmedQuantity() : item.getRequestedQuantity();
                    subtotal += price * qty;
                }
            }
            order.setTotalAmount(subtotal);
            order.setDeliveryCharge(order.getDeliveryType() == Order.DeliveryType.HOME_DELIVERY ? 40.0 : 0.0);
        } else {
            order.setStatus(Order.OrderStatus.CANCELLED);
        }

        Order saved = orderRepository.save(order);

        // Notify Shop Owner
        if (order.getShop().getOwner().getFcmToken() != null) {
            fcmService.sendPushNotification(
                    order.getShop().getOwner().getFcmToken(),
                    "Order Status Updated",
                    "Order #" + order.getId().substring(0, 8).toUpperCase() + " has been " + (accept ? "Accepted" : "Cancelled") + " by the customer."
            );
        }

        return mapToOrderResponse(saved);
    }

    @Transactional
    public OrderResponse setDeliveryType(String orderId, String deliveryTypeStr, String deliveryAddress, String customerId) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));

        if (!order.getCustomer().getId().equals(customerId)) {
            throw new BadRequestException("Only the customer of this order can change delivery settings");
        }

        Order.DeliveryType deliveryType = Order.DeliveryType.valueOf(deliveryTypeStr.toUpperCase());
        order.setDeliveryType(deliveryType);
        order.setDeliveryAddress(deliveryAddress);

        if (deliveryType == Order.DeliveryType.HOME_DELIVERY) {
            order.setDeliveryCharge(40.0);
        } else {
            order.setDeliveryCharge(0.0);
        }

        return mapToOrderResponse(orderRepository.save(order));
    }

    @Transactional(readOnly = true)
    public List<OrderResponse> getOwnerOrders(String ownerId, String statusStr) {
        Shop shop = shopRepository.findByOwnerId(ownerId)
                .orElseThrow(() -> new ResourceNotFoundException("Shop not found for this owner"));

        Order.OrderStatus status = null;
        if (statusStr != null && !statusStr.trim().isEmpty()) {
            try {
                status = Order.OrderStatus.valueOf(statusStr.toUpperCase());
            } catch (IllegalArgumentException e) {
                // ignore invalid status, return all
            }
        }

        return orderRepository.findByShopIdAndStatus(shop.getId(), status).stream()
                .map(this::mapToOrderResponse)
                .collect(Collectors.toList());
    }

    @Transactional
    public OrderResponse updateItemAvailability(String orderId, List<ItemAvailabilityRequest> itemRequests) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));

        for (ItemAvailabilityRequest req : itemRequests) {
            OrderItem item = order.getItems().stream()
                    .filter(i -> i.getId().equals(req.getOrderItemId()))
                    .findFirst()
                    .orElseThrow(() -> new ResourceNotFoundException("Order item not found: " + req.getOrderItemId()));

            item.setAvailable(req.isAvailable());
            item.setConfirmedQuantity(req.getConfirmedQuantity());
            item.setConfirmedPrice(req.getConfirmedPrice());
        }

        order.setStatus(Order.OrderStatus.SHOP_REVIEWING);
        Order saved = orderRepository.save(order);
        return mapToOrderResponse(saved);
    }

    @Transactional
    public OrderResponse sendAvailabilityConfirmation(String orderId) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));

        order.setStatus(Order.OrderStatus.SHOP_REVIEWING);
        Order saved = orderRepository.save(order);

        // Notify Customer
        if (order.getCustomer().getFcmToken() != null) {
            fcmService.sendPushNotification(
                    order.getCustomer().getFcmToken(),
                    "Shop Availability Response",
                    "Shop has reviewed your order #" + order.getId().substring(0, 8).toUpperCase() + ". Review the details and confirm!"
            );
        }

        return mapToOrderResponse(saved);
    }

    @Transactional
    public OrderResponse updateOrderStatus(String orderId, String statusStr) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));

        Order.OrderStatus status = Order.OrderStatus.valueOf(statusStr.toUpperCase());
        order.setStatus(status);

        // If status is OUT_FOR_DELIVERY / DELIVERED, adjust product inventory
        if (status == Order.OrderStatus.DELIVERED) {
            for (OrderItem item : order.getItems()) {
                if (Boolean.TRUE.equals(item.getAvailable())) {
                    Product product = productRepository.findById(item.getProductId()).orElse(null);
                    if (product != null) {
                        int confirmedQty = item.getConfirmedQuantity() != null ? item.getConfirmedQuantity() : item.getRequestedQuantity();
                        product.setStockQuantity(Math.max(0, product.getStockQuantity() - confirmedQty));
                        productRepository.save(product);
                    }
                }
            }
        }

        Order saved = orderRepository.save(order);

        // Notify Customer
        if (order.getCustomer().getFcmToken() != null) {
            String title = "Order Status: " + status.name().replace('_', ' ');
            String body = "Your order #" + order.getId().substring(0, 8).toUpperCase() + " status is now: " + status.name();
            fcmService.sendPushNotification(order.getCustomer().getFcmToken(), title, body);
        }

        return mapToOrderResponse(saved);
    }

    @Transactional(readOnly = true)
    public List<OrderResponse> getAllOrders(String statusStr, String shopId, String customerId) {
        List<Order> orders = orderRepository.findAllByOrderByCreatedAtDesc();

        if (statusStr != null && !statusStr.trim().isEmpty()) {
            Order.OrderStatus status = Order.OrderStatus.valueOf(statusStr.toUpperCase());
            orders = orders.stream().filter(o -> o.getStatus() == status).collect(Collectors.toList());
        }

        if (shopId != null && !shopId.trim().isEmpty()) {
            orders = orders.stream().filter(o -> o.getShop().getId().equals(shopId)).collect(Collectors.toList());
        }

        if (customerId != null && !customerId.trim().isEmpty()) {
            orders = orders.stream().filter(o -> o.getCustomer().getId().equals(customerId)).collect(Collectors.toList());
        }

        return orders.stream().map(this::mapToOrderResponse).collect(Collectors.toList());
    }

    private OrderResponse mapToOrderResponse(Order order) {
        DateTimeFormatter formatter = DateTimeFormatter.ISO_DATE_TIME;
        List<OrderItemResponse> itemResponses = order.getItems().stream().map(item -> OrderItemResponse.builder()
                .id(item.getId())
                .productId(item.getProductId())
                .productName(item.getProductName())
                .requestedPrice(item.getRequestedPrice())
                .confirmedPrice(item.getConfirmedPrice())
                .requestedQuantity(item.getRequestedQuantity())
                .confirmedQuantity(item.getConfirmedQuantity())
                .available(item.getAvailable())
                .imageUrl(item.getImageUrl())
                .build()).collect(Collectors.toList());

        return OrderResponse.builder()
                .id(order.getId())
                .customerId(order.getCustomer().getId())
                .shopId(order.getShop().getId())
                .shopName(order.getShop().getName())
                .items(itemResponses)
                .status(order.getStatus().name())
                .deliveryType(order.getDeliveryType().name())
                .deliveryAddress(order.getDeliveryAddress())
                .totalAmount(order.getTotalAmount())
                .deliveryCharge(order.getDeliveryCharge())
                .customerNote(order.getCustomerNote())
                .ocrImageUrl(order.getOcrImageUrl())
                .createdAt(order.getCreatedAt().format(formatter))
                .updatedAt(order.getUpdatedAt().format(formatter))
                .build();
    }
}
