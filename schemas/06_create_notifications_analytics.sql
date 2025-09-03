-- Notifications table
CREATE TABLE notifications (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    
    -- Notification content
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    notification_type VARCHAR(50) NOT NULL, -- order_update, delivery_reminder, promotional, etc.
    
    -- Notification channels
    channel VARCHAR(20) NOT NULL CHECK (channel IN (
        'push', 'email', 'sms', 'in_app'
    )),
    
    -- Status and delivery
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN (
        'pending', 'sent', 'delivered', 'failed', 'read'
    )),
    sent_at TIMESTAMP WITH TIME ZONE,
    delivered_at TIMESTAMP WITH TIME ZONE,
    read_at TIMESTAMP WITH TIME ZONE,
    
    -- Related entities
    order_id INTEGER REFERENCES orders(id) ON DELETE SET NULL,
    subscription_id INTEGER REFERENCES subscriptions(id) ON DELETE SET NULL,
    
    -- Notification metadata
    data JSONB, -- Additional data for the notification
    external_id VARCHAR(255), -- ID from external service (FCM, email provider, etc.)
    error_message TEXT,
    
    -- Priority and scheduling
    priority VARCHAR(10) DEFAULT 'normal' CHECK (priority IN ('low', 'normal', 'high', 'urgent')),
    scheduled_for TIMESTAMP WITH TIME ZONE,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Notification templates table
CREATE TABLE notification_templates (
    id SERIAL PRIMARY KEY,
    template_name VARCHAR(100) UNIQUE NOT NULL,
    template_type VARCHAR(50) NOT NULL, -- order_confirmation, delivery_update, etc.
    channel VARCHAR(20) NOT NULL,
    
    -- Template content
    subject VARCHAR(255), -- For email notifications
    title_template VARCHAR(255),
    message_template TEXT NOT NULL,
    
    -- Template variables
    variables JSONB, -- JSON object describing available variables
    
    -- Template status
    is_active BOOLEAN DEFAULT TRUE,
    version INTEGER DEFAULT 1,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- User activity logs table
CREATE TABLE user_activity_logs (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    
    -- Activity details
    activity_type VARCHAR(50) NOT NULL, -- login, logout, order_placed, etc.
    description TEXT,
    
    -- Request details
    ip_address INET,
    user_agent TEXT,
    device_type VARCHAR(30), -- mobile, tablet, desktop
    
    -- Location data
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    city VARCHAR(100),
    country VARCHAR(100),
    
    -- Related entities
    order_id INTEGER REFERENCES orders(id) ON DELETE SET NULL,
    product_id INTEGER REFERENCES products(id) ON DELETE SET NULL,
    
    -- Session tracking
    session_id VARCHAR(255),
    
    -- Additional data
    metadata JSONB,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- System logs table
CREATE TABLE system_logs (
    id SERIAL PRIMARY KEY,
    
    -- Log details
    log_level VARCHAR(10) NOT NULL CHECK (log_level IN ('DEBUG', 'INFO', 'WARN', 'ERROR', 'FATAL')),
    service_name VARCHAR(50) NOT NULL, -- api, payment_service, notification_service, etc.
    message TEXT NOT NULL,
    
    -- Error details (if applicable)
    error_code VARCHAR(50),
    stack_trace TEXT,
    
    -- Request context
    request_id VARCHAR(255),
    user_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
    session_id VARCHAR(255),
    
    -- Additional context
    metadata JSONB,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Business analytics tables
CREATE TABLE daily_metrics (
    id SERIAL PRIMARY KEY,
    metric_date DATE UNIQUE NOT NULL,
    
    -- User metrics
    new_users_count INTEGER DEFAULT 0,
    active_users_count INTEGER DEFAULT 0,
    total_users_count INTEGER DEFAULT 0,
    
    -- Order metrics
    total_orders INTEGER DEFAULT 0,
    successful_orders INTEGER DEFAULT 0,
    cancelled_orders INTEGER DEFAULT 0,
    total_order_value DECIMAL(12,2) DEFAULT 0,
    average_order_value DECIMAL(10,2) DEFAULT 0,
    
    -- Subscription metrics
    new_subscriptions INTEGER DEFAULT 0,
    active_subscriptions INTEGER DEFAULT 0,
    cancelled_subscriptions INTEGER DEFAULT 0,
    subscription_revenue DECIMAL(12,2) DEFAULT 0,
    
    -- Product metrics
    top_selling_products JSONB, -- JSON with product IDs and quantities
    total_products_sold INTEGER DEFAULT 0,
    
    -- Delivery metrics
    successful_deliveries INTEGER DEFAULT 0,
    failed_deliveries INTEGER DEFAULT 0,
    average_delivery_time_minutes INTEGER DEFAULT 0,
    
    -- Agent metrics
    active_agents_count INTEGER DEFAULT 0,
    total_agent_deliveries INTEGER DEFAULT 0,
    average_agent_rating DECIMAL(3,2) DEFAULT 0,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Customer referrals table
CREATE TABLE referrals (
    id SERIAL PRIMARY KEY,
    referrer_user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    referred_user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    
    -- Referral details
    referral_code VARCHAR(50) NOT NULL,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN (
        'pending', 'completed', 'credited', 'expired'
    )),
    
    -- Rewards
    referrer_reward_amount DECIMAL(8,2) DEFAULT 0,
    referred_reward_amount DECIMAL(8,2) DEFAULT 0,
    referrer_credited BOOLEAN DEFAULT FALSE,
    referred_credited BOOLEAN DEFAULT FALSE,
    
    -- Completion criteria
    completion_criteria VARCHAR(50) DEFAULT 'first_order', -- first_order, first_subscription, etc.
    completed_at TIMESTAMP WITH TIME ZONE,
    credited_at TIMESTAMP WITH TIME ZONE,
    
    expires_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE(referrer_user_id, referred_user_id)
);

-- Create indexes for better performance
CREATE INDEX idx_notifications_user ON notifications(user_id);
CREATE INDEX idx_notifications_status ON notifications(status);
CREATE INDEX idx_notifications_type ON notifications(notification_type);
CREATE INDEX idx_notifications_channel ON notifications(channel);
CREATE INDEX idx_notifications_scheduled ON notifications(scheduled_for);
CREATE INDEX idx_user_activity_logs_user ON user_activity_logs(user_id);
CREATE INDEX idx_user_activity_logs_type ON user_activity_logs(activity_type);
CREATE INDEX idx_user_activity_logs_created ON user_activity_logs(created_at);
CREATE INDEX idx_system_logs_level ON system_logs(log_level);
CREATE INDEX idx_system_logs_service ON system_logs(service_name);
CREATE INDEX idx_system_logs_created ON system_logs(created_at);
CREATE INDEX idx_daily_metrics_date ON daily_metrics(metric_date);
CREATE INDEX idx_referrals_referrer ON referrals(referrer_user_id);
CREATE INDEX idx_referrals_referred ON referrals(referred_user_id);
CREATE INDEX idx_referrals_code ON referrals(referral_code);
CREATE INDEX idx_referrals_status ON referrals(status);