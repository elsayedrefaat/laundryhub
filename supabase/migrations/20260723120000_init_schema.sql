-- =============================================================================
-- Cleanzy — Phase 1 database schema
-- Migration: init_schema
-- =============================================================================
-- Scope of THIS migration (per approved plan):
--   * PostgreSQL enum types
--   * Tables
--   * Constraints (PK, CHECK, UNIQUE)
--   * Foreign keys
--   * Indexes
--
-- Intentionally NOT in this migration (later phases):
--   * RLS policies
--   * Storage buckets
--   * Triggers (incl. updated_at maintenance & auth.users -> profiles provisioning)
--   * Edge Functions / RPCs
--   * Seed data
--
-- Conventions:
--   * snake_case, plural tables; PK is always `id` (uuid, gen_random_uuid()),
--     except `profiles.id` which equals auth.users.id.
--   * money is numeric(10,2); timestamps are timestamptz (UTC).
--   * catalog is resolved by a stable, unique `slug`.
--   * image columns store a bucket-relative STORAGE PATH only (never a URL).
-- =============================================================================

-- =============================================================================
-- 1. ENUM TYPES
-- =============================================================================

create type user_role as enum (
  'customer',
  'employee',
  'admin',
  'super_admin'
);

create type order_status as enum (
  'pending',
  'confirmed',
  'pickup_scheduled',
  'picked_up',
  'in_progress',
  'out_for_delivery',
  'delivered',
  'cancelled'
);

create type slot_period as enum (
  'morning',
  'afternoon'
);

create type order_item_kind as enum (
  'service',
  'bag',
  'special_item'
);

create type promo_discount_type as enum (
  'flat',
  'percent'
);

create type notification_target_type as enum (
  'order',
  'promo',
  'banner',
  'none'
);

create type banner_action_type as enum (
  'order',
  'promo',
  'url',
  'none'
);

-- =============================================================================
-- 2. profiles  (1:1 with auth.users; carries role + profile + preferences)
-- =============================================================================

create table profiles (
  id                    uuid        primary key references auth.users (id) on delete cascade,
  role                  user_role   not null default 'customer',
  full_name             text,
  email                 text,
  phone                 text,
  phone_verified        boolean     not null default false,
  avatar_path           text,       -- storage object path in `avatars` bucket (not a URL)
  notifications_enabled boolean     not null default true,
  language              text        not null default 'en',
  two_factor_enabled    boolean     not null default false,
  is_active             boolean     not null default true,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now()
);

create index idx_profiles_role on profiles (role);
create index idx_profiles_email on profiles (email);
create index idx_profiles_active on profiles (id) where is_active;

-- =============================================================================
-- 3. app_settings  (generic, extensible key/value config)
-- =============================================================================

create table app_settings (
  key         text        primary key,
  value       jsonb       not null,
  description text,
  updated_by  uuid        references profiles (id) on delete set null,
  updated_at  timestamptz not null default now()
);

-- =============================================================================
-- 4. CATALOG: service_categories -> services, bag_options, special_items
-- =============================================================================

