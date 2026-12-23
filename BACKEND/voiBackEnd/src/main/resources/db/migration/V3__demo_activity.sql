-- V3: demo activity so the admin dashboard, orders, reviews and analytics have data.
-- 10 customers (password: admin123), their addresses and carts, 89 orders with items
-- and shipments spread over the last 11 months (several in the last 7 days), and reviews.
-- Dates are relative to when this migration runs. IDs are offset from the current maximum,
-- so it is safe on a database that already has users or orders of its own.

SET @u := (SELECT COALESCE(MAX(user_id), 0) FROM sys_user);
SET @a := (SELECT COALESCE(MAX(address_id), 0) FROM address);
SET @o := (SELECT COALESCE(MAX(order_id), 0) FROM sys_order);

-- CUSTOMERS
INSERT INTO sys_user (user_id, first_name, last_name, email, password, phone, register_date, role) VALUES
(@u + 1, 'Sara', 'Adel', 'sara.adel@example.com', '$2a$10$LsxNf/PqSVhg5Va2nmHyXOkiFVFgAimPe9sSj97pmlk9qHKZn/VIG', '01009900001', NOW() - INTERVAL 331 DAY, 'ROLE_Customer'),
(@u + 2, 'Omar', 'Hassan', 'omar.hassan@example.com', '$2a$10$LsxNf/PqSVhg5Va2nmHyXOkiFVFgAimPe9sSj97pmlk9qHKZn/VIG', '01009900002', NOW() - INTERVAL 322 DAY, 'ROLE_Customer'),
(@u + 3, 'Mona', 'Khaled', 'mona.khaled@example.com', '$2a$10$LsxNf/PqSVhg5Va2nmHyXOkiFVFgAimPe9sSj97pmlk9qHKZn/VIG', '01009900003', NOW() - INTERVAL 313 DAY, 'ROLE_Customer'),
(@u + 4, 'Youssef', 'Ali', 'youssef.ali@example.com', '$2a$10$LsxNf/PqSVhg5Va2nmHyXOkiFVFgAimPe9sSj97pmlk9qHKZn/VIG', '01009900004', NOW() - INTERVAL 304 DAY, 'ROLE_Customer'),
(@u + 5, 'Nour', 'Ibrahim', 'nour.ibrahim@example.com', '$2a$10$LsxNf/PqSVhg5Va2nmHyXOkiFVFgAimPe9sSj97pmlk9qHKZn/VIG', '01009900005', NOW() - INTERVAL 295 DAY, 'ROLE_Customer'),
(@u + 6, 'Karim', 'Mostafa', 'karim.mostafa@example.com', '$2a$10$LsxNf/PqSVhg5Va2nmHyXOkiFVFgAimPe9sSj97pmlk9qHKZn/VIG', '01009900006', NOW() - INTERVAL 286 DAY, 'ROLE_Customer'),
(@u + 7, 'Laila', 'Samir', 'laila.samir@example.com', '$2a$10$LsxNf/PqSVhg5Va2nmHyXOkiFVFgAimPe9sSj97pmlk9qHKZn/VIG', '01009900007', NOW() - INTERVAL 277 DAY, 'ROLE_Customer'),
(@u + 8, 'Ahmed', 'Fathy', 'ahmed.fathy@example.com', '$2a$10$LsxNf/PqSVhg5Va2nmHyXOkiFVFgAimPe9sSj97pmlk9qHKZn/VIG', '01009900008', NOW() - INTERVAL 268 DAY, 'ROLE_Customer'),
(@u + 9, 'Hana', 'Mahmoud', 'hana.mahmoud@example.com', '$2a$10$LsxNf/PqSVhg5Va2nmHyXOkiFVFgAimPe9sSj97pmlk9qHKZn/VIG', '01009900009', NOW() - INTERVAL 259 DAY, 'ROLE_Customer'),
(@u + 10, 'Tarek', 'Nabil', 'tarek.nabil@example.com', '$2a$10$LsxNf/PqSVhg5Va2nmHyXOkiFVFgAimPe9sSj97pmlk9qHKZn/VIG', '01009900010', NOW() - INTERVAL 250 DAY, 'ROLE_Customer');
INSERT INTO customer (customer_id, points) VALUES
(@u + 1, 10),
(@u + 2, 60),
(@u + 3, 60),
(@u + 4, 10),
(@u + 5, 25),
(@u + 6, 60),
(@u + 7, 40),
(@u + 8, 120),
(@u + 9, 60),
(@u + 10, 0);
INSERT INTO shopping_cart (customer_id) VALUES
(@u + 1),
(@u + 2),
(@u + 3),
(@u + 4),
(@u + 5),
(@u + 6),
(@u + 7),
(@u + 8),
(@u + 9),
(@u + 10);
INSERT INTO address (address_id, customer_id, street, city, state, zipcode, address_type, is_default) VALUES
(@a + 1, @u + 1, '12 Tahrir St', 'Cairo', 'Cairo', '11537', 'HOME', TRUE),
(@a + 2, @u + 2, '45 Pyramids Rd', 'Giza', 'Giza', '11574', 'HOME', TRUE),
(@a + 3, @u + 3, '8 Corniche Ave', 'Alexandria', 'Alexandria', '11611', 'HOME', TRUE),
(@a + 4, @u + 4, '21 University St', 'Mansoura', 'Dakahlia', '11648', 'HOME', TRUE),
(@a + 5, @u + 5, '3 Zamalek Blvd', 'Cairo', 'Cairo', '11685', 'HOME', TRUE),
(@a + 6, @u + 6, '77 El Bahr St', 'Tanta', 'Gharbia', '11722', 'HOME', TRUE),
(@a + 7, @u + 7, '5 Nile View Rd', 'Aswan', 'Aswan', '11759', 'HOME', TRUE),
(@a + 8, @u + 8, '19 Canal St', 'Ismailia', 'Ismailia', '11796', 'HOME', TRUE),
(@a + 9, @u + 9, '30 Karnak Ave', 'Luxor', 'Luxor', '11833', 'HOME', TRUE),
(@a + 10, @u + 10, '11 Port Rd', 'Suez', 'Suez', '11870', 'HOME', TRUE);

