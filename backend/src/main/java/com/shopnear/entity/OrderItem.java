package com.shopnear.entity;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "order_items")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class OrderItem {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private String id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "order_id", nullable = false)
    private Order order;

    @Column(name = "product_id", nullable = false)
    private String productId;

    @Column(name = "product_name", nullable = false)
    private String productName;

    @Column(name = "requested_price", nullable = false)
    private double requestedPrice;

    @Column(name = "confirmed_price")
    private Double confirmedPrice;

    @Column(name = "requested_quantity", nullable = false)
    private int requestedQuantity;

    @Column(name = "confirmed_quantity")
    private Integer confirmedQuantity;

    @Column(name = "is_available")
    private Boolean available;

    @Column(name = "image_url")
    private String imageUrl;
}
