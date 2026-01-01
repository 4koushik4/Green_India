# EcoSort Smart Waste Management - Database Schema Guide

## 📋 Table of Contents

1. [Overview](#overview)
2. [Table Structures](#table-structures)
3. [Relationships](#relationships)
4. [How to Deploy](#how-to-deploy)
5. [Data Types Reference](#data-types-reference)
6. [Constraints & Validation](#constraints--validation)

---

## Overview

The EcoSort application uses **12 interconnected tables** in Supabase PostgreSQL to manage:

- 🚚 Waste Pickup Scheduling
- 📋 Environmental Issue Reporting
- 💬 User Communication & Messaging
- ♻️ Material Buyback Programs
- 🛒 Marketplace & Item Selling
- 🏭 Recycling Centers Directory
- 👤 User Profiles & Gamification
- 🎁 Points & Voucher System

---

## Table Structures

### 1. **pickups** - Schedule Waste Pickup

**Purpose:** Store waste pickup requests and track collection status

```sql
Columns:
├── id (UUID) - Primary key
├── user_id (VARCHAR) - User requesting pickup
├── worker_id (VARCHAR) - Assigned collection worker
├── name (VARCHAR) - Contact person name
├── email (VARCHAR) - Contact email
├── phone (VARCHAR) - Contact phone number
├── address (TEXT) - Pickup location
├── waste_type (VARCHAR) - Type of waste
│   └── Enum: 'e-waste', 'hazardous', 'bulk', 'other', 'biodegradable', 'recyclable'
├── pickup_date (TIMESTAMP) - Scheduled date/time
├── description (TEXT) - Additional details
├── status (VARCHAR) - Current status
│   └── Enum: 'requested', 'scheduled', 'collected', 'missed', 'cancelled'
├── created_at (TIMESTAMP) - Record creation time
└── updated_at (TIMESTAMP) - Last update time
```

**Indexes:**

- `user_id` - Find pickups by user
- `status` - Filter by status
- `pickup_date` - Schedule queries
- `worker_id` - Assign to workers

**Sample Data:**

```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "user_id": "mock-user-1",
  "name": "John Doe",
  "email": "john@example.com",
  "phone": "+1 234 567 8900",
  "address": "123 Main St, City, 12345",
  "waste_type": "e-waste",
  "pickup_date": "2024-01-20T10:00:00",
  "description": "Old computer and peripherals",
  "status": "scheduled"
}
```

---

### 2. **illegal_reports** - Report Environmental Issues

**Purpose:** Users report illegal dumping, hazardous waste, and environmental issues

```sql
Columns:
├── id (UUID) - Primary key
├── user_id (VARCHAR) - User filing report
├── title (VARCHAR) - Report title
├── description (TEXT) - Detailed description (required)
├── category (VARCHAR) - Issue type
│   └── Enum: 'illegal_dumping', 'hazardous_waste', 'blocked_drainage', 'broken_bin', 'other'
├── severity (VARCHAR) - Urgency level
│   └── Enum: 'low', 'medium', 'high', 'urgent'
├── photo_url (TEXT) - Evidence photo (base64 or URL)
├── latitude (NUMERIC) - GPS latitude
├── longitude (NUMERIC) - GPS longitude
├── address (TEXT) - Location address
├── status (VARCHAR) - Report status
│   └── Enum: 'new', 'in_progress', 'resolved', 'rejected'
├── created_at (TIMESTAMP) - Report submission time
└── updated_at (TIMESTAMP) - Last status update
```

**Indexes:**

- `user_id` - User's reports
- `status` - Track resolution
- `category` - Filter by issue type
- `severity` - Prioritize urgent cases
- `location (latitude, longitude)` - Geographic queries

**Sample Data:**

```json
{
  "id": "660e8400-e29b-41d4-a716-446655440001",
  "user_id": "mock-user-1",
  "title": "Illegal Waste Dump Site",
  "description": "Found large pile of electronic waste dumped near river",
  "category": "illegal_dumping",
  "severity": "high",
  "photo_url": "data:image/jpeg;base64,...",
  "latitude": 40.7128,
  "longitude": -74.006,
  "address": "Near Central Park, New York",
  "status": "in_progress"
}
```

---

### 3. **messages** - Chat & Communication

**Purpose:** Store messages between users and collection workers

```sql
Columns:
├── id (UUID) - Primary key
├── pickup_id (UUID) - Associated pickup (optional)
├── from_user_id (VARCHAR) - Sender user ID
├── to_user_id (VARCHAR) - Recipient user ID
├── body (TEXT) - Message content
└── created_at (TIMESTAMP) - Message timestamp
```

**Indexes:**

- `pickup_id` - Messages for specific pickup
- `from_user_id` - Sent messages
- `to_user_id` - Received messages
- `conversation (pickup_id, from_user_id, to_user_id)` - Full conversation threads

**Sample Data:**

```json
{
  "id": "770e8400-e29b-41d4-a716-446655440002",
  "pickup_id": "550e8400-e29b-41d4-a716-446655440000",
  "from_user_id": "mock-user-1",
  "to_user_id": "worker-bot",
  "body": "When can you pick up my items? I'm available after 5 PM",
  "created_at": "2024-01-15T14:30:00"
}
```

---

### 4. **buyback_orders** - Sell Recyclables

**Purpose:** Track buyback orders for recyclable materials

```sql
Columns:
├── id (UUID) - Primary key
├── user_id (VARCHAR) - Seller user ID
├── material_type (VARCHAR) - Type of material
│   └── Enum: 'plastic', 'paper', 'metal', 'glass', 'e-waste', 'other'
├── weight_kg (NUMERIC) - Weight in kilograms
├── price_quote (NUMERIC) - Quoted price in rupees
├── status (VARCHAR) - Order status
│   └── Enum: 'quote', 'confirmed', 'picked_up', 'paid', 'cancelled'
├── pickup_id (UUID) - Associated pickup (optional)
├── payout_ref (VARCHAR) - Payment reference
├── created_at (TIMESTAMP) - Order creation
└── updated_at (TIMESTAMP) - Last update
```

**Indexes:**

- `user_id` - User's orders
- `status` - Track order progress
- `material_type` - Inventory management

**Sample Data:**

```json
{
  "id": "880e8400-e29b-41d4-a716-446655440003",
  "user_id": "mock-user-1",
  "material_type": "plastic",
  "weight_kg": 5.5,
  "price_quote": 55.0,
  "status": "confirmed"
}
```

**Price Quote Formula:**

```
Plastic: ₹10/kg
Paper: ₹6/kg
Metal: ₹25/kg
Glass: ₹2/kg
E-waste: ₹40/kg
Other: ₹3/kg
```

---

### 5. **marketplace_listings** - Sell Items

**Purpose:** List pre-loved items for sale

```sql
Columns:
├── id (UUID) - Primary key
├── user_id (VARCHAR) - Seller user ID
├── title (VARCHAR) - Item title
├── category (VARCHAR) - Item category
│   └── Enum: 'electronics', 'furniture', 'books', 'clothes', 'other'
├── condition (VARCHAR) - Item condition
│   └── Enum: 'new', 'used', 'repair'
├── description (TEXT) - Item details
├── price (NUMERIC) - Asking price in rupees
├── images (TEXT[]) - Array of image URLs or base64
├── is_active (BOOLEAN) - Listing active status
├── created_at (TIMESTAMP) - Listed date
└── updated_at (TIMESTAMP) - Last modified
```

**Indexes:**

- `user_id` - Seller's listings
- `category` - Browse by type
- `condition` - Filter by condition
- `is_active` - Active listings only
- `price` - Price range queries

**Sample Data:**

```json
{
  "id": "990e8400-e29b-41d4-a716-446655440004",
  "user_id": "mock-user-1",
  "title": "Dell XPS 13 Laptop - Like New",
  "category": "electronics",
  "condition": "used",
  "description": "Excellent condition, 256GB SSD, 8GB RAM, Core i5",
  "price": 45000.0,
  "images": [
    "https://example.com/laptop1.jpg",
    "https://example.com/laptop2.jpg"
  ],
  "is_active": true
}
```

---

### 6. **marketplace_orders** - Purchase Orders

**Purpose:** Track marketplace purchase orders

```sql
Columns:
├── id (UUID) - Primary key
├── listing_id (UUID) - Referenced listing (FK)
├── buyer_id (VARCHAR) - Buyer user ID
├── seller_id (VARCHAR) - Seller user ID
├── price (NUMERIC) - Final purchase price
├── status (VARCHAR) - Order status
│   └── Enum: 'pending', 'confirmed', 'paid', 'delivered', 'cancelled'
├── created_at (TIMESTAMP) - Order date
└── updated_at (TIMESTAMP) - Last update
```

**Relationships:**

- 1 listing → many orders
- FK constraint: listing_id → marketplace_listings(id) [CASCADE]

**Sample Data:**

```json
{
  "id": "aa0e8400-e29b-41d4-a716-446655440005",
  "listing_id": "990e8400-e29b-41d4-a716-446655440004",
  "buyer_id": "mock-user-2",
  "seller_id": "mock-user-1",
  "price": 43000.0,
  "status": "confirmed"
}
```

---

### 7. **marketplace_offers** - Price Negotiation

**Purpose:** Handle buyer offers on listings

```sql
Columns:
├── id (UUID) - Primary key
├── listing_id (UUID) - Referenced listing (FK)
├── buyer_id (VARCHAR) - Offer maker ID
├── seller_id (VARCHAR) - Seller user ID
├── offer_price (NUMERIC) - Proposed price
├── status (VARCHAR) - Offer status
│   └── Enum: 'open', 'accepted', 'rejected', 'withdrawn'
├── created_at (TIMESTAMP) - Offer date
└── updated_at (TIMESTAMP) - Last update
```

**Sample Data:**

```json
{
  "id": "bb0e8400-e29b-41d4-a716-446655440006",
  "listing_id": "990e8400-e29b-41d4-a716-446655440004",
  "buyer_id": "mock-user-2",
  "seller_id": "mock-user-1",
  "offer_price": 40000.0,
  "status": "open"
}
```

---

### 8. **recycling_centers** - Facilities Directory

**Purpose:** Store information about recycling facilities

```sql
Columns:
├── id (VARCHAR) - Primary key (OSM ID)
├── name (VARCHAR) - Center name
├── address (TEXT) - Full address
├── latitude (NUMERIC) - GPS latitude
├── longitude (NUMERIC) - GPS longitude
├── amenity (VARCHAR) - Facility type
├── recycling_types (TEXT[]) - Accepted waste types
├── opening_hours (TEXT) - Operating hours
├── phone (VARCHAR) - Contact number
├── website (VARCHAR) - Website URL
├── distance (NUMERIC) - Distance in km
├── rating (NUMERIC) - Average rating (0-5)
├── operational_status (VARCHAR) - open/closed/maintenance/full
├── estimated_wait_time (INTEGER) - Wait time in minutes
├── facilities (TEXT[]) - Available facilities
├── accessibility_* (BOOLEAN) - Accessibility features
├── pricing_* - Pricing information
├── certifications (TEXT[]) - Certifications
└── last_verified (TIMESTAMP) - Last verification date
```

**Sample Data:**

```json
{
  "id": "mock-1",
  "name": "Green Recycling Hub",
  "address": "123 Eco Street, Green City, 12345",
  "latitude": 40.7128,
  "longitude": -74.006,
  "amenity": "recycling",
  "recycling_types": ["plastic", "glass", "metal", "paper"],
  "opening_hours": "Mo-Fr 08:00-18:00; Sa 09:00-16:00",
  "phone": "+1 234 567 8900",
  "rating": 4.7,
  "operational_status": "open"
}
```

---

### 9. **user_profiles** - User Information

**Purpose:** Extended user profile data beyond auth

```sql
Columns:
├── id (VARCHAR) - Primary key (Supabase auth.users.id)
├── name (VARCHAR) - Full name
├── email (VARCHAR) - Email address
├── phone (VARCHAR) - Phone number
├── avatar_url (TEXT) - Profile picture URL
├── bio (TEXT) - User bio/description
├── eco_score (NUMERIC) - Environmental impact score
├── points (NUMERIC) - Accumulated eco-points
├── waste_classified_kg (NUMERIC) - Total waste classified
├── pickups_completed (INTEGER) - Number of completed pickups
├── items_recycled (INTEGER) - Items recycled count
├── joined_date (TIMESTAMP) - Account creation date
├── last_active (TIMESTAMP) - Last login/activity
├── preferences_dark_mode (BOOLEAN) - UI preference
├── preferences_notifications (BOOLEAN) - Notification setting
├── preferences_language (VARCHAR) - Language preference (e.g., 'en', 'hi')
├── created_at (TIMESTAMP) - Record creation
└── updated_at (TIMESTAMP) - Last profile update
```

**Sample Data:**

```json
{
  "id": "mock-user-1",
  "name": "Koushik Juluri",
  "email": "koushik@example.com",
  "phone": "+91 9876543210",
  "eco_score": 850.0,
  "points": 5000.0,
  "waste_classified_kg": 125.5,
  "pickups_completed": 8,
  "joined_date": "2024-01-01T00:00:00"
}
```

---

### 10. **user_points** - Points Ledger

**Purpose:** Track all point transactions for audit trail

```sql
Columns:
├── id (UUID) - Primary key
├── user_id (VARCHAR) - User (FK)
├── points (NUMERIC) - Points awarded/deducted
├── reason (VARCHAR) - Reason for points
├── reference_id (VARCHAR) - Related transaction ID
├── reference_type (VARCHAR) - Type (pickup, report, buyback, etc.)
└── created_at (TIMESTAMP) - Transaction date
```

**Sample Reasons:**

- "Completed pickup"
- "Waste classification"
- "Environmental report"
- "Marketplace purchase"
- "Buyback order completion"

---

### 11. **vouchers** - Reward Codes

**Purpose:** Manage discount vouchers and reward codes

```sql
Columns:
├── id (UUID) - Primary key
├── user_id (VARCHAR) - Recipient user (FK)
├── code (VARCHAR) - Unique voucher code
├── discount_amount (NUMERIC) - Fixed discount in rupees
├── discount_percentage (NUMERIC) - Percentage discount
├── expiry_date (TIMESTAMP) - Expiration date
├── is_used (BOOLEAN) - Redemption status
├── used_at (TIMESTAMP) - Redemption timestamp
├── description (TEXT) - Voucher description
└── created_at (TIMESTAMP) - Issuance date
```

---

### 12. **activity_logs** - Audit Trail

**Purpose:** Track all user activities for monitoring

```sql
Columns:
├── id (UUID) - Primary key
├── user_id (VARCHAR) - Actor user ID
├── action (VARCHAR) - Action performed
├── resource_type (VARCHAR) - Affected resource type
├── resource_id (VARCHAR) - Affected resource ID
├── description (TEXT) - Action details
├── ip_address (VARCHAR) - Source IP
├── user_agent (TEXT) - Browser/client info
└── created_at (TIMESTAMP) - Action timestamp
```

---

## Relationships

```
User Profiles (1) ──── (Many) Pickups
                   ──── (Many) Reports
                   ──── (Many) Buyback Orders
                   ──── (Many) Marketplace Listings
                   ──── (Many) User Points
                   ──── (Many) Vouchers

Pickups (1) ──── (Many) Messages
        ──── (1) Buyback Order

Marketplace Listings (1) ──── (Many) Orders
                          ──── (Many) Offers

Buyers/Sellers ──── Marketplace Orders
                ──── Marketplace Offers
```

---

## How to Deploy

### Step 1: Access Supabase SQL Editor

1. Log in to [Supabase Dashboard](https://supabase.com)
2. Select your project
3. Go to **SQL Editor** → **New Query**

### Step 2: Run the Schema SQL

1. Copy the entire content of `SUPABASE_SCHEMA.sql`
2. Paste into the SQL Editor
3. Click **Run** button
4. Wait for successful completion

### Step 3: Verify Tables

```sql
-- Check all tables were created
SELECT * FROM information_schema.tables
WHERE table_schema = 'public';
```

### Step 4: Verify Row Level Security

```sql
-- Check RLS policies
SELECT * FROM pg_policies
WHERE schemaname = 'public';
```

### Step 5: Test Insert

```sql
-- Test inserting a user profile
INSERT INTO user_profiles (id, name, email)
VALUES ('test-user', 'Test User', 'test@example.com');

-- Verify
SELECT * FROM user_profiles WHERE id = 'test-user';
```

---

## Data Types Reference

| Type                     | Description                 | Example                                  |
| ------------------------ | --------------------------- | ---------------------------------------- |
| UUID                     | Unique 36-char identifier   | `550e8400-e29b-41d4-a716-446655440000`   |
| VARCHAR(n)               | Text with max length        | `'scheduled'`, `'plastic'`               |
| TEXT                     | Unlimited text              | Long descriptions, JSON                  |
| NUMERIC(a,b)             | Decimal numbers             | `150.50` (weight, price)                 |
| INTEGER                  | Whole numbers               | `5`, `100`                               |
| BOOLEAN                  | True/False                  | `TRUE`, `FALSE`                          |
| TIMESTAMP WITH TIME ZONE | Date and time with timezone | `2024-01-15 14:30:00+00`                 |
| TEXT[]                   | Array of text               | `['plastic', 'glass', 'metal']`          |
| JSONB                    | JSON data structure         | `{"type": "electronics", "value": 5000}` |

---

## Constraints & Validation

### Check Constraints

```sql
-- Waste type validation
CONSTRAINT valid_waste_type CHECK (
  waste_type IN ('e-waste', 'hazardous', 'bulk', 'other', 'biodegradable', 'recyclable')
)

-- Status validation
CONSTRAINT valid_status CHECK (
  status IN ('requested', 'scheduled', 'collected', 'missed', 'cancelled')
)

-- Price validation
CONSTRAINT positive_price CHECK (price > 0)
CONSTRAINT positive_weight CHECK (weight_kg > 0)
```

### Foreign Key Constraints

```sql
-- Buyback order references pickup
ALTER TABLE buyback_orders
ADD CONSTRAINT fk_buyback_pickup
FOREIGN KEY (pickup_id) REFERENCES pickups(id);

-- Marketplace order references listing
ALTER TABLE marketplace_orders
ADD CONSTRAINT fk_order_listing
FOREIGN KEY (listing_id) REFERENCES marketplace_listings(id);
```

### Unique Constraints

```sql
-- Unique voucher codes
ALTER TABLE vouchers ADD UNIQUE(code);

-- Unique email in profiles
ALTER TABLE user_profiles ADD UNIQUE(email);
```

---

## Row Level Security (RLS)

All tables have RLS enabled with the following policies:

### pickups

- ✅ Users can view their own pickups
- ✅ Users can insert their own pickups
- ✅ Users can update their own pickups

### illegal_reports

- ✅ Users can view their own reports
- ✅ Admins can view all reports
- ✅ Users can insert reports

### messages

- ✅ Users can only view messages they sent or received
- ✅ Authenticated users can see all messages

### marketplace_listings

- ✅ Anyone can view active listings
- ✅ Users can only modify their own listings

### user_profiles

- ✅ Users can only view and update their own profile

---

## Common Queries

### Find user's recent pickups

```sql
SELECT * FROM pickups
WHERE user_id = 'user-id'
ORDER BY created_at DESC
LIMIT 10;
```

### Get pending reports

```sql
SELECT * FROM illegal_reports
WHERE status = 'new'
ORDER BY severity DESC, created_at ASC;
```

### Calculate user points

```sql
SELECT user_id, SUM(points) as total_points
FROM user_points
GROUP BY user_id;
```

### Find nearby recycling centers

```sql
SELECT id, name, address,
       SQRT(POWER(latitude - 40.7128, 2) + POWER(longitude - (-74.006), 2)) as distance
FROM recycling_centers
WHERE operational_status = 'open'
ORDER BY distance
LIMIT 10;
```

### Get active marketplace listings

```sql
SELECT * FROM marketplace_listings
WHERE is_active = TRUE
AND category = 'electronics'
ORDER BY created_at DESC;
```

---

## Support & Troubleshooting

### Issue: "Row level security" errors

**Solution:** Ensure you're authenticated with Supabase. Use the authenticated user's ID.

### Issue: Foreign key constraint violation

**Solution:** Ensure referenced records exist before inserting. E.g., create user profile before inserting points.

### Issue: Duplicate key value violates unique constraint

**Solution:** Check for duplicate emails, codes, or IDs before insertion.

### Issue: Column type mismatch

**Solution:** Verify data types match table schema. Convert string IDs to VARCHAR, numeric values to NUMERIC, etc.

---

**Created:** January 2024  
**Version:** 1.0  
**Status:** Production Ready ✅
