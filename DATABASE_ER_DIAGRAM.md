# Entity Relationship Diagram (ERD)

## Complete System Overview

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                          ECOSORT DATABASE SCHEMA                                │
└─────────────────────────────────────────────────────────────────────────────────┘

┌──────────────────────┐
│  user_profiles       │ (Core Entity)
├──────────────────────┤
│ id (VARCHAR) [PK]    │
│ name                 │
│ email                │
│ phone                │
│ avatar_url           │
│ eco_score            │
│ points               │
│ joined_date          │
└──────────────────────┘
        │
        ├─────────────────────────────────────────────────┐
        │                                                 │
        ▼                                                 ▼
┌──────────────────────┐                      ┌──────────────────────┐
│  pickups             │ 1:N                 │  user_points         │
├──────────────────────┤                      ├──────────────────────┤
│ id (UUID) [PK]       │─────────────────────│ id (UUID) [PK]       │
│ user_id [FK]         │                      │ user_id [FK]         │
│ worker_id            │                      │ points               │
│ name                 │                      │ reason               │
│ email                │                      │ reference_id         │
│ phone                │                      │ reference_type       │
│ address              │                      │ created_at           │
│ waste_type ✓         │                      └──────────────────────┘
│ pickup_date          │
│ description          │
│ status ✓             │      ┌─ Enums ─────────┐
│ created_at           │      │ waste_type:     │
│ updated_at           │      │  e-waste        │
└──────────────────────┘      │  hazardous      │
        │                      │  bulk           │
        │                      │  biodegradable  │
        ▼ 1:1                  │  recyclable     │
┌──────────────────────┐      │                 │
│  messages            │      │ status:         │
├──────────────────────┤      │  requested      │
│ id (UUID) [PK]       │      │  scheduled      │
│ pickup_id [FK]       │      │  collected      │
│ from_user_id [FK]    │      │  missed         │
│ to_user_id           │      │  cancelled      │
│ body                 │      │                 │
│ created_at           │      └─────────────────┘
└──────────────────────┘
        │
        ├────────────────────────┐
        │                        │
        ▼ N:1                    ▼ 1:N
┌──────────────────────┐      ┌──────────────────────┐
│  buyback_orders      │      │  illegal_reports     │
├──────────────────────┤      ├──────────────────────┤
│ id (UUID) [PK]       │      │ id (UUID) [PK]       │
│ user_id [FK]         │      │ user_id [FK]         │
│ material_type ✓      │      │ title                │
│ weight_kg            │      │ description          │
│ price_quote          │      │ category ✓           │
│ status ✓             │      │ severity ✓           │
│ pickup_id [FK]       │      │ photo_url            │
│ payout_ref           │      │ latitude             │
│ created_at           │      │ longitude            │
│ updated_at           │      │ address              │
└──────────────────────┘      │ status ✓             │
                              │ created_at           │
                              │ updated_at           │
                              └──────────────────────┘
        │
        └────────────────────────────┐
                                     │
                                     ▼ 1:N
                              ┌──────────────────────┐
                              │  vouchers            │
                              ├──────────────────────┤
                              │ id (UUID) [PK]       │
                              │ user_id [FK]         │
                              │ code (UNIQUE)        │
                              │ discount_amount      │
                              │ discount_percentage  │
                              │ expiry_date          │
                              │ is_used              │
                              │ used_at              │
                              │ description          │
                              │ created_at           │
                              └──────────────────────┘


┌──────────────────────────────────────────────────────────────────┐
│                      MARKETPLACE SUBSYSTEM                       │
└──────────────────────────────────────────────────────────────────┘

                     user_profiles (From above)
                            │
                            ├─ 1:N ────────────────────┐
                            │                          │
                            ▼ seller/buyer ids        ▼ seller/buyer ids
        ┌──────────────────────────────┐    ┌──────────────────────────┐
        │ marketplace_listings         │    │ marketplace_orders       │
        ├──────────────────────────────┤    ├──────────────────────────┤
        │ id (UUID) [PK]               │    │ id (UUID) [PK]           │
        │ user_id [FK] ← seller       │    │ listing_id [FK]          │
        │ title                        │    │ buyer_id [FK]            │
        │ category ✓                   │    │ seller_id [FK]           │
        │ condition ✓                  │◄──┤ price                    │
        │ description                  │1:N │ status ✓                 │
        │ price                        │    │ created_at               │
        │ images (TEXT[])              │    │ updated_at               │
        │ is_active                    │    └──────────────────────────┘
        │ created_at                   │
        │ updated_at                   │
        └──────────────────────────────┘
                    │
                    │ 1:N
                    ▼
        ┌──────────────────────────────┐
        │ marketplace_offers           │
        ├──────────────────────────────┤
        │ id (UUID) [PK]               │
        │ listing_id [FK]              │
        │ buyer_id [FK]                │
        │ seller_id [FK]               │
        │ offer_price                  │
        │ status ✓                     │
        │ created_at                   │
        │ updated_at                   │
        └──────────────────────────────┘


