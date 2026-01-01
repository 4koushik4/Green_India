-- =====================================================
-- GREEN INDIA - ADDITIONAL RECOMMENDED TABLES
-- =====================================================

-- These tables extend your existing schema with features that
-- complement waste classification and recycling management

-- =====================================================
-- 1. WASTE PICKUP REQUESTS (Schedule collections)
-- =====================================================
CREATE TABLE public.waste_pickups (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    waste_type TEXT NOT NULL,
    description TEXT,
    quantity TEXT, -- "small", "medium", "large"
    location JSONB NOT NULL, -- {lat, lng, address}
    scheduled_date TIMESTAMP WITH TIME ZONE,
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'scheduled', 'collected', 'cancelled')),
    worker_assigned_id UUID,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_waste_pickups_user_id ON public.waste_pickups(user_id);
CREATE INDEX idx_waste_pickups_status ON public.waste_pickups(status);
CREATE INDEX idx_waste_pickups_scheduled_date ON public.waste_pickups(scheduled_date);

-- =====================================================
-- 2. ENVIRONMENTAL ISSUE REPORTS
-- =====================================================
CREATE TABLE public.environmental_reports (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    report_type TEXT CHECK (report_type IN ('illegal_dumping', 'hazardous_waste', 'water_pollution', 'broken_bin', 'other')),
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    image_url TEXT,
    location JSONB NOT NULL, -- {lat, lng, address}
    severity TEXT CHECK (severity IN ('low', 'medium', 'high', 'urgent')),
    status TEXT DEFAULT 'new' CHECK (status IN ('new', 'acknowledged', 'in_progress', 'resolved', 'closed')),
    assigned_to UUID,
    resolution_notes TEXT,
    verified BOOLEAN DEFAULT FALSE,
    verification_date TIMESTAMP WITH TIME ZONE,
    points_awarded INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_environmental_reports_user_id ON public.environmental_reports(user_id);
CREATE INDEX idx_environmental_reports_status ON public.environmental_reports(status);
CREATE INDEX idx_environmental_reports_severity ON public.environmental_reports(severity);

-- =====================================================
-- 3. MESSAGES AND NOTIFICATIONS
-- =====================================================
CREATE TABLE public.messages (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    sender_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    recipient_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    subject TEXT,
    content TEXT NOT NULL,
    message_type TEXT CHECK (message_type IN ('personal', 'notification', 'alert', 'achievement')),
    related_to_id UUID, -- Reference to other tables (pickup, report, etc)
    related_to_type TEXT, -- 'waste_pickup', 'environmental_report', 'reward_redemption', etc
    read BOOLEAN DEFAULT FALSE,
    read_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_messages_recipient_id ON public.messages(recipient_id);
CREATE INDEX idx_messages_sender_id ON public.messages(sender_id);
CREATE INDEX idx_messages_created_at ON public.messages(created_at);

-- =====================================================
-- 4. MARKETPLACE - SELL ITEMS
-- =====================================================
CREATE TABLE public.marketplace_listings (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    seller_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    category TEXT CHECK (category IN ('electronics', 'furniture', 'clothing', 'books', 'other')),
    condition TEXT CHECK (condition IN ('new', 'like_new', 'used', 'needs_repair')),
    price INTEGER NOT NULL, -- in paise (lowest unit)
    images TEXT[], -- Array of image URLs
    location JSONB,
    is_active BOOLEAN DEFAULT TRUE,
    views INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_marketplace_listings_seller_id ON public.marketplace_listings(seller_id);
CREATE INDEX idx_marketplace_listings_is_active ON public.marketplace_listings(is_active);
CREATE INDEX idx_marketplace_listings_category ON public.marketplace_listings(category);

-- =====================================================
-- 5. MARKETPLACE ORDERS
-- =====================================================
CREATE TABLE public.marketplace_orders (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    listing_id UUID REFERENCES public.marketplace_listings(id) ON DELETE CASCADE NOT NULL,
    buyer_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    seller_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    final_price INTEGER NOT NULL,
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'shipped', 'delivered', 'cancelled')),
    payment_method TEXT,
    shipping_address JSONB,
    tracking_number TEXT,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    completed_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_marketplace_orders_buyer_id ON public.marketplace_orders(buyer_id);
CREATE INDEX idx_marketplace_orders_seller_id ON public.marketplace_orders(seller_id);
CREATE INDEX idx_marketplace_orders_status ON public.marketplace_orders(status);

-- =====================================================
-- 6. RECYCLING CENTER REVIEWS
-- =====================================================
CREATE TABLE public.recycling_center_reviews (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    center_id UUID REFERENCES public.recycling_centers(id) ON DELETE CASCADE NOT NULL,
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    rating INTEGER CHECK (rating >= 1 AND rating <= 5),
    review_text TEXT,
    cleanliness_rating INTEGER,
    staff_rating INTEGER,
    facilities_rating INTEGER,
    helpful_votes INTEGER DEFAULT 0,
    verified_visit BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(center_id, user_id)
);

CREATE INDEX idx_recycling_center_reviews_center_id ON public.recycling_center_reviews(center_id);
CREATE INDEX idx_recycling_center_reviews_user_id ON public.recycling_center_reviews(user_id);

-- =====================================================
-- 7. BUYBACK PROGRAM (Sell waste materials)
-- =====================================================
CREATE TABLE public.buyback_orders (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    material_type TEXT CHECK (material_type IN ('plastic', 'paper', 'metal', 'glass', 'e_waste', 'other')),
    weight_kg DECIMAL(10, 2) NOT NULL,
    unit_price INTEGER NOT NULL, -- price per kg in paise
    total_amount INTEGER NOT NULL,
    status TEXT DEFAULT 'quote' CHECK (status IN ('quote', 'confirmed', 'picked_up', 'paid', 'cancelled')),
    payment_received BOOLEAN DEFAULT FALSE,
    payment_method TEXT,
    scheduled_pickup TIMESTAMP WITH TIME ZONE,
    completed_at TIMESTAMP WITH TIME ZONE,
    points_earned INTEGER DEFAULT 0,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_buyback_orders_user_id ON public.buyback_orders(user_id);
CREATE INDEX idx_buyback_orders_status ON public.buyback_orders(status);

-- =====================================================
-- 8. USER SOCIAL FEATURES
-- =====================================================
CREATE TABLE public.user_followers (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    follower_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    following_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(follower_id, following_id),
    CHECK (follower_id != following_id)
);

CREATE INDEX idx_user_followers_follower_id ON public.user_followers(follower_id);
CREATE INDEX idx_user_followers_following_id ON public.user_followers(following_id);

-- =====================================================
-- 9. CARBON FOOTPRINT TRACKING
-- =====================================================
CREATE TABLE public.carbon_footprint (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    activity_type TEXT CHECK (activity_type IN ('waste_classified', 'item_recycled', 'tree_planted', 'emission_avoided')),
    carbon_amount DECIMAL(10, 4), -- in kg CO2 equivalent
    description TEXT,
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_carbon_footprint_user_id ON public.carbon_footprint(user_id);
CREATE INDEX idx_carbon_footprint_created_at ON public.carbon_footprint(created_at);

-- =====================================================
-- 10. CHALLENGES & CONTESTS
-- =====================================================
CREATE TABLE public.challenges (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    title TEXT NOT NULL,
    description TEXT,
    challenge_type TEXT CHECK (challenge_type IN ('weekly', 'monthly', 'seasonal', 'global')),
    start_date TIMESTAMP WITH TIME ZONE,
    end_date TIMESTAMP WITH TIME ZONE,
    goal_description TEXT,
    reward_points INTEGER,
    reward_id UUID REFERENCES public.rewards(id),
    image_url TEXT,
    active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE public.user_challenge_participation (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    challenge_id UUID REFERENCES public.challenges(id) ON DELETE CASCADE NOT NULL,
    progress_percentage INTEGER DEFAULT 0,
    status TEXT DEFAULT 'active' CHECK (status IN ('active', 'completed', 'abandoned')),
    completed_at TIMESTAMP WITH TIME ZONE,
    points_earned INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, challenge_id)
);

CREATE INDEX idx_user_challenge_participation_user_id ON public.user_challenge_participation(user_id);
CREATE INDEX idx_user_challenge_participation_challenge_id ON public.user_challenge_participation(challenge_id);

-- =====================================================
-- 11. BADGES & CERTIFICATIONS
-- =====================================================
CREATE TABLE public.badges (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    description TEXT,
    icon_url TEXT,
    category TEXT CHECK (category IN ('environmental', 'social', 'education', 'milestone')),
    criteria_description TEXT,
    points_required INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE public.user_badges (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    badge_id UUID REFERENCES public.badges(id) ON DELETE CASCADE NOT NULL,
    earned_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, badge_id)
);

CREATE INDEX idx_user_badges_user_id ON public.user_badges(user_id);

-- =====================================================
-- 12. DONATION & IMPACT TRACKING
-- =====================================================
CREATE TABLE public.donations (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    donation_type TEXT CHECK (donation_type IN ('plant_tree', 'carbon_offset', 'cleanup_fund', 'education', 'research')),
    amount_paise INTEGER, -- in paise
    amount_points INTEGER DEFAULT 0,
    cause_description TEXT,
    proof_url TEXT, -- Image/certificate of impact
    organization TEXT,
    impact_metric TEXT, -- "1 tree planted", "100kg CO2 offset", etc
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_donations_user_id ON public.donations(user_id);

-- =====================================================
-- ROW LEVEL SECURITY - NEW TABLES
-- =====================================================

ALTER TABLE public.waste_pickups ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.environmental_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.marketplace_listings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.marketplace_orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.buyback_orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.carbon_footprint ENABLE ROW LEVEL SECURITY;

-- Waste pickups RLS
CREATE POLICY "Users can view own pickups" ON public.waste_pickups
    FOR SELECT USING (auth.uid() = user_id);
    
CREATE POLICY "Users can create pickups" ON public.waste_pickups
    FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Environmental reports RLS
CREATE POLICY "Users can view own reports" ON public.environmental_reports
    FOR SELECT USING (auth.uid() = user_id);
    
CREATE POLICY "Users can create reports" ON public.environmental_reports
    FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Messages RLS
CREATE POLICY "Users can view own messages" ON public.messages
    FOR SELECT USING (auth.uid() = sender_id OR auth.uid() = recipient_id);
    
CREATE POLICY "Users can send messages" ON public.messages
    FOR INSERT WITH CHECK (auth.uid() = sender_id);

-- Marketplace listings RLS
CREATE POLICY "Users can view active listings" ON public.marketplace_listings
    FOR SELECT USING (is_active = TRUE);
    
CREATE POLICY "Users can manage own listings" ON public.marketplace_listings
    FOR ALL USING (auth.uid() = seller_id);

-- Marketplace orders RLS
CREATE POLICY "Users can view own orders" ON public.marketplace_orders
    FOR SELECT USING (auth.uid() = buyer_id OR auth.uid() = seller_id);

-- Buyback orders RLS
CREATE POLICY "Users can view own buyback orders" ON public.buyback_orders
    FOR SELECT USING (auth.uid() = user_id);

-- Carbon footprint RLS
CREATE POLICY "Users can view own footprint" ON public.carbon_footprint
    FOR SELECT USING (auth.uid() = user_id);

-- =====================================================
-- FUNCTIONS FOR NEW TABLES
-- =====================================================

-- Function to award points for completing a pickup
CREATE OR REPLACE FUNCTION public.complete_waste_pickup(pickup_id UUID)
RETURNS VOID AS $$
DECLARE
    pickup_user_id UUID;
    points_to_award INTEGER := 50;
BEGIN
    SELECT user_id INTO pickup_user_id FROM public.waste_pickups WHERE id = pickup_id;
    
    UPDATE public.waste_pickups 
    SET status = 'collected', updated_at = NOW()
    WHERE id = pickup_id;
    
    -- Award points
    PERFORM public.update_user_points(pickup_user_id, points_to_award);
    
    -- Log activity
    INSERT INTO public.user_activities (user_id, activity_type, description, points_earned)
    VALUES (pickup_user_id, 'waste_pickup', 'Completed waste pickup', points_to_award);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to award points for environmental report verification
CREATE OR REPLACE FUNCTION public.verify_environmental_report(report_id UUID, verified_points INTEGER DEFAULT 100)
RETURNS VOID AS $$
DECLARE
    report_user_id UUID;
BEGIN
    SELECT user_id INTO report_user_id FROM public.environmental_reports WHERE id = report_id;
    
    UPDATE public.environmental_reports 
    SET verified = TRUE, 
        status = 'resolved',
        verification_date = NOW(),
        points_awarded = verified_points
    WHERE id = report_id;
    
    -- Award points to reporter
    PERFORM public.update_user_points(report_user_id, verified_points);
    
    -- Log activity
    INSERT INTO public.user_activities (user_id, activity_type, description, points_earned)
    VALUES (report_user_id, 'environmental_report', 'Environmental report verified', verified_points);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to complete a buyback order and award points
CREATE OR REPLACE FUNCTION public.complete_buyback_order(order_id UUID)
RETURNS VOID AS $$
DECLARE
    order_user_id UUID;
    points_earned INTEGER;
BEGIN
    SELECT user_id, ROUND(total_amount::numeric / 10)::INTEGER INTO order_user_id, points_earned
    FROM public.buyback_orders 
    WHERE id = order_id;
    
    UPDATE public.buyback_orders 
    SET status = 'paid',
        payment_received = TRUE,
        points_earned = points_earned,
        completed_at = NOW()
    WHERE id = order_id;
    
    -- Award points (1 point per 10 paise)
    PERFORM public.update_user_points(order_user_id, points_earned);
    
    -- Log activity
    INSERT INTO public.user_activities (user_id, activity_type, description, points_earned)
    VALUES (order_user_id, 'buyback_order', 'Completed buyback order', points_earned);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =====================================================
-- INITIAL DATA FOR NEW TABLES
-- =====================================================

-- Insert sample challenges
INSERT INTO public.challenges (title, description, challenge_type, goal_description, reward_points) VALUES
('Weekly Waste Champion', 'Classify 20 items this week', 'weekly', 'Classify 20 different waste items', 200),
('Tree Planter', 'Plant 5 virtual trees through donations', 'monthly', 'Donate to plant 5 trees', 500),
('Eco Streaker', 'Participate 7 days in a row', 'seasonal', 'Complete activities for 7 consecutive days', 300),
('Recycling Hero', 'Recycle 50kg of materials', 'monthly', 'Process 50kg of recyclable materials', 400);

-- Insert sample badges
INSERT INTO public.badges (name, description, icon_url, category, criteria_description, points_required) VALUES
('Waste Classifier', 'Classified your first waste item', '🏷️', 'environmental', 'Complete your first waste classification', 0),
('Green Thumb', 'Planted trees through donations', '🌱', 'environmental', 'Donate to plant at least 1 tree', 250),
('Clean Community', 'Reported environmental issues', '🚨', 'social', 'Report and get verification on 5 issues', 500),
('Points Master', 'Earned 1000+ points', '⭐', 'milestone', 'Accumulate 1000 points', 1000),
('Marketplace Expert', 'Completed 5 marketplace orders', '🛍️', 'social', 'Buy or sell 5 items', 400),
('Carbon Conscious', 'Offset significant carbon', '♻️', 'environmental', 'Offset 100kg CO2 equivalent', 600);

-- =====================================================
-- HELPFUL VIEWS FOR ANALYTICS
-- =====================================================

-- View for user statistics
CREATE OR REPLACE VIEW public.user_statistics AS
SELECT 
    up.id,
    up.full_name,
    up.points,
    up.level,
    COALESCE(COUNT(DISTINCT wc.id), 0) as total_classifications,
    COALESCE(COUNT(DISTINCT br.id), 0) as total_reports,
    COALESCE(SUM(cf.carbon_amount), 0) as total_carbon_avoided,
    up.joined_date
FROM public.user_profiles up
LEFT JOIN public.waste_classifications wc ON up.id = wc.user_id
LEFT JOIN public.environmental_reports br ON up.id = br.user_id
LEFT JOIN public.carbon_footprint cf ON up.id = cf.user_id
GROUP BY up.id, up.full_name, up.points, up.level, up.joined_date;

-- =====================================================
-- DONE! All new tables created successfully
-- =====================================================
-- New Tables (12):
--  1. waste_pickups
--  2. environmental_reports
--  3. messages
--  4. marketplace_listings
--  5. marketplace_orders
--  6. buyback_orders
--  7. user_followers
--  8. carbon_footprint
--  9. challenges
-- 10. user_challenge_participation
-- 11. badges
-- 12. donations
-- 13. recycling_center_reviews (bonus)
-- =====================================================
