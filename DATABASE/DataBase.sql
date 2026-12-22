-- =====================================================
-- ecodb_full_setup.sql
-- DROPS and recreates the whole ecodb database, then loads:
--   categories, admins, and the 40 ORIGINAL products with their images.
-- Admin logins: admin1@ecodb.com / admin2@ecodb.com / newadmin@ecodb.com
--   (password for all: admin123, stored as a BCrypt hash)
-- Image files are expected in <backend>/uploads/products/
-- =====================================================
SET NAMES utf8mb4;

drop database if exists ecodb;
CREATE DATABASE ecodb;
use ecodb;

drop table if exists sys_user;
CREATE TABLE sys_user(
user_id			BIGINT		 							NOT NULL auto_increment,
first_name		VARCHAR(50)  							NOT NULL,
last_name		VARCHAR(50)  							NOT NULL,
email 			VARCHAR(100) 							NOT NULL unique,
password  	 	VARCHAR(100) 							NOT NULL,
phone 			VARCHAR(20) 							NOT NULL unique,
register_date	timestamp not null default now(),
role 			ENUM('ROLE_Customer','ROLE_ADMIN')	NOT NULL,
image           VARCHAR(255),

CONSTRAINT user_pk PRIMARY KEY (user_id)

);

drop table if exists customer;
CREATE TABLE customer(
customer_id		BIGINT				NOT NULL,
points			double DEFAULT 0,
CONSTRAINT customer_PK PRIMARY KEY (customer_id),
CONSTRAINT customer_FK FOREIGN KEY (customer_id) REFERENCES sys_user (user_id) ON DELETE CASCADE ON UPDATE CASCADE
);

drop table if exists sys_admin;
CREATE TABLE sys_admin(
admin_id		BIGINT		NOT NULL,
is_active		boolean		default true,
CONSTRAINT admin_PK PRIMARY KEY (admin_id),
CONSTRAINT admin_FK FOREIGN KEY (admin_id) REFERENCES sys_user (user_id) ON DELETE CASCADE ON UPDATE CASCADE
);

drop table if exists credit_card;
CREATE TABLE credit_card(
card_id			BIGINT				NOT NULL auto_increment,
user_id			BIGINT				NOT NULL,
provider		VARCHAR(50)			NOT NULL,
account_number	VARCHAR(50)			NOT NULL,
expire_date		TIMESTAMP			NOT NULL,
is_default		BOOLEAN				NOT NULL,
CONSTRAINT card_PK PRIMARY KEY (card_id),
CONSTRAINT card_FK FOREIGN KEY (user_id) REFERENCES sys_user (user_id) ON DELETE CASCADE ON UPDATE CASCADE
);

drop table if exists address;
CREATE TABLE address(
address_id		BIGINT 				NOT NULL auto_increment,
customer_id		BIGINT				NOT NULL,
street			VARCHAR(100) 		NOT NULL,
city			VARCHAR(50) 		NOT NULL,
state			VARCHAR(50) 		NOT NULL,
zipcode         VARCHAR(20),
address_type	ENUM('WORK','HOME') NOT NULL,
is_default      BOOLEAN             DEFAULT false,
CONSTRAINT address_PK PRIMARY KEY (address_id),
CONSTRAINT address_FK FOREIGN KEY (customer_id) REFERENCES customer (customer_id) ON DELETE CASCADE ON UPDATE CASCADE
);

drop table if exists category;
CREATE TABLE category(
category_id		BIGINT		NOT NULL auto_increment,
category_name	VARCHAR(50)	NOT NULL,
CONSTRAINT category_pk PRIMARY KEY (category_id)
);

drop table if exists promotion;
CREATE TABLE promotion(
promotion_id		BIGINT		NOT NULL auto_increment,
promo_name			VARCHAR(50)	NOT NULL,
promo_description	VARCHAR(255),
discount			DECIMAL(5,2)	NOT NULL,
start_date			TIMESTAMP	NOT NULL,
end_date			TIMESTAMP	NOT NULL,
CONSTRAINT promotion_PK PRIMARY KEY (promotion_id)
);

drop table if exists promotion_category;
CREATE TABLE promotion_category(
category_id		BIGINT		NOT NULL,
promotion_id	BIGINT		NOT NULL,
CONSTRAINT promotion_category_PK PRIMARY KEY (category_id,promotion_id),
CONSTRAINT promotion_category_FK1 FOREIGN KEY (category_id) REFERENCES category (category_id) ON DELETE CASCADE ON UPDATE CASCADE,
CONSTRAINT promotion_category_FK2 FOREIGN KEY (promotion_id) REFERENCES promotion (promotion_id) ON DELETE CASCADE ON UPDATE CASCADE
);

