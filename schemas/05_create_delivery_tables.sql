-- Delivery zones table
CREATE TABLE delivery_zones (
    id SERIAL PRIMARY KEY,
    zone_name VARCHAR(100) NOT NULL,
    zone_code VARCHAR(20) UNIQUE NOT NULL,
    description TEXT,
    
    -- Geographic boundaries
    postal_codes TEXT[], -- Array of postal codes covered
    city VARCHAR(100),
    state VARCHAR(100),
    
    -- Zone configuration
    delivery_fee DECIMAL(8,2) DEFAULT 0.00,
    free_delivery_threshold DECIMAL(10,2), -- Minimum order for free delivery
    is_active BOOLEAN DEFAULT TRUE,
    max_daily_capacity INTEGER DEFAULT 100, -- Maximum orders per day
    
    -- Delivery time slots
    available_time_slots JSONB, -- JSON with available time slots
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Agent profiles table (extends users table for agents)
CREATE TABLE agent_profiles (
    id SERIAL PRIMARY KEY,
    user_id INTEGER UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    
    -- Agent details
    employee_id VARCHAR(50) UNIQUE,
    vehicle_type VARCHAR(30), -- bike, scooter, van, etc.
    vehicle_number VARCHAR(20),
    license_number VARCHAR(50),
    
    -- Service areas
    assigned_zones INTEGER[] DEFAULT '{}', -- Array of zone IDs
    max_daily_capacity INTEGER DEFAULT 50,
    
    -- Agent status
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN (
        'active', 'inactive', 'on_leave', 'suspended'
    )),
    availability_status VARCHAR(20) DEFAULT 'available' CHECK (availability_status IN (
        'available', 'busy', 'offline'
    )),
    
    -- Performance metrics
    total_deliveries INTEGER DEFAULT 0,
    successful_deliveries INTEGER DEFAULT 0,
    average_rating DECIMAL(3,2) DEFAULT 0.00,
    total_ratings INTEGER DEFAULT 0,
    
    -- Location tracking
    current_latitude DECIMAL(10, 8),
    current_longitude DECIMAL(11, 8),
    last_location_update TIMESTAMP WITH TIME ZONE,
    
    -- Contact and emergency details
    emergency_contact_name VARCHAR(100),
    emergency_contact_phone VARCHAR(15),
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Agent schedules table
CREATE TABLE agent_schedules (
    id SERIAL PRIMARY KEY,
    agent_id INTEGER REFERENCES agent_profiles(id) ON DELETE CASCADE,
    
    -- Schedule details
    work_date DATE NOT NULL,
    shift_start_time TIME NOT NULL,
    shift_end_time TIME NOT NULL,
    status VARCHAR(20) DEFAULT 'scheduled' CHECK (status IN (
        'scheduled', 'started', 'completed', 'cancelled'
    )),
    
    -- Break times
    break_start_time TIME,
    break_end_time TIME,
    
    -- Actual times
    actual_start_time TIMESTAMP WITH TIME ZONE,
    actual_end_time TIMESTAMP WITH TIME ZONE,
    
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE(agent_id, work_date, shift_start_time)
);

-- Delivery routes table
CREATE TABLE delivery_routes (
    id SERIAL PRIMARY KEY,
    route_name VARCHAR(100) NOT NULL,
    agent_id INTEGER REFERENCES agent_profiles(id) ON DELETE SET NULL,
    delivery_date DATE NOT NULL,
    zone_id INTEGER REFERENCES delivery_zones(id) ON DELETE SET NULL,
    
    -- Route details
    status VARCHAR(20) DEFAULT 'planned' CHECK (status IN (
        'planned', 'in_progress', 'completed', 'cancelled'
    )),
    total_orders INTEGER DEFAULT 0,
    completed_orders INTEGER DEFAULT 0,
    
    -- Route optimization
    optimized_sequence JSONB, -- JSON array with order IDs in optimized sequence
    estimated_duration_minutes INTEGER,
    actual_duration_minutes INTEGER,
    total_distance_km DECIMAL(8,2),
    
    -- Route times
    planned_start_time TIMESTAMP WITH TIME ZONE,
    actual_start_time TIMESTAMP WITH TIME ZONE,
    completed_at TIMESTAMP WITH TIME ZONE,
    
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Delivery attempts table
CREATE TABLE delivery_attempts (
    id SERIAL PRIMARY KEY,
    order_id INTEGER REFERENCES orders(id) ON DELETE CASCADE,
    agent_id INTEGER REFERENCES agent_profiles(id) ON DELETE SET NULL,
    route_id INTEGER REFERENCES delivery_routes(id) ON DELETE SET NULL,
    
    -- Attempt details
    attempt_number INTEGER NOT NULL DEFAULT 1,
    status VARCHAR(30) NOT NULL CHECK (status IN (
        'attempted', 'delivered', 'failed', 'rescheduled'
    )),
    
    -- Location and timing
    attempted_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    
    -- Delivery proof
    delivery_photo_urls TEXT[], -- Array of photo URLs
    customer_signature_url TEXT,
    otp_verified BOOLEAN DEFAULT FALSE,
    
    -- Failure details
    failure_reason VARCHAR(255),
    customer_notes TEXT,
    agent_notes TEXT,
    
    -- Rescheduling
    rescheduled_date DATE,
    rescheduled_time_slot VARCHAR(20),
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Agent ratings table
CREATE TABLE agent_ratings (
    id SERIAL PRIMARY KEY,
    agent_id INTEGER REFERENCES agent_profiles(id) ON DELETE CASCADE,
    order_id INTEGER REFERENCES orders(id) ON DELETE CASCADE,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    
    -- Rating details
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    feedback TEXT,
    
    -- Rating categories
    punctuality_rating INTEGER CHECK (punctuality_rating >= 1 AND punctuality_rating <= 5),
    politeness_rating INTEGER CHECK (politeness_rating >= 1 AND politeness_rating <= 5),
    product_handling_rating INTEGER CHECK (product_handling_rating >= 1 AND product_handling_rating <= 5),
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE(agent_id, order_id, user_id)
);

-- Create indexes for better performance
CREATE INDEX idx_delivery_zones_active ON delivery_zones(is_active);
CREATE INDEX idx_delivery_zones_postal_codes ON delivery_zones USING GIN(postal_codes);
CREATE INDEX idx_agent_profiles_user ON agent_profiles(user_id);
CREATE INDEX idx_agent_profiles_status ON agent_profiles(status);
CREATE INDEX idx_agent_profiles_zones ON agent_profiles USING GIN(assigned_zones);
CREATE INDEX idx_agent_schedules_agent ON agent_schedules(agent_id);
CREATE INDEX idx_agent_schedules_date ON agent_schedules(work_date);
CREATE INDEX idx_delivery_routes_agent ON delivery_routes(agent_id);
CREATE INDEX idx_delivery_routes_date ON delivery_routes(delivery_date);
CREATE INDEX idx_delivery_routes_status ON delivery_routes(status);
CREATE INDEX idx_delivery_attempts_order ON delivery_attempts(order_id);
CREATE INDEX idx_delivery_attempts_agent ON delivery_attempts(agent_id);
CREATE INDEX idx_agent_ratings_agent ON agent_ratings(agent_id);
CREATE INDEX idx_agent_ratings_order ON agent_ratings(order_id);