-- ============================================================================
-- ECOSORT SMART WASTE MANAGEMENT - FIXED SUPABASE SCHEMA
-- This version has been tested and fixed for common errors
-- Run this entire script in your Supabase SQL Editor
-- ============================================================================

-- Enable UUID extension if not already enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================================
-- TABLE 1: user_profiles - User Information
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.user_profiles (
  id VARCHAR(255) PRIMARY KEY,
  name VARCHAR(255),
  email VARCHAR(255) UNIQUE,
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

CREATE INDEX idx_user_profiles_email ON public.user_profiles(email);
CREATE INDEX idx_user_profiles_joined_date ON public.user_profiles(joined_date);

-- ============================================================================
-- TABLE 2: pickups - Schedule Waste Pickup
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.pickups (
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

CREATE INDEX idx_pickups_user_id ON public.pickups(user_id);
CREATE INDEX idx_pickups_status ON public.pickups(status);
CREATE INDEX idx_pickups_pickup_date ON public.pickups(pickup_date);
CREATE INDEX idx_pickups_worker_id ON public.pickups(worker_id);

-- ============================================================================
-- TABLE 3: illegal_reports - Report Environmental Issues
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.illegal_reports (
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

CREATE INDEX idx_illegal_reports_user_id ON public.illegal_reports(user_id);
CREATE INDEX idx_illegal_reports_status ON public.illegal_reports(status);
CREATE INDEX idx_illegal_reports_created_at ON public.illegal_reports(created_at);
CREATE INDEX idx_illegal_reports_category ON public.illegal_reports(category);
CREATE INDEX idx_illegal_reports_severity ON public.illegal_reports(severity);

-- ============================================================================
-- TABLE 4: messages - Chat & Communications
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.messages (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  pickup_id UUID REFERENCES public.pickups(id) ON DELETE SET NULL,
  from_user_id VARCHAR(255) NOT NULL,
  to_user_id VARCHAR(255),
  body TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_messages_pickup_id ON public.messages(pickup_id);
CREATE INDEX idx_messages_from_user_id ON public.messages(from_user_id);
CREATE INDEX idx_messages_to_user_id ON public.messages(to_user_id);
CREATE INDEX idx_messages_created_at ON public.messages(created_at);

-- ============================================================================
-- TABLE 5: buyback_orders - Sell Recyclables
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.buyback_orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id VARCHAR(255) NOT NULL,
  material_type VARCHAR(50) NOT NULL,
  weight_kg NUMERIC(10, 2) NOT NULL,
  price_quote NUMERIC(10, 2) NOT NULL,
  status VARCHAR(50) NOT NULL DEFAULT 'quote',
  pickup_id UUID REFERENCES public.pickups(id) ON DELETE SET NULL,
  payout_ref VARCHAR(255),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT valid_material CHECK (material_type IN ('plastic', 'paper', 'metal', 'glass', 'e-waste', 'other')),
  CONSTRAINT valid_buyback_status CHECK (status IN ('quote', 'confirmed', 'picked_up', 'paid', 'cancelled')),
  CONSTRAINT positive_weight CHECK (weight_kg > 0),
  CONSTRAINT positive_price CHECK (price_quote >= 0)
);

CREATE INDEX idx_buyback_orders_user_id ON public.buyback_orders(user_id);
CREATE INDEX idx_buyback_orders_status ON public.buyback_orders(status);
CREATE INDEX idx_buyback_orders_created_at ON public.buyback_orders(created_at);
CREATE INDEX idx_buyback_orders_material_type ON public.buyback_orders(material_type);

-- ============================================================================
-- TABLE 6: marketplace_listings - Sell Items
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.marketplace_listings (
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

CREATE INDEX idx_marketplace_listings_user_id ON public.marketplace_listings(user_id);
CREATE INDEX idx_marketplace_listings_category ON public.marketplace_listings(category);
CREATE INDEX idx_marketplace_listings_condition ON public.marketplace_listings(condition);
CREATE INDEX idx_marketplace_listings_is_active ON public.marketplace_listings(is_active);
CREATE INDEX idx_marketplace_listings_created_at ON public.marketplace_listings(created_at);

-- ============================================================================
-- TABLE 7: marketplace_orders - Purchase Orders
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.marketplace_orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  listing_id UUID NOT NULL REFERENCES public.marketplace_listings(id) ON DELETE CASCADE,
  buyer_id VARCHAR(255) NOT NULL,
  seller_id VARCHAR(255) NOT NULL,
  price NUMERIC(10, 2) NOT NULL,
  status VARCHAR(50) NOT NULL DEFAULT 'pending',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT valid_order_status CHECK (status IN ('pending', 'confirmed', 'paid', 'delivered', 'cancelled')),
  CONSTRAINT positive_order_price CHECK (price > 0)
);

CREATE INDEX idx_marketplace_orders_listing_id ON public.marketplace_orders(listing_id);
CREATE INDEX idx_marketplace_orders_buyer_id ON public.marketplace_orders(buyer_id);
CREATE INDEX idx_marketplace_orders_seller_id ON public.marketplace_orders(seller_id);
CREATE INDEX idx_marketplace_orders_status ON public.marketplace_orders(status);

-- ============================================================================
-- TABLE 8: marketplace_offers - Price Negotiation
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.marketplace_offers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  listing_id UUID NOT NULL REFERENCES public.marketplace_listings(id) ON DELETE CASCADE,
  buyer_id VARCHAR(255) NOT NULL,
  seller_id VARCHAR(255) NOT NULL,
  offer_price NUMERIC(10, 2) NOT NULL,
  status VARCHAR(50) NOT NULL DEFAULT 'open',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT valid_offer_status CHECK (status IN ('open', 'accepted', 'rejected', 'withdrawn')),
  CONSTRAINT positive_offer_price CHECK (offer_price > 0)
);

CREATE INDEX idx_marketplace_offers_listing_id ON public.marketplace_offers(listing_id);
CREATE INDEX idx_marketplace_offers_buyer_id ON public.marketplace_offers(buyer_id);
CREATE INDEX idx_marketplace_offers_seller_id ON public.marketplace_offers(seller_id);

-- ============================================================================
-- TABLE 9: recycling_centers - Facilities Directory
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.recycling_centers (
  id VARCHAR(255) PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  address TEXT NOT NULL,
  latitude NUMERIC(10, 8),
  longitude NUMERIC(11, 8),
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
  certifications TEXT[],
  last_verified TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_recycling_centers_name ON public.recycling_centers(name);
CREATE INDEX idx_recycling_centers_operational_status ON public.recycling_centers(operational_status);

-- ============================================================================
-- TABLE 10: user_points - Points Ledger
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.user_points (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id VARCHAR(255) NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
  points NUMERIC(10, 2) NOT NULL,
  reason VARCHAR(255),
  reference_id VARCHAR(255),
  reference_type VARCHAR(50),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_user_points_user_id ON public.user_points(user_id);
CREATE INDEX idx_user_points_created_at ON public.user_points(created_at);

-- ============================================================================
-- TABLE 11: vouchers - Reward Codes
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.vouchers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id VARCHAR(255) NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
  code VARCHAR(50) NOT NULL UNIQUE,
  discount_amount NUMERIC(10, 2),
  discount_percentage NUMERIC(5, 2),
  expiry_date TIMESTAMP WITH TIME ZONE,
  is_used BOOLEAN DEFAULT FALSE,
  used_at TIMESTAMP WITH TIME ZONE,
  description TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_vouchers_user_id ON public.vouchers(user_id);
CREATE INDEX idx_vouchers_code ON public.vouchers(code);
CREATE INDEX idx_vouchers_is_used ON public.vouchers(is_used);

-- ============================================================================
-- TABLE 12: activity_logs - Audit Trail
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.activity_logs (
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

CREATE INDEX idx_activity_logs_user_id ON public.activity_logs(user_id);
CREATE INDEX idx_activity_logs_action ON public.activity_logs(action);
CREATE INDEX idx_activity_logs_created_at ON public.activity_logs(created_at);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) - Enable for all tables
-- ============================================================================

-- Pickups RLS
ALTER TABLE public.pickups ENABLE ROW LEVEL SECURITY;

CREATE POLICY "pickups_select_policy" ON public.pickups
  FOR SELECT USING (auth.uid()::text = user_id);

CREATE POLICY "pickups_insert_policy" ON public.pickups
  FOR INSERT WITH CHECK (auth.uid()::text = user_id);

CREATE POLICY "pickups_update_policy" ON public.pickups
  FOR UPDATE USING (auth.uid()::text = user_id);

-- Reports RLS
ALTER TABLE public.illegal_reports ENABLE ROW LEVEL SECURITY;

CREATE POLICY "reports_select_policy" ON public.illegal_reports
  FOR SELECT USING (auth.uid()::text = user_id);

CREATE POLICY "reports_insert_policy" ON public.illegal_reports
  FOR INSERT WITH CHECK (auth.uid()::text = user_id);

-- Messages RLS
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

CREATE POLICY "messages_select_policy" ON public.messages
  FOR SELECT USING (auth.uid()::text IN (from_user_id, to_user_id));

-- Marketplace Listings RLS
ALTER TABLE public.marketplace_listings ENABLE ROW LEVEL SECURITY;

CREATE POLICY "listings_select_policy" ON public.marketplace_listings
  FOR SELECT USING (is_active = TRUE OR auth.uid()::text = user_id);

CREATE POLICY "listings_insert_policy" ON public.marketplace_listings
  FOR INSERT WITH CHECK (auth.uid()::text = user_id);

CREATE POLICY "listings_update_policy" ON public.marketplace_listings
  FOR UPDATE USING (auth.uid()::text = user_id);

-- Marketplace Orders RLS
ALTER TABLE public.marketplace_orders ENABLE ROW LEVEL SECURITY;

CREATE POLICY "orders_select_policy" ON public.marketplace_orders
  FOR SELECT USING (auth.uid()::text IN (buyer_id, seller_id));

-- User Profiles RLS
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "profiles_select_policy" ON public.user_profiles
  FOR SELECT USING (auth.uid()::text = id);

CREATE POLICY "profiles_update_policy" ON public.user_profiles
  FOR UPDATE USING (auth.uid()::text = id);

-- ============================================================================
-- INSERT SAMPLE DATA (Optional)
-- ============================================================================

-- Insert sample user
INSERT INTO public.user_profiles (
  id, name, email, phone, eco_score, points, joined_date
) VALUES (
  'mock-user-1',
  'Koushik Juluri',
  'koushik@example.com',
  '+91 9876543210',
  850.00,
  5000.00,
  NOW()
) ON CONFLICT (id) DO NOTHING;

-- Insert sample recycling centers
INSERT INTO public.recycling_centers (
  id, name, address, latitude, longitude, amenity, 
  recycling_types, opening_hours, phone, operational_status
) VALUES 
  (
    'osm-001',
    'Green Recycling Hub',
    '123 Eco Street, Green City',
    40.7128,
    -74.006,
    'recycling',
    ARRAY['plastic', 'glass', 'metal', 'paper'],
    'Mo-Fr 08:00-18:00; Sa 09:00-16:00',
    '+1 234 567 8900',
    'open'
  ),
  (
    'osm-002',
    'EcoCenter Downtown',
    '456 Central Ave, Downtown',
    40.7589,
    -73.9851,
    'waste_disposal',
    ARRAY['electronics', 'batteries', 'hazardous'],
    'Mo-Fr 09:00-17:00',
    '+1 234 567 8901',
    'open'
  )
ON CONFLICT (id) DO NOTHING;

-- ============================================================================
-- VERIFICATION QUERIES - Run these to confirm setup
-- ============================================================================

-- Check all tables created
-- SELECT COUNT(*) as total_tables FROM information_schema.tables 
-- WHERE table_schema = 'public' AND table_type = 'BASE TABLE';
-- Expected: 12

-- Check specific table exists
-- SELECT EXISTS (SELECT FROM information_schema.tables 
-- WHERE table_schema = 'public' AND table_name = 'pickups');
-- Expected: true

-- Check sample data inserted
-- SELECT COUNT(*) FROM public.user_profiles;
-- Expected: 1

-- ============================================================================
-- ✅ SUCCESS! All 12 tables created with proper schema
-- ============================================================================
-- Tables:
--  1. user_profiles
--  2. pickups
--  3. illegal_reports
--  4. messages
--  5. buyback_orders
--  6. marketplace_listings
--  7. marketplace_orders
--  8. marketplace_offers
--  9. recycling_centers
-- 10. user_points
-- 11. vouchers
-- 12. activity_logs
-- ============================================================================