-- ORDERS (totals are filled in from the items below)
INSERT INTO sys_order (order_id, customer_id, total_price, creation_date, order_status, payment_status, shipping_address_id, billing_address_id) VALUES
(@o + 1, @u + 5, 0, NOW() - INTERVAL 316 DAY - INTERVAL 6 HOUR, 'Delivered', 'Completed', @a + 5, @a + 5),
(@o + 2, @u + 3, 0, NOW() - INTERVAL 312 DAY - INTERVAL 11 HOUR, 'Delivered', 'Completed', @a + 3, @a + 3),
(@o + 3, @u + 10, 0, NOW() - INTERVAL 298 DAY - INTERVAL 12 HOUR, 'Cancelled', 'Refunded', @a + 10, @a + 10),
(@o + 4, @u + 4, 0, NOW() - INTERVAL 284 DAY - INTERVAL 12 HOUR, 'Delivered', 'Completed', @a + 4, @a + 4),
(@o + 5, @u + 8, 0, NOW() - INTERVAL 276 DAY - INTERVAL 13 HOUR, 'Delivered', 'Completed', @a + 8, @a + 8),
(@o + 6, @u + 10, 0, NOW() - INTERVAL 271 DAY - INTERVAL 4 HOUR, 'Delivered', 'Completed', @a + 10, @a + 10),
(@o + 7, @u + 2, 0, NOW() - INTERVAL 266 DAY - INTERVAL 4 HOUR, 'Cancelled', 'Refunded', @a + 2, @a + 2),
(@o + 8, @u + 3, 0, NOW() - INTERVAL 264 DAY - INTERVAL 10 HOUR, 'Delivered', 'Completed', @a + 3, @a + 3),
(@o + 9, @u + 2, 0, NOW() - INTERVAL 261 DAY - INTERVAL 2 HOUR, 'Delivered', 'Completed', @a + 2, @a + 2),
(@o + 10, @u + 6, 0, NOW() - INTERVAL 252 DAY - INTERVAL 6 HOUR, 'Delivered', 'Completed', @a + 6, @a + 6),
(@o + 11, @u + 9, 0, NOW() - INTERVAL 251 DAY - INTERVAL 6 HOUR, 'Delivered', 'Completed', @a + 9, @a + 9),
(@o + 12, @u + 8, 0, NOW() - INTERVAL 250 DAY - INTERVAL 5 HOUR, 'Delivered', 'Completed', @a + 8, @a + 8),
(@o + 13, @u + 5, 0, NOW() - INTERVAL 240 DAY - INTERVAL 11 HOUR, 'Delivered', 'Completed', @a + 5, @a + 5),
(@o + 14, @u + 2, 0, NOW() - INTERVAL 233 DAY - INTERVAL 9 HOUR, 'Delivered', 'Completed', @a + 2, @a + 2),
(@o + 15, @u + 2, 0, NOW() - INTERVAL 217 DAY - INTERVAL 2 HOUR, 'Delivered', 'Completed', @a + 2, @a + 2),
(@o + 16, @u + 3, 0, NOW() - INTERVAL 207 DAY - INTERVAL 1 HOUR, 'Delivered', 'Completed', @a + 3, @a + 3),
(@o + 17, @u + 3, 0, NOW() - INTERVAL 202 DAY - INTERVAL 5 HOUR, 'Delivered', 'Completed', @a + 3, @a + 3),
(@o + 18, @u + 4, 0, NOW() - INTERVAL 201 DAY - INTERVAL 9 HOUR, 'Delivered', 'Completed', @a + 4, @a + 4),
(@o + 19, @u + 8, 0, NOW() - INTERVAL 196 DAY - INTERVAL 7 HOUR, 'Cancelled', 'Refunded', @a + 8, @a + 8),
(@o + 20, @u + 10, 0, NOW() - INTERVAL 192 DAY - INTERVAL 4 HOUR, 'Delivered', 'Completed', @a + 10, @a + 10),
(@o + 21, @u + 4, 0, NOW() - INTERVAL 185 DAY - INTERVAL 13 HOUR, 'Delivered', 'Completed', @a + 4, @a + 4),
(@o + 22, @u + 1, 0, NOW() - INTERVAL 178 DAY - INTERVAL 6 HOUR, 'Delivered', 'Completed', @a + 1, @a + 1),
(@o + 23, @u + 3, 0, NOW() - INTERVAL 172 DAY - INTERVAL 2 HOUR, 'Cancelled', 'Refunded', @a + 3, @a + 3),
(@o + 24, @u + 4, 0, NOW() - INTERVAL 164 DAY - INTERVAL 2 HOUR, 'Cancelled', 'Refunded', @a + 4, @a + 4),
(@o + 25, @u + 2, 0, NOW() - INTERVAL 154 DAY - INTERVAL 13 HOUR, 'Delivered', 'Completed', @a + 2, @a + 2),
(@o + 26, @u + 2, 0, NOW() - INTERVAL 152 DAY - INTERVAL 9 HOUR, 'Cancelled', 'Refunded', @a + 2, @a + 2),
(@o + 27, @u + 7, 0, NOW() - INTERVAL 144 DAY - INTERVAL 8 HOUR, 'Delivered', 'Completed', @a + 7, @a + 7),
(@o + 28, @u + 1, 0, NOW() - INTERVAL 134 DAY - INTERVAL 13 HOUR, 'Delivered', 'Completed', @a + 1, @a + 1),
(@o + 29, @u + 1, 0, NOW() - INTERVAL 133 DAY - INTERVAL 3 HOUR, 'Delivered', 'Completed', @a + 1, @a + 1),
(@o + 30, @u + 8, 0, NOW() - INTERVAL 132 DAY - INTERVAL 3 HOUR, 'Delivered', 'Completed', @a + 8, @a + 8),
(@o + 31, @u + 1, 0, NOW() - INTERVAL 129 DAY - INTERVAL 7 HOUR, 'Delivered', 'Completed', @a + 1, @a + 1),
(@o + 32, @u + 4, 0, NOW() - INTERVAL 126 DAY - INTERVAL 3 HOUR, 'Delivered', 'Completed', @a + 4, @a + 4),
(@o + 33, @u + 8, 0, NOW() - INTERVAL 124 DAY - INTERVAL 13 HOUR, 'Cancelled', 'Refunded', @a + 8, @a + 8),
(@o + 34, @u + 1, 0, NOW() - INTERVAL 122 DAY - INTERVAL 6 HOUR, 'Delivered', 'Completed', @a + 1, @a + 1),
(@o + 35, @u + 2, 0, NOW() - INTERVAL 121 DAY - INTERVAL 1 HOUR, 'Delivered', 'Completed', @a + 2, @a + 2),
(@o + 36, @u + 8, 0, NOW() - INTERVAL 119 DAY - INTERVAL 6 HOUR, 'Cancelled', 'Refunded', @a + 8, @a + 8),
(@o + 37, @u + 3, 0, NOW() - INTERVAL 117 DAY - INTERVAL 7 HOUR, 'Delivered', 'Completed', @a + 3, @a + 3),
(@o + 38, @u + 6, 0, NOW() - INTERVAL 116 DAY - INTERVAL 13 HOUR, 'Delivered', 'Completed', @a + 6, @a + 6),
(@o + 39, @u + 3, 0, NOW() - INTERVAL 112 DAY - INTERVAL 3 HOUR, 'Delivered', 'Completed', @a + 3, @a + 3),
(@o + 40, @u + 8, 0, NOW() - INTERVAL 111 DAY - INTERVAL 8 HOUR, 'Cancelled', 'Refunded', @a + 8, @a + 8),
(@o + 41, @u + 7, 0, NOW() - INTERVAL 110 DAY - INTERVAL 13 HOUR, 'Shipped', 'Completed', @a + 7, @a + 7),
(@o + 42, @u + 3, 0, NOW() - INTERVAL 108 DAY - INTERVAL 11 HOUR, 'Delivered', 'Completed', @a + 3, @a + 3),
(@o + 43, @u + 9, 0, NOW() - INTERVAL 107 DAY - INTERVAL 9 HOUR, 'Delivered', 'Completed', @a + 9, @a + 9),
(@o + 44, @u + 10, 0, NOW() - INTERVAL 104 DAY - INTERVAL 1 HOUR, 'Cancelled', 'Refunded', @a + 10, @a + 10),
(@o + 45, @u + 4, 0, NOW() - INTERVAL 98 DAY - INTERVAL 11 HOUR, 'Delivered', 'Completed', @a + 4, @a + 4),
(@o + 46, @u + 4, 0, NOW() - INTERVAL 95 DAY - INTERVAL 2 HOUR, 'Delivered', 'Completed', @a + 4, @a + 4),
(@o + 47, @u + 2, 0, NOW() - INTERVAL 90 DAY - INTERVAL 9 HOUR, 'Delivered', 'Completed', @a + 2, @a + 2),
(@o + 48, @u + 1, 0, NOW() - INTERVAL 89 DAY - INTERVAL 6 HOUR, 'Delivered', 'Completed', @a + 1, @a + 1),
(@o + 49, @u + 9, 0, NOW() - INTERVAL 87 DAY - INTERVAL 7 HOUR, 'Delivered', 'Completed', @a + 9, @a + 9),
(@o + 50, @u + 2, 0, NOW() - INTERVAL 83 DAY - INTERVAL 1 HOUR, 'Delivered', 'Completed', @a + 2, @a + 2),
(@o + 51, @u + 1, 0, NOW() - INTERVAL 82 DAY - INTERVAL 6 HOUR, 'Delivered', 'Completed', @a + 1, @a + 1),
(@o + 52, @u + 2, 0, NOW() - INTERVAL 78 DAY - INTERVAL 4 HOUR, 'Delivered', 'Completed', @a + 2, @a + 2),
(@o + 53, @u + 8, 0, NOW() - INTERVAL 75 DAY - INTERVAL 9 HOUR, 'Shipped', 'Completed', @a + 8, @a + 8),
(@o + 54, @u + 5, 0, NOW() - INTERVAL 74 DAY - INTERVAL 12 HOUR, 'Delivered', 'Completed', @a + 5, @a + 5),
(@o + 55, @u + 3, 0, NOW() - INTERVAL 70 DAY - INTERVAL 1 HOUR, 'Delivered', 'Completed', @a + 3, @a + 3),
(@o + 56, @u + 1, 0, NOW() - INTERVAL 65 DAY - INTERVAL 5 HOUR, 'Delivered', 'Completed', @a + 1, @a + 1),
(@o + 57, @u + 5, 0, NOW() - INTERVAL 63 DAY - INTERVAL 4 HOUR, 'Delivered', 'Completed', @a + 5, @a + 5),
(@o + 58, @u + 10, 0, NOW() - INTERVAL 57 DAY - INTERVAL 4 HOUR, 'Shipped', 'Completed', @a + 10, @a + 10),
(@o + 59, @u + 3, 0, NOW() - INTERVAL 56 DAY - INTERVAL 1 HOUR, 'Delivered', 'Completed', @a + 3, @a + 3),
(@o + 60, @u + 3, 0, NOW() - INTERVAL 55 DAY - INTERVAL 2 HOUR, 'Delivered', 'Completed', @a + 3, @a + 3),
(@o + 61, @u + 5, 0, NOW() - INTERVAL 52 DAY - INTERVAL 9 HOUR, 'Delivered', 'Completed', @a + 5, @a + 5),
(@o + 62, @u + 10, 0, NOW() - INTERVAL 51 DAY - INTERVAL 10 HOUR, 'Delivered', 'Completed', @a + 10, @a + 10),
(@o + 63, @u + 9, 0, NOW() - INTERVAL 50 DAY - INTERVAL 8 HOUR, 'Cancelled', 'Refunded', @a + 9, @a + 9),
(@o + 64, @u + 7, 0, NOW() - INTERVAL 45 DAY - INTERVAL 7 HOUR, 'Delivered', 'Completed', @a + 7, @a + 7),
(@o + 65, @u + 1, 0, NOW() - INTERVAL 38 DAY - INTERVAL 3 HOUR, 'Delivered', 'Completed', @a + 1, @a + 1),
(@o + 66, @u + 9, 0, NOW() - INTERVAL 37 DAY - INTERVAL 2 HOUR, 'Delivered', 'Completed', @a + 9, @a + 9),
(@o + 67, @u + 8, 0, NOW() - INTERVAL 32 DAY - INTERVAL 8 HOUR, 'Delivered', 'Completed', @a + 8, @a + 8),
(@o + 68, @u + 3, 0, NOW() - INTERVAL 23 DAY - INTERVAL 3 HOUR, 'Cancelled', 'Refunded', @a + 3, @a + 3),
(@o + 69, @u + 1, 0, NOW() - INTERVAL 22 DAY - INTERVAL 3 HOUR, 'Delivered', 'Completed', @a + 1, @a + 1),
(@o + 70, @u + 9, 0, NOW() - INTERVAL 19 DAY - INTERVAL 4 HOUR, 'Delivered', 'Completed', @a + 9, @a + 9),
(@o + 71, @u + 3, 0, NOW() - INTERVAL 18 DAY - INTERVAL 5 HOUR, 'Delivered', 'Completed', @a + 3, @a + 3),
(@o + 72, @u + 6, 0, NOW() - INTERVAL 17 DAY - INTERVAL 9 HOUR, 'Shipped', 'Completed', @a + 6, @a + 6),
(@o + 73, @u + 8, 0, NOW() - INTERVAL 13 DAY - INTERVAL 9 HOUR, 'Delivered', 'Completed', @a + 8, @a + 8),
(@o + 74, @u + 5, 0, NOW() - INTERVAL 11 DAY - INTERVAL 4 HOUR, 'Delivered', 'Completed', @a + 5, @a + 5),
(@o + 75, @u + 3, 0, NOW() - INTERVAL 6 DAY - INTERVAL 2 HOUR, 'Pending', 'Pending', @a + 3, @a + 3),
(@o + 76, @u + 9, 0, NOW() - INTERVAL 6 DAY - INTERVAL 10 HOUR, 'Pending', 'Pending', @a + 9, @a + 9),
(@o + 77, @u + 10, 0, NOW() - INTERVAL 5 DAY - INTERVAL 6 HOUR, 'Shipped', 'Completed', @a + 10, @a + 10),
(@o + 78, @u + 10, 0, NOW() - INTERVAL 4 DAY - INTERVAL 9 HOUR, 'Shipped', 'Completed', @a + 10, @a + 10),
(@o + 79, @u + 3, 0, NOW() - INTERVAL 4 DAY - INTERVAL 8 HOUR, 'Shipped', 'Completed', @a + 3, @a + 3),
(@o + 80, @u + 2, 0, NOW() - INTERVAL 3 DAY - INTERVAL 7 HOUR, 'Pending', 'Pending', @a + 2, @a + 2),
(@o + 81, @u + 2, 0, NOW() - INTERVAL 3 DAY - INTERVAL 6 HOUR, 'Shipped', 'Completed', @a + 2, @a + 2),
(@o + 82, @u + 5, 0, NOW() - INTERVAL 2 DAY - INTERVAL 6 HOUR, 'Processing', 'Completed', @a + 5, @a + 5),
(@o + 83, @u + 6, 0, NOW() - INTERVAL 2 DAY - INTERVAL 4 HOUR, 'Pending', 'Pending', @a + 6, @a + 6),
(@o + 84, @u + 5, 0, NOW() - INTERVAL 1 DAY - INTERVAL 4 HOUR, 'Pending', 'Pending', @a + 5, @a + 5),
(@o + 85, @u + 8, 0, NOW() - INTERVAL 1 DAY - INTERVAL 6 HOUR, 'Processing', 'Completed', @a + 8, @a + 8),
(@o + 86, @u + 9, 0, NOW() - INTERVAL 1 DAY - INTERVAL 4 HOUR, 'Pending', 'Pending', @a + 9, @a + 9),
(@o + 87, @u + 8, 0, NOW() - INTERVAL 0 DAY - INTERVAL 3 HOUR, 'Pending', 'Pending', @a + 8, @a + 8),
(@o + 88, @u + 7, 0, NOW() - INTERVAL 0 DAY - INTERVAL 5 HOUR, 'Pending', 'Pending', @a + 7, @a + 7),
(@o + 89, @u + 6, 0, NOW() - INTERVAL 0 DAY - INTERVAL 2 HOUR, 'Pending', 'Pending', @a + 6, @a + 6);

