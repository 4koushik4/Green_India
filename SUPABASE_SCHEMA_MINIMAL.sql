-- ============================================================================
-- ECOSORT - MINIMAL WORKING SCHEMA
-- This is the simplest possible version - no complex columns, just essentials
-- ============================================================================

-- Enable UUID
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================================
-- 1. USER PROFILES - Essential fields only
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.user_profiles (
  id VARCHAR(255) PRIMARY KEY,
  name VARCHAR(255),
  email VARCHAR(255) UNIQUE,
  phone VARCHAR(20),
  eco_score NUMERIC(10, 2) DEFAULT 0,
  points NUMERIC(10, 2) DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 2. PICKUPS - Schedule waste pickup
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.pickups (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id VARCHAR(255) NOT NULL,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL,
  phone VARCHAR(20) NOT NULL,
  address TEXT NOT NULL,
  waste_type VARCHAR(50) NOT NULL,
  pickup_date TIMESTAMP NOT NULL,
  description TEXT,
  status VARCHAR(50) NOT NULL DEFAULT 'scheduled',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_pickups_user_id ON public.pickups(user_id);
CREATE INDEX idx_pickups_status ON public.pickups(status);

-- ============================================================================
-- 3. ILLEGAL REPORTS - Environmental issues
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
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_illegal_reports_user_id ON public.illegal_reports(user_id);
CREATE INDEX idx_illegal_reports_status ON public.illegal_reports(status);

-- ============================================================================
-- 4. MESSAGES - Chat and communications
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

-- ============================================================================
-- 5. BUYBACK ORDERS - Sell recyclables
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.buyback_orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id VARCHAR(255) NOT NULL,
  material_type VARCHAR(50) NOT NULL,
  weight_kg NUMERIC(10, 2) NOT NULL,
  price_quote NUMERIC(10, 2) NOT NULL,
  status VARCHAR(50) NOT NULL DEFAULT 'quote',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_buyback_orders_user_id ON public.buyback_orders(user_id);
CREATE INDEX idx_buyback_orders_status ON public.buyback_orders(status);

-- ============================================================================
-- 6. MARKETPLACE LISTINGS - Sell items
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
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_marketplace_listings_user_id ON public.marketplace_listings(user_id);
CREATE INDEX idx_marketplace_listings_is_active ON public.marketplace_listings(is_active);

-- ============================================================================
-- 7. MARKETPLACE ORDERS - Purchase orders
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.marketplace_orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  listing_id UUID NOT NULL REFERENCES public.marketplace_listings(id) ON DELETE CASCADE,
  buyer_id VARCHAR(255) NOT NULL,
  seller_id VARCHAR(255) NOT NULL,
  price NUMERIC(10, 2) NOT NULL,
  status VARCHAR(50) NOT NULL DEFAULT 'pending',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_marketplace_orders_listing_id ON public.marketplace_orders(listing_id);
CREATE INDEX idx_marketplace_orders_buyer_id ON public.marketplace_orders(buyer_id);

-- ============================================================================
-- 8. MARKETPLACE OFFERS - Price negotiation
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.marketplace_offers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  listing_id UUID NOT NULL REFERENCES public.marketplace_listings(id) ON DELETE CASCADE,
  buyer_id VARCHAR(255) NOT NULL,
  seller_id VARCHAR(255) NOT NULL,
  offer_price NUMERIC(10, 2) NOT NULL,
  status VARCHAR(50) NOT NULL DEFAULT 'open',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_marketplace_offers_listing_id ON public.marketplace_offers(listing_id);

-- ============================================================================
-- 9. RECYCLING CENTERS - Facilities directory (SIMPLE VERSION)
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.recycling_centers (
  id VARCHAR(255) PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  address TEXT NOT NULL,
  latitude NUMERIC(10, 8),
  longitude NUMERIC(11, 8),
  amenity VARCHAR(100),
  opening_hours TEXT,
  phone VARCHAR(20),
  website VARCHAR(255),
  distance NUMERIC(10, 2),
  rating NUMERIC(3, 1),
  recycling_types TEXT[],
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_recycling_centers_name ON public.recycling_centers(name);

-- ============================================================================
-- 10. USER POINTS - Points ledger
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.user_points (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id VARCHAR(255) NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
  points NUMERIC(10, 2) NOT NULL,
  reason VARCHAR(255),
  reference_id VARCHAR(255),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_user_points_user_id ON public.user_points(user_id);

-- ============================================================================
-- 11. VOUCHERS - Discount codes
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.vouchers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id VARCHAR(255) NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
  code VARCHAR(50) NOT NULL UNIQUE,
  discount_amount NUMERIC(10, 2),
  discount_percentage NUMERIC(5, 2),
  is_used BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_vouchers_user_id ON public.vouchers(user_id);
CREATE INDEX idx_vouchers_code ON public.vouchers(code);

-- ============================================================================
-- 12. ACTIVITY LOGS - Audit trail
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.activity_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id VARCHAR(255) NOT NULL,
  action VARCHAR(100) NOT NULL,
  resource_type VARCHAR(50),
  resource_id VARCHAR(255),
  description TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_activity_logs_user_id ON public.activity_logs(user_id);

-- ============================================================================
-- ENABLE ROW LEVEL SECURITY
-- ============================================================================

ALTER TABLE public.pickups ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.illegal_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.marketplace_listings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- RLS POLICIES - Simple and safe
-- ============================================================================

-- Pickups: Users can only see their own
CREATE POLICY "pickups_select" ON public.pickups
  FOR SELECT USING (auth.uid()::text = user_id);

CREATE POLICY "pickups_insert" ON public.pickups
  FOR INSERT WITH CHECK (auth.uid()::text = user_id);

-- Reports: Users can only see their own
CREATE POLICY "reports_select" ON public.illegal_reports
  FOR SELECT USING (auth.uid()::text = user_id);

CREATE POLICY "reports_insert" ON public.illegal_reports
  FOR INSERT WITH CHECK (auth.uid()::text = user_id);

-- Messages: Users can see messages they're part of
CREATE POLICY "messages_select" ON public.messages
  FOR SELECT USING (auth.uid()::text IN (from_user_id, to_user_id));

-- Listings: Everyone sees active listings, users manage their own
CREATE POLICY "listings_select" ON public.marketplace_listings
  FOR SELECT USING (is_active = TRUE OR auth.uid()::text = user_id);

CREATE POLICY "listings_manage" ON public.marketplace_listings
  FOR INSERT WITH CHECK (auth.uid()::text = user_id);

-- Profiles: Users manage their own
CREATE POLICY "profiles_select" ON public.user_profiles
  FOR SELECT USING (auth.uid()::text = id);

CREATE POLICY "profiles_update" ON public.user_profiles
  FOR UPDATE USING (auth.uid()::text = id);

-- ============================================================================
-- SAMPLE DATA
-- ============================================================================

INSERT INTO public.user_profiles (id, name, email, phone, eco_score, points)
VALUES ('mock-user-1', 'Koushik Juluri', 'koushik@example.com', '+91 9876543210', 850, 5000)
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.recycling_centers (id, name, address, latitude, longitude, amenity, phone)
VALUES 
  ('osm-001', 'Green Recycling Hub', '123 Eco Street', 40.7128, -74.006, 'recycling', '+1 234 567 8900'),
  ('osm-002', 'EcoCenter Downtown', '456 Central Ave', 40.7589, -73.9851, 'waste_disposal', '+1 234 567 8901')
ON CONFLICT (id) DO NOTHING;

-- ============================================================================
-- ✅ DONE! 12 simple, working tables created
-- ============================================================================
