package com.shopnear.repository;

import com.shopnear.entity.Order;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface OrderRepository extends JpaRepository<Order, String> {
    List<Order> findByCustomerIdOrderByCreatedAtDesc(String customerId);

    @Query("SELECT o FROM Order o WHERE o.shop.id = :shopId AND (:status IS NULL OR o.status = :status) ORDER BY o.createdAt DESC")
    List<Order> findByShopIdAndStatus(
            @Param("shopId") String shopId,
            @Param("status") Order.OrderStatus status
    );

    List<Order> findAllByOrderByCreatedAtDesc();
}