┌──────────────────────────────────────────────────────────────────┐
│                    REFERENCE DATA                                │
└──────────────────────────────────────────────────────────────────┘

┌──────────────────────────────┐
│  recycling_centers           │ (Read-mostly table)
├──────────────────────────────┤
│ id (VARCHAR) [PK] (OSM ID)   │
│ name                         │
│ address                      │
│ latitude                     │
│ longitude                    │
│ amenity                      │
│ recycling_types (TEXT[])     │
│ opening_hours                │
│ phone                        │
│ website                      │
│ rating                       │
│ operational_status ✓         │
│ estimated_wait_time          │
│ facilities (TEXT[])          │
│ accessibility_wheelchair     │
│ accessibility_braille        │
│ accessibility_audio          │
│ pricing_free_types (TEXT[])  │
│ pricing_paid_types (JSONB)   │
│ certifications (TEXT[])      │
│ last_verified                │
│ created_at                   │
│ updated_at                   │
└──────────────────────────────┘


┌──────────────────────────────────────────────────────────────────┐
│                    AUDIT & LOGGING                               │
└──────────────────────────────────────────────────────────────────┘

┌──────────────────────────────┐
│  activity_logs               │ (Append-only table)
├──────────────────────────────┤
│ id (UUID) [PK]               │
│ user_id (FK)                 │
│ action                       │
│ resource_type                │
│ resource_id                  │
│ description                  │
│ ip_address                   │
│ user_agent                   │
│ created_at                   │
└──────────────────────────────┘
```

---

## Data Flow Diagrams

### 1. Pickup Workflow

```
User fills form
    │
    ▼
[pickups table]
    │
    ├─ Creates notification
    ├─ Worker assigned (worker_id)
    │
    ▼
[messages table] ◄─────── Worker communication
    │
    ▼
[user_points table] ◄─ Points awarded for pickup
    │
    ├─ When collected: status → 'collected'
    └─ [activity_logs] records action
```

### 2. Environmental Report Workflow

```
User reports issue
    │
    ├─ Uploads photo (base64)
    ├─ Sets location (geolocation)
    │
    ▼
[illegal_reports table]
    │
    ├─ Status: 'new' → 'in_progress' → 'resolved'
    ├─ Severity: low/medium/high/urgent
    │
    ▼
[activity_logs] tracks status changes
    │
    ▼
Points awarded (if resolved) → [user_points]
```

### 3. Marketplace Transaction Workflow

```
User lists item
    │
    ▼
[marketplace_listings] (is_active = true)
    │
    ├─ Buyer makes offer
    ├─ [marketplace_offers] (status = 'open')
    │
    ▼
Seller accepts/rejects
    │
    ├─ If accepted: [marketplace_orders] created
    │
    ▼
[messages] for buyer-seller communication
    │
    ▼
Order completion
    ├─ Status: 'pending' → 'confirmed' → 'paid' → 'delivered'
    └─ [user_points] awarded to both parties
```

### 4. Buyback Program Workflow

```
User enters material details
    │
    ├─ Type: plastic/paper/metal/glass/e-waste/other
    ├─ Weight: kg
    │
    ▼
[buyback_orders] (initial status = 'quote')
    │
    ├─ Price calculated: weight × material_rate
    │
    ├─ If approved:
    │  ├─ Status → 'confirmed'
    │  ├─ [pickups] may be created
    │  └─ [messages] for coordination
    │
    ▼
When collected: status → 'picked_up'
    │
    ▼
When paid: status → 'paid'
    │
    └─ [user_points] awarded based on price_quote