drop table if exists product;
CREATE TABLE product(
product_id		BIGINT 		NOT NULL auto_increment,
admin_id		BIGINT		NOT NULL,
category_id		BIGINT		NOT NULL,
product_name    VARCHAR(100) NOT NULL,
price			double		NOT NULL,
is_available	boolean		default true,
creation_date	timestamp	default now(),
pro_description VARCHAR(1000),
details         TEXT,
quantity_in_stock INT       DEFAULT 0,
size            VARCHAR(50),
color           VARCHAR(50),
CONSTRAINT product_pk PRIMARY KEY (product_id),
CONSTRAINT product_fk1 FOREIGN KEY (admin_id) REFERENCES sys_admin (admin_id) ON DELETE CASCADE ON UPDATE CASCADE,
CONSTRAINT product_fk2 FOREIGN KEY (category_id) REFERENCES category (category_id) ON UPDATE CASCADE
);

-- New table for product images
drop table if exists product_image;
CREATE TABLE product_image(
image_id		BIGINT		NOT NULL auto_increment,
product_id		BIGINT		NOT NULL,
image_url		VARCHAR(255)	NOT NULL,
is_main			BOOLEAN		DEFAULT false,
CONSTRAINT image_pk PRIMARY KEY (image_id),
CONSTRAINT image_fk FOREIGN KEY (product_id) REFERENCES product (product_id) ON DELETE CASCADE ON UPDATE CASCADE
);

drop table if exists shopping_cart;
CREATE TABLE shopping_cart(
cart_id			BIGINT		NOT NULL auto_increment,
customer_id		BIGINT		NOT NULL UNIQUE,
cart_status		ENUM('Active','Completed') DEFAULT 'Active',
created_at      TIMESTAMP   DEFAULT NOW(),
updated_at      TIMESTAMP   DEFAULT NOW() ON UPDATE NOW(),
CONSTRAINT cart_PK PRIMARY KEY (cart_id),
CONSTRAINT cart_FK FOREIGN KEY (customer_id) REFERENCES customer (customer_id) ON DELETE CASCADE ON UPDATE CASCADE
);

drop table if exists cart_item;
CREATE TABLE cart_item(
cart_id			BIGINT		NOT NULL,
product_id		BIGINT		NOT NULL,
quantity		INT			NOT NULL DEFAULT 1 CHECK (quantity > 0),
CONSTRAINT cart_item_PK	PRIMARY KEY (cart_id, product_id),
CONSTRAINT cart_item_FK1 FOREIGN KEY (cart_id) REFERENCES shopping_cart (cart_id) ON DELETE CASCADE ON UPDATE CASCADE,
CONSTRAINT cart_item_FK2 FOREIGN KEY (product_id) REFERENCES product (product_id) ON UPDATE CASCADE ON DELETE CASCADE
);

drop table if exists sys_order;
CREATE TABLE sys_order(
order_id		BIGINT		NOT NULL auto_increment,
customer_id		BIGINT		NOT NULL,
total_price		DOUBLE		NOT NULL,
creation_date	timestamp	default now(),
order_status	ENUM('Pending','Processing','Shipped','Delivered','Cancelled') DEFAULT 'Pending',
payment_status  ENUM('Pending','Completed','Failed','Refunded') DEFAULT 'Pending',
shipping_address_id BIGINT,
billing_address_id BIGINT,
CONSTRAINT order_PK PRIMARY KEY (order_id),
CONSTRAINT order_FK1 FOREIGN KEY (customer_id) REFERENCES customer (customer_id) ON DELETE CASCADE ON UPDATE CASCADE,
CONSTRAINT order_FK2 FOREIGN KEY (shipping_address_id) REFERENCES address (address_id) ON DELETE SET NULL ON UPDATE CASCADE,
CONSTRAINT order_FK3 FOREIGN KEY (billing_address_id) REFERENCES address (address_id) ON DELETE SET NULL ON UPDATE CASCADE
);

drop table if exists order_item;
CREATE TABLE order_item (
order_id 		BIGINT 		NOT NULL,
product_id 		BIGINT 		NOT NULL,
quantity 		INT NOT NULL CHECK (quantity > 0),
price_at_purchase DOUBLE    NOT NULL,
CONSTRAINT order_item_PK PRIMARY KEY (order_id, product_id),
CONSTRAINT order_item_FK1 FOREIGN KEY (order_id) REFERENCES sys_order (order_id) ON DELETE CASCADE ON UPDATE CASCADE,
CONSTRAINT order_item_FK2 FOREIGN KEY (product_id) REFERENCES product (product_id) ON DELETE CASCADE ON UPDATE CASCADE
);

