# Green India Smart Waste Management - Database Integration Guide

## 📊 Current Schema Overview

You have a solid foundation with these 9 tables:

1. **user_profiles** - User accounts with points/level system
2. **waste_classifications** - AI-classified waste items
3. **achievements** - Achievement definitions
4. **user_achievements** - User achievement tracking
5. **rewards** - Reward catalog
6. **reward_redemptions** - Reward usage tracking
7. **recycling_centers** - Recycling facility directory
8. **user_activities** - Activity logging
9. **leaderboard_entries** - Ranking system

---

## 🆕 What New Tables to Add

I've created **13 additional tables** to extend your system. Here's what they do:

### **High Priority (Add First) - Core Features**

#### 1. **waste_pickups** ⭐

- Schedule waste collection from users' homes
- Track pickup status and workers
- Award points when collection completed
- **Why needed:** Converts passive classification into active collection service

#### 2. **environmental_reports** ⭐

- Users report illegal dumping, pollution, broken bins
- Track severity and resolution progress
- Award points for verified reports
- **Why needed:** Community engagement & environmental impact tracking

#### 3. **messages** ⭐

- Notifications and user-to-user communication
- Links to pickups, reports, orders
- Read/unread tracking
- **Why needed:** Essential for user engagement and alerts

### **Medium Priority (Add Second) - Community Features**

#### 4. **marketplace_listings** & **marketplace_orders**

- Users sell unused items instead of throwing away
- Promote circular economy
- Track sales and buyer/seller ratings
- **Why needed:** Increases user engagement and app stickiness

#### 5. **buyback_orders**

- Users sell recyclable materials (plastic, metal, paper, glass)
- Track material type, weight, payment
- Convert waste into income
- **Why needed:** Incentivizes waste segregation

#### 6. **user_followers**

- Social features - follow friends and communities
- Create local community groups
- **Why needed:** Gamification and social engagement

#### 7. **recycling_center_reviews**

- User reviews of recycling centers
- Track quality metrics (cleanliness, staff, facilities)
- Update center ratings
- **Why needed:** Community-driven quality improvement

### **Lower Priority (Add Last) - Analytics & Engagement**

#### 8. **carbon_footprint**

- Track CO2 saved from waste recycling
- Convert waste kg → CO2 equivalent
- Show user environmental impact
- **Why needed:** Gamification and environmental awareness

#### 9. **challenges** & **user_challenge_participation**

- Weekly/monthly community challenges
- "Classify 20 items this week"
- "Plant 5 trees through donations"
- **Why needed:** Increase user engagement and retention

#### 10. **badges**

- Additional achievement system
- Visual badges for user profiles
- **Why needed:** Recognition and motivation

#### 11. **donations**

- Track donations made through points
- "Plant a tree", "Carbon offset", "Cleanup fund"
- Proof/impact certificates
- **Why needed:** Connect waste → environmental impact visually

---

## 🚀 Implementation Roadmap

### **Phase 1: Core Features (Week 1-2)**

Priority: **Must Have**

```
Run: waste_pickups + environmental_reports + messages
├── Setup database tables
├── Create API endpoints
├── Build React UI components
└── Test end-to-end flows
```

### **Phase 2: Marketplace Features (Week 3)**

Priority: **Should Have**

```
Run: marketplace_listings + marketplace_orders + buyback_orders
├── Create listing creation UI
├── Build order management
├── Integrate payment system
└── Setup seller dashboard
```

### **Phase 3: Community Features (Week 4)**

Priority: **Nice to Have**

```
Run: user_followers + recycling_center_reviews
├── Social following system
├── Review submission UI
├── Center ratings display
└── Community leaderboards
```

### **Phase 4: Analytics & Gamification (Week 5+)**

Priority: **Future Enhancement**

```
Run: carbon_footprint + challenges + badges + donations
├── Carbon calculator
├── Challenge dashboard
├── Badge display system
└── Donation tracking
```

---

## 📋 Step-by-Step Implementation

### **STEP 1: Choose Your Priority Features**

Decide which tables match your immediate goals:

**Option A: Full Feature App**

- Add ALL new tables now
- Comprehensive feature set
- More complex integration

**Option B: MVP Approach**

- Add Phase 1 only (waste_pickups + environmental_reports + messages)
- Launch quickly
- Add features incrementally

**Option C: Marketplace Focus**

- Add Phase 1 + Phase 2
- Circular economy emphasis
- Incentivize waste segregation

---

### **STEP 2: Run the SQL Script**

