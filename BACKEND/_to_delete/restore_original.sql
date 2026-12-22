-- =====================================================
-- restore_original.sql
-- Restores the ORIGINAL product data. Customers, carts of other
-- products and addresses are not touched. Safe to run more than once.
-- Products: 10   (ids 31 to 40)
-- =====================================================
SET NAMES utf8mb4;   -- keeps accents such as the e in "sauteing" intact
USE ecodb;

-- 1) Categories (ids match the frontend: 1 Electronics, 2 Groceries, 3 Clothes)
INSERT INTO category (category_id, category_name) VALUES
(1, 'Electronics'), (2, 'Groceries'), (3, 'Clothes')
ON DUPLICATE KEY UPDATE category_name = VALUES(category_name);

-- 2) Product owner admin(s). The JSON only has the display name, so the e-mail below
--    is a placeholder. Password for every admin created here: admin123
--    (BCrypt hash). Skipped automatically if the e-mail already exists.
INSERT INTO sys_user (first_name, last_name, email, password, phone, role)
SELECT 'New', 'Admin', 'newadmin@ecodb.com', '$2a$10$LsxNf/PqSVhg5Va2nmHyXOkiFVFgAimPe9sSj97pmlk9qHKZn/VIG', '1234567903', 'ROLE_ADMIN' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM sys_user WHERE email = 'newadmin@ecodb.com');
SET @admin_3 := (SELECT user_id FROM sys_user WHERE email = 'newadmin@ecodb.com');
INSERT IGNORE INTO sys_admin (admin_id) VALUES (@admin_3);

-- 3) Remove every current product (images, cart items, wish-list rows and
--    reviews of those products are removed with them by the foreign keys)
DELETE FROM product WHERE product_id > 0;

-- 4) Original products
INSERT INTO product (product_id, admin_id, category_id, product_name, price, is_available,
                     creation_date, pro_description, details, quantity_in_stock, size, color) VALUES
