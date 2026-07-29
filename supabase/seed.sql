-- =============================================================================
-- Cleanzy — seed data (MVP, production-safe)
-- File: supabase/seed.sql
-- =============================================================================
-- Reference/catalog data only. Runs on a FRESH Supabase project with NO
-- auth.users records required — there are no inserts into any table that
-- depends on auth.users.
--
-- User-related data (profiles, addresses, orders, order_items,
-- order_status_events, order_ratings, notifications, activity_logs) is
-- intentionally NOT seeded here. It is created at runtime through Supabase Auth
-- (profiles are provisioned by the handle_new_user trigger) and the app's
-- business-logic Edge Functions / RPCs.
--
-- Conventions:
--   * Deterministic UUIDs (no gen_random_uuid()), so ids are stable across
--     environments and can be referenced by later data/config.
--   * Prices are in EGP.
--   * Runs with elevated privileges (supabase db reset / psql as postgres),
--     which bypasses RLS.
--
-- UUID blocks (first segment = entity type):
--   categories   a1000000..    services      a2000000..
--   bag_options  a3000000..    special_items a4000000..
--   promo_codes  a5000000..    banners       a6000000..
-- =============================================================================


-- =============================================================================
-- 1. App settings  (generic key/value; jsonb values)
-- =============================================================================
insert into public.app_settings (key, value, description) values
  ('currency',      '"EGP"'::jsonb,                    'ISO currency code used across the app'),
  ('shipping_fee',  '30'::jsonb,                       'Flat delivery fee in EGP'),
  ('tax_rate',      '0.14'::jsonb,                     'VAT rate applied to (subtotal + shipping); Egypt standard VAT 14%'),
  ('business_name', '"Cleanzy"'::jsonb,                'Public business name'),
  ('support_phone', '"+20 100 123 4567"'::jsonb,       'Customer support phone'),
  ('support_email', '"support@cleanzy.example"'::jsonb, 'Customer support email');

-- =============================================================================
-- 2. Service categories
-- =============================================================================
insert into public.service_categories (id, slug, name, sort_order, is_active) values
  ('a1000000-0000-4000-8000-000000000001', 'laundry',      'Laundry',      1, true),
  ('a1000000-0000-4000-8000-000000000002', 'dry-cleaning', 'Dry Cleaning', 2, true),
  ('a1000000-0000-4000-8000-000000000003', 'ironing',      'Ironing',      3, true),
  ('a1000000-0000-4000-8000-000000000004', 'home-care',    'Home Care',    4, true);
-- Note: 'home-care' is seeded for future services (e.g. carpet/curtain
-- cleaning). The current Flutter app uses the four services below only.

