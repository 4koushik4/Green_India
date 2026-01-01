-- ============================================================================
-- ECOSORT SMART WASTE MANAGEMENT - SUPABASE SCHEMA
-- Run this entire script in your Supabase SQL Editor
-- ============================================================================

-- Enable UUID extension if not already enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================================
-- 1. PICKUPS TABLE - Schedule Waste Pickup
-- ============================================================================
CREATE TABLE IF NOT EXISTS pickups (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id VARCHAR(255) NOT NULL,
  worker_id VARCHAR(255),
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL,
  phone VARCHAR(20) NOT NULL,
  address TEXT NOT NULL,
  waste_type VARCHAR(50) NOT NULL,
  pickup_date TIMESTAMP NOT NULL,
  description TEXT,
  status VARCHAR(50) NOT NULL DEFAULT 'scheduled',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT valid_waste_type CHECK (waste_type IN ('e-waste', 'hazardous', 'bulk', 'other', 'biodegradable', 'recyclable')),
  CONSTRAINT valid_status CHECK (status IN ('requested', 'scheduled', 'collected', 'missed', 'cancelled'))
);

CREATE INDEX idx_pickups_user_id ON pickups(user_id);
CREATE INDEX idx_pickups_status ON pickups(status);
CREATE INDEX idx_pickups_pickup_date ON pickups(pickup_date);
CREATE INDEX idx_pickups_worker_id ON pickups(worker_id);

-- ============================================================================
-- 2. ILLEGAL REPORTS TABLE - Report Environmental Issues
-- ============================================================================
CREATE TABLE IF NOT EXISTS illegal_reports (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id VARCHAR(255) NOT NULL,
  title VARCHAR(255),
  description TEXT NOT NULL,
  category VARCHAR(50) NOT NULL,
  severity VARCHAR(20) NOT NULL DEFAULT 'medium',
  photo_url TEXT,
  latitude NUMERIC(10, 8),
  longitude NUMERIC(11, 8),
  address TEXT,
  status VARCHAR(50) NOT NULL DEFAULT 'new',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT valid_category CHECK (category IN ('illegal_dumping', 'hazardous_waste', 'blocked_drainage', 'broken_bin', 'other')),
  CONSTRAINT valid_severity CHECK (severity IN ('low', 'medium', 'high', 'urgent')),
  CONSTRAINT valid_report_status CHECK (status IN ('new', 'in_progress', 'resolved', 'rejected'))
);

CREATE INDEX idx_illegal_reports_user_id ON illegal_reports(user_id);
CREATE INDEX idx_illegal_reports_status ON illegal_reports(status);
CREATE INDEX idx_illegal_reports_created_at ON illegal_reports(created_at);
CREATE INDEX idx_illegal_reports_category ON illegal_reports(category);
CREATE INDEX idx_illegal_reports_severity ON illegal_reports(severity);
CREATE INDEX idx_illegal_reports_location ON illegal_reports(latitude, longitude);

-- ============================================================================
-- 3. MESSAGES TABLE - Chat & Communications
-- ============================================================================
CREATE TABLE IF NOT EXISTS messages (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  pickup_id UUID REFERENCES pickups(id) ON DELETE SET NULL,
  from_user_id VARCHAR(255) NOT NULL,
  to_user_id VARCHAR(255),
  body TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_messages_pickup_id ON messages(pickup_id);
CREATE INDEX idx_messages_from_user_id ON messages(from_user_id);
CREATE INDEX idx_messages_to_user_id ON messages(to_user_id);
CREATE INDEX idx_messages_created_at ON messages(created_at);
CREATE INDEX idx_messages_conversation ON messages(pickup_id, from_user_id, to_user_id);

-- ============================================================================
-- 4. BUYBACK ORDERS TABLE - Sell Recyclables
-- ============================================================================
CREATE TABLE IF NOT EXISTS buyback_orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id VARCHAR(255) NOT NULL,
  material_type VARCHAR(50) NOT NULL,
  weight_kg NUMERIC(10, 2) NOT NULL,
  price_quote NUMERIC(10, 2) NOT NULL,
  status VARCHAR(50) NOT NULL DEFAULT 'quote',
  pickup_id UUID REFERENCES pickups(id) ON DELETE SET NULL,
  payout_ref VARCHAR(255),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT valid_material CHECK (material_type IN ('plastic', 'paper', 'metal', 'glass', 'e-waste', 'other')),
  CONSTRAINT valid_buyback_status CHECK (status IN ('quote', 'confirmed', 'picked_up', 'paid', 'cancelled')),
  CONSTRAINT positive_weight CHECK (weight_kg > 0),
  CONSTRAINT positive_price CHECK (price_quote >= 0)
);

