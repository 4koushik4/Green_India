# 🚀 Quick Start: Supabase SQL Setup

## Step 1: Copy the SQL Schema

Copy the **entire content** from `SUPABASE_SCHEMA.sql` file

## Step 2: Open Supabase SQL Editor

1. Go to [Supabase Dashboard](https://supabase.com)
2. Login to your project
3. Click **SQL Editor** in the left sidebar
4. Click **New Query** button

## Step 3: Paste & Run

1. Paste the SQL code into the editor
2. Click the **RUN** button (▶️)
3. Wait for the green success message

```
✅ Success! 12 tables created
```

---

## ✅ What Gets Created

| #   | Table Name             | Purpose                       |
| --- | ---------------------- | ----------------------------- |
| 1   | `pickups`              | Waste pickup scheduling       |
| 2   | `illegal_reports`      | Environmental issue reporting |
| 3   | `messages`             | User-to-worker communication  |
| 4   | `buyback_orders`       | Recyclable material buyback   |
| 5   | `marketplace_listings` | Item listings for sale        |
| 6   | `marketplace_orders`   | Purchase orders               |
| 7   | `marketplace_offers`   | Price negotiation offers      |
| 8   | `recycling_centers`    | Facilities directory          |
| 9   | `user_profiles`        | User information              |
| 10  | `user_points`          | Points transaction ledger     |
| 11  | `vouchers`             | Discount codes                |
| 12  | `activity_logs`        | Audit trail                   |

---

## 📊 Table Statistics

### pickups

- **Records Expected:** ~100-1000 per month
- **Key Fields:** user_id, status, pickup_date
- **Growth:** High volume during peak seasons

### illegal_reports

- **Records Expected:** ~50-200 per month
- **Key Fields:** status, category, severity
- **Priority:** Urgent reports handled first

### messages

- **Records Expected:** ~1000+ per month
- **Key Fields:** pickup_id, from_user_id, created_at
- **Type:** High-frequency, time-series data

### marketplace_listings

- **Records Expected:** ~500-2000 total
- **Key Fields:** user_id, category, is_active
- **Growth:** Depends on user engagement

### recycling_centers

- **Records Expected:** ~100-500 total
- **Key Fields:** location (latitude, longitude)
- **Update Frequency:** Monthly verification

---

## 🔑 Key Indexes Created

All tables have optimized indexes for common queries:

```
pickups:
  ✅ user_id         - Find user's pickups
  ✅ status          - Filter by status
  ✅ pickup_date     - Schedule queries
  ✅ worker_id       - Assign to workers

illegal_reports:
  ✅ user_id         - User's reports
  ✅ status          - Track progress
  ✅ category        - Group by type
  ✅ severity        - Prioritization
  ✅ location        - Geographic search

messages:
  ✅ pickup_id       - Conversation threads
  ✅ from_user_id    - Sent messages
  ✅ to_user_id      - Received messages
  ✅ conversation    - Full threads

marketplace_listings:
  ✅ user_id         - Seller's items
  ✅ category        - Browse by type
  ✅ is_active       - Active items only
  ✅ price           - Price range queries

recycling_centers:
  ✅ location        - Geographic queries
  ✅ operational_status - Find open centers
```

---

## 🔐 Security: Row Level Security (RLS)

All tables have RLS enabled:

### ✅ pickups

- Users see only their own pickups
- Workers can see assigned pickups

### ✅ illegal_reports

- Users see only their own reports
- Admins see all reports

### ✅ messages

- Users see only their messages (sent/received)

### ✅ marketplace_listings

- Everyone sees active listings
- Users edit only their own

### ✅ user_profiles

- Users see and edit only their own profile

---

## 📱 Data Entry Examples

### Create a Pickup Request

```sql
INSERT INTO pickups (
  user_id, name, email, phone, address,
  waste_type, pickup_date, description, status
)
VALUES (
  'user-123',
  'John Doe',
  'john@example.com',
  '+91 9876543210',
  '123 Main Street, City Name',
  'e-waste',
  '2024-02-15 10:00:00',
  'Old computer and monitor',
  'scheduled'
);
```

### Report an Environmental Issue

```sql
INSERT INTO illegal_reports (
  user_id, title, description, category, severity,
  latitude, longitude, address, status
)
VALUES (
  'user-123',
  'Illegal Dump Site',
  'Found large pile of waste near river',
  'illegal_dumping',
  'high',
  28.7041,
  77.1025,
  'Near Yamuna River, Delhi',
  'new'
);
```

### Create Marketplace Listing

```sql
INSERT INTO marketplace_listings (
  user_id, title, category, condition,
  description, price, is_active
)
VALUES (
  'user-123',
  'Dell Laptop - Excellent Condition',
  'electronics',
  'used',
  'Core i5, 8GB RAM, 256GB SSD - No damage',
  35000.00,
  true
);
```

### Create Buyback Order

```sql
INSERT INTO buyback_orders (
  user_id, material_type, weight_kg, price_quote, status
)
VALUES (
  'user-123',
  'plastic',
  5.5,
  55.00,
  'confirmed'
);
```

---

## 🔍 Useful Queries

### See all user's pickups

```sql
SELECT id, waste_type, pickup_date, status
FROM pickups
WHERE user_id = 'user-123'
ORDER BY created_at DESC;
```

### Get pending environmental reports

```sql
SELECT id, title, category, severity, status
FROM illegal_reports
WHERE status IN ('new', 'in_progress')
ORDER BY severity DESC;
```

### Find active marketplace listings

```sql
SELECT id, title, price, category
FROM marketplace_listings
WHERE is_active = TRUE
ORDER BY created_at DESC;
```

### Search nearby recycling centers

```sql
SELECT name, address,
       ROUND(SQRT(POWER(latitude - 28.7041, 2) +
                  POWER(longitude - 77.1025, 2))::numeric, 2) as distance_degrees
FROM recycling_centers
WHERE operational_status = 'open'
ORDER BY distance_degrees ASC
LIMIT 10;
```

### Get user points summary

```sql
SELECT
  user_id,
  SUM(CASE WHEN points > 0 THEN points ELSE 0 END) as points_earned,
  SUM(CASE WHEN points < 0 THEN points ELSE 0 END) as points_used,
  SUM(points) as total_points
FROM user_points
GROUP BY user_id
ORDER BY total_points DESC;
```

### Check active vouchers for user

```sql
SELECT code, discount_amount, discount_percentage, expiry_date
FROM vouchers
WHERE user_id = 'user-123'
  AND is_used = FALSE
  AND expiry_date > NOW();
```

---

## 🚨 Troubleshooting

### Error: "syntax error at or near public"

**Solution:** Copy the entire SQL file, don't skip lines

### Error: "relation already exists"

**Solution:** Tables already created. Run verification query:

```sql
SELECT COUNT(*) FROM information_schema.tables
WHERE table_schema = 'public' AND table_name IN (
  'pickups', 'illegal_reports', 'messages', 'buyback_orders',
  'marketplace_listings', 'marketplace_orders', 'marketplace_offers',
  'recycling_centers', 'user_profiles', 'user_points', 'vouchers', 'activity_logs'
);
```

Should return: `12` (if all tables exist)

### Error: "permission denied for schema public"

**Solution:** Ensure you have sufficient permissions in Supabase:

1. Go to **Database** → **Roles**
2. Verify your role has create permissions

### RLS Policy Errors

**Solution:** Make sure to authenticate first:

```javascript
// In your app
const { data, error } = await supabase.from("pickups").select("*");
// Will work for authenticated users only
```

---

## 📈 Database Optimization Tips

### 1. Regular Backups

```sql
-- Supabase backs up automatically, but you can export:
-- Dashboard → Database → Backups → Download
```

### 2. Monitor Performance

```sql
-- Check slow queries
SELECT * FROM pg_stat_statements
ORDER BY mean_exec_time DESC
LIMIT 10;
```

### 3. Archive Old Data

```sql
-- Move pickups older than 1 year to archive
INSERT INTO pickups_archive
SELECT * FROM pickups
WHERE created_at < NOW() - INTERVAL '1 year';

DELETE FROM pickups
WHERE created_at < NOW() - INTERVAL '1 year';
```

### 4. Update Statistics

```sql
-- Keep query planner updated
ANALYZE pickups;
ANALYZE illegal_reports;
ANALYZE messages;
```

---

## 🎯 Next Steps

1. ✅ Run the SQL schema
2. ✅ Verify all 12 tables created
3. ✅ Add sample data (optional)
4. ✅ Connect from your React app using Supabase client
5. ✅ Enable RLS policies for security
6. ✅ Test CRUD operations

---

## 📚 Connection String

For backend services, use:

```
postgresql://[user]:[password]@[host]:[port]/[database]
```

Get from Supabase Dashboard:

1. Click **Settings** → **Database** → **Connection String**
2. Copy the PostgreSQL URI
3. Use in your backend `.env` file

---

## ✨ You're All Set!

Your EcoSort database is now ready for:

- 🚚 Waste pickups
- 📋 Environmental reports
- 💬 User messaging
- ♻️ Buyback programs
- 🛒 Marketplace
- 🏭 Recycling centers
- 👤 User profiles
- 🎁 Gamification

**Happy coding! 🚀**
