-- Sample data for MilkWay application
-- This file contains sample data for development and testing

-- Insert sample users
INSERT INTO users (email, phone, password_hash, first_name, last_name, role, email_verified, phone_verified) VALUES
-- Customers
('john.doe@example.com', '+919876543210', '$2b$10$sample.hash.for.development.only', 'John', 'Doe', 'customer', true, true),
('jane.smith@example.com', '+919876543211', '$2b$10$sample.hash.for.development.only', 'Jane', 'Smith', 'customer', true, true),
('raj.patel@example.com', '+919876543212', '$2b$10$sample.hash.for.development.only', 'Raj', 'Patel', 'customer', true, true),
-- Delivery agents
('agent1@milkway.com', '+919876543220', '$2b$10$sample.hash.for.development.only', 'Ramesh', 'Kumar', 'agent', true, true),
('agent2@milkway.com', '+919876543221', '$2b$10$sample.hash.for.development.only', 'Suresh', 'Singh', 'agent', true, true),
-- Admin
('admin@milkway.com', '+919876543230', '$2b$10$sample.hash.for.development.only', 'Admin', 'User', 'admin', true, true);

-- Insert sample addresses
INSERT INTO user_addresses (user_id, address_line_1, address_line_2, city, state, postal_code, address_type, latitude, longitude, is_default) VALUES
(1, 'House No. 123, Sector 15', 'Near Metro Station', 'New Delhi', 'Delhi', '110001', 'home', 28.6139, 77.2090, true),
(1, 'Office Tower, Plot 45', 'Cyber City', 'Gurgaon', 'Haryana', '122002', 'office', 28.4595, 77.0266, false),
(2, 'Flat 302, Building A', 'Whitefield Layout', 'Bangalore', 'Karnataka', '560066', 'home', 12.9698, 77.7500, true),
(3, 'Villa 15, Palm Gardens', 'Andheri West', 'Mumbai', 'Maharashtra', '400058', 'home', 19.1136, 72.8697, true);

-- Insert sample user preferences
INSERT INTO user_preferences (user_id, preferred_delivery_time_start, preferred_delivery_time_end, notification_email, notification_sms, notification_push) VALUES
(1, '06:00:00', '08:00:00', true, true, true),
(2, '08:00:00', '10:00:00', true, false, true),
(3, '06:30:00', '09:00:00', false, true, true);

-- Insert sample products
INSERT INTO products (category_id, name, description, sku, brand, volume_ml, fat_content, protein_content, unit_price, stock_quantity, is_active, is_featured, image_urls, tags, slug) VALUES
(1, 'Fresh Whole Milk', 'Farm fresh full cream milk with natural goodness', 'MW-FRESH-500', 'MilkWay Fresh', 500, 3.5, 3.2, 35.00, 100, true, true, 
 ARRAY['https://example.com/images/fresh-milk-500ml.jpg'], ARRAY['fresh', 'whole', 'cream', 'natural'], 'fresh-whole-milk-500ml'),
(1, 'Fresh Whole Milk', 'Farm fresh full cream milk with natural goodness - 1L pack', 'MW-FRESH-1000', 'MilkWay Fresh', 1000, 3.5, 3.2, 65.00, 80, true, true, 
 ARRAY['https://example.com/images/fresh-milk-1l.jpg'], ARRAY['fresh', 'whole', 'cream', 'natural'], 'fresh-whole-milk-1l'),
(1, 'Low Fat Milk', 'Healthy low fat milk for fitness enthusiasts', 'MW-LOWFAT-500', 'MilkWay Lite', 500, 1.5, 3.5, 38.00, 75, true, false, 
 ARRAY['https://example.com/images/lowfat-milk-500ml.jpg'], ARRAY['lowfat', 'healthy', 'fitness'], 'low-fat-milk-500ml'),
(3, 'Organic Milk', 'Certified organic milk from grass-fed cows', 'MW-ORGANIC-500', 'MilkWay Organic', 500, 4.0, 3.8, 55.00, 50, true, true, 
 ARRAY['https://example.com/images/organic-milk-500ml.jpg'], ARRAY['organic', 'grass-fed', 'premium'], 'organic-milk-500ml'),
(2, 'Fresh Curd', 'Homestyle fresh curd made from pure milk', 'MW-CURD-400', 'MilkWay Fresh', 400, 4.5, 4.0, 45.00, 60, true, false, 
 ARRAY['https://example.com/images/fresh-curd-400g.jpg'], ARRAY['curd', 'yogurt', 'probiotic'], 'fresh-curd-400g');

-- Insert product variants
INSERT INTO product_variants (product_id, variant_name, sku, unit_price, volume_ml, packaging_type, stock_quantity) VALUES
(1, '500ml Bottle', 'MW-FRESH-500-BTL', 35.00, 500, 'bottle', 100),
(2, '1L Carton', 'MW-FRESH-1000-CTN', 65.00, 1000, 'carton', 80),
(3, '500ml Bottle', 'MW-LOWFAT-500-BTL', 38.00, 500, 'bottle', 75);

-- Insert sample agent profiles
INSERT INTO agent_profiles (user_id, employee_id, vehicle_type, vehicle_number, assigned_zones, max_daily_capacity) VALUES
(4, 'AG001', 'bike', 'DL01AB1234', ARRAY[1, 3], 50),
(5, 'AG002', 'scooter', 'MH01CD5678', ARRAY[2], 45);

