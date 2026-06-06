package com.shopnear.service;

import com.shopnear.dto.CategoryResponse;
import com.shopnear.dto.ProductRequest;
import com.shopnear.dto.ProductResponse;
import com.shopnear.entity.Category;
import com.shopnear.entity.Product;
import com.shopnear.entity.Shop;
import com.shopnear.exception.ResourceNotFoundException;
import com.shopnear.repository.CategoryRepository;
import com.shopnear.repository.ProductRepository;
import com.shopnear.repository.ShopRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class ProductService {

    private final ProductRepository productRepository;
    private final ShopRepository shopRepository;
    private final CategoryRepository categoryRepository;

    public ProductService(ProductRepository productRepository, ShopRepository shopRepository, CategoryRepository categoryRepository) {
        this.productRepository = productRepository;
        this.shopRepository = shopRepository;
        this.categoryRepository = categoryRepository;
    }

    @Transactional(readOnly = true)
    public List<ProductResponse> getShopProducts(String shopId, String categoryId, String search) {
        List<Product> products = productRepository.searchShopProducts(shopId, categoryId, search);
        return products.stream().map(this::mapToProductResponse).collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<CategoryResponse> getShopCategories(String shopId) {
        // Return all categories, but in a real app, you could filter by those present in shop's product list
        List<Category> categories = categoryRepository.findAll();
        return categories.stream().map(cat -> CategoryResponse.builder()
                .id(cat.getId())
                .name(cat.getName())
                .productCount(10) // mock count
                .build()).collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<ProductResponse> getOwnerProducts(String shopId) {
        List<Product> products = productRepository.findByShopId(shopId);
        return products.stream().map(this::mapToProductResponse).collect(Collectors.toList());
    }

    @Transactional
    public ProductResponse addProduct(String shopId, ProductRequest req) {
        Shop shop = shopRepository.findById(shopId)
                .orElseThrow(() -> new ResourceNotFoundException("Shop not found"));

        Category category = categoryRepository.findById(req.getCategoryId())
                .orElseThrow(() -> new ResourceNotFoundException("Category not found"));

        Product product = Product.builder()
                .name(req.getName())
                .description(req.getDescription())
                .imageUrl(req.getImageUrl())
                .price(req.getPrice())
                .stockQuantity(req.getStockQuantity())
                .unit(req.getUnit())
                .available(req.isAvailable())
                .shop(shop)
                .category(category)
                .build();

        return mapToProductResponse(productRepository.save(product));
    }

    @Transactional
    public ProductResponse updateProduct(String productId, ProductRequest req) {
        Product product = productRepository.findById(productId)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found"));

        Category category = categoryRepository.findById(req.getCategoryId())
                .orElseThrow(() -> new ResourceNotFoundException("Category not found"));

        product.setName(req.getName());
        product.setDescription(req.getDescription());
        if (req.getImageUrl() != null) {
            product.setImageUrl(req.getImageUrl());
        }
        product.setPrice(req.getPrice());
        product.setStockQuantity(req.getStockQuantity());
        product.setUnit(req.getUnit());
        product.setAvailable(req.isAvailable());
        product.setCategory(category);

        return mapToProductResponse(productRepository.save(product));
    }

    @Transactional
    public void deleteProduct(String productId) {
        if (!productRepository.existsById(productId)) {
            throw new ResourceNotFoundException("Product not found");
        }
        productRepository.deleteById(productId);
    }

    public ProductResponse mapToProductResponse(Product product) {
        return ProductResponse.builder()
                .id(product.getId())
                .shopId(product.getShop().getId())
                .categoryId(product.getCategory().getId())
                .name(product.getName())
                .description(product.getDescription())
                .price(product.getPrice())
                .stockQuantity(product.getStockQuantity())
                .imageUrl(product.getImageUrl())
                .isAvailable(product.isAvailable())
                .unit(product.getUnit())
                .build();
    }
}
