-- MilkWay Database Initialization Script
-- This script creates the complete database schema for the milk delivery application

-- Create database (run this separately if needed)
-- CREATE DATABASE milkway_db;

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "postgis"; -- For geographic data (optional)

-- Drop existing tables in correct order (if recreating)
-- DROP TABLE IF EXISTS referrals CASCADE;
-- DROP TABLE IF EXISTS daily_metrics CASCADE;
-- DROP TABLE IF EXISTS system_logs CASCADE;
-- DROP TABLE IF EXISTS user_activity_logs CASCADE;
-- DROP TABLE IF EXISTS notification_templates CASCADE;
-- DROP TABLE IF EXISTS notifications CASCADE;
-- ... (add other drops in reverse dependency order)

-- Execute schema files in correct order
\i '01_create_users_table.sql';
\i '02_create_products_table.sql';
\i '03_create_orders_table.sql';
\i '04_create_payments_table.sql';
\i '05_create_delivery_tables.sql';
\i '06_create_notifications_analytics.sql';

-- Create some useful database functions
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Add updated_at triggers to all tables that have updated_at column
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_user_addresses_updated_at BEFORE UPDATE ON user_addresses
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_user_preferences_updated_at BEFORE UPDATE ON user_preferences
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_product_categories_updated_at BEFORE UPDATE ON product_categories
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_products_updated_at BEFORE UPDATE ON products
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_product_variants_updated_at BEFORE UPDATE ON product_variants
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_orders_updated_at BEFORE UPDATE ON orders
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_subscriptions_updated_at BEFORE UPDATE ON subscriptions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_subscription_items_updated_at BEFORE UPDATE ON subscription_items
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_payments_updated_at BEFORE UPDATE ON payments
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_delivery_zones_updated_at BEFORE UPDATE ON delivery_zones
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_agent_profiles_updated_at BEFORE UPDATE ON agent_profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Create function to generate order numbers
CREATE OR REPLACE FUNCTION generate_order_number()
RETURNS TEXT AS $$
DECLARE
    order_number TEXT;
BEGIN
    order_number := 'MW' || TO_CHAR(CURRENT_DATE, 'YYYYMMDD') || 
                   LPAD(nextval('orders_id_seq')::TEXT, 6, '0');
    RETURN order_number;
END;
$$ LANGUAGE plpgsql;

-- Create function to generate subscription numbers
CREATE OR REPLACE FUNCTION generate_subscription_number()
RETURNS TEXT AS $$
DECLARE
    sub_number TEXT;
BEGIN
    sub_number := 'SUB' || TO_CHAR(CURRENT_DATE, 'YYYYMMDD') || 
                 LPAD(nextval('subscriptions_id_seq')::TEXT, 6, '0');
    RETURN sub_number;
END;
$$ LANGUAGE plpgsql;

-- Insert initial configuration data
INSERT INTO product_categories (name, description, sort_order) VALUES
('Fresh Milk', 'Pure and fresh milk varieties', 1),
('Dairy Products', 'Cheese, butter, yogurt and other dairy items', 2),
('Organic', 'Organic and farm-fresh products', 3),
('Special Variants', 'Low-fat, lactose-free and specialty milk', 4);

INSERT INTO delivery_zones (zone_name, zone_code, city, state, delivery_fee, free_delivery_threshold, available_time_slots) VALUES
('Central Delhi', 'DEL-C', 'New Delhi', 'Delhi', 25.00, 500.00, 
 '{"slots": ["06:00-08:00", "08:00-10:00", "10:00-12:00", "16:00-18:00", "18:00-20:00"]}'),
('North Mumbai', 'MUM-N', 'Mumbai', 'Maharashtra', 30.00, 600.00,
 '{"slots": ["06:00-08:00", "08:00-10:00", "10:00-12:00", "16:00-18:00", "18:00-20:00"]}'),
('Whitefield Bangalore', 'BLR-W', 'Bangalore', 'Karnataka', 20.00, 400.00,
 '{"slots": ["06:00-08:00", "08:00-10:00", "16:00-18:00", "18:00-20:00"]}');

-- Create a view for order summary
CREATE OR REPLACE VIEW order_summary AS
SELECT 
    o.id,
    o.order_number,
    o.status,
    o.total_amount,
    o.delivery_date,
    o.created_at,
    u.first_name || ' ' || u.last_name as customer_name,
    u.email as customer_email,
    COUNT(oi.id) as item_count,
    COALESCE(agent.first_name || ' ' || agent.last_name, 'Unassigned') as agent_name
FROM orders o
JOIN users u ON o.user_id = u.id
LEFT JOIN users agent ON o.assigned_agent_id = agent.id
LEFT JOIN order_items oi ON o.id = oi.order_id
GROUP BY o.id, u.id, agent.id;

-- Create a view for subscription summary
CREATE OR REPLACE VIEW subscription_summary AS
SELECT 
    s.id,
    s.subscription_number,
    s.status,
    s.frequency,
    s.next_delivery_date,
    s.total_amount_per_delivery,
    s.created_at,
    u.first_name || ' ' || u.last_name as customer_name,
    u.email as customer_email,
    COUNT(si.id) as item_count
FROM subscriptions s
JOIN users u ON s.user_id = u.id
LEFT JOIN subscription_items si ON s.id = si.subscription_id
GROUP BY s.id, u.id;

-- Grant permissions (adjust as needed)
-- GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO milkway_app;
-- GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO milkway_app;

COMMIT;