drop table if exists shipment;
CREATE TABLE shipment(
shipment_id		BIGINT		NOT NULL auto_increment,
order_id		BIGINT		NOT NULL UNIQUE,
is_delivered	BOOLEAN		DEFAULT false,
tracking_number VARCHAR(50),
carrier         VARCHAR(50),
expected_time	TIMESTAMP,
actual_delivery_time TIMESTAMP,
CONSTRAINT shipment_pk PRIMARY KEY (shipment_id),	
CONSTRAINT shipment_fk1 FOREIGN KEY (order_id) REFERENCES sys_order (order_id) ON UPDATE CASCADE ON DELETE CASCADE
);

drop table if exists product_review;
CREATE TABLE product_review(
review_id		BIGINT		NOT NULL auto_increment,
customer_id		BIGINT		NOT NULL,
product_id		BIGINT		NOT NULL,
title			VARCHAR(100)	NOT NULL,
review_text		VARCHAR(1000) NOT NULL,
rating          INT         NOT NULL CHECK (rating BETWEEN 1 AND 5),
recommended		BOOLEAN		NOT NULL,
review_date     TIMESTAMP   DEFAULT now(),
CONSTRAINT review_pk PRIMARY KEY (review_id),	
CONSTRAINT review_fk1 FOREIGN KEY (product_id) REFERENCES product (product_id) ON DELETE CASCADE ON UPDATE CASCADE,
CONSTRAINT review_fk2 FOREIGN KEY (customer_id) REFERENCES customer (customer_id) ON DELETE CASCADE ON UPDATE CASCADE
);

drop table if exists wish_list;
CREATE TABLE wish_list(
wish_item_id	BIGINT		NOT NULL auto_increment,
customer_id		BIGINT		NOT NULL,
product_id		BIGINT		NOT NULL,
added_date      TIMESTAMP   DEFAULT NOW(),
CONSTRAINT wish_list_pk PRIMARY KEY (wish_item_id),	
CONSTRAINT wish_list_fk1 FOREIGN KEY (product_id) REFERENCES product (product_id) ON DELETE CASCADE ON UPDATE CASCADE,
CONSTRAINT wish_list_fk2 FOREIGN KEY (customer_id) REFERENCES customer (customer_id) ON DELETE CASCADE ON UPDATE CASCADE,
CONSTRAINT wish_list_unique UNIQUE (customer_id, product_id)
);