create table service_categories (
  id         uuid        primary key default gen_random_uuid(),
  slug       text        not null unique,
  name       text        not null,
  sort_order integer     not null default 0,
  is_active  boolean     not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index idx_service_categories_active on service_categories (is_active, sort_order);

create table services (
  id          uuid        primary key default gen_random_uuid(),
  slug        text        not null unique,
  category_id uuid        references service_categories (id) on delete set null,
  icon_key    text,
  title       text        not null,
  subtitle    text,
  is_active   boolean     not null default true,
  sort_order  integer     not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create index idx_services_category on services (category_id);
create index idx_services_active on services (is_active, sort_order);

create table bag_options (
  id              uuid          primary key default gen_random_uuid(),
  slug            text          not null unique,
  title           text          not null,
  subtitle        text,
  price           numeric(10,2) not null check (price >= 0),
  is_most_popular boolean       not null default false,
  is_active       boolean       not null default true,
  sort_order      integer       not null default 0,
  created_at      timestamptz   not null default now(),
  updated_at      timestamptz   not null default now()
);

create index idx_bag_options_active on bag_options (is_active, sort_order);

create table special_items (
  id         uuid          primary key default gen_random_uuid(),
  slug       text          not null unique,
  name       text          not null,
  price      numeric(10,2) not null check (price >= 0),
  is_active  boolean       not null default true,
  sort_order integer       not null default 0,
  created_at timestamptz   not null default now(),
  updated_at timestamptz   not null default now()
);

create index idx_special_items_active on special_items (is_active, sort_order);

-- =============================================================================
-- 5. addresses
-- =============================================================================

create table addresses (
  id             uuid        primary key default gen_random_uuid(),
  user_id        uuid        not null references profiles (id) on delete cascade,
  label          text        not null,
  street_address text        not null,
  city           text        not null,
  is_default     boolean     not null default false,
  deleted_at     timestamptz,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);

create index idx_addresses_user on addresses (user_id);

-- At most one active (non-deleted) default address per user.
create unique index uq_addresses_one_default_per_user
  on addresses (user_id)
  where is_default and deleted_at is null;

-- =============================================================================
-- 6. promo_codes
-- =============================================================================

create table promo_codes (
  id              uuid                primary key default gen_random_uuid(),
  code            text                not null,
  discount_type   promo_discount_type not null,
  discount_value  numeric(10,2)       not null check (discount_value >= 0),
  valid_from      timestamptz,
  valid_to        timestamptz,
  usage_limit     integer             check (usage_limit >= 0),
  per_user_limit  integer             check (per_user_limit >= 0),
  min_order_value numeric(10,2)       check (min_order_value >= 0),
  is_active       boolean             not null default true,
  created_at      timestamptz         not null default now(),
  updated_at      timestamptz         not null default now(),
  constraint chk_promo_valid_window
    check (valid_from is null or valid_to is null or valid_to > valid_from)
);

-- Case-insensitive uniqueness of the code.
create unique index uq_promo_codes_code on promo_codes (lower(code));
create index idx_promo_codes_active on promo_codes (is_active);

-- =============================================================================
-- 7. ORDERS: orders -> order_items, order_status_events, order_ratings
-- =============================================================================

create table orders (
  id                   uuid          primary key default gen_random_uuid(),
  order_number         text          not null unique,
  user_id              uuid          not null references profiles (id) on delete restrict,
  status               order_status  not null default 'pending',
  pickup_address_id    uuid          references addresses (id) on delete restrict,
  delivery_address_id  uuid          references addresses (id) on delete restrict,
  pickup_date          date          not null,
  pickup_period        slot_period   not null,
  delivery_date        date          not null,
  delivery_period      slot_period   not null,
  subtotal             numeric(10,2) not null check (subtotal >= 0),
  shipping_fee         numeric(10,2) not null default 0 check (shipping_fee >= 0),
  tax_amount           numeric(10,2) not null default 0 check (tax_amount >= 0),
  promo_code_id        uuid          references promo_codes (id) on delete set null,
  discount_amount      numeric(10,2) not null default 0 check (discount_amount >= 0),
  total                numeric(10,2) not null check (total >= 0),
  currency             text          not null,
  carrier_label        text,
  eta_label            text,
  assigned_employee_id uuid          references profiles (id) on delete set null,
  completed_at         timestamptz,
  created_at           timestamptz   not null default now(),
  updated_at           timestamptz   not null default now(),
  constraint chk_orders_delivery_after_pickup
    check (delivery_date > pickup_date)
);

create index idx_orders_user on orders (user_id);
create index idx_orders_status on orders (status);
create index idx_orders_assigned_employee on orders (assigned_employee_id);
create index idx_orders_user_status_created on orders (user_id, status, created_at);

create table order_items (
  id           uuid            primary key default gen_random_uuid(),
  order_id     uuid            not null references orders (id) on delete cascade,
  kind         order_item_kind not null,
  catalog_slug text            not null,
  label        text            not null,   -- snapshot label at time of order
  unit_price   numeric(10,2)   not null check (unit_price >= 0),
  quantity     integer         not null default 1 check (quantity > 0),
  line_total   numeric(10,2)   not null check (line_total >= 0),
  created_at   timestamptz     not null default now()
);

create index idx_order_items_order on order_items (order_id);

create table order_status_events (
  id         uuid         primary key default gen_random_uuid(),
  order_id   uuid         not null references orders (id) on delete cascade,
  status     order_status not null,
  note       text,
  created_by uuid         references profiles (id) on delete set null,
  created_at timestamptz  not null default now()
);

create index idx_order_status_events_order on order_status_events (order_id, created_at);

create table order_ratings (
  id         uuid        primary key default gen_random_uuid(),
  order_id   uuid        not null unique references orders (id) on delete cascade,
  user_id    uuid        not null references profiles (id) on delete cascade,
  stars      integer     not null check (stars between 1 and 5),
  comment    text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index idx_order_ratings_user on order_ratings (user_id);

-- =============================================================================
-- 8. ENGAGEMENT: notifications, banners, device_tokens
-- =============================================================================

create table notifications (
  id          uuid                     primary key default gen_random_uuid(),
  user_id     uuid                     not null references profiles (id) on delete cascade,
  type_key    text                     not null,   -- visual treatment (delivery/delivered/offer)
  title       text                     not null,
  description text                     not null,
  target_type notification_target_type not null default 'none',
  target_id   uuid,                                -- deep-link target id (nullable)
  is_read     boolean                  not null default false,
  created_at  timestamptz              not null default now()
);

create index idx_notifications_user_created on notifications (user_id, created_at);
create index idx_notifications_unread on notifications (user_id) where not is_read;

create table banners (
  id            uuid               primary key default gen_random_uuid(),
  title         text               not null,
  subtitle      text,
  image_path    text               not null,   -- storage object path in `banners` bucket (not a URL)
  action_type   banner_action_type not null default 'none',
  action_target text,
  is_active     boolean            not null default true,
  sort_order    integer            not null default 0,
  starts_at     timestamptz,
  ends_at       timestamptz,
  created_at    timestamptz        not null default now(),
  updated_at    timestamptz        not null default now(),
  constraint chk_banners_schedule_window
    check (starts_at is null or ends_at is null or ends_at > starts_at)
);

create index idx_banners_active on banners (is_active, sort_order);
create index idx_banners_schedule on banners (starts_at, ends_at);

create table device_tokens (
  id           uuid        primary key default gen_random_uuid(),
  user_id      uuid        not null references profiles (id) on delete cascade,
  platform     text        not null,   -- ios | android | web
  token        text        not null unique,
  last_seen_at timestamptz,
  created_at   timestamptz not null default now()
);

create index idx_device_tokens_user on device_tokens (user_id);

-- =============================================================================
-- 9. activity_logs  (append-only audit of admin/employee actions)
-- =============================================================================

create table activity_logs (
  id          uuid        primary key default gen_random_uuid(),
  actor_id    uuid        references profiles (id) on delete set null,
  actor_role  user_role,               -- snapshot of the actor's role at action time
  action      text        not null,    -- e.g. 'order.status_changed', 'service.updated'
  entity_type text,                     -- e.g. 'order', 'service', 'promo_code'
  entity_id   uuid,
  metadata    jsonb,
  created_at  timestamptz not null default now()
);

create index idx_activity_logs_actor on activity_logs (actor_id, created_at);
create index idx_activity_logs_entity on activity_logs (entity_type, entity_id);

-- =============================================================================
-- End of init_schema
-- =============================================================================