-- ORDER ITEMS (price taken from the product table)
INSERT INTO order_item (order_id, product_id, quantity, price_at_purchase)
SELECT @o + t.n, p.product_id, t.qty, p.price FROM product p JOIN (
SELECT 1 AS n, 37 AS pid, 2 AS qty
  UNION ALL SELECT 1, 32, 4
  UNION ALL SELECT 1, 40, 2
  UNION ALL SELECT 2, 32, 4
  UNION ALL SELECT 3, 5, 1
  UNION ALL SELECT 4, 40, 2
  UNION ALL SELECT 4, 35, 3
  UNION ALL SELECT 5, 8, 2
  UNION ALL SELECT 5, 11, 1
  UNION ALL SELECT 6, 31, 4
  UNION ALL SELECT 6, 38, 1
  UNION ALL SELECT 6, 32, 4
  UNION ALL SELECT 7, 9, 1
  UNION ALL SELECT 8, 33, 3
  UNION ALL SELECT 8, 31, 2
  UNION ALL SELECT 9, 31, 4
  UNION ALL SELECT 9, 36, 3
  UNION ALL SELECT 10, 30, 4
  UNION ALL SELECT 11, 4, 1
  UNION ALL SELECT 11, 15, 1
  UNION ALL SELECT 12, 22, 1
  UNION ALL SELECT 12, 26, 4
  UNION ALL SELECT 13, 23, 3
  UNION ALL SELECT 14, 14, 1
  UNION ALL SELECT 14, 18, 2
  UNION ALL SELECT 14, 10, 2
  UNION ALL SELECT 15, 40, 1
  UNION ALL SELECT 15, 37, 3
  UNION ALL SELECT 15, 36, 3
  UNION ALL SELECT 16, 12, 2
  UNION ALL SELECT 16, 11, 1
  UNION ALL SELECT 16, 13, 1
  UNION ALL SELECT 17, 22, 4
  UNION ALL SELECT 17, 23, 4
  UNION ALL SELECT 17, 24, 2
  UNION ALL SELECT 18, 25, 3
  UNION ALL SELECT 19, 19, 1
  UNION ALL SELECT 19, 10, 2
  UNION ALL SELECT 19, 16, 1
  UNION ALL SELECT 20, 16, 1
  UNION ALL SELECT 21, 15, 1
  UNION ALL SELECT 21, 4, 1
  UNION ALL SELECT 21, 10, 2
  UNION ALL SELECT 22, 29, 3
  UNION ALL SELECT 22, 21, 3
  UNION ALL SELECT 23, 22, 3
  UNION ALL SELECT 24, 16, 1
  UNION ALL SELECT 25, 6, 2
  UNION ALL SELECT 26, 10, 2
  UNION ALL SELECT 26, 1, 2
  UNION ALL SELECT 27, 36, 4
  UNION ALL SELECT 27, 40, 3
  UNION ALL SELECT 28, 38, 2
  UNION ALL SELECT 29, 23, 1
  UNION ALL SELECT 30, 11, 1
  UNION ALL SELECT 30, 14, 1
  UNION ALL SELECT 31, 34, 1
  UNION ALL SELECT 32, 20, 1
  UNION ALL SELECT 33, 18, 1
  UNION ALL SELECT 34, 2, 2
  UNION ALL SELECT 35, 2, 1
  UNION ALL SELECT 35, 16, 1
  UNION ALL SELECT 35, 20, 1
  UNION ALL SELECT 36, 20, 1
  UNION ALL SELECT 36, 13, 1
  UNION ALL SELECT 37, 18, 1
  UNION ALL SELECT 37, 13, 2
  UNION ALL SELECT 38, 12, 1
  UNION ALL SELECT 38, 9, 2
  UNION ALL SELECT 39, 3, 1
  UNION ALL SELECT 39, 4, 1
  UNION ALL SELECT 40, 26, 1
  UNION ALL SELECT 40, 21, 2
  UNION ALL SELECT 41, 10, 1
  UNION ALL SELECT 41, 4, 1
  UNION ALL SELECT 41, 15, 1
  UNION ALL SELECT 42, 34, 3
  UNION ALL SELECT 43, 36, 4
  UNION ALL SELECT 43, 39, 2
  UNION ALL SELECT 43, 34, 1
  UNION ALL SELECT 44, 3, 2
  UNION ALL SELECT 44, 4, 2
  UNION ALL SELECT 45, 27, 1
  UNION ALL SELECT 45, 28, 3
  UNION ALL SELECT 46, 26, 3
  UNION ALL SELECT 47, 20, 1
  UNION ALL SELECT 48, 7, 1
  UNION ALL SELECT 48, 11, 1
  UNION ALL SELECT 49, 14, 2
  UNION ALL SELECT 49, 16, 1
  UNION ALL SELECT 49, 20, 1
  UNION ALL SELECT 50, 2, 1
  UNION ALL SELECT 50, 16, 1
  UNION ALL SELECT 50, 20, 1
  UNION ALL SELECT 51, 5, 2
  UNION ALL SELECT 51, 4, 1
  UNION ALL SELECT 52, 37, 2
  UNION ALL SELECT 52, 36, 4
  UNION ALL SELECT 53, 10, 2
  UNION ALL SELECT 53, 1, 1
  UNION ALL SELECT 54, 31, 2
  UNION ALL SELECT 55, 36, 1
  UNION ALL SELECT 55, 40, 4
  UNION ALL SELECT 56, 20, 1
  UNION ALL SELECT 57, 26, 1
  UNION ALL SELECT 57, 21, 4
  UNION ALL SELECT 58, 29, 2
  UNION ALL SELECT 58, 26, 3
  UNION ALL SELECT 59, 28, 4
  UNION ALL SELECT 59, 29, 3
  UNION ALL SELECT 60, 32, 4
  UNION ALL SELECT 60, 37, 4
  UNION ALL SELECT 60, 36, 3
  UNION ALL SELECT 61, 2, 1
  UNION ALL SELECT 61, 14, 2
  UNION ALL SELECT 61, 16, 1
  UNION ALL SELECT 62, 25, 4
  UNION ALL SELECT 62, 22, 1
  UNION ALL SELECT 63, 34, 3
  UNION ALL SELECT 63, 35, 2
  UNION ALL SELECT 64, 11, 1
  UNION ALL SELECT 65, 16, 1
  UNION ALL SELECT 66, 35, 1
  UNION ALL SELECT 67, 23, 2
  UNION ALL SELECT 68, 13, 1
  UNION ALL SELECT 68, 1, 2
  UNION ALL SELECT 69, 5, 1
  UNION ALL SELECT 70, 6, 1
  UNION ALL SELECT 70, 1, 1
  UNION ALL SELECT 71, 3, 1
  UNION ALL SELECT 71, 7, 1
  UNION ALL SELECT 71, 1, 2
  UNION ALL SELECT 72, 28, 3
  UNION ALL SELECT 72, 21, 4
  UNION ALL SELECT 73, 15, 1
  UNION ALL SELECT 73, 13, 1
  UNION ALL SELECT 73, 7, 1
  UNION ALL SELECT 74, 27, 2
  UNION ALL SELECT 75, 39, 1
  UNION ALL SELECT 75, 35, 4
  UNION ALL SELECT 76, 20, 2
  UNION ALL SELECT 76, 7, 1
  UNION ALL SELECT 76, 11, 1
  UNION ALL SELECT 77, 35, 3
  UNION ALL SELECT 77, 40, 2
  UNION ALL SELECT 78, 24, 4
  UNION ALL SELECT 78, 25, 3
  UNION ALL SELECT 79, 30, 4
  UNION ALL SELECT 80, 25, 4
  UNION ALL SELECT 80, 21, 4
  UNION ALL SELECT 80, 24, 2
  UNION ALL SELECT 81, 4, 2
  UNION ALL SELECT 81, 14, 1
  UNION ALL SELECT 82, 12, 2
  UNION ALL SELECT 82, 4, 1
  UNION ALL SELECT 83, 1, 1
  UNION ALL SELECT 83, 5, 1
  UNION ALL SELECT 83, 3, 2
  UNION ALL SELECT 84, 18, 1
  UNION ALL SELECT 84, 15, 1
  UNION ALL SELECT 85, 27, 2
  UNION ALL SELECT 85, 24, 3
  UNION ALL SELECT 85, 28, 3
  UNION ALL SELECT 86, 32, 3
  UNION ALL SELECT 86, 37, 4
  UNION ALL SELECT 86, 31, 1
  UNION ALL SELECT 87, 7, 2
  UNION ALL SELECT 87, 17, 1
  UNION ALL SELECT 88, 22, 4
  UNION ALL SELECT 89, 4, 2
  UNION ALL SELECT 89, 11, 1
) t ON t.pid = p.product_id;

