package com.example.ecodb.config;

import com.example.ecodb.Repository.AdminRepository;
import com.example.ecodb.Repository.CategoryRepository;
import com.example.ecodb.Repository.ProductRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;

/**
 * The database is created and seeded by Flyway, not by this class:
 * <ul>
 *   <li>{@code db/migration/V1__create_schema.sql}: tables and constraints</li>
 *   <li>{@code db/migration/V2__seed_data.sql}: categories, admins, products and their images</li>
 * </ul>
 * Flyway runs each script once, before the application starts. This runner only reports
 * what the database holds, so a missing seed is visible in the startup log.
 */
@Slf4j
@Component
@RequiredArgsConstructor
@ConditionalOnProperty(name = "app.db.initialize", havingValue = "true", matchIfMissing = true)
public class DataInitializer implements CommandLineRunner {

    private final CategoryRepository categoryRepository;
    private final AdminRepository adminRepository;
    private final ProductRepository productRepository;

    @Override
    public void run(String... args) {
        long categories = categoryRepository.count();
        long admins = adminRepository.count();
        long products = productRepository.count();

        if (categories == 0 || admins == 0 || products == 0) {
            log.warn("Seed data missing: {} categories, {} admins, {} products. "
                    + "Flyway seeds only an empty database; to reseed, drop the ecodb database and restart.",
                    categories, admins, products);
        } else {
            log.info("Database ready: {} categories, {} admins, {} products", categories, admins, products);
        }
    }
}
