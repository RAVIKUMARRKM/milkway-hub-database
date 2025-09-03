-- Orders table
CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    order_number VARCHAR(50) UNIQUE NOT NULL,
    
    -- Order status and type
    status VARCHAR(30) DEFAULT 'pending' CHECK (status IN (
        'pending', 'confirmed', 'processing', 'out_for_delivery', 
        'delivered', 'cancelled', 'refunded', 'failed'
    )),
    order_type VARCHAR(20) DEFAULT 'regular' CHECK (order_type IN ('regular', 'subscription')),
    
    -- Pricing details
    subtotal DECIMAL(10,2) NOT NULL,
    discount_amount DECIMAL(10,2) DEFAULT 0,
    tax_amount DECIMAL(10,2) DEFAULT 0,
    delivery_fee DECIMAL(10,2) DEFAULT 0,
    total_amount DECIMAL(10,2) NOT NULL,
    
    -- Payment details
    payment_status VARCHAR(20) DEFAULT 'pending' CHECK (payment_status IN (
        'pending', 'paid', 'failed', 'refunded', 'partially_refunded'
    )),
    payment_method VARCHAR(30), -- card, upi, wallet, cod, etc.
    
    -- Delivery details
    delivery_address_id INTEGER REFERENCES user_addresses(id),
    delivery_date DATE,
    delivery_time_slot VARCHAR(20), -- "6:00-8:00", "8:00-10:00", etc.
    delivery_instructions TEXT,
    delivered_at TIMESTAMP WITH TIME ZONE,
    
    -- Agent assignment
    assigned_agent_id INTEGER REFERENCES users(id),
    
    -- Order notes and metadata
    notes TEXT,
    cancellation_reason TEXT,
    cancelled_at TIMESTAMP WITH TIME ZONE,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Order items table
CREATE TABLE order_items (
    id SERIAL PRIMARY KEY,
    order_id INTEGER REFERENCES orders(id) ON DELETE CASCADE,
    product_id INTEGER REFERENCES products(id),
    product_variant_id INTEGER REFERENCES product_variants(id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    discount_percentage DECIMAL(5,2) DEFAULT 0,
    total_price DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Subscriptions table
CREATE TABLE subscriptions (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    subscription_number VARCHAR(50) UNIQUE NOT NULL,
    
    -- Subscription details
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN (
        'active', 'paused', 'cancelled', 'expired'
    )),
    frequency VARCHAR(20) NOT NULL CHECK (frequency IN (
        'daily', 'alternate_days', 'weekly', 'bi_weekly', 'monthly'
    )),
    
    -- Delivery preferences
    delivery_address_id INTEGER REFERENCES user_addresses(id),
    preferred_delivery_time_slot VARCHAR(20),
    delivery_days TEXT[], -- Array of days like ['monday', 'wednesday', 'friday']
    
    -- Subscription period
    start_date DATE NOT NULL,
    end_date DATE,
    next_delivery_date DATE,
    
    -- Pricing
    total_amount_per_delivery DECIMAL(10,2) NOT NULL,
    discount_percentage DECIMAL(5,2) DEFAULT 0,
    
    -- Auto-renewal and billing
    auto_renew BOOLEAN DEFAULT TRUE,
    billing_cycle VARCHAR(20) DEFAULT 'monthly' CHECK (billing_cycle IN (
        'weekly', 'monthly', 'quarterly', 'yearly'
    )),
    
    -- Subscription notes
    notes TEXT,
    cancellation_reason TEXT,
    cancelled_at TIMESTAMP WITH TIME ZONE,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Subscription items table
CREATE TABLE subscription_items (
    id SERIAL PRIMARY KEY,
    subscription_id INTEGER REFERENCES subscriptions(id) ON DELETE CASCADE,
    product_id INTEGER REFERENCES products(id),
    product_variant_id INTEGER REFERENCES product_variants(id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Order tracking table
CREATE TABLE order_tracking (
    id SERIAL PRIMARY KEY,
    order_id INTEGER REFERENCES orders(id) ON DELETE CASCADE,
    status VARCHAR(30) NOT NULL,
    message TEXT,
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    tracking_notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for better performance
CREATE INDEX idx_orders_user_id ON orders(user_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_order_number ON orders(order_number);
CREATE INDEX idx_orders_delivery_date ON orders(delivery_date);
CREATE INDEX idx_orders_agent ON orders(assigned_agent_id);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_order_items_product ON order_items(product_id);
CREATE INDEX idx_subscriptions_user ON subscriptions(user_id);
CREATE INDEX idx_subscriptions_status ON subscriptions(status);
CREATE INDEX idx_subscriptions_next_delivery ON subscriptions(next_delivery_date);
CREATE INDEX idx_subscription_items_subscription ON subscription_items(subscription_id);
CREATE INDEX idx_order_tracking_order ON order_tracking(order_id);