UPDATE sys_order o
JOIN (SELECT order_id, ROUND(SUM(quantity * price_at_purchase), 2) AS total FROM order_item GROUP BY order_id) s
  ON s.order_id = o.order_id
SET o.total_price = s.total
WHERE o.order_id > @o;

-- SHIPMENTS for shipped and delivered orders
INSERT INTO shipment (order_id, is_delivered, tracking_number, carrier, expected_time, actual_delivery_time) VALUES
(@o + 1, TRUE, 'TRK107919', 'FedEx', NOW() - INTERVAL 316 DAY - INTERVAL 6 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 316 DAY - INTERVAL 6 HOUR + INTERVAL 5 DAY),
(@o + 2, TRUE, 'TRK115838', 'FedEx', NOW() - INTERVAL 312 DAY - INTERVAL 11 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 312 DAY - INTERVAL 11 HOUR + INTERVAL 5 DAY),
(@o + 4, TRUE, 'TRK131676', 'Aramex', NOW() - INTERVAL 284 DAY - INTERVAL 12 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 284 DAY - INTERVAL 12 HOUR + INTERVAL 4 DAY),
(@o + 5, TRUE, 'TRK139595', 'FedEx', NOW() - INTERVAL 276 DAY - INTERVAL 13 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 276 DAY - INTERVAL 13 HOUR + INTERVAL 5 DAY),
(@o + 6, TRUE, 'TRK147514', 'DHL', NOW() - INTERVAL 271 DAY - INTERVAL 4 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 271 DAY - INTERVAL 4 HOUR + INTERVAL 3 DAY),
(@o + 8, TRUE, 'TRK163352', 'FedEx', NOW() - INTERVAL 264 DAY - INTERVAL 10 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 264 DAY - INTERVAL 10 HOUR + INTERVAL 2 DAY),
(@o + 9, TRUE, 'TRK171271', 'Aramex', NOW() - INTERVAL 261 DAY - INTERVAL 2 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 261 DAY - INTERVAL 2 HOUR + INTERVAL 2 DAY),
(@o + 10, TRUE, 'TRK179190', 'FedEx', NOW() - INTERVAL 252 DAY - INTERVAL 6 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 252 DAY - INTERVAL 6 HOUR + INTERVAL 3 DAY),
(@o + 11, TRUE, 'TRK187109', 'Bosta', NOW() - INTERVAL 251 DAY - INTERVAL 6 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 251 DAY - INTERVAL 6 HOUR + INTERVAL 4 DAY),
(@o + 12, TRUE, 'TRK195028', 'Bosta', NOW() - INTERVAL 250 DAY - INTERVAL 5 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 250 DAY - INTERVAL 5 HOUR + INTERVAL 2 DAY),
(@o + 13, TRUE, 'TRK202947', 'FedEx', NOW() - INTERVAL 240 DAY - INTERVAL 11 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 240 DAY - INTERVAL 11 HOUR + INTERVAL 2 DAY),
(@o + 14, TRUE, 'TRK210866', 'Bosta', NOW() - INTERVAL 233 DAY - INTERVAL 9 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 233 DAY - INTERVAL 9 HOUR + INTERVAL 3 DAY),
(@o + 15, TRUE, 'TRK218785', 'FedEx', NOW() - INTERVAL 217 DAY - INTERVAL 2 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 217 DAY - INTERVAL 2 HOUR + INTERVAL 2 DAY),
(@o + 16, TRUE, 'TRK226704', 'FedEx', NOW() - INTERVAL 207 DAY - INTERVAL 1 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 207 DAY - INTERVAL 1 HOUR + INTERVAL 2 DAY),
(@o + 17, TRUE, 'TRK234623', 'DHL', NOW() - INTERVAL 202 DAY - INTERVAL 5 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 202 DAY - INTERVAL 5 HOUR + INTERVAL 5 DAY),
(@o + 18, TRUE, 'TRK242542', 'Bosta', NOW() - INTERVAL 201 DAY - INTERVAL 9 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 201 DAY - INTERVAL 9 HOUR + INTERVAL 2 DAY),
(@o + 20, TRUE, 'TRK258380', 'FedEx', NOW() - INTERVAL 192 DAY - INTERVAL 4 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 192 DAY - INTERVAL 4 HOUR + INTERVAL 3 DAY),
(@o + 21, TRUE, 'TRK266299', 'Aramex', NOW() - INTERVAL 185 DAY - INTERVAL 13 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 185 DAY - INTERVAL 13 HOUR + INTERVAL 2 DAY),
(@o + 22, TRUE, 'TRK274218', 'Bosta', NOW() - INTERVAL 178 DAY - INTERVAL 6 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 178 DAY - INTERVAL 6 HOUR + INTERVAL 4 DAY),
(@o + 25, TRUE, 'TRK297975', 'FedEx', NOW() - INTERVAL 154 DAY - INTERVAL 13 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 154 DAY - INTERVAL 13 HOUR + INTERVAL 5 DAY),
(@o + 27, TRUE, 'TRK313813', 'FedEx', NOW() - INTERVAL 144 DAY - INTERVAL 8 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 144 DAY - INTERVAL 8 HOUR + INTERVAL 3 DAY),
(@o + 28, TRUE, 'TRK321732', 'DHL', NOW() - INTERVAL 134 DAY - INTERVAL 13 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 134 DAY - INTERVAL 13 HOUR + INTERVAL 3 DAY),
(@o + 29, TRUE, 'TRK329651', 'DHL', NOW() - INTERVAL 133 DAY - INTERVAL 3 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 133 DAY - INTERVAL 3 HOUR + INTERVAL 5 DAY),
(@o + 30, TRUE, 'TRK337570', 'DHL', NOW() - INTERVAL 132 DAY - INTERVAL 3 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 132 DAY - INTERVAL 3 HOUR + INTERVAL 5 DAY),
(@o + 31, TRUE, 'TRK345489', 'FedEx', NOW() - INTERVAL 129 DAY - INTERVAL 7 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 129 DAY - INTERVAL 7 HOUR + INTERVAL 5 DAY),
(@o + 32, TRUE, 'TRK353408', 'Bosta', NOW() - INTERVAL 126 DAY - INTERVAL 3 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 126 DAY - INTERVAL 3 HOUR + INTERVAL 4 DAY),
(@o + 34, TRUE, 'TRK369246', 'Aramex', NOW() - INTERVAL 122 DAY - INTERVAL 6 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 122 DAY - INTERVAL 6 HOUR + INTERVAL 2 DAY),
(@o + 35, TRUE, 'TRK377165', 'FedEx', NOW() - INTERVAL 121 DAY - INTERVAL 1 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 121 DAY - INTERVAL 1 HOUR + INTERVAL 4 DAY),
(@o + 37, TRUE, 'TRK393003', 'Bosta', NOW() - INTERVAL 117 DAY - INTERVAL 7 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 117 DAY - INTERVAL 7 HOUR + INTERVAL 3 DAY),
(@o + 38, TRUE, 'TRK400922', 'FedEx', NOW() - INTERVAL 116 DAY - INTERVAL 13 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 116 DAY - INTERVAL 13 HOUR + INTERVAL 2 DAY),
(@o + 39, TRUE, 'TRK408841', 'Aramex', NOW() - INTERVAL 112 DAY - INTERVAL 3 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 112 DAY - INTERVAL 3 HOUR + INTERVAL 2 DAY),
(@o + 41, FALSE, 'TRK424679', 'Aramex', NOW() - INTERVAL 110 DAY - INTERVAL 13 HOUR + INTERVAL 5 DAY, NULL),
(@o + 42, TRUE, 'TRK432598', 'DHL', NOW() - INTERVAL 108 DAY - INTERVAL 11 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 108 DAY - INTERVAL 11 HOUR + INTERVAL 3 DAY),
(@o + 43, TRUE, 'TRK440517', 'Aramex', NOW() - INTERVAL 107 DAY - INTERVAL 9 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 107 DAY - INTERVAL 9 HOUR + INTERVAL 2 DAY),
(@o + 45, TRUE, 'TRK456355', 'FedEx', NOW() - INTERVAL 98 DAY - INTERVAL 11 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 98 DAY - INTERVAL 11 HOUR + INTERVAL 5 DAY),
(@o + 46, TRUE, 'TRK464274', 'DHL', NOW() - INTERVAL 95 DAY - INTERVAL 2 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 95 DAY - INTERVAL 2 HOUR + INTERVAL 5 DAY),
(@o + 47, TRUE, 'TRK472193', 'DHL', NOW() - INTERVAL 90 DAY - INTERVAL 9 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 90 DAY - INTERVAL 9 HOUR + INTERVAL 4 DAY),
(@o + 48, TRUE, 'TRK480112', 'DHL', NOW() - INTERVAL 89 DAY - INTERVAL 6 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 89 DAY - INTERVAL 6 HOUR + INTERVAL 5 DAY),
(@o + 49, TRUE, 'TRK488031', 'Aramex', NOW() - INTERVAL 87 DAY - INTERVAL 7 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 87 DAY - INTERVAL 7 HOUR + INTERVAL 3 DAY),
(@o + 50, TRUE, 'TRK495950', 'FedEx', NOW() - INTERVAL 83 DAY - INTERVAL 1 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 83 DAY - INTERVAL 1 HOUR + INTERVAL 5 DAY),
(@o + 51, TRUE, 'TRK503869', 'FedEx', NOW() - INTERVAL 82 DAY - INTERVAL 6 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 82 DAY - INTERVAL 6 HOUR + INTERVAL 5 DAY),
(@o + 52, TRUE, 'TRK511788', 'Bosta', NOW() - INTERVAL 78 DAY - INTERVAL 4 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 78 DAY - INTERVAL 4 HOUR + INTERVAL 5 DAY),
(@o + 53, FALSE, 'TRK519707', 'Bosta', NOW() - INTERVAL 75 DAY - INTERVAL 9 HOUR + INTERVAL 5 DAY, NULL),
(@o + 54, TRUE, 'TRK527626', 'DHL', NOW() - INTERVAL 74 DAY - INTERVAL 12 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 74 DAY - INTERVAL 12 HOUR + INTERVAL 2 DAY),
(@o + 55, TRUE, 'TRK535545', 'DHL', NOW() - INTERVAL 70 DAY - INTERVAL 1 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 70 DAY - INTERVAL 1 HOUR + INTERVAL 3 DAY),
(@o + 56, TRUE, 'TRK543464', 'FedEx', NOW() - INTERVAL 65 DAY - INTERVAL 5 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 65 DAY - INTERVAL 5 HOUR + INTERVAL 4 DAY),
(@o + 57, TRUE, 'TRK551383', 'Aramex', NOW() - INTERVAL 63 DAY - INTERVAL 4 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 63 DAY - INTERVAL 4 HOUR + INTERVAL 3 DAY),
(@o + 58, FALSE, 'TRK559302', 'Aramex', NOW() - INTERVAL 57 DAY - INTERVAL 4 HOUR + INTERVAL 5 DAY, NULL),
(@o + 59, TRUE, 'TRK567221', 'DHL', NOW() - INTERVAL 56 DAY - INTERVAL 1 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 56 DAY - INTERVAL 1 HOUR + INTERVAL 4 DAY),
(@o + 60, TRUE, 'TRK575140', 'Bosta', NOW() - INTERVAL 55 DAY - INTERVAL 2 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 55 DAY - INTERVAL 2 HOUR + INTERVAL 5 DAY),
(@o + 61, TRUE, 'TRK583059', 'Aramex', NOW() - INTERVAL 52 DAY - INTERVAL 9 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 52 DAY - INTERVAL 9 HOUR + INTERVAL 4 DAY),
(@o + 62, TRUE, 'TRK590978', 'Bosta', NOW() - INTERVAL 51 DAY - INTERVAL 10 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 51 DAY - INTERVAL 10 HOUR + INTERVAL 2 DAY),
(@o + 64, TRUE, 'TRK606816', 'FedEx', NOW() - INTERVAL 45 DAY - INTERVAL 7 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 45 DAY - INTERVAL 7 HOUR + INTERVAL 4 DAY),
(@o + 65, TRUE, 'TRK614735', 'DHL', NOW() - INTERVAL 38 DAY - INTERVAL 3 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 38 DAY - INTERVAL 3 HOUR + INTERVAL 2 DAY),
(@o + 66, TRUE, 'TRK622654', 'FedEx', NOW() - INTERVAL 37 DAY - INTERVAL 2 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 37 DAY - INTERVAL 2 HOUR + INTERVAL 4 DAY),
(@o + 67, TRUE, 'TRK630573', 'FedEx', NOW() - INTERVAL 32 DAY - INTERVAL 8 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 32 DAY - INTERVAL 8 HOUR + INTERVAL 3 DAY),
(@o + 69, TRUE, 'TRK646411', 'Aramex', NOW() - INTERVAL 22 DAY - INTERVAL 3 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 22 DAY - INTERVAL 3 HOUR + INTERVAL 3 DAY),
(@o + 70, TRUE, 'TRK654330', 'DHL', NOW() - INTERVAL 19 DAY - INTERVAL 4 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 19 DAY - INTERVAL 4 HOUR + INTERVAL 2 DAY),
(@o + 71, TRUE, 'TRK662249', 'DHL', NOW() - INTERVAL 18 DAY - INTERVAL 5 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 18 DAY - INTERVAL 5 HOUR + INTERVAL 2 DAY),
(@o + 72, FALSE, 'TRK670168', 'FedEx', NOW() - INTERVAL 17 DAY - INTERVAL 9 HOUR + INTERVAL 5 DAY, NULL),
(@o + 73, TRUE, 'TRK678087', 'DHL', NOW() - INTERVAL 13 DAY - INTERVAL 9 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 13 DAY - INTERVAL 9 HOUR + INTERVAL 4 DAY),
(@o + 74, TRUE, 'TRK686006', 'Aramex', NOW() - INTERVAL 11 DAY - INTERVAL 4 HOUR + INTERVAL 5 DAY, NOW() - INTERVAL 11 DAY - INTERVAL 4 HOUR + INTERVAL 2 DAY),
(@o + 77, FALSE, 'TRK709763', 'Aramex', NOW() - INTERVAL 5 DAY - INTERVAL 6 HOUR + INTERVAL 5 DAY, NULL),
(@o + 78, FALSE, 'TRK717682', 'FedEx', NOW() - INTERVAL 4 DAY - INTERVAL 9 HOUR + INTERVAL 5 DAY, NULL),
(@o + 79, FALSE, 'TRK725601', 'Aramex', NOW() - INTERVAL 4 DAY - INTERVAL 8 HOUR + INTERVAL 5 DAY, NULL),
(@o + 81, FALSE, 'TRK741439', 'Aramex', NOW() - INTERVAL 3 DAY - INTERVAL 6 HOUR + INTERVAL 5 DAY, NULL);