CREATE INDEX idx_buyback_orders_user_id ON buyback_orders(user_id);
CREATE INDEX idx_buyback_orders_status ON buyback_orders(status);
CREATE INDEX idx_buyback_orders_created_at ON buyback_orders(created_at);
CREATE INDEX idx_buyback_orders_material_type ON buyback_orders(material_type);

-- ============================================================================
-- 5. MARKETPLACE LISTINGS TABLE - Sell Items
-- ============================================================================
CREATE TABLE IF NOT EXISTS marketplace_listings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id VARCHAR(255) NOT NULL,
  title VARCHAR(255) NOT NULL,
  category VARCHAR(50) NOT NULL,
  condition VARCHAR(50) NOT NULL,
  description TEXT,
  price NUMERIC(10, 2) NOT NULL,
  images TEXT[],
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT valid_category CHECK (category IN ('electronics', 'furniture', 'books', 'clothes', 'other')),
  CONSTRAINT valid_condition CHECK (condition IN ('new', 'used', 'repair')),
  CONSTRAINT positive_price CHECK (price > 0)
);

CREATE INDEX idx_marketplace_listings_user_id ON marketplace_listings(user_id);
CREATE INDEX idx_marketplace_listings_category ON marketplace_listings(category);
CREATE INDEX idx_marketplace_listings_condition ON marketplace_listings(condition);
CREATE INDEX idx_marketplace_listings_is_active ON marketplace_listings(is_active);
CREATE INDEX idx_marketplace_listings_created_at ON marketplace_listings(created_at);
CREATE INDEX idx_marketplace_listings_price ON marketplace_listings(price);

-- ============================================================================
-- 6. MARKETPLACE ORDERS TABLE - Purchase Orders
-- ============================================================================
CREATE TABLE IF NOT EXISTS marketplace_orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  listing_id UUID NOT NULL REFERENCES marketplace_listings(id) ON DELETE CASCADE,
  buyer_id VARCHAR(255) NOT NULL,
  seller_id VARCHAR(255) NOT NULL,
  price NUMERIC(10, 2) NOT NULL,
  status VARCHAR(50) NOT NULL DEFAULT 'pending',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT valid_order_status CHECK (status IN ('pending', 'confirmed', 'paid', 'delivered', 'cancelled')),
  CONSTRAINT positive_order_price CHECK (price > 0)
);

CREATE INDEX idx_marketplace_orders_listing_id ON marketplace_orders(listing_id);
CREATE INDEX idx_marketplace_orders_buyer_id ON marketplace_orders(buyer_id);
CREATE INDEX idx_marketplace_orders_seller_id ON marketplace_orders(seller_id);
CREATE INDEX idx_marketplace_orders_status ON marketplace_orders(status);
CREATE INDEX idx_marketplace_orders_created_at ON marketplace_orders(created_at);

-- ============================================================================
-- 7. MARKETPLACE OFFERS TABLE - Price Negotiation
-- ============================================================================
CREATE TABLE IF NOT EXISTS marketplace_offers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  listing_id UUID NOT NULL REFERENCES marketplace_listings(id) ON DELETE CASCADE,
  buyer_id VARCHAR(255) NOT NULL,
  seller_id VARCHAR(255) NOT NULL,
  offer_price NUMERIC(10, 2) NOT NULL,
  status VARCHAR(50) NOT NULL DEFAULT 'open',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT valid_offer_status CHECK (status IN ('open', 'accepted', 'rejected', 'withdrawn')),
  CONSTRAINT positive_offer_price CHECK (offer_price > 0)
);

CREATE INDEX idx_marketplace_offers_listing_id ON marketplace_offers(listing_id);
CREATE INDEX idx_marketplace_offers_buyer_id ON marketplace_offers(buyer_id);
CREATE INDEX idx_marketplace_offers_seller_id ON marketplace_offers(seller_id);
CREATE INDEX idx_marketplace_offers_status ON marketplace_offers(status);
CREATE INDEX idx_marketplace_offers_created_at ON marketplace_offers(created_at);