-- Insert sample orders
INSERT INTO orders (user_id, order_number, status, subtotal, tax_amount, total_amount, payment_status, delivery_address_id, delivery_date, delivery_time_slot, assigned_agent_id) VALUES
(1, generate_order_number(), 'delivered', 100.00, 18.00, 118.00, 'paid', 1, CURRENT_DATE - INTERVAL '2 days', '06:00-08:00', 4),
(2, generate_order_number(), 'out_for_delivery', 155.00, 27.90, 182.90, 'paid', 3, CURRENT_DATE, '08:00-10:00', 5),
(3, generate_order_number(), 'confirmed', 75.00, 13.50, 88.50, 'paid', 4, CURRENT_DATE + INTERVAL '1 day', '06:00-08:00', 4);

-- Insert sample order items
INSERT INTO order_items (order_id, product_id, quantity, unit_price, total_price) VALUES
-- Order 1 items
(1, 1, 2, 35.00, 70.00),
(1, 5, 1, 45.00, 45.00),
-- Order 2 items  
(2, 2, 2, 65.00, 130.00),
(2, 4, 1, 55.00, 55.00),
-- Order 3 items
(3, 3, 2, 38.00, 76.00);

-- Insert sample subscriptions
INSERT INTO subscriptions (user_id, subscription_number, status, frequency, delivery_address_id, preferred_delivery_time_slot, start_date, next_delivery_date, total_amount_per_delivery, delivery_days) VALUES
(1, generate_subscription_number(), 'active', 'daily', 1, '06:00-08:00', CURRENT_DATE - INTERVAL '30 days', CURRENT_DATE + INTERVAL '1 day', 70.00, 
 ARRAY['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday']),
(2, generate_subscription_number(), 'active', 'alternate_days', 3, '08:00-10:00', CURRENT_DATE - INTERVAL '15 days', CURRENT_DATE + INTERVAL '2 days', 100.00,
 ARRAY['monday', 'wednesday', 'friday', 'sunday']);

-- Insert sample subscription items
INSERT INTO subscription_items (subscription_id, product_id, quantity, unit_price) VALUES
-- Subscription 1 items
(1, 1, 2, 35.00),
-- Subscription 2 items
(2, 2, 1, 65.00),
(2, 4, 1, 55.00);

-- Insert sample payment methods
INSERT INTO payment_methods (user_id, method_type, card_last_four, card_brand, is_default, nickname, is_verified) VALUES
(1, 'card', '1234', 'visa', true, 'My Visa Card', true),
(2, 'upi', null, null, true, 'My UPI', true),
(3, 'card', '5678', 'mastercard', true, 'My Mastercard', true);

-- Insert sample payments
INSERT INTO payments (order_id, user_id, amount, status, gateway_provider, gateway_transaction_id, payment_method_type, completed_at) VALUES
(1, 1, 118.00, 'completed', 'razorpay', 'pay_sample123', 'card', CURRENT_TIMESTAMP - INTERVAL '2 days'),
(2, 2, 182.90, 'completed', 'razorpay', 'pay_sample124', 'upi', CURRENT_TIMESTAMP - INTERVAL '1 hour'),
(3, 3, 88.50, 'completed', 'razorpay', 'pay_sample125', 'card', CURRENT_TIMESTAMP - INTERVAL '30 minutes');

-- Insert sample user wallets
INSERT INTO user_wallet (user_id, balance, total_earned, total_spent) VALUES
(1, 150.00, 200.00, 50.00),
(2, 75.50, 100.00, 24.50),
(3, 0.00, 25.00, 25.00);

-- Insert sample notifications
INSERT INTO notifications (user_id, title, message, notification_type, channel, status, order_id, sent_at, delivered_at) VALUES
(1, 'Order Delivered', 'Your order MW20240901000001 has been successfully delivered!', 'order_update', 'push', 'delivered', 1, CURRENT_TIMESTAMP - INTERVAL '2 days', CURRENT_TIMESTAMP - INTERVAL '2 days'),
(2, 'Out for Delivery', 'Your order is out for delivery and will reach you soon!', 'order_update', 'sms', 'delivered', 2, CURRENT_TIMESTAMP - INTERVAL '2 hours', CURRENT_TIMESTAMP - INTERVAL '1 hour'),
(3, 'Order Confirmed', 'Your order has been confirmed and will be delivered tomorrow.', 'order_update', 'email', 'delivered', 3, CURRENT_TIMESTAMP - INTERVAL '1 hour', CURRENT_TIMESTAMP - INTERVAL '30 minutes');

-- Insert sample product reviews
INSERT INTO product_reviews (product_id, user_id, rating, title, comment, is_verified_purchase, is_approved) VALUES
(1, 1, 5, 'Excellent Quality!', 'The milk is fresh and tastes great. Delivery was on time.', true, true),
(2, 2, 4, 'Good but packaging could be better', 'Quality is good but the carton was slightly damaged.', true, true),
(4, 3, 5, 'Love the organic taste', 'Worth the premium price. Kids love it too!', true, true);

COMMIT;