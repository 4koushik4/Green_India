# Green India - Feature to Table Mapping

## 🎯 Choose Your Features, Get Your Tables

Use this guide to select exactly which tables you need based on the features you want to build.

---

## 📋 Feature Modules

### 🚚 **PICKUP COLLECTION SYSTEM**

**What it does:** Users schedule waste pickups from their homes, workers collect it

**Tables needed:**

```
✅ waste_pickups (REQUIRED)
✅ messages (for notifications)
✅ user_activities (for logging)
✅ carbon_footprint (to track impact)
```

**Components:**

```
SchedulePickupPage/
├── PickupRequestForm
├── MyPickupsPage
├── PickupDetailPage (track status)
└── PickupHistoryPage

AdminDashboard/
└── WorkerAssignmentUI
```

**Points System:**

```
Schedule pickup        → +10 points
Confirm location       → +5 points
Complete collection    → +50 points
TOTAL:                 → up to 65 points per pickup
```

**Complexity:** ⭐⭐⭐ Medium
**Time to implement:** 1-2 weeks

---

### 📋 **ENVIRONMENTAL REPORTING**

**What it does:** Users report illegal dumping, pollution, broken bins; track resolution

**Tables needed:**

```
✅ environmental_reports (REQUIRED)
✅ messages (for status updates)
✅ user_activities (for logging)
✅ carbon_footprint (impact tracking)
```

**Components:**

```
ReportIssueePage/
├── ReportForm (with photo upload & geolocation)
├── MyReportsPage
└── ReportDetailPage (track status)

AdminDashboard/
└── ReportVerificationUI
```

**Points System:**

```
File report                  → +20 points
Get administrative review    → notification
Verified as accurate         → +80 points
Resolution within 48h        → +50 bonus points
TOTAL:                       → up to 150 points per report
```

**Complexity:** ⭐⭐⭐ Medium
**Time to implement:** 1-2 weeks

---

### 🛒 **MARKETPLACE - SELL ITEMS**

**What it does:** Users list unused items for sale (promote reuse)

**Tables needed:**

```
✅ marketplace_listings (REQUIRED)
✅ marketplace_orders (REQUIRED)
✅ messages (for buyer-seller chat)
✅ user_activities (activity logging)
✅ recycling_center_reviews (optional: ratings)
```

**Components:**

```
MarketplacePage/
├── BrowseListingsPage (search, filter by category)
├── CreateListingPage (form with image upload)
├── ListingDetailPage (with photos & seller info)
├── CheckoutPage (order creation)
└── MyOrdersPage

SellerDashboard/
├── MyListingsPage (manage listings)
├── SalesPage (track sales)
└── EarningsPage (revenue tracking)
```

**Points System:**

```
Create listing        → +5 points
List for 7 days       → +5 points bonus
Complete sale         → +10 points (seller)
                      → +5 points (buyer)
Get 5-star review     → +25 points bonus
TOTAL per listing:    → up to 45 points
```

**Complexity:** ⭐⭐⭐⭐ High (payment integration needed)
**Time to implement:** 2-3 weeks

---

### ♻️ **BUYBACK PROGRAM**

**What it does:** Users sell recyclable materials (plastic, metal, paper) for cash

**Tables needed:**

```
✅ buyback_orders (REQUIRED)
✅ messages (for order updates)
✅ user_activities (logging)
✅ carbon_footprint (environmental impact)
```

**Components:**

```
BuybackPage/
├── BuybackFormPage (material type, weight, price calc)
├── MyOrdersPage (order history)
├── EarningsPage (money earned)
└── PickupSchedulerPage (when to collect)

WorkerDashboard/
└── PendingBuybacksUI (collection queue)
```

**Points System:**

```
Submit order           → +10 points
Confirm details        → +5 points
Pickup completed       → +10 per kg
Payment received       → +50 points base + 1 point per rupee
TOTAL per order:       → depends on weight & value
```

**Complexity:** ⭐⭐⭐ Medium (payment integration)
**Time to implement:** 2 weeks

---

### 💬 **MESSAGING & NOTIFICATIONS**

**What it does:** In-app messaging for order updates, alerts, support

**Tables needed:**

