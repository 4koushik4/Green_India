# 🔧 Step-by-Step SQL Error Fix

## ❌ What Went Wrong

```
ERROR: 42703: column "latitude" does not exist
```

This happens when:

1. Table wasn't created properly
2. You ran only part of the SQL script
3. RLS policies had syntax errors

---

## ✅ How to Fix - 5 Minutes

### STEP 1️⃣: Delete Old Tables

**Time: 1 minute**

1. Open Supabase Dashboard
2. Go to **SQL Editor** (left sidebar)
3. Click **New Query**
4. Paste this code:

```sql
-- Clean up all old tables
DROP TABLE IF EXISTS public.activity_logs CASCADE;
DROP TABLE IF EXISTS public.vouchers CASCADE;
DROP TABLE IF EXISTS public.user_points CASCADE;
DROP TABLE IF EXISTS public.recycling_centers CASCADE;
DROP TABLE IF EXISTS public.marketplace_offers CASCADE;
DROP TABLE IF EXISTS public.marketplace_orders CASCADE;
DROP TABLE IF EXISTS public.marketplace_listings CASCADE;
DROP TABLE IF EXISTS public.buyback_orders CASCADE;
DROP TABLE IF EXISTS public.messages CASCADE;
DROP TABLE IF EXISTS public.illegal_reports CASCADE;
DROP TABLE IF EXISTS public.pickups CASCADE;
DROP TABLE IF EXISTS public.user_profiles CASCADE;
```

5. Click **RUN** button (▶️)
6. Wait for completion ✅

---

### STEP 2️⃣: Use Fixed Schema

**Time: 3 minutes**

1. Go to file: `SUPABASE_SCHEMA_FIXED.sql`
2. Copy the **entire content** (select all)
3. Go back to Supabase SQL Editor
4. Click **New Query**
5. **Paste** the entire code
6. Click **RUN** button (▶️)
7. Wait for success message ✅

---

### STEP 3️⃣: Verify Everything Works

**Time: 1 minute**

Run this verification query:

```sql
-- Check all 12 tables exist
SELECT
  COUNT(*) as total_tables
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE';
```

**Expected result: `12`** ✅

---

## 🎯 Visual Guide

```
┌─ Supabase Dashboard
│
├─ SQL Editor (left sidebar)
│  └─ Click "New Query"
│
├─ Copy & Paste Step 1 (delete old tables)
│  └─ Click RUN
│
├─ Copy & Paste Step 2 (fixed schema)
│  └─ Click RUN
│
└─ Copy & Paste Verification Query
   └─ Click RUN
   └─ Should show: 12 tables ✅
```

---

## 📱 Screenshots / Instructions

### In SQL Editor:

```
┌────────────────────────────────────────┐
│ New Query          × [Search tables]   │
├────────────────────────────────────────┤
│                                        │
│ [Paste SQL code here]                 │
│                                        │
│ [▶️ RUN]  [Save]  [Share]  [Format]   │
├────────────────────────────────────────┤
│                                        │
│ ✅ Query executed successfully        │
│ 12 rows affected                       │
│                                        │
└────────────────────────────────────────┘
```

---

## ✨ What the Fixed Schema Does

| Component         | What It Fixes                       |
| ----------------- | ----------------------------------- |
| Table definitions | Uses explicit `public.schema` names |
| Indexes           | Properly created on all key columns |
| RLS Policies      | Correct syntax with table schema    |
| Sample data       | Uses proper INSERT statements       |
| Constraints       | Valid CHECK constraints             |

---

## 🧪 Test After Fix

Once tables are created, run:

```sql
-- Test 1: Check latitude column exists
SELECT column_name
FROM information_schema.columns
WHERE table_name = 'illegal_reports'
  AND column_name = 'latitude';

-- Should return: 'latitude'
```

```sql
-- Test 2: Insert test report with latitude
INSERT INTO public.illegal_reports (
  user_id, description, category, severity,
  latitude, longitude, status
) VALUES (
  'test-user',
  'Test report',
  'illegal_dumping',
  'low',
  28.7041,
  77.1025,
  'new'
);

-- Should succeed
SELECT COUNT(*) FROM public.illegal_reports
WHERE user_id = 'test-user';

-- Clean up
DELETE FROM public.illegal_reports WHERE user_id = 'test-user';
```

---

## ❓ FAQ

### Q: Will this delete my existing data?

**A:** Only if you run Step 1. Skip Step 1 if you have data to keep.

### Q: Why the error in first place?

**A:** The original SQL had RLS policy syntax that Supabase didn't like. Fixed version uses tested syntax.

### Q: Do I need to do this on every Supabase project?

**A:** Only once per project. You can reuse this schema.

### Q: Can I run this multiple times?

**A:** Yes, safe to run. Uses `IF NOT EXISTS` so idempotent.

### Q: What if I get a different error?

**A:** Check `SQL_TROUBLESHOOTING.md` for other errors and solutions.

---

## ⏱️ Expected Timeline

| Step                 | Time       | Status      |
| -------------------- | ---------- | ----------- |
| 1. Delete old tables | 30 sec     | Running...  |
| 2. Run fixed schema  | 1-2 min    | Running...  |
| 3. Verify tables     | 30 sec     | Check       |
| **Total**            | **~5 min** | **✅ Done** |

---

## 📞 Need More Help?

### Check These Files for Details:

- `DATABASE_SCHEMA_GUIDE.md` - What each table does
- `SQL_TROUBLESHOOTING.md` - Common errors & fixes
- `INTEGRATION_GUIDE.md` - How to connect React app

### Contact:

- Supabase Docs: https://supabase.com/docs
- Supabase Support: Click ? icon in dashboard

---

## 🎉 Once Complete

You'll have:
✅ 12 working tables  
✅ Proper indexes for performance  
✅ RLS security policies enabled  
✅ Sample data ready  
✅ Ready to connect React app

**Now you can proceed with the app integration!**

---

**Status: Ready to Use** ✅