```sql
-- In Supabase SQL Editor
-- Copy entire content from: GREEN_INDIA_ADDITIONAL_TABLES.sql
-- Click RUN
```

**Expected Result:**

```
✅ 13 new tables created
✅ RLS policies enabled
✅ Functions created
✅ Initial data inserted
```

---

### **STEP 3: Map to React Components**

Create UI components for each table:

```
waste_pickups/
├── SchedulePickupForm.tsx      (Create pickup request)
├── MyPickupsPage.tsx            (List user's pickups)
├── PickupDetailPage.tsx         (Track individual pickup)
└── WorkerPickupDashboard.tsx    (For collection workers)

environmental_reports/
├── ReportIssueForm.tsx          (File new report)
├── MyReportsPage.tsx            (View submitted reports)
├── ReportDetailPage.tsx         (Track status)
└── AdminReportDashboard.tsx     (For administrators)

marketplace/
├── CreateListingPage.tsx        (Sell item form)
├── BrowseMarketplacePage.tsx    (Search/browse items)
├── ListingDetailPage.tsx        (Item details & reviews)
├── CheckoutPage.tsx             (Purchase flow)
└── MyOrdersPage.tsx             (Order history)

buyback/
├── BuybackFormPage.tsx          (Submit materials)
├── MyBuybackOrdersPage.tsx      (Track buyback orders)
└── BuybackHistoryPage.tsx       (Payment history)

social/
├── UserFollowButton.tsx         (Follow/Unfollow)
├── FollowersPage.tsx            (View followers)
└── CommunityPage.tsx            (Local community)

challenges/
├── ChallengesPage.tsx           (View active challenges)
├── ChallengeDetailPage.tsx      (Challenge progress)
└── UserChallengesPage.tsx       (My challenges)
```

---

## 🔗 API Endpoints Needed

### **Waste Pickups**

```
POST   /api/pickups                    - Create pickup request
GET    /api/pickups                    - Get user's pickups
GET    /api/pickups/:id                - Get pickup detail
PUT    /api/pickups/:id                - Update pickup status
POST   /api/pickups/:id/complete       - Mark as collected
DELETE /api/pickups/:id                - Cancel pickup
```

### **Environmental Reports**

```
POST   /api/reports                    - File new report
GET    /api/reports                    - Get user's reports
GET    /api/reports/:id                - Get report detail
PUT    /api/reports/:id                - Update report
POST   /api/reports/:id/verify         - Verify and award points
```

### **Messages**

```
POST   /api/messages                   - Send message
GET    /api/messages                   - Get inbox
PUT    /api/messages/:id/read          - Mark as read
```

### **Marketplace**

```
POST   /api/listings                   - Create listing
GET    /api/listings                   - Browse listings
GET    /api/listings/:id               - Get listing detail
POST   /api/orders                     - Place order
GET    /api/orders                     - Get user's orders
```

### **Buyback**

```
POST   /api/buyback                    - Create buyback order
GET    /api/buyback                    - Get user's buyback orders
PUT    /api/buyback/:id/complete       - Mark as completed
```

---

## 🎯 Key Integration Points

### **1. Points System**

When to award points:

```typescript
// waste_pickups
- On creation: +10 points (initiative)
- On completion: +50 points (actual collection)

// environmental_reports
- On creation: +20 points (reporting)
- On verification: +80 points (community service)

// buyback_orders
- On completion: +10 points per kg sold

// marketplace_orders
- Buyer: +5 points (circular economy)
- Seller: +10 points (reuse promotion)

// challenges
- On completion: challenge.reward_points

// donations
- Based on amount: amount_points / 10
```

### **2. User Leveling**

Update the existing level calculation:

```typescript
Points Range → Level
0-500        → Beginner
500-1,000    → Green Starter
1,000-2,000  → Eco Enthusiast
2,000-5,000  → Green Warrior
5,000-10,000 → Eco Expert
10,000+      → Environmental Champion
```

### **3. Notifications**

Send messages when:

```
// Pickups
- When pickup is scheduled
- When collection worker assigned
- When collection completed
- When points awarded

// Reports
- When report acknowledged
- When status changes
- When verified & points awarded

// Orders
- When order created
- When order shipped
- When order delivered

// Challenges
- New challenge available
- Challenge progress milestones
- Challenge completion
```

### **4. Leaderboards**

Extend existing leaderboard_entries with new data:

```sql
-- Current: points-based ranking
-- Add these columns:
- pickups_completed
- reports_submitted
- items_recycled_kg
- carbon_avoided_kg
- challenges_completed
```

