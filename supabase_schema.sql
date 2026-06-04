-- =============================================================================
-- FURNITURE E-COMMERCE COMPLETE DATABASE SCHEMA & DATA (SUPABASE / POSTGRESQL)
-- Product Management Tables for Catalog & Inventory Operations
-- Execute this script in the Supabase SQL Editor to populate all database tables.
-- =============================================================================

-- Enable UUID extension if not already enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- -----------------------------------------------------------------------------
-- 1. CATEGORIES TABLE
-- Stores product categories (e.g., Sofa, Bed, Chair, Table)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    icon_name VARCHAR(100) DEFAULT 'grid_view_rounded',
    description TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 2. BRANDS TABLE
-- Stores furniture brand details (e.g., IKEA, Urban Ladder, LUXE Studio)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.brands (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    logo_url TEXT,
    description TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 3. PRODUCTS TABLE
-- Stores main product information
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.products (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    brand_id UUID REFERENCES public.brands(id) ON DELETE SET NULL,
    category_id UUID REFERENCES public.categories(id) ON DELETE SET NULL,
    price NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
    discount_price NUMERIC(10, 2) CHECK (discount_price IS NULL OR discount_price < price),
    material VARCHAR(100),
    rating NUMERIC(3, 2) DEFAULT 0.0 CHECK (rating >= 0 AND rating <= 5),
    is_active BOOLEAN DEFAULT TRUE,
    is_recommended BOOLEAN DEFAULT FALSE,
    image_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 4. PRODUCT IMAGES TABLE
-- Stores multiple product image URLs / storage paths for gallery views
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.product_images (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    product_id UUID NOT NULL REFERENCES public.products(id) ON DELETE CASCADE,
    image_url TEXT NOT NULL,
    display_order INT DEFAULT 0,
    is_primary BOOLEAN DEFAULT FALSE,
    alt_text VARCHAR(255),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 5. PRODUCT VARIANTS TABLE
-- Stores product variations (e.g., Grey, Brown, Black, Leather, Velvet, King, Queen)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.product_variants (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    product_id UUID NOT NULL REFERENCES public.products(id) ON DELETE CASCADE,
    sku VARCHAR(100) UNIQUE NOT NULL,
    price NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
    discount_price NUMERIC(10, 2),
    stock INT DEFAULT 0 CHECK (stock >= 0),
    color VARCHAR(50),
    size VARCHAR(50),
    material VARCHAR(100),
    image_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 6. INVENTORY TABLE
-- Tracks available physical stock per product and variant
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.inventory (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    product_id UUID REFERENCES public.products(id) ON DELETE CASCADE,
    variant_id UUID REFERENCES public.product_variants(id) ON DELETE CASCADE,
    stock_quantity INT NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    reserved_quantity INT DEFAULT 0 CHECK (reserved_quantity >= 0),
    location VARCHAR(100) DEFAULT 'Main Warehouse',
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================================================
-- INDEXES FOR QUERY OPTIMIZATION
-- =============================================================================
CREATE INDEX IF NOT EXISTS idx_products_category ON public.products(category_id);
CREATE INDEX IF NOT EXISTS idx_products_brand ON public.products(brand_id);
CREATE INDEX IF NOT EXISTS idx_products_active ON public.products(is_active);
CREATE INDEX IF NOT EXISTS idx_product_images_product ON public.product_images(product_id);
CREATE INDEX IF NOT EXISTS idx_product_variants_product ON public.product_variants(product_id);
CREATE INDEX IF NOT EXISTS idx_inventory_product ON public.inventory(product_id);
CREATE INDEX IF NOT EXISTS idx_inventory_variant ON public.inventory(variant_id);

-- =============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- Read access for public/authenticated users, admin access for writes
-- =============================================================================
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.brands ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_images ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_variants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inventory ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow public read categories" ON public.categories;
DROP POLICY IF EXISTS "Allow public read brands" ON public.brands;
DROP POLICY IF EXISTS "Allow public read products" ON public.products;
DROP POLICY IF EXISTS "Allow public read product_images" ON public.product_images;
DROP POLICY IF EXISTS "Allow public read product_variants" ON public.product_variants;
DROP POLICY IF EXISTS "Allow public read inventory" ON public.inventory;

CREATE POLICY "Allow public read categories" ON public.categories FOR SELECT USING (true);
CREATE POLICY "Allow public read brands" ON public.brands FOR SELECT USING (true);
CREATE POLICY "Allow public read products" ON public.products FOR SELECT USING (is_active = true);
CREATE POLICY "Allow public read product_images" ON public.product_images FOR SELECT USING (true);
CREATE POLICY "Allow public read product_variants" ON public.product_variants FOR SELECT USING (true);
CREATE POLICY "Allow public read inventory" ON public.inventory FOR SELECT USING (true);

-- =============================================================================
-- FULL CATALOG SEED DATA IN SUPABASE SQL
-- =============================================================================
DO $$
DECLARE
    -- Category UUIDs
    cat_sofa UUID := '11111111-1111-1111-1111-111111111111';
    cat_chair UUID := '22222222-2222-2222-2222-222222222222';
    cat_table UUID := '33333333-3333-3333-3333-333333333333';
    cat_bed UUID := '44444444-4444-4444-4444-444444444444';

    -- Brand UUIDs
    brand_urban UUID := 'a1111111-1111-1111-1111-111111111111';
    brand_ikea UUID := 'a2222222-2222-2222-2222-222222222222';
    brand_luxe UUID := 'a3333333-3333-3333-3333-333333333333';
    brand_nordic UUID := 'a4444444-4444-4444-4444-444444444444';

    -- Product UUIDs
    prod_m3s_sofa UUID := '55555555-5555-5555-5555-555555555555';
    prod_blk_chair UUID := 'b1111111-1111-1111-1111-111111111111';
    prod_brn_chair UUID := 'b2222222-2222-2222-2222-222222222222';
    prod_blk_sofa UUID := 'b3333333-3333-3333-3333-333333333333';
    prod_red_sofa UUID := 'b4444444-4444-4444-4444-444444444444';
    prod_dining_table UUID := 'b5555555-5555-5555-5555-555555555555';
    prod_platform_bed UUID := 'b6666666-6666-6666-6666-666666666666';

    -- Variant UUIDs
    var_m3s_gry UUID := '66666666-6666-6666-6666-666666666666';
    var_m3s_brn UUID := 'c1111111-1111-1111-1111-111111111111';
    var_m3s_blk UUID := 'c2222222-2222-2222-2222-222222222222';
    var_blk_chr_std UUID := 'c3333333-3333-3333-3333-333333333333';
    var_blk_chr_lrg UUID := 'c4444444-4444-4444-4444-444444444444';
    var_brn_chr_std UUID := 'c5555555-5555-5555-5555-555555555555';
    var_blk_sofa_3s UUID := 'c6666666-6666-6666-6666-666666666666';
    var_bed_queen UUID := 'c7777777-7777-7777-7777-777777777777';
    var_bed_king UUID := 'c8888888-8888-8888-8888-888888888888';
BEGIN
    -- 1. SEED CATEGORIES
    INSERT INTO public.categories (id, title, icon_name, description) VALUES
    (cat_sofa, 'Sofas', 'sofa', 'Comfortable 2-seater and 3-seater living room couches'),
    (cat_chair, 'Chairs', 'chair', 'Ergonomic lounge and dining chairs'),
    (cat_table, 'Tables', 'table', 'Solid oak minimalist and dining tables'),
    (cat_bed, 'Beds', 'bed', 'Modern platform beds with upholstered headboards')
    ON CONFLICT (id) DO UPDATE SET title = EXCLUDED.title, icon_name = EXCLUDED.icon_name;

    -- 2. SEED BRANDS
    INSERT INTO public.brands (id, name, description) VALUES
    (brand_urban, 'Urban Ladder', 'Premium handcrafted furniture brand'),
    (brand_ikea, 'IKEA', 'Scandinavian design modern furniture'),
    (brand_luxe, 'LUXE Studio', 'Luxury handcrafted modern living furniture'),
    (brand_nordic, 'Nordic Living', 'Minimalist Scandinavian home decor')
    ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description;

    -- 3. SEED PRODUCTS
    INSERT INTO public.products (
        id, name, description, brand_id, category_id, price, discount_price, material, rating, is_active, is_recommended, image_url
    ) VALUES
    (
        prod_m3s_sofa,
        'Modern 3-Seater Sofa',
        'Comfortable modern sofa with premium high-density foam cushions and solid wood frame.',
        brand_urban, cat_sofa, 32999.00, 27999.00, 'Fabric', 4.50, TRUE, TRUE,
        'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=600'
    ),
    (
        prod_blk_chair,
        'Black Simple Chair',
        'Minimalist black wooden accent chair for living rooms.',
        brand_ikea, cat_chair, 249.99, 199.99, 'Wood & Cushion', 4.70, TRUE, TRUE,
        'https://images.unsplash.com/photo-1567538096630-e0c55bd6374c?w=600'
    ),
    (
        prod_brn_chair,
        'Modern Brown Chair',
        'Ergonomic lounge chair with brown leather cushioning.',
        brand_urban, cat_chair, 709.99, NULL, 'Leather', 4.80, TRUE, TRUE,
        'https://images.unsplash.com/photo-1580481072645-022f9a6d83d0?w=600'
    ),
    (
        prod_blk_sofa,
        'Black Sofa',
        'Spacious 3-seater premium leather couch.',
        brand_nordic, cat_sofa, 1990.99, 1699.99, 'Premium Leather', 4.80, TRUE, TRUE,
        'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=600'
    ),
    (
        prod_red_sofa,
        'Red Accent Sofa',
        'Vibrant velvet red accent sofa.',
        brand_urban, cat_sofa, 2500.99, 2199.99, 'Velvet', 4.90, TRUE, TRUE,
        'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=600'
    ),
    (
        prod_dining_table,
        'Simple Dining Table',
        'Solid oak minimalist dining table.',
        brand_ikea, cat_table, 1300.99, NULL, 'Solid Oak Wood', 4.80, TRUE, TRUE,
        'https://images.unsplash.com/photo-1530018607912-eff2daa1bac4?w=600'
    ),
    (
        prod_platform_bed,
        'Modern Platform Bed',
        'Modern platform bed with upholstered headboard.',
        brand_luxe, cat_bed, 760.99, NULL, 'Oak Wood & Upholstered', 4.80, TRUE, TRUE,
        'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?w=600'
    )
    ON CONFLICT (id) DO UPDATE SET
        name = EXCLUDED.name, description = EXCLUDED.description, price = EXCLUDED.price,
        discount_price = EXCLUDED.discount_price, material = EXCLUDED.material, image_url = EXCLUDED.image_url;

    -- 4. SEED PRODUCT IMAGES
    INSERT INTO public.product_images (product_id, image_url, display_order, is_primary, alt_text) VALUES
    (prod_m3s_sofa, 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=600', 1, TRUE, 'Front View'),
    (prod_m3s_sofa, 'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=600', 2, FALSE, 'Side View'),
    (prod_blk_chair, 'https://images.unsplash.com/photo-1567538096630-e0c55bd6374c?w=600', 1, TRUE, 'Front View'),
    (prod_brn_chair, 'https://images.unsplash.com/photo-1580481072645-022f9a6d83d0?w=600', 1, TRUE, 'Front View'),
    (prod_blk_sofa, 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=600', 1, TRUE, 'Front View'),
    (prod_red_sofa, 'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=600', 1, TRUE, 'Front View'),
    (prod_dining_table, 'https://images.unsplash.com/photo-1530018607912-eff2daa1bac4?w=600', 1, TRUE, 'Front View'),
    (prod_platform_bed, 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?w=600', 1, TRUE, 'Front View')
    ON CONFLICT DO NOTHING;

    -- 5. SEED PRODUCT VARIANTS
    INSERT INTO public.product_variants (id, product_id, sku, price, discount_price, stock, color, size, material) VALUES
    (var_m3s_gry, prod_m3s_sofa, 'M3S-SOFA-GRY', 32999.00, 27999.00, 15, 'Grey', '3-Seater', 'Fabric'),
    (var_m3s_brn, prod_m3s_sofa, 'M3S-SOFA-BRN', 32999.00, 27999.00, 10, 'Brown', '3-Seater', 'Leather'),
    (var_m3s_blk, prod_m3s_sofa, 'M3S-SOFA-BLK', 34999.00, 29999.00, 5, 'Black', '3-Seater', 'Leather'),
    (var_blk_chr_std, prod_blk_chair, 'BLK-CHR-STD', 249.99, 199.99, 15, 'Black', 'Standard', 'Wood'),
    (var_blk_chr_lrg, prod_blk_chair, 'BLK-CHR-LRG', 279.99, 229.99, 8, 'Black', 'Large', 'Wood'),
    (var_brn_chr_std, prod_brn_chair, 'BRN-CHR-STD', 709.99, NULL, 10, 'Brown', 'Standard', 'Leather'),
    (var_blk_sofa_3s, prod_blk_sofa, 'BLK-SOFA-3S', 1990.99, 1699.99, 5, 'Black', '3-Seater', 'Leather'),
    (var_bed_queen, prod_platform_bed, 'BED-QUEEN', 760.99, NULL, 6, 'Natural', 'Queen', 'Wood'),
    (var_bed_king, prod_platform_bed, 'BED-KING', 920.99, NULL, 4, 'Natural', 'King', 'Wood')
    ON CONFLICT (id) DO UPDATE SET price = EXCLUDED.price, stock = EXCLUDED.stock;

    -- 6. SEED INVENTORY
    INSERT INTO public.inventory (product_id, variant_id, stock_quantity, reserved_quantity, location) VALUES
    (prod_m3s_sofa, var_m3s_gry, 15, 0, 'Central Warehouse'),
    (prod_blk_chair, var_blk_chr_std, 15, 2, 'North Outlet'),
    (prod_brn_chair, var_brn_chr_std, 10, 1, 'South Outlet'),
    (prod_blk_sofa, var_blk_sofa_3s, 5, 0, 'Central Warehouse'),
    (prod_platform_bed, var_bed_queen, 6, 0, 'Main Warehouse')
    ON CONFLICT DO NOTHING;
END $$;
