package com.shopnear.repository;

import com.shopnear.entity.Product;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface ProductRepository extends JpaRepository<Product, String> {
    List<Product> findByShopIdAndAvailableTrue(String shopId);
    List<Product> findByShopId(String shopId);

    @Query("SELECT p FROM Product p WHERE p.shop.id = :shopId AND p.available = true AND " +
           "(:categoryId IS NULL OR p.category.id = :categoryId) AND " +
           "(:search IS NULL OR LOWER(p.name) LIKE LOWER(CONCAT('%', :search, '%')))")
    List<Product> searchShopProducts(
            @Param("shopId") String shopId,
            @Param("categoryId") String categoryId,
            @Param("search") String search
    );
}