---

## 📊 Database Relationships

```
user_profiles (1) ──┬── (N) waste_pickups
                    ├── (N) environmental_reports
                    ├── (N) messages
                    ├── (N) marketplace_listings
                    ├── (N) marketplace_orders (buyer)
                    ├── (N) marketplace_orders (seller)
                    ├── (N) buyback_orders
                    ├── (N) user_followers
                    ├── (N) carbon_footprint
                    ├── (N) donations
                    └── (N) user_challenge_participation

marketplace_listings (1) ── (N) marketplace_orders

recycling_centers (1) ── (N) recycling_center_reviews

challenges (1) ── (N) user_challenge_participation

badges (1) ── (N) user_badges

rewards (1) ── (N) donations
```

---

## ✅ Implementation Checklist

### **Database Setup**

- [ ] Run GREEN_INDIA_ADDITIONAL_TABLES.sql
- [ ] Verify 13 new tables created
- [ ] Test RLS policies
- [ ] Verify functions created

### **Backend (Node.js / Next.js)**

- [ ] Create API routes for each table
- [ ] Add database query functions
- [ ] Implement authentication/authorization
- [ ] Setup webhook for point updates
- [ ] Add logging and error handling

### **Frontend (React)**

- [ ] Create form components
- [ ] Build list/detail pages
- [ ] Add search and filters
- [ ] Implement status tracking UI
- [ ] Add notifications/alerts

### **Integration**

- [ ] Connect API to database
- [ ] Test CRUD operations
- [ ] Verify points awarding
- [ ] Test RLS policies
- [ ] Check leaderboard updates

### **Testing**

- [ ] Unit tests for functions
- [ ] Integration tests
- [ ] User acceptance testing
- [ ] Load testing
- [ ] Security audit

---

## 🔒 Security Considerations

All new tables have RLS enabled. Remember:

```typescript
// User can only see their own data
const { data } = await supabase.from("waste_pickups").select("*");
// RLS automatically filters to auth.uid()

// Messages only visible to sender/recipient
const { data } = await supabase.from("messages").select("*");
// RLS automatically filters

// Sensitive operations use SECURITY DEFINER functions
// - Only callable by authenticated users
// - Points awarded through functions, not direct updates
```

---

## 📈 Performance Tips

1. **Indexes Already Created:**
   - All key lookup columns indexed
   - Composite indexes on common filters
   - Foreign keys properly indexed

2. **Recommended Additional Indexes:**

   ```sql
   -- If you perform frequent searches:
   CREATE INDEX idx_marketplace_listings_price_category
   ON public.marketplace_listings(price, category)
   WHERE is_active = TRUE;

   CREATE INDEX idx_challenges_active_start_date
   ON public.challenges(start_date)
   WHERE active = TRUE;
   ```

3. **Caching Strategy:**
   - Cache leaderboards (update hourly)
   - Cache user statistics (update on activity)
   - Cache popular marketplace listings (update every hour)

---

## 🆘 Common Issues & Solutions

### **Issue: Points not updating after action**

**Solution:** Ensure you're calling the function, not direct UPDATE

```typescript
// ❌ Wrong
await supabase
  .from("user_profiles")
  .update({ points: user.points + 50 })
  .eq("id", userId);

// ✅ Correct
await supabase.rpc("update_user_points", {
  user_uuid: userId,
  points_to_add: 50,
});
```

### **Issue: RLS policy blocking reads**

**Solution:** Check that you're authenticated

```typescript
// Make sure Supabase session is active
const {
  data: { session },
} = await supabase.auth.getSession();
if (!session) console.error("Not authenticated");
```

### **Issue: Messages to "worker" user not working**

**Solution:** Create a system user in user_profiles

```sql
INSERT INTO public.user_profiles (id, email, full_name)
VALUES ('system-worker', 'worker@green-india.local', 'Green India Worker');
```

---

## 📚 Next Steps

1. **Choose Phase 1-4 features** based on your MVP goals
2. **Run the SQL script** with the tables you need
3. **Build API endpoints** for each feature
4. **Create React components** for each page
5. **Test thoroughly** before launching
6. **Deploy and monitor** user adoption

---

## 🎯 Success Metrics

After implementation, track:

- User engagement (classifications per user)
- Pickup completion rate
- Environmental report verification rate
- Marketplace transaction volume
- Average user points earned
- Level distribution
- Challenge participation rate

---

**Status: Ready to Implement** ✅

Choose your features and let's build! 🚀