```

---

## Relationships Summary

### One-to-Many (1:N)

- user_profiles (1) → pickups (N)
- user_profiles (1) → illegal_reports (N)
- user_profiles (1) → buyback_orders (N)
- user_profiles (1) → marketplace_listings (N)
- user_profiles (1) → user_points (N)
- user_profiles (1) → vouchers (N)
- pickups (1) → messages (N)
- marketplace_listings (1) → marketplace_orders (N)
- marketplace_listings (1) → marketplace_offers (N)

### One-to-One (1:1) Foreign Keys

- messages.pickup_id → pickups (optional)
- buyback_orders.pickup_id → pickups (optional)

### No Direct Relationships

- recycling_centers (reference data, no FK)
- activity_logs (audit data, loose FK to user_id)

---

## Primary Keys & Unique Constraints

| Table                | Primary Key  | Unique Constraint |
| -------------------- | ------------ | ----------------- |
| user_profiles        | id (VARCHAR) | email             |
| pickups              | id (UUID)    | None              |
| illegal_reports      | id (UUID)    | None              |
| messages             | id (UUID)    | None              |
| buyback_orders       | id (UUID)    | None              |
| marketplace_listings | id (UUID)    | None              |
| marketplace_orders   | id (UUID)    | None              |
| marketplace_offers   | id (UUID)    | None              |
| recycling_centers    | id (VARCHAR) | None              |
| user_points          | id (UUID)    | None              |
| vouchers             | id (UUID)    | code              |
| activity_logs        | id (UUID)    | None              |

---

## Indexes for Performance

```
LEAF NODES (Most Queried)
├── user_profiles
│   └── idx_user_profiles_email
│
├── pickups
│   ├── idx_pickups_user_id
│   ├── idx_pickups_status
│   └── idx_pickups_pickup_date
│
├── illegal_reports
│   ├── idx_illegal_reports_user_id
│   ├── idx_illegal_reports_status
│   └── idx_illegal_reports_location
│
└── marketplace_listings
    ├── idx_marketplace_listings_user_id
    ├── idx_marketplace_listings_category
    └── idx_marketplace_listings_is_active
```

---

## Cardinality Examples

### Example 1: Pickup with Messages

```
User (id: 'user-1')
└── Pickup (id: 'uuid-1', waste_type: 'e-waste')
    └── Messages (pickup_id: 'uuid-1')
        ├── Message 1: from user → to worker
        ├── Message 2: from worker → to user
        └── Message 3: from user → to worker
```

### Example 2: Marketplace Transaction

```
Seller (id: 'user-1')
└── Listing (id: 'uuid-1', title: 'Laptop')
    ├── Offer 1 (buyer: 'user-2', price: 40000)
    └── Order (buyer: 'user-3', final_price: 45000)
```

### Example 3: User with Points

```
User (id: 'user-1')
└── Points History
    ├── +500 points (reason: 'Completed pickup')
    ├── +100 points (reason: 'Waste classification')
    ├── +50 points (reason: 'Environmental report')
    └── -50 points (reason: 'Voucher redeemed')
    ─────────────────────
    Total: 600 points
```

---

## Data Volume Estimates

| Table                | Monthly Growth   | Annual         | Notes                   |
| -------------------- | ---------------- | -------------- | ----------------------- |
| pickups              | 100-500          | 1.2k-6k        | Peak in monsoon, winter |
| illegal_reports      | 50-200           | 600-2.4k       | Event-driven            |
| messages             | 1000+            | 12k+           | High frequency          |
| buyback_orders       | 100-300          | 1.2k-3.6k      | Seasonal                |
| marketplace_listings | 50-200 (active)  | 500-2k (total) | User-generated          |
| marketplace_orders   | 30-100           | 360-1.2k       | Low adoption initially  |
| marketplace_offers   | 50-150           | 600-1.8k       | Per listing             |
| recycling_centers    | 0-10 (additions) | Ref data       | Minimal changes         |
| user_points          | 5000+            | 60k+           | One per action          |
| vouchers             | 100-500          | 1.2k-6k        | Marketing campaigns     |
| activity_logs        | 10000+           | 120k+          | High detail             |

---

## Storage Estimates

```
Estimated Database Size (after 1 year):
├── pickups: ~50 MB
├── illegal_reports: ~100 MB (with photos)
├── messages: ~30 MB
├── buyback_orders: ~20 MB
├── marketplace_listings: ~50 MB (with images)
├── marketplace_orders: ~10 MB
├── marketplace_offers: ~10 MB
├── recycling_centers: ~5 MB
├── user_profiles: ~20 MB
├── user_points: ~50 MB
├── vouchers: ~5 MB
├── activity_logs: ~200 MB
│
└── Total: ~550 MB ✅ (Well within Supabase free tier limits)
```

---

## Scalability Considerations

### ✅ Scales Well

- Horizontal partitioning by user_id
- Geo-spatial indexing for centers
- Time-based partitioning for logs
- Archive old pickups (> 1 year)

### ⚠️ Monitor

- messages table (high insert rate)
- activity_logs table (unbounded growth)
- Images in listings (use external storage)

### 🎯 Recommendations

- Keep images in Supabase Storage, not in DB
- Archive reports and logs quarterly
- Use materialized views for reporting
- Implement caching for recycling_centers

---

**Generated:** January 2024  
**Complexity Level:** Medium  
**Status:** Production Ready ✅