```
✅ messages (REQUIRED)
```

**Components:**

```
MessagingUI/
├── InboxPage
├── ConversationPage
└── NotificationCenter

Features:
├── Message filtering (by type)
├── Read/unread tracking
├── Related links (to pickups, orders, etc)
└── Auto-notifications (from system)
```

**Complexity:** ⭐⭐ Low
**Time to implement:** 1 week

---

### 👥 **SOCIAL FEATURES**

**What it does:** Follow friends, local communities, group leaderboards

**Tables needed:**

```
✅ user_followers (REQUIRED)
✅ leaderboard_entries (extend existing)
```

**Components:**

```
CommunityPage/
├── FollowUserButton
├── UserFollowersPage
├── FollowingPage
└── LocalCommunityPage

SocialDashboard/
├── FriendsLeaderboardPage
├── LocalLeaderboardPage
└── CommunityStatsPage
```

**Points System:**

```
Invite friend         → +50 points (one-time)
Friend completes action → +10 bonus points (for you)
Reach #1 in local     → +100 points + badge
Monthly top 3 global  → +500 + special recognition
```

**Complexity:** ⭐⭐ Low-Medium
**Time to implement:** 1-2 weeks

---

### 🏆 **CHALLENGES & CONTESTS**

**What it does:** Time-limited challenges (weekly, monthly) with rewards

**Tables needed:**

```
✅ challenges (REQUIRED)
✅ user_challenge_participation (REQUIRED)
✅ badges (optional but recommended)
```

**Components:**

```
ChallengesPage/
├── ActiveChallengesDisplay
├── ChallengeDetailPage (progress bar)
├── CompletedChallengesPage
└── ChallengeResultsPage

Dashboard/
└── MyChallengesWidget (quick view)
```

**Sample Challenges:**

```
Weekly:
- "Sort It Fast!" - Classify 20 items this week (100 points)
- "Report Patrol" - File 5 environmental reports (250 points)
- "Pickup Champion" - Schedule 3 pickups (150 points)

Monthly:
- "Sustainability Warrior" - Earn 1000 points (500 bonus)
- "Green Champion" - Complete all weekly challenges (1000 bonus)

Seasonal:
- "Tree Planter" - Donate to plant 5 trees (2000 points)
- "Cleanup Hero" - Participate in 4 cleanup events (3000 points)
```

**Complexity:** ⭐⭐⭐ Medium
**Time to implement:** 1-2 weeks

---

### 🌍 **CARBON FOOTPRINT & IMPACT**

**What it does:** Show users environmental impact of their waste recycling

**Tables needed:**

```
✅ carbon_footprint (REQUIRED)
✅ donations (optional: for verified impact)
```

**Components:**

```
ImpactPage/
├── CarbonTracker (CO2 saved visualization)
├── TreesPlantedCounter
├── WaterSavedMeter
├── ImpactTimeline
└── ComparisonWithAverage

Dashboard/
└── ImpactSummaryWidget
```

**Sample Conversions:**

```
1 kg plastic recycled      → 1.5 kg CO2 avoided
1 kg paper recycled        → 0.8 kg CO2 avoided
1 kg glass recycled        → 0.2 kg CO2 avoided
1 kg metal recycled        → 2.0 kg CO2 avoided

Total CO2 saved converted:
5 tons CO2  → = 1 tree planted
10 tons CO2 → = 5000 km car driving avoided
20 tons CO2 → = 1 month of home energy
```

**Complexity:** ⭐⭐ Low
**Time to implement:** 1 week

---

### 🎁 **BADGES & ACHIEVEMENTS**

**What it does:** Visual badges/achievements to recognize user milestones

**Tables needed:**

```
✅ badges (REQUIRED)
✅ user_badges (REQUIRED)
```

**Components:**

```
AchievementsPage/
├── AllBadgesDisplay
├── EarnedBadgesPage
├── Badge detail & story
└── ShareBadgeButton

ProfileUI/
└── Badge showcase section
```

**Sample Badges:**