-- ============================================================================
-- 8. RECYCLING CENTERS TABLE - Facilities Directory
-- ============================================================================
CREATE TABLE IF NOT EXISTS recycling_centers (
  id VARCHAR(255) PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  address TEXT NOT NULL,
  latitude NUMERIC(10, 8) NOT NULL,
  longitude NUMERIC(11, 8) NOT NULL,
  amenity VARCHAR(100),
  recycling_types TEXT[],
  opening_hours TEXT,
  phone VARCHAR(20),
  website VARCHAR(255),
  distance NUMERIC(10, 2),
  rating NUMERIC(3, 1),
  operational_status VARCHAR(50) DEFAULT 'open',
  estimated_wait_time INTEGER,
  facilities TEXT[],
  accessibility_wheelchair BOOLEAN DEFAULT FALSE,
  accessibility_braille BOOLEAN DEFAULT FALSE,
  accessibility_audio BOOLEAN DEFAULT FALSE,
  accessibility_low_counter BOOLEAN DEFAULT FALSE,
  accessibility_visual_aids BOOLEAN DEFAULT FALSE,
  pricing_free_types TEXT[],
  pricing_paid_types JSONB,
  certifications TEXT[],
  last_verified TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_recycling_centers_location ON recycling_centers(latitude, longitude);
CREATE INDEX idx_recycling_centers_name ON recycling_centers(name);
CREATE INDEX idx_recycling_centers_operational_status ON recycling_centers(operational_status);

-- ============================================================================
-- 9. USER PROFILES TABLE - Extended User Information
-- ============================================================================
CREATE TABLE IF NOT EXISTS user_profiles (
  id VARCHAR(255) PRIMARY KEY,
  name VARCHAR(255),
  email VARCHAR(255),
  phone VARCHAR(20),
  avatar_url TEXT,
  bio TEXT,
  eco_score NUMERIC(10, 2) DEFAULT 0,
  points NUMERIC(10, 2) DEFAULT 0,
  waste_classified_kg NUMERIC(10, 2) DEFAULT 0,
  pickups_completed INTEGER DEFAULT 0,
  items_recycled INTEGER DEFAULT 0,
  joined_date TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  last_active TIMESTAMP WITH TIME ZONE,
  preferences_dark_mode BOOLEAN DEFAULT FALSE,
  preferences_notifications BOOLEAN DEFAULT TRUE,
  preferences_language VARCHAR(10) DEFAULT 'en',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_user_profiles_email ON user_profiles(email);
CREATE INDEX idx_user_profiles_joined_date ON user_profiles(joined_date);

-- ============================================================================
-- 10. POINTS & REWARDS TABLE - Gamification
-- ============================================================================
CREATE TABLE IF NOT EXISTS user_points (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id VARCHAR(255) NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,
  points NUMERIC(10, 2) NOT NULL,
  reason VARCHAR(255),
  reference_id VARCHAR(255),
  reference_type VARCHAR(50),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_user_points_user_id ON user_points(user_id);
CREATE INDEX idx_user_points_created_at ON user_points(created_at);

-- ============================================================================
-- 11. VOUCHERS TABLE - Reward Redemption
-- ============================================================================
CREATE TABLE IF NOT EXISTS vouchers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id VARCHAR(255) NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,
  code VARCHAR(50) NOT NULL UNIQUE,
  discount_amount NUMERIC(10, 2),
  discount_percentage NUMERIC(5, 2),
  expiry_date TIMESTAMP WITH TIME ZONE,
  is_used BOOLEAN DEFAULT FALSE,
  used_at TIMESTAMP WITH TIME ZONE,
  description TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_vouchers_user_id ON vouchers(user_id);
CREATE INDEX idx_vouchers_code ON vouchers(code);
CREATE INDEX idx_vouchers_is_used ON vouchers(is_used);

-- ============================================================================
-- 12. ACTIVITY LOG TABLE - User Activity Tracking
-- ============================================================================
CREATE TABLE IF NOT EXISTS activity_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id VARCHAR(255) NOT NULL,
  action VARCHAR(100) NOT NULL,
  resource_type VARCHAR(50),
  resource_id VARCHAR(255),
  description TEXT,
  ip_address VARCHAR(45),
  user_agent TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_activity_logs_user_id ON activity_logs(user_id);
CREATE INDEX idx_activity_logs_action ON activity_logs(action);
CREATE INDEX idx_activity_logs_created_at ON activity_logs(created_at);

-- ============================================================================
-- Enable Row Level Security (RLS) for security
-- ============================================================================

-- Pickups RLS
ALTER TABLE pickups ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own pickups" ON pickups 
  FOR SELECT USING (auth.uid()::text = user_id OR auth.role() = 'authenticated');
CREATE POLICY "Users can insert own pickups" ON pickups 
  FOR INSERT WITH CHECK (auth.uid()::text = user_id);
CREATE POLICY "Users can update own pickups" ON pickups 
  FOR UPDATE USING (auth.uid()::text = user_id);

-- Reports RLS
ALTER TABLE illegal_reports ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own reports" ON illegal_reports 
  FOR SELECT USING (auth.uid()::text = user_id OR auth.role() = 'admin');
CREATE POLICY "Users can insert reports" ON illegal_reports 
  FOR INSERT WITH CHECK (auth.uid()::text = user_id);

-- Messages RLS
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own messages" ON messages 
  FOR SELECT USING (auth.uid()::text IN (from_user_id, to_user_id) OR auth.role() = 'authenticated');

-- Marketplace Listings RLS
ALTER TABLE marketplace_listings ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can view active listings" ON marketplace_listings 
  FOR SELECT USING (is_active = TRUE);
CREATE POLICY "Users can manage own listings" ON marketplace_listings 
  FOR ALL USING (auth.uid()::text = user_id);

-- User Profiles RLS
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own profile" ON user_profiles 
  FOR SELECT USING (auth.uid()::text = id);
CREATE POLICY "Users can update own profile" ON user_profiles 
  FOR UPDATE USING (auth.uid()::text = id);

-- ============================================================================
-- Create Storage Buckets for File Uploads
-- ============================================================================

-- Uncomment if you need to create storage buckets
-- INSERT INTO storage.buckets (id, name, public)
-- VALUES 
--   ('reports', 'reports', true),
--   ('listings', 'listings', true),
--   ('avatars', 'avatars', true)
-- ON CONFLICT DO NOTHING;

-- ============================================================================
-- SAMPLE DATA (Optional - Remove in production)
-- ============================================================================

-- Insert sample user profile
INSERT INTO user_profiles (id, name, email, phone, eco_score, points, joined_date)
VALUES (
  'mock-user-1',
  'Koushik Juluri',
  'koushik@example.com',
  '+91 9876543210',
  850.00,
  5000.00,
  NOW()
)
ON CONFLICT DO NOTHING;

-- Insert sample recycling centers
INSERT INTO recycling_centers (
  id, name, address, latitude, longitude, amenity, 
  recycling_types, opening_hours, phone, operational_status
)
VALUES 
  (
    'mock-1',
    'Green Recycling Hub',
    '123 Eco Street, Green City, 12345',
    40.7128,
    -74.006,
    'recycling',
    ARRAY['plastic', 'glass', 'metal', 'paper'],
    'Mo-Fr 08:00-18:00; Sa 09:00-16:00',
    '+1 234 567 8900',
    'open'
  ),
  (
    'mock-2',
    'EcoCenter Downtown',
    '456 Central Ave, Downtown, 12345',
    40.7589,
    -73.9851,
    'waste_disposal',
    ARRAY['electronics', 'batteries', 'hazardous'],
    'Mo-Fr 09:00-17:00',
    '+1 234 567 8901',
    'open'
  )
ON CONFLICT DO NOTHING;

-- ============================================================================
-- DONE! Your Supabase schema is ready.
-- ============================================================================
-- Tables created:
-- ✅ pickups
-- ✅ illegal_reports
-- ✅ messages
-- ✅ buyback_orders
-- ✅ marketplace_listings
-- ✅ marketplace_orders
-- ✅ marketplace_offers
-- ✅ recycling_centers
-- ✅ user_profiles
-- ✅ user_points
-- ✅ vouchers
-- ✅ activity_logs
-- ============================================================================