-- REVIEWS
INSERT INTO product_review (customer_id, product_id, title, review_text, rating, recommended, review_date) VALUES
(@u + 4, 21, 'Absolutely love it', 'Works exactly as described and arrived quickly. Would buy again.', 4, TRUE, NOW() - INTERVAL 20 DAY - INTERVAL 17 HOUR),
(@u + 10, 16, 'Pretty good', 'Does the job well. A couple of small things could be better but overall fine.', 3, FALSE, NOW() - INTERVAL 247 DAY - INTERVAL 10 HOUR),
(@u + 8, 23, 'Great value', 'Really good quality for the price. Very happy with this purchase.', 4, TRUE, NOW() - INTERVAL 300 DAY - INTERVAL 19 HOUR),
(@u + 10, 9, 'Exceeded my expectations', 'Better than I hoped. The quality is excellent and it feels premium.', 4, TRUE, NOW() - INTERVAL 276 DAY - INTERVAL 2 HOUR),
(@u + 5, 28, 'Highly recommend', 'Using it every day now. No complaints at all.', 4, TRUE, NOW() - INTERVAL 6 DAY - INTERVAL 15 HOUR),
(@u + 9, 8, 'Great value', 'Really good quality for the price. Very happy with this purchase.', 4, TRUE, NOW() - INTERVAL 102 DAY - INTERVAL 16 HOUR),
(@u + 7, 16, 'Disappointed', 'Did not meet my expectations. The quality felt cheaper than the photos.', 2, FALSE, NOW() - INTERVAL 212 DAY - INTERVAL 8 HOUR),
(@u + 5, 12, 'Exceeded my expectations', 'Better than I hoped. The quality is excellent and it feels premium.', 5, TRUE, NOW() - INTERVAL 0 DAY - INTERVAL 8 HOUR),
(@u + 8, 20, 'Great value', 'Really good quality for the price. Very happy with this purchase.', 5, TRUE, NOW() - INTERVAL 1 DAY - INTERVAL 12 HOUR),
(@u + 4, 39, 'Highly recommend', 'Using it every day now. No complaints at all.', 5, TRUE, NOW() - INTERVAL 224 DAY - INTERVAL 6 HOUR),
(@u + 1, 24, 'Highly recommend', 'Using it every day now. No complaints at all.', 5, TRUE, NOW() - INTERVAL 16 DAY - INTERVAL 17 HOUR),
(@u + 8, 27, 'Highly recommend', 'Using it every day now. No complaints at all.', 5, TRUE, NOW() - INTERVAL 2 DAY - INTERVAL 4 HOUR),
(@u + 6, 27, 'Disappointed', 'Did not meet my expectations. The quality felt cheaper than the photos.', 2, FALSE, NOW() - INTERVAL 171 DAY - INTERVAL 17 HOUR),
(@u + 5, 10, 'Great value', 'Really good quality for the price. Very happy with this purchase.', 4, TRUE, NOW() - INTERVAL 235 DAY - INTERVAL 2 HOUR),
(@u + 6, 38, 'Pretty good', 'Does the job well. A couple of small things could be better but overall fine.', 3, FALSE, NOW() - INTERVAL 289 DAY - INTERVAL 10 HOUR),
(@u + 5, 38, 'Highly recommend', 'Using it every day now. No complaints at all.', 4, TRUE, NOW() - INTERVAL 156 DAY - INTERVAL 18 HOUR),
(@u + 7, 23, 'Great value', 'Really good quality for the price. Very happy with this purchase.', 4, TRUE, NOW() - INTERVAL 103 DAY - INTERVAL 13 HOUR),
(@u + 6, 8, 'Exceeded my expectations', 'Better than I hoped. The quality is excellent and it feels premium.', 4, TRUE, NOW() - INTERVAL 95 DAY - INTERVAL 13 HOUR),
(@u + 4, 30, 'Not worth it', 'Had issues after a short time. I would look for something else.', 2, FALSE, NOW() - INTERVAL 253 DAY - INTERVAL 7 HOUR),
(@u + 9, 11, 'Absolutely love it', 'Works exactly as described and arrived quickly. Would buy again.', 4, TRUE, NOW() - INTERVAL 0 DAY - INTERVAL 13 HOUR),
(@u + 9, 36, 'Exceeded my expectations', 'Better than I hoped. The quality is excellent and it feels premium.', 5, TRUE, NOW() - INTERVAL 148 DAY - INTERVAL 11 HOUR),
(@u + 5, 15, 'Absolutely love it', 'Works exactly as described and arrived quickly. Would buy again.', 5, TRUE, NOW() - INTERVAL 3 DAY - INTERVAL 9 HOUR),
(@u + 3, 24, 'Great value', 'Really good quality for the price. Very happy with this purchase.', 5, TRUE, NOW() - INTERVAL 121 DAY - INTERVAL 12 HOUR),
(@u + 2, 22, 'Great value', 'Really good quality for the price. Very happy with this purchase.', 5, TRUE, NOW() - INTERVAL 49 DAY - INTERVAL 11 HOUR),
(@u + 3, 10, 'Highly recommend', 'Using it every day now. No complaints at all.', 5, TRUE, NOW() - INTERVAL 267 DAY - INTERVAL 15 HOUR),
(@u + 9, 28, 'Highly recommend', 'Using it every day now. No complaints at all.', 4, TRUE, NOW() - INTERVAL 227 DAY - INTERVAL 18 HOUR),
(@u + 10, 18, 'Disappointed', 'Did not meet my expectations. The quality felt cheaper than the photos.', 2, FALSE, NOW() - INTERVAL 23 DAY - INTERVAL 1 HOUR),
(@u + 3, 14, 'Great value', 'Really good quality for the price. Very happy with this purchase.', 4, TRUE, NOW() - INTERVAL 6 DAY - INTERVAL 18 HOUR),
(@u + 6, 37, 'Great value', 'Really good quality for the price. Very happy with this purchase.', 5, TRUE, NOW() - INTERVAL 44 DAY - INTERVAL 10 HOUR),
(@u + 2, 10, 'Great value', 'Really good quality for the price. Very happy with this purchase.', 4, TRUE, NOW() - INTERVAL 51 DAY - INTERVAL 3 HOUR),
(@u + 2, 9, 'Absolutely love it', 'Works exactly as described and arrived quickly. Would buy again.', 5, TRUE, NOW() - INTERVAL 207 DAY - INTERVAL 15 HOUR),
(@u + 10, 36, 'Great value', 'Really good quality for the price. Very happy with this purchase.', 4, TRUE, NOW() - INTERVAL 8 DAY - INTERVAL 14 HOUR),
(@u + 1, 11, 'Exceeded my expectations', 'Better than I hoped. The quality is excellent and it feels premium.', 5, TRUE, NOW() - INTERVAL 6 DAY - INTERVAL 7 HOUR),
(@u + 1, 25, 'Decent', 'It is okay for the price. Not amazing, not bad.', 3, FALSE, NOW() - INTERVAL 174 DAY - INTERVAL 15 HOUR),
(@u + 1, 16, 'Great value', 'Really good quality for the price. Very happy with this purchase.', 5, TRUE, NOW() - INTERVAL 1 DAY - INTERVAL 13 HOUR),
(@u + 10, 21, 'Great value', 'Really good quality for the price. Very happy with this purchase.', 5, TRUE, NOW() - INTERVAL 56 DAY - INTERVAL 1 HOUR),
(@u + 4, 15, 'Exceeded my expectations', 'Better than I hoped. The quality is excellent and it feels premium.', 4, TRUE, NOW() - INTERVAL 114 DAY - INTERVAL 19 HOUR);