```
Bronze Level (easy):
- First Sort (classify 1 item)
- Good Start (classify 10 items)
- Waste Master (classify 50 items)

Silver Level (medium):
- Reporting Hero (report 5 issues)
- Eco Warrior (earn 1000 points)
- Marketplace Expert (sell 5 items)

Gold Level (hard):
- Environmental Champion (1000 pickups)
- Carbon Warrior (10 tons CO2 avoided)
- Community Leader (1000 followers)

Platinum (very hard):
- Sustainability Legend (50+ badges)
- Global Top 100 (top 100 all-time)
```

**Complexity:** ⭐ Very Low
**Time to implement:** 3-5 days

---

### 💚 **DONATIONS & GIVING**

**What it does:** Users donate points to environmental causes

**Tables needed:**

```
✅ donations (REQUIRED)
✅ rewards (extend existing)
```

**Components:**

```
DonationsPage/
├── AvailableCausesDisplay
├── DonationHistoryPage
├── ImpactCertificatePage (downloadable)
└── DonationLeaderboardPage

Causes:
├── Plant a Tree (₹50 = 1 tree)
├── Carbon Offset (₹100 = 1 ton CO2)
├── Cleanup Fund (₹25 = 1 cleanup event)
├── Education (₹200 = materials for school)
└── Research (₹500 = sustainability research)
```

**Complexity:** ⭐⭐ Low
**Time to implement:** 1 week

---

## 📊 Implementation Recommendation Matrix

| Feature                  | Difficulty | Dev Time | User Value | Recommended Order |
| ------------------------ | ---------- | -------- | ---------- | ----------------- |
| Waste Classification     | Low        | 1 week   | High       | 1 (existing)      |
| Messaging                | Low        | 1 week   | High       | 2                 |
| Pickup Collection        | Medium     | 2 weeks  | Very High  | 3                 |
| Environmental Reports    | Medium     | 2 weeks  | Very High  | 4                 |
| Badges & Achievements    | Very Low   | 5 days   | Medium     | 5                 |
| Carbon Footprint         | Low        | 1 week   | High       | 6                 |
| Challenges               | Medium     | 2 weeks  | High       | 7                 |
| Social Features          | Medium     | 2 weeks  | Medium     | 8                 |
| Marketplace              | High       | 3 weeks  | Medium     | 9                 |
| Buyback Program          | Medium     | 2 weeks  | High       | 10                |
| Recycling Center Reviews | Low        | 1 week   | Medium     | 11                |
| Donations                | Low        | 1 week   | Medium     | 12                |

---

## 🎯 Quick Implementation Profiles

### **PROFILE A: MVP (Minimum Viable Product)**

Launch in 4 weeks with core features

```
Must add tables:
✅ messages
✅ waste_pickups
✅ environmental_reports
✅ carbon_footprint

Optional:
- badges (easy to add)
- challenges (high engagement)
```

### **PROFILE B: Community-Focused**

Launch in 6 weeks emphasizing community

```
Must add tables:
✅ messages
✅ waste_pickups
✅ environmental_reports
✅ user_followers
✅ challenges
✅ badges
✅ carbon_footprint

Optional:
- donations (for goodwill)
- recycling_center_reviews
```

### **PROFILE C: Full-Featured**

Launch in 10 weeks with complete ecosystem

```
Add all 13 tables in this order:
1. waste_pickups
2. environmental_reports
3. messages
4. recycling_center_reviews
5. marketplace_listings & marketplace_orders
6. buyback_orders
7. user_followers
8. carbon_footprint
9. challenges & user_challenge_participation
10. badges & user_badges
11. donations
```

### **PROFILE D: Marketplace-First**

Launch in 8 weeks emphasizing circular economy

```
Must add tables:
✅ messages
✅ marketplace_listings
✅ marketplace_orders
✅ buyback_orders
✅ carbon_footprint
✅ challenges
✅ badges

Optional:
- waste_pickups (for collection service)
- environmental_reports
```

---

## ✅ Next Steps

1. **Choose your implementation profile** (A, B, C, or D)
2. **Get list of tables** from the profile
3. **Run GREEN_INDIA_ADDITIONAL_TABLES.sql** to create all tables (includes RLS and sample data)
4. **Create API endpoints** for your chosen features
5. **Build React components** for each feature
6. **Test thoroughly** and launch!

---

**Your schema is solid. These tables complete the picture.** 🚀