(31, @admin_3, 2, 'Organic Whole Milk', 5.99, TRUE, '2025-06-08 10:35:30', 'Farm-fresh organic whole milk from grass-fed cows raised on sustainable pastures. Rich in essential vitamins A, D, and B12, plus high-quality protein and calcium for strong bones. No added hormones, antibiotics, or artificial ingredients. Perfectly creamy texture with a naturally sweet taste, ideal for drinking, cereal, coffee, baking, and cooking. Sourced from local dairy farms committed to ethical animal treatment and environmental stewardship. 1-gallon jug with convenient resealable cap for freshness.', NULL, 220, NULL, NULL),
(32, @admin_3, 2, 'Premium Angus Ground Beef', 12.99, TRUE, '2025-06-08 10:35:50', '100% grass-fed Angus ground beef, 85% lean, sourced from premium cattle raised on open pastures without antibiotics, hormones, or artificial feed additives. Rich, robust flavor with perfect marbling for juicy burgers, meatballs, tacos, pasta sauces, and casseroles. Humanely raised cattle graze on nutrient-rich grasses, resulting in beef higher in omega-3 fatty acids and vitamins. Vacuum-sealed for maximum freshness and food safety. Family pack size perfect for meal planning and batch cooking.', NULL, 249, NULL, NULL),
(33, @admin_3, 2, 'Artisan Sourdough Bread', 4.49, TRUE, '2025-06-08 10:36:00', 'Handcrafted sourdough bread made with organic stone-ground flour and traditional wild yeast starter cultured for over 100 years. Crispy golden crust gives way to a tender, tangy interior with complex flavors developed through slow fermentation. Perfect for gourmet sandwiches, avocado toast, or alongside soups and stews. Baked fresh daily using time-honored European techniques. No preservatives or artificial additives - just flour, water, salt, and time. Stays fresh for days and makes excellent French toast.', NULL, 300, NULL, NULL),
(34, @admin_3, 2, 'Organic Baby Spinach', 3.99, TRUE, '2025-06-08 10:36:11', 'Fresh organic baby spinach leaves, tender and nutrient-dense, grown in pristine conditions without pesticides, herbicides, or synthetic fertilizers. Rich in iron, folate, vitamin K, and antioxidants like lutein for eye health. Perfect for fresh salads, green smoothies, sandwiches, pasta dishes, and sautéing. Pre-washed and ready to eat for convenience. Mild, sweet flavor appeals to all ages. Packaged in breathable containers to maintain optimal freshness and crispness. Supports sustainable farming practices.', NULL, 208, NULL, NULL),
(35, @admin_3, 2, 'Wild Alaskan Salmon Fillets', 18.99, TRUE, '2025-06-08 10:36:23', 'Premium wild-caught Alaskan salmon fillets from pristine Arctic waters, rich in heart-healthy omega-3 fatty acids, high-quality protein, and essential vitamins D and B12. Sustainably harvested using responsible fishing practices that protect marine ecosystems. Firm, flaky texture with a rich, clean flavor that''s never fishy. Perfect for grilling, baking, pan-searing, or cedar plank cooking. Individually vacuum-sealed portions for convenience and freshness. No artificial colors or preservatives - just pure, natural salmon at its finest.', NULL, 240, NULL, NULL),
(36, @admin_3, 2, 'Organic Free-Range Eggs', 6.49, TRUE, '2025-06-08 10:36:33', 'Grade A large organic eggs from happy hens raised on spacious pastures with access to outdoor areas for natural foraging. Fed certified organic, non-GMO feed without antibiotics or hormones. Rich golden yolks indicate superior nutrition and flavor compared to conventional eggs. Higher in omega-3s, vitamin E, and beta-carotene. Perfect for scrambling, baking, poaching, or making fresh pasta. Shells are strong and clean, indicating healthy hens. Supports humane farming practices and animal welfare standards.', NULL, 270, NULL, NULL),
(37, @admin_3, 2, 'Honeycrisp Apples', 4.99, TRUE, '2025-06-08 10:36:48', 'Fresh, crisp Honeycrisp apples with the perfect balance of sweet and tart flavors, grown in premium orchards and hand-selected for quality and size consistency. Each apple delivers a satisfying crunch with juicy, refreshing flesh that stays white longer than other varieties. Rich in dietary fiber, vitamin C, and antioxidants for immune support. Excellent for fresh snacking, fruit salads, baking pies and crisps, or adding natural sweetness to salads. Keeps fresh for weeks when properly stored. No wax coating - just natural apple goodness.', NULL, 228, NULL, NULL),
(38, @admin_3, 2, 'Greek Style Yogurt', 5.99, TRUE, '2025-06-08 10:36:58', 'Thick, creamy Greek-style yogurt made from organic milk through traditional straining methods that remove excess whey, concentrating the protein and creating a luxuriously smooth texture. Packed with probiotics for digestive health and gut microbiome support. High in protein to help maintain muscle mass and keep you satisfied longer. Versatile ingredient perfect for breakfast parfaits with berries and granola, smoothie bowls, healthy baking substitutions, or as a base for savory dips and sauces. No artificial flavors or preservatives.', NULL, 260, NULL, NULL),
(39, @admin_3, 2, 'Extra Virgin Olive Oil', 12.99, TRUE, '2025-06-08 10:37:07', 'Cold-pressed extra virgin olive oil from hand-picked Mediterranean olives harvested at peak ripeness for optimal flavor and nutrition. Rich, fruity flavor with notes of grass and pepper, perfect for finishing dishes, salad dressings, marinades, and light sautéing. High in heart-healthy monounsaturated fats and powerful antioxidants like vitamin E and polyphenols. First cold-press extraction preserves delicate flavors and beneficial compounds. Dark glass bottle protects from light degradation. Certified authentic by international olive oil standards.', NULL, 210, NULL, NULL),
(40, @admin_3, 2, 'Organic Brown Rice', 8.0, TRUE, '2025-06-08 10:37:16', 'Long-grain organic brown rice with a nutty, earthy flavor and satisfying chewy texture that retains the nutritious bran and germ layers. Rich in fiber, protein, B vitamins, magnesium, and selenium for sustained energy and overall health. Grown without pesticides, herbicides, or synthetic fertilizers on sustainable farms. Perfect as a side dish, base for grain bowls, stuffing for vegetables, or in hearty soups and stews. Cooks in 45 minutes to fluffy perfection. Resealable bag maintains freshness and prevents pests.', NULL, 294, NULL, NULL);