drop table if exists feedback;
CREATE TABLE feedback(
feedback_id		BIGINT		NOT NULL auto_increment,
customer_id		BIGINT		NOT NULL,
feedback_text	VARCHAR(1000)	NOT NULL,
feedback_date	TIMESTAMP	DEFAULT NOW(),
is_satisfied	BOOLEAN		NOT NULL,
CONSTRAINT feedback_pk PRIMARY KEY (feedback_id),
CONSTRAINT feedback_fk FOREIGN KEY (customer_id) REFERENCES customer (customer_id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- =====================================================
-- CATEGORIES (same ids as in the original data and in the frontend)
-- =====================================================
INSERT INTO category (category_id, category_name) VALUES
(1, 'Electronics'),
(2, 'Groceries'),
(3, 'Clothes');

-- =====================================================
-- ADMINS (ids kept: product owner in the original data is admin 3)
-- =====================================================
INSERT INTO sys_user (user_id, first_name, last_name, email, password, phone, role) VALUES
(1, 'Admin', 'One', 'admin1@ecodb.com', '$2a$10$LsxNf/PqSVhg5Va2nmHyXOkiFVFgAimPe9sSj97pmlk9qHKZn/VIG', '1234567891', 'ROLE_ADMIN'),
(2, 'Admin', 'Two', 'admin2@ecodb.com', '$2a$10$LsxNf/PqSVhg5Va2nmHyXOkiFVFgAimPe9sSj97pmlk9qHKZn/VIG', '1234567892', 'ROLE_ADMIN'),
(3, 'New', 'Admin', 'newadmin@ecodb.com', '$2a$10$LsxNf/PqSVhg5Va2nmHyXOkiFVFgAimPe9sSj97pmlk9qHKZn/VIG', '1234567893', 'ROLE_ADMIN');
INSERT INTO sys_admin (admin_id) VALUES (1), (2), (3);

-- =====================================================
-- PRODUCTS (original ids)
-- =====================================================
INSERT INTO product (product_id, admin_id, category_id, product_name, price, is_available,
                     creation_date, pro_description, details, quantity_in_stock, size, color) VALUES
(1, 3, 1, 'Quantum X3 Laptop', 899.99, TRUE, '2025-06-08 06:56:18', NULL, NULL, 40, NULL, NULL),
(2, 3, 1, 'TechPro Smart Watch', 149.99, TRUE, '2025-06-08 06:56:49', NULL, NULL, 40, NULL, NULL),
(3, 3, 1, 'SoundWave Wireless Headphones', 199.99, TRUE, '2025-06-08 06:57:09', NULL, NULL, 40, NULL, NULL),
(4, 3, 1, 'PowerBeam 4K Projector', 579.99, TRUE, '2025-06-08 06:57:26', NULL, NULL, 40, NULL, NULL),
(5, 3, 1, 'DataVault External SSD', 129.99, TRUE, '2025-06-08 06:57:49', NULL, NULL, 40, NULL, NULL),
(6, 3, 1, 'SmartHome Hub', 89.99, TRUE, '2025-06-08 06:58:13', NULL, NULL, 40, NULL, NULL),
(7, 3, 1, 'ClearView 32" Monitor', 349.99, TRUE, '2025-06-08 06:58:30', NULL, NULL, 40, NULL, NULL),
(8, 3, 1, 'PhotoPro Digital Camera', 699.99, TRUE, '2025-06-08 06:58:52', NULL, NULL, 40, NULL, NULL),
(9, 3, 1, 'PowerBank Ultra', 49.99, TRUE, '2025-06-08 06:59:09', NULL, NULL, 40, NULL, NULL),
(10, 3, 1, 'GameStation Pro Console', 499.99, TRUE, '2025-06-08 06:59:29', NULL, NULL, 40, NULL, NULL),
(11, 3, 1, 'RoboVac Smart Cleaner', 299.99, TRUE, '2025-06-08 06:59:44', NULL, NULL, 40, NULL, NULL),
(12, 3, 1, 'AirPurifier Premium', 179.99, TRUE, '2025-06-08 07:00:02', NULL, NULL, 40, NULL, NULL),
(13, 3, 1, 'SoundBar Elite', 249.99, TRUE, '2025-06-08 07:00:15', NULL, NULL, 40, NULL, NULL),
(14, 3, 1, 'TechTab 10" Tablet', 329.99, TRUE, '2025-06-08 07:00:49', NULL, NULL, 40, NULL, NULL),
(15, 3, 1, 'SmartLock Pro', 159.99, TRUE, '2025-06-08 07:01:09', NULL, NULL, 40, NULL, NULL),
(16, 3, 1, 'EcoThermostat', 129.99, TRUE, '2025-06-08 07:01:23', NULL, NULL, 40, NULL, NULL),
(17, 3, 1, 'QuadDrone X7', 399.99, TRUE, '2025-06-08 07:01:41', NULL, NULL, 40, NULL, NULL),
(18, 3, 1, 'VR Headset Deluxe', 299.99, TRUE, '2025-06-08 07:01:58', NULL, NULL, 40, NULL, NULL),
(19, 3, 1, 'WirelessCharger Pad', 39.99, TRUE, '2025-06-08 07:02:11', NULL, NULL, 36, NULL, NULL),
(20, 3, 1, 'SmartScale', 69.99, TRUE, '2025-06-08 07:02:35', NULL, NULL, 40, NULL, NULL),
(21, 3, 3, 'Premium Cotton T-Shirt', 24.99, TRUE, '2025-06-08 09:35:02', 'Ultra-soft premium cotton t-shirt crafted from 100% organic cotton with a relaxed fit and breathable fabric. Pre-shrunk and double-stitched for durability, featuring reinforced seams and a tagless design for maximum comfort. Perfect for casual wear, layering, or lounging. Available in classic colors that won''t fade after washing. Ethically sourced cotton supports sustainable farming practices. Machine washable and gets softer with each wash. Ideal for everyday wear, gym sessions, or as a base layer under jackets and sweaters.', NULL, 149, NULL, NULL),
(22, 3, 3, 'Designer Denim Jeans', 89.99, TRUE, '2025-06-08 09:35:41', 'Premium designer denim jeans made from high-quality stretch denim that moves with your body while maintaining its shape. Features a modern slim-fit cut with subtle distressing and classic five-pocket styling. Reinforced stress points ensure long-lasting wear, while the comfortable waistband provides all-day comfort. Perfect for casual outings, date nights, or smart-casual work environments. The versatile design pairs well with t-shirts, button-downs, or sweaters. Includes signature branding and comes with a leather patch. Machine washable with fade-resistant dye.', NULL, 75, NULL, NULL),
(23, 3, 3, 'Elegant Evening Dress', 159.99, TRUE, '2025-06-08 09:35:58', 'Sophisticated evening dress crafted from luxurious chiffon fabric with a flattering A-line silhouette that complements all body types. Features delicate lace detailing at the neckline and sleeves, with a flowing midi-length skirt that moves gracefully. Perfect for formal events, cocktail parties, weddings, or special occasions. The dress includes a subtle back zipper and is fully lined for comfort and opacity. Hand-finished seams and attention to detail ensure a premium feel. Dry clean only to maintain the fabric''s elegant drape and color vibrancy.', NULL, 40, NULL, NULL),
(24, 3, 3, 'Wool Blend Sweater', 79.99, TRUE, '2025-06-08 09:36:20', 'Cozy wool blend sweater perfect for cooler weather, featuring a classic crew neck design and ribbed cuffs and hem for a polished look. Made from a soft blend of merino wool and synthetic fibers that provide warmth without bulk. The breathable fabric regulates temperature while remaining comfortable against the skin. Ideal for layering over shirts or wearing alone with jeans or dress pants. Available in versatile colors that coordinate with any wardrobe. Machine washable on gentle cycle with proper care instructions included.', NULL, 90, NULL, NULL),
(25, 3, 3, 'Athletic Performance Jacket', 119.99, TRUE, '2025-06-08 09:36:40', 'High-performance athletic jacket designed for active lifestyles, featuring moisture-wicking technology and four-way stretch fabric for unrestricted movement. Wind and water-resistant outer shell with breathable mesh lining keeps you comfortable during workouts or outdoor activities. Multiple zip pockets provide secure storage for essentials, while reflective accents enhance visibility during low-light conditions. Perfect for running, hiking, cycling, or gym sessions. The sleek design transitions seamlessly from workout to casual wear. Machine washable and quick-drying for easy maintenance.', NULL, 60, NULL, NULL),
(26, 3, 3, 'Classic Business Shirt', 49.99, TRUE, '2025-06-08 09:36:55', 'Professional business shirt crafted from premium cotton blend fabric with a crisp, wrinkle-resistant finish that maintains its appearance throughout long workdays. Features a tailored fit with classic spread collar, button-down cuffs, and a curved hem suitable for tucking in or wearing untucked. Perfect for office environments, business meetings, or formal events. The breathable fabric keeps you comfortable under suits or blazers. Available in timeless patterns and colors that coordinate with any professional wardrobe. Easy-care fabric requires minimal ironing.', NULL, 110, NULL, NULL),
(27, 3, 3, 'Comfortable Yoga Leggings', 39.99, TRUE, '2025-06-08 09:37:12', 'Ultra-comfortable yoga leggings made from a soft, stretchy blend of polyester and spandex that moves with your body during any activity. High-waisted design provides tummy control and a flattering silhouette, while the full-length cut offers complete coverage. Features a hidden waistband pocket for small essentials and flat-seam construction to prevent chafing. Perfect for yoga, pilates, running, or casual wear. The moisture-wicking fabric keeps you dry and comfortable during intense workouts. Available in versatile colors that pair well with any athletic or casual top.', NULL, 125, NULL, NULL),
(28, 3, 3, 'Luxury Cashmere Scarf', 149.99, TRUE, '2025-06-08 09:37:27', 'Exquisite cashmere scarf made from 100% pure cashmere fiber, offering unparalleled softness and warmth for the coldest days. Hand-woven by skilled artisans with attention to detail in every stitch. The generous size allows for multiple styling options - wear it draped, wrapped, or knotted to complement any outfit. Perfect accessory for formal coats, casual jackets, or as an elegant finishing touch to any ensemble. The timeless design transcends seasonal trends, making it a lasting wardrobe investment. Comes with care instructions to maintain its luxurious feel for years.', NULL, 34, NULL, NULL),
(29, 3, 3, 'Casual Summer Shorts', 34.99, TRUE, '2025-06-08 09:37:42', 'Lightweight summer shorts perfect for warm weather activities, crafted from breathable cotton twill fabric with a comfortable relaxed fit. Features a classic chino-style design with slant front pockets, back welt pockets, and a button closure with zip fly. The versatile 9-inch inseam hits at the perfect length for most body types. Ideal for beach days, barbecues, casual outings, or vacation wear. Pairs effortlessly with t-shirts, polo shirts, or casual button-downs. Pre-washed fabric prevents shrinking and maintains color vibrancy wash after wash.', NULL, 95, NULL, NULL),
(30, 3, 3, 'Winter Parka Coat', 199.99, TRUE, '2025-06-08 09:37:51', 'Heavy-duty winter parka designed to withstand harsh weather conditions while maintaining style and comfort. Features a water-resistant outer shell with synthetic insulation that provides exceptional warmth without excessive bulk. The removable faux fur hood trim adds both warmth and style, while multiple interior and exterior pockets offer ample storage for essentials. Adjustable cuffs and hem drawcords help seal out cold air. Perfect for daily commuting, outdoor work, or winter sports activities. The durable construction ensures years of reliable protection against wind, rain, and snow.', NULL, 45, NULL, NULL),
(31, 3, 2, 'Organic Whole Milk', 5.99, TRUE, '2025-06-08 10:35:30', 'Farm-fresh organic whole milk from grass-fed cows raised on sustainable pastures. Rich in essential vitamins A, D, and B12, plus high-quality protein and calcium for strong bones. No added hormones, antibiotics, or artificial ingredients. Perfectly creamy texture with a naturally sweet taste, ideal for drinking, cereal, coffee, baking, and cooking. Sourced from local dairy farms committed to ethical animal treatment and environmental stewardship. 1-gallon jug with convenient resealable cap for freshness.', NULL, 220, NULL, NULL),
(32, 3, 2, 'Premium Angus Ground Beef', 12.99, TRUE, '2025-06-08 10:35:50', '100% grass-fed Angus ground beef, 85% lean, sourced from premium cattle raised on open pastures without antibiotics, hormones, or artificial feed additives. Rich, robust flavor with perfect marbling for juicy burgers, meatballs, tacos, pasta sauces, and casseroles. Humanely raised cattle graze on nutrient-rich grasses, resulting in beef higher in omega-3 fatty acids and vitamins. Vacuum-sealed for maximum freshness and food safety. Family pack size perfect for meal planning and batch cooking.', NULL, 249, NULL, NULL),
(33, 3, 2, 'Artisan Sourdough Bread', 4.49, TRUE, '2025-06-08 10:36:00', 'Handcrafted sourdough bread made with organic stone-ground flour and traditional wild yeast starter cultured for over 100 years. Crispy golden crust gives way to a tender, tangy interior with complex flavors developed through slow fermentation. Perfect for gourmet sandwiches, avocado toast, or alongside soups and stews. Baked fresh daily using time-honored European techniques. No preservatives or artificial additives - just flour, water, salt, and time. Stays fresh for days and makes excellent French toast.', NULL, 300, NULL, NULL),
(34, 3, 2, 'Organic Baby Spinach', 3.99, TRUE, '2025-06-08 10:36:11', 'Fresh organic baby spinach leaves, tender and nutrient-dense, grown in pristine conditions without pesticides, herbicides, or synthetic fertilizers. Rich in iron, folate, vitamin K, and antioxidants like lutein for eye health. Perfect for fresh salads, green smoothies, sandwiches, pasta dishes, and sautéing. Pre-washed and ready to eat for convenience. Mild, sweet flavor appeals to all ages. Packaged in breathable containers to maintain optimal freshness and crispness. Supports sustainable farming practices.', NULL, 208, NULL, NULL),
(35, 3, 2, 'Wild Alaskan Salmon Fillets', 18.99, TRUE, '2025-06-08 10:36:23', 'Premium wild-caught Alaskan salmon fillets from pristine Arctic waters, rich in heart-healthy omega-3 fatty acids, high-quality protein, and essential vitamins D and B12. Sustainably harvested using responsible fishing practices that protect marine ecosystems. Firm, flaky texture with a rich, clean flavor that''s never fishy. Perfect for grilling, baking, pan-searing, or cedar plank cooking. Individually vacuum-sealed portions for convenience and freshness. No artificial colors or preservatives - just pure, natural salmon at its finest.', NULL, 240, NULL, NULL),
(36, 3, 2, 'Organic Free-Range Eggs', 6.49, TRUE, '2025-06-08 10:36:33', 'Grade A large organic eggs from happy hens raised on spacious pastures with access to outdoor areas for natural foraging. Fed certified organic, non-GMO feed without antibiotics or hormones. Rich golden yolks indicate superior nutrition and flavor compared to conventional eggs. Higher in omega-3s, vitamin E, and beta-carotene. Perfect for scrambling, baking, poaching, or making fresh pasta. Shells are strong and clean, indicating healthy hens. Supports humane farming practices and animal welfare standards.', NULL, 270, NULL, NULL),
(37, 3, 2, 'Honeycrisp Apples', 4.99, TRUE, '2025-06-08 10:36:48', 'Fresh, crisp Honeycrisp apples with the perfect balance of sweet and tart flavors, grown in premium orchards and hand-selected for quality and size consistency. Each apple delivers a satisfying crunch with juicy, refreshing flesh that stays white longer than other varieties. Rich in dietary fiber, vitamin C, and antioxidants for immune support. Excellent for fresh snacking, fruit salads, baking pies and crisps, or adding natural sweetness to salads. Keeps fresh for weeks when properly stored. No wax coating - just natural apple goodness.', NULL, 228, NULL, NULL),
(38, 3, 2, 'Greek Style Yogurt', 5.99, TRUE, '2025-06-08 10:36:58', 'Thick, creamy Greek-style yogurt made from organic milk through traditional straining methods that remove excess whey, concentrating the protein and creating a luxuriously smooth texture. Packed with probiotics for digestive health and gut microbiome support. High in protein to help maintain muscle mass and keep you satisfied longer. Versatile ingredient perfect for breakfast parfaits with berries and granola, smoothie bowls, healthy baking substitutions, or as a base for savory dips and sauces. No artificial flavors or preservatives.', NULL, 260, NULL, NULL),
(39, 3, 2, 'Extra Virgin Olive Oil', 12.99, TRUE, '2025-06-08 10:37:07', 'Cold-pressed extra virgin olive oil from hand-picked Mediterranean olives harvested at peak ripeness for optimal flavor and nutrition. Rich, fruity flavor with notes of grass and pepper, perfect for finishing dishes, salad dressings, marinades, and light sautéing. High in heart-healthy monounsaturated fats and powerful antioxidants like vitamin E and polyphenols. First cold-press extraction preserves delicate flavors and beneficial compounds. Dark glass bottle protects from light degradation. Certified authentic by international olive oil standards.', NULL, 210, NULL, NULL),
(40, 3, 2, 'Organic Brown Rice', 8.0, TRUE, '2025-06-08 10:37:16', 'Long-grain organic brown rice with a nutty, earthy flavor and satisfying chewy texture that retains the nutritious bran and germ layers. Rich in fiber, protein, B vitamins, magnesium, and selenium for sustained energy and overall health. Grown without pesticides, herbicides, or synthetic fertilizers on sustainable farms. Perfect as a side dish, base for grain bowls, stuffing for vegetables, or in hearty soups and stews. Cooks in 45 minutes to fluffy perfection. Resealable bag maintains freshness and prevents pests.', NULL, 294, NULL, NULL);

-- =====================================================
-- PRODUCT IMAGES (paths are relative to the uploads folder)
-- =====================================================
INSERT INTO product_image (image_id, product_id, image_url, is_main) VALUES
(31, 11, 'products/20250608090444-0866f818.jpg', TRUE),
(32, 11, 'products/20250608090459-9ae5a546.jpg', FALSE),
(33, 11, 'products/20250608090506-5a791504.jpg', FALSE),
(34, 11, 'products/20250608090511-0f45d952.jpg', FALSE),
(28, 12, 'products/20250608090414-8240e2e7.jpg', TRUE),
(29, 12, 'products/20250608090422-db688169.jpg', FALSE),
(30, 12, 'products/20250608090427-dea52858.png', FALSE),
(25, 13, 'products/20250608090258-9d532434.jpg', TRUE),
(26, 13, 'products/20250608090314-645da200.webp', FALSE),
(27, 13, 'products/20250608090322-46419d04.jpg', FALSE),
(22, 14, 'products/20250608090211-e22a4623.png', TRUE),
(23, 14, 'products/20250608090223-dc954bd0.png', FALSE),
(24, 14, 'products/20250608090234-3d9d7184.png', FALSE),
(19, 15, 'products/20250608090122-197d0588.jpg', TRUE),
(20, 15, 'products/20250608090133-41fb5e40.png', FALSE),
(21, 15, 'products/20250608090144-6012ac5a.jpg', FALSE),
(16, 16, 'products/20250608085955-92b0edc0.webp', TRUE),
(17, 16, 'products/20250608090028-78afbbd2.webp', FALSE),
(18, 16, 'products/20250608090035-ed98ce54.jpg', FALSE),
(13, 17, 'products/20250608085907-4cac1c10.jpg', TRUE),
(14, 17, 'products/20250608085915-9b105607.webp', FALSE),
(15, 17, 'products/20250608085920-f642cb2b.webp', FALSE),
(9, 18, 'products/20250608085750-a3def25e.jpeg', TRUE),
(10, 18, 'products/20250608085803-a47f406c.webp', FALSE),
(11, 18, 'products/20250608085812-bb25dbb4.jpg', FALSE),
(12, 18, 'products/20250608085819-1d031506.webp', FALSE),
(5, 19, 'products/20250608085619-d8563e5d.jpeg', TRUE),
(6, 19, 'products/20250608085634-7a359bcf.jpeg', FALSE),
(7, 19, 'products/20250608085641-d57d929e.webp', FALSE),
(8, 19, 'products/20250608085648-6ed0c9da.jpg', FALSE),
(1, 20, 'products/20250608083749-b1b6d6eb.jpeg', TRUE),
(2, 20, 'products/20250608083759-2910da62.jpeg', FALSE),
(3, 20, 'products/20250608083806-e5e3bec4.webp', FALSE),
(4, 20, 'products/20250608083818-c3ef0cfc.jpg', FALSE),
(35, 21, 'products/20250608101020-0ed02467.webp', TRUE),
(36, 21, 'products/20250608101039-d8b926b5.png', FALSE),
(37, 21, 'products/20250608101047-b57ae349.jpg', FALSE),
(38, 22, 'products/20250608101114-97c7716e.webp', TRUE),
(39, 22, 'products/20250608101127-8df2d7ba.webp', FALSE),
(40, 22, 'products/20250608101133-a13c2ebd.webp', FALSE),
(41, 23, 'products/20250608101202-498dca22.jpeg', TRUE),
(42, 23, 'products/20250608101216-09b20fc9.webp', FALSE),
(43, 23, 'products/20250608101223-6a81b69c.webp', FALSE),
(44, 24, 'products/20250608102334-63106227.webp', TRUE),
(45, 24, 'products/20250608102346-9950e996.webp', FALSE),
(46, 24, 'products/20250608102355-23f8b465.avif', FALSE),
(47, 24, 'products/20250608102402-e7f0664e.jpg', FALSE),
(48, 25, 'products/20250608102432-69dd8a6c.webp', TRUE),
(49, 25, 'products/20250608102448-b380312f.webp', FALSE),
(50, 25, 'products/20250608102457-b443941b.jpg', FALSE),
(51, 26, 'products/20250608102614-d2248a76.webp', TRUE),
(52, 26, 'products/20250608102622-fb4bb59b.jpg', FALSE),
(53, 26, 'products/20250608102628-3f7ddf05.jpg', FALSE),
(54, 26, 'products/20250608102633-af346896.avif', FALSE),
(55, 27, 'products/20250608102710-8b297f30.jpg', TRUE),
(56, 27, 'products/20250608102720-e5f3f36c.jpg', FALSE),
(57, 27, 'products/20250608102741-16517a1e.webp', FALSE),
(58, 28, 'products/20250608102815-014ceb8d.jpg', TRUE),
(59, 28, 'products/20250608102826-92a74cf4.webp', FALSE),
(60, 28, 'products/20250608102835-dd779504.webp', FALSE),
(61, 28, 'products/20250608102840-8b4106a9.jpg', FALSE),
(62, 29, 'products/20250608102911-f3ebdc19.jpg', TRUE),
(63, 29, 'products/20250608102927-305ea172.webp', FALSE),
(64, 29, 'products/20250608102937-c3b2db74.jpg', FALSE),
(65, 29, 'products/20250608102943-a850b31f.jpeg', FALSE),
(66, 30, 'products/20250608103109-378f53e2.jpg', TRUE),
(67, 30, 'products/20250608103120-43530c9a.jpeg', FALSE),
(68, 30, 'products/20250608103127-9b22b8b2.jpg', FALSE),
(69, 30, 'products/20250608103132-ce10c25d.jpg', FALSE),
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

-- =====================================================
-- CHECKS
-- =====================================================
SELECT c.category_id, c.category_name, COUNT(DISTINCT p.product_id) AS products, COUNT(i.image_id) AS images
FROM category c
LEFT JOIN product p ON p.category_id = c.category_id
LEFT JOIN product_image i ON i.product_id = p.product_id
GROUP BY c.category_id, c.category_name ORDER BY c.category_id;

SELECT u.user_id, u.first_name, u.last_name, u.email, a.is_active, COUNT(p.product_id) AS products
FROM sys_user u JOIN sys_admin a ON a.admin_id = u.user_id
LEFT JOIN product p ON p.admin_id = a.admin_id
GROUP BY u.user_id, u.first_name, u.last_name, u.email, a.is_active ORDER BY u.user_id;