-- =============================================================================
-- 3. Services  (slugs match the Flutter app's catalog exactly)
-- =============================================================================
insert into public.services (id, slug, category_id, icon_key, title, subtitle, is_active, sort_order) values
  ('a2000000-0000-4000-8000-000000000001', 'wash-and-iron', 'a1000000-0000-4000-8000-000000000001', 'wash_and_iron', 'Wash & Iron',  'Cleaned & Pressed',  true, 1),
  ('a2000000-0000-4000-8000-000000000002', 'iron-only',     'a1000000-0000-4000-8000-000000000003', 'iron_only',     'Iron Only',    'Crisp finishing',    true, 2),
  ('a2000000-0000-4000-8000-000000000003', 'dry-clean',     'a1000000-0000-4000-8000-000000000002', 'dry_clean',     'Dry Clean',    'Professional care',  true, 3),
  ('a2000000-0000-4000-8000-000000000004', 'special-care',  'a1000000-0000-4000-8000-000000000001', 'special_care',  'Special Care', 'Delicate fabrics',   true, 4);

-- =============================================================================
-- 4. Bag options  (realistic EGP pricing)
-- =============================================================================
insert into public.bag_options (id, slug, title, subtitle, price, is_most_popular, is_active, sort_order) values
  ('a3000000-0000-4000-8000-000000000001', 'small',  'Small Bag',  '5 - 8 Items Included',   120.00, false, true, 1),
  ('a3000000-0000-4000-8000-000000000002', 'medium', 'Medium Bag', '10 - 15 Items Included', 200.00, true,  true, 2),
  ('a3000000-0000-4000-8000-000000000003', 'large',  'Large Bag',  '20+ Items Included',     300.00, false, true, 3);

-- =============================================================================
-- 5. Special items  (realistic EGP pricing)
-- =============================================================================
insert into public.special_items (id, slug, name, price, is_active, sort_order) values
  ('a4000000-0000-4000-8000-000000000001', 'blanket', 'Blanket',  60.00, true, 1),
  ('a4000000-0000-4000-8000-000000000002', 'carpet',  'Carpet',  120.00, true, 2),
  ('a4000000-0000-4000-8000-000000000003', 'curtain', 'Curtain',  50.00, true, 3),
  ('a4000000-0000-4000-8000-000000000004', 'pillow',  'Pillow',   30.00, true, 4),
  ('a4000000-0000-4000-8000-000000000005', 'shoes',   'Shoes',    45.00, true, 5),
  ('a4000000-0000-4000-8000-000000000006', 'suit',    'Suit',     90.00, true, 6),
  ('a4000000-0000-4000-8000-000000000007', 'dress',   'Dress',    70.00, true, 7),
  ('a4000000-0000-4000-8000-000000000008', 'bulky',   'Bulky items', 100.00, true, 8);
-- 'bulky' retained from the app's original catalog; 'pillow/shoes/suit/dress'
-- added per the requested MVP item set.

-- =============================================================================
-- 6. Promo codes  (validity windows + limits)
-- =============================================================================
insert into public.promo_codes
  (id, code, discount_type, discount_value, valid_from, valid_to, usage_limit, per_user_limit, min_order_value, is_active) values
  ('a5000000-0000-4000-8000-000000000001', 'WELCOME10',    'percent', 10.00, '2026-01-01 00:00:00+00', '2026-12-31 23:59:59+00', 1000, 1,   100.00, true),
  ('a5000000-0000-4000-8000-000000000002', 'SAVE20',       'flat',    20.00, '2026-01-01 00:00:00+00', '2026-12-31 23:59:59+00', null, 5,   null,   true),
  ('a5000000-0000-4000-8000-000000000003', 'FREEDELIVERY', 'flat',    30.00, '2026-06-01 00:00:00+00', '2026-09-30 23:59:59+00', 500,  1,   150.00, true),
  ('a5000000-0000-4000-8000-000000000004', 'SUMMER15',     'percent', 15.00, '2026-06-01 00:00:00+00', '2026-09-30 23:59:59+00', null, 3,   200.00, true);
-- FREEDELIVERY is modelled as a flat 30 EGP discount equal to the shipping fee.

-- =============================================================================
-- 7. Home banners  (image_path = storage object path only, never a URL)
-- =============================================================================
insert into public.banners
  (id, title, subtitle, image_path, action_type, action_target, is_active, sort_order, starts_at, ends_at) values
  ('a6000000-0000-4000-8000-000000000001', 'Welcome to Cleanzy',        'Fresh laundry, zero hassle',        'banners/welcome.jpg',       'none',  null,                           true, 1, null,                     null),
  ('a6000000-0000-4000-8000-000000000002', 'Summer Offer — 15% Off',    'Use code SUMMER15 at checkout',     'banners/summer_offer.jpg',  'promo', 'SUMMER15',                     true, 2, '2026-06-01 00:00:00+00', '2026-09-30 23:59:59+00'),
  ('a6000000-0000-4000-8000-000000000003', 'Free Delivery',             'On orders over 150 EGP',            'banners/free_delivery.jpg', 'promo', 'FREEDELIVERY',                 true, 3, '2026-06-01 00:00:00+00', '2026-09-30 23:59:59+00'),
  ('a6000000-0000-4000-8000-000000000004', 'Professional Dry Cleaning', 'Delicate care for your finest',     'banners/dry_clean.jpg',     'url',   'cleanzy://services/dry-clean', true, 4, null,                     null),
  ('a6000000-0000-4000-8000-000000000005', 'Refer a Friend',            'Share Cleanzy and both save',       'banners/refer_friend.jpg',  'url',   'cleanzy://referral',           true, 5, null,                     null);

-- =============================================================================
-- End of seed
-- =============================================================================
