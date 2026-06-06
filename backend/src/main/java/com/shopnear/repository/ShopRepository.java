package com.shopnear.repository;

import com.shopnear.entity.Shop;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import java.util.List;
import java.util.Optional;

@Repository
public interface ShopRepository extends JpaRepository<Shop, String> {
    Optional<Shop> findByOwnerId(String ownerId);

    @Query(value = "SELECT * FROM shops s WHERE s.is_approved = true AND " +
            "(6371 * acos(cos(radians(:lat)) * cos(radians(s.latitude)) * " +
            "cos(radians(s.longitude) - radians(:lng)) + sin(radians(:lat)) * " +
            "sin(radians(s.latitude)))) <= :radius", nativeQuery = true)
    List<Shop> findNearbyShops(
            @Param("lat") double lat,
            @Param("lng") double lng,
            @Param("radius") double radius
    );
}