-- 5) Original product images (paths are stored relative to the uploads folder)
INSERT INTO product_image (image_id, product_id, image_url, is_main) VALUES
(70, 31, 'products/20250608110624-a136f8e9.webp', TRUE),
(71, 31, 'products/20250608110636-9b42b8b3.png', FALSE),
(72, 31, 'products/20250608110655-60e36814.webp', FALSE),
(73, 31, 'products/20250608110705-64690854.png', FALSE),
(74, 32, 'products/20250608110731-be645a49.jpg', TRUE),
(75, 32, 'products/20250608110745-6f9bb29d.webp', FALSE),
(76, 32, 'products/20250608110750-9bf0024d.png', FALSE),
(77, 33, 'products/20250608110818-10ae688d.webp', FALSE),
(78, 33, 'products/20250608110824-ab3691fe.jpg', TRUE),
(79, 33, 'products/20250608110845-66182a83.jpg', FALSE),
(80, 33, 'products/20250608110854-fa3f2e27.jpg', FALSE),
(81, 34, 'products/20250608110927-c800cf60.jpg', TRUE),
(82, 34, 'products/20250608110937-d9a2f1ee.jpg', FALSE),
(83, 34, 'products/20250608110951-21658501.webp', FALSE),
(84, 35, 'products/20250608111017-671f794c.jpg', TRUE),
(85, 35, 'products/20250608111028-a01f50c6.jpg', FALSE),
(86, 35, 'products/20250608111041-9ccd7dc6.jpg', FALSE),
(87, 35, 'products/20250608111051-d8d018fe.webp', FALSE),
(88, 36, 'products/20250608111154-4b3d3367.webp', TRUE),
(89, 36, 'products/20250608111205-05150a0c.webp', FALSE),
(90, 36, 'products/20250608111215-8db88bd7.png', FALSE),
(91, 36, 'products/20250608111223-e6a95e91.jpg', FALSE),
(92, 37, 'products/20250608111241-29324859.webp', TRUE),
(93, 37, 'products/20250608111251-4514d2ad.webp', FALSE),
(94, 37, 'products/20250608111258-61b54c0a.jpeg', FALSE),
(95, 37, 'products/20250608111303-47d7bf6e.webp', FALSE),
(107, 38, 'products/20250608111942-b7bbcdcb.png', TRUE),
(108, 38, 'products/20250608111953-a2576612.avif', FALSE),
(109, 38, 'products/20250608111958-d04daad2.jpg', FALSE),
(110, 38, 'products/20250608112004-9da9030c.jpeg', FALSE),
(99, 39, 'products/20250608111503-9a4b813b.jpg', TRUE),
(100, 39, 'products/20250608111513-a0a3b346.webp', FALSE),
(101, 39, 'products/20250608111519-e047f037.jpg', FALSE),
(102, 39, 'products/20250608111524-2f0276a4.webp', FALSE),
(103, 40, 'products/20250608111648-a39c6d43.webp', TRUE),
(104, 40, 'products/20250608111701-1359b358.webp', FALSE),
(105, 40, 'products/20250608111707-305f875d.webp', FALSE),
(106, 40, 'products/20250608111713-e3634c53.jpg', FALSE);

-- Check
SELECT c.category_name, COUNT(DISTINCT p.product_id) AS products, COUNT(i.image_id) AS images
FROM category c
LEFT JOIN product p ON p.category_id = c.category_id
LEFT JOIN product_image i ON i.product_id = p.product_id
GROUP BY c.category_id, c.category_name ORDER BY c.category_id;
