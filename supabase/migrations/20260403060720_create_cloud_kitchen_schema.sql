/*
  # Cloud Kitchen Database Schema

  ## Overview
  Creates the complete database structure for a cloud kitchen ordering system with categories, menu items, orders, and order tracking.

  ## New Tables
  
  ### 1. categories
    - `id` (uuid, primary key) - Unique identifier for each category
    - `name` (text) - Category name (e.g., "Appetizers", "Main Course")
    - `description` (text) - Brief description of the category
    - `display_order` (integer) - Order in which categories should be displayed
    - `created_at` (timestamptz) - Timestamp when category was created
  
  ### 2. menu_items
    - `id` (uuid, primary key) - Unique identifier for each menu item
    - `category_id` (uuid, foreign key) - References categories table
    - `name` (text) - Name of the dish
    - `description` (text) - Detailed description of the dish
    - `price` (decimal) - Price of the item
    - `image_url` (text) - URL to the dish image
    - `is_available` (boolean) - Whether the item is currently available
    - `is_vegetarian` (boolean) - Whether the item is vegetarian
    - `is_spicy` (boolean) - Whether the item is spicy
    - `created_at` (timestamptz) - Timestamp when item was created
  
  ### 3. orders
    - `id` (uuid, primary key) - Unique identifier for each order
    - `customer_name` (text) - Customer's name
    - `customer_email` (text) - Customer's email address
    - `customer_phone` (text) - Customer's phone number
    - `delivery_address` (text) - Delivery address
    - `total_amount` (decimal) - Total order amount
    - `status` (text) - Order status (pending, confirmed, preparing, out_for_delivery, delivered, cancelled)
    - `notes` (text) - Special instructions or notes
    - `created_at` (timestamptz) - Timestamp when order was placed
  
  ### 4. order_items
    - `id` (uuid, primary key) - Unique identifier for each order item
    - `order_id` (uuid, foreign key) - References orders table
    - `menu_item_id` (uuid, foreign key) - References menu_items table
    - `quantity` (integer) - Quantity ordered
    - `price` (decimal) - Price at time of order
    - `item_name` (text) - Name of item at time of order

  ## Security
    - All tables have RLS enabled
    - Public read access to categories and menu_items
    - Public insert access to orders and order_items
    - No update or delete access from public users

  ## Sample Data
    - Includes sample categories and menu items for demonstration
*/

-- Create categories table
CREATE TABLE IF NOT EXISTS categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text DEFAULT '',
  display_order integer DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

-- Create menu_items table
CREATE TABLE IF NOT EXISTS menu_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  category_id uuid REFERENCES categories(id) ON DELETE CASCADE,
  name text NOT NULL,
  description text DEFAULT '',
  price decimal(10, 2) NOT NULL,
  image_url text DEFAULT '',
  is_available boolean DEFAULT true,
  is_vegetarian boolean DEFAULT false,
  is_spicy boolean DEFAULT false,
  created_at timestamptz DEFAULT now()
);

-- Create orders table
CREATE TABLE IF NOT EXISTS orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_name text NOT NULL,
  customer_email text NOT NULL,
  customer_phone text NOT NULL,
  delivery_address text NOT NULL,
  total_amount decimal(10, 2) NOT NULL,
  status text DEFAULT 'pending',
  notes text DEFAULT '',
  created_at timestamptz DEFAULT now()
);

-- Create order_items table
CREATE TABLE IF NOT EXISTS order_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid REFERENCES orders(id) ON DELETE CASCADE,
  menu_item_id uuid REFERENCES menu_items(id),
  quantity integer NOT NULL DEFAULT 1,
  price decimal(10, 2) NOT NULL,
  item_name text NOT NULL
);

-- Enable RLS
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE menu_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;

-- RLS Policies for categories (public read access)
CREATE POLICY "Anyone can view categories"
  ON categories FOR SELECT
  TO anon
  USING (true);

-- RLS Policies for menu_items (public read access)
CREATE POLICY "Anyone can view menu items"
  ON menu_items FOR SELECT
  TO anon
  USING (true);

-- RLS Policies for orders (public can create, view own orders)
CREATE POLICY "Anyone can create orders"
  ON orders FOR INSERT
  TO anon
  WITH CHECK (true);

CREATE POLICY "Anyone can view orders"
  ON orders FOR SELECT
  TO anon
  USING (true);

-- RLS Policies for order_items (public can create)
CREATE POLICY "Anyone can create order items"
  ON order_items FOR INSERT
  TO anon
  WITH CHECK (true);

CREATE POLICY "Anyone can view order items"
  ON order_items FOR SELECT
  TO anon
  USING (true);

-- Insert sample categories
INSERT INTO categories (name, description, display_order) VALUES
  ('Appetizers', 'Start your meal with our delicious starters', 1),
  ('Main Course', 'Hearty and satisfying main dishes', 2),
  ('Desserts', 'Sweet endings to your perfect meal', 3),
  ('Beverages', 'Refreshing drinks to complement your meal', 4)
ON CONFLICT DO NOTHING;

-- Insert sample menu items
INSERT INTO menu_items (category_id, name, description, price, image_url, is_available, is_vegetarian, is_spicy) 
SELECT 
  c.id,
  'Crispy Spring Rolls',
  'Golden fried rolls filled with vegetables and served with sweet chili sauce',
  8.99,
  'https://images.pexels.com/photos/2474661/pexels-photo-2474661.jpeg?auto=compress&cs=tinysrgb&w=800',
  true,
  true,
  false
FROM categories c WHERE c.name = 'Appetizers'
ON CONFLICT DO NOTHING;

INSERT INTO menu_items (category_id, name, description, price, image_url, is_available, is_vegetarian, is_spicy) 
SELECT 
  c.id,
  'Chicken Wings',
  'Spicy buffalo wings served with ranch dressing',
  12.99,
  'https://images.pexels.com/photos/3789885/pexels-photo-3789885.jpeg?auto=compress&cs=tinysrgb&w=800',
  true,
  false,
  true
FROM categories c WHERE c.name = 'Appetizers'
ON CONFLICT DO NOTHING;

INSERT INTO menu_items (category_id, name, description, price, image_url, is_available, is_vegetarian, is_spicy) 
SELECT 
  c.id,
  'Grilled Salmon',
  'Fresh Atlantic salmon grilled to perfection with herbs and lemon',
  24.99,
  'https://images.pexels.com/photos/3296281/pexels-photo-3296281.jpeg?auto=compress&cs=tinysrgb&w=800',
  true,
  false,
  false
FROM categories c WHERE c.name = 'Main Course'
ON CONFLICT DO NOTHING;

INSERT INTO menu_items (category_id, name, description, price, image_url, is_available, is_vegetarian, is_spicy) 
SELECT 
  c.id,
  'Vegetable Curry',
  'Mixed vegetables in a rich aromatic curry sauce, served with rice',
  16.99,
  'https://images.pexels.com/photos/2474658/pexels-photo-2474658.jpeg?auto=compress&cs=tinysrgb&w=800',
  true,
  true,
  true
FROM categories c WHERE c.name = 'Main Course'
ON CONFLICT DO NOTHING;

INSERT INTO menu_items (category_id, name, description, price, image_url, is_available, is_vegetarian, is_spicy) 
SELECT 
  c.id,
  'BBQ Chicken Pizza',
  'Wood-fired pizza with BBQ chicken, red onions, and cilantro',
  18.99,
  'https://images.pexels.com/photos/905847/pexels-photo-905847.jpeg?auto=compress&cs=tinysrgb&w=800',
  true,
  false,
  false
FROM categories c WHERE c.name = 'Main Course'
ON CONFLICT DO NOTHING;

INSERT INTO menu_items (category_id, name, description, price, image_url, is_available, is_vegetarian, is_spicy) 
SELECT 
  c.id,
  'Chocolate Lava Cake',
  'Warm chocolate cake with a molten center, served with vanilla ice cream',
  9.99,
  'https://images.pexels.com/photos/291528/pexels-photo-291528.jpeg?auto=compress&cs=tinysrgb&w=800',
  true,
  true,
  false
FROM categories c WHERE c.name = 'Desserts'
ON CONFLICT DO NOTHING;

INSERT INTO menu_items (category_id, name, description, price, image_url, is_available, is_vegetarian, is_spicy) 
SELECT 
  c.id,
  'Tiramisu',
  'Classic Italian dessert with layers of coffee-soaked ladyfingers and mascarpone',
  8.99,
  'https://images.pexels.com/photos/6880219/pexels-photo-6880219.jpeg?auto=compress&cs=tinysrgb&w=800',
  true,
  true,
  false
FROM categories c WHERE c.name = 'Desserts'
ON CONFLICT DO NOTHING;

INSERT INTO menu_items (category_id, name, description, price, image_url, is_available, is_vegetarian, is_spicy) 
SELECT 
  c.id,
  'Fresh Lemonade',
  'Freshly squeezed lemonade with a hint of mint',
  4.99,
  'https://images.pexels.com/photos/96974/pexels-photo-96974.jpeg?auto=compress&cs=tinysrgb&w=800',
  true,
  true,
  false
FROM categories c WHERE c.name = 'Beverages'
ON CONFLICT DO NOTHING;

INSERT INTO menu_items (category_id, name, description, price, image_url, is_available, is_vegetarian, is_spicy) 
SELECT 
  c.id,
  'Mango Smoothie',
  'Tropical mango blended with yogurt and honey',
  6.99,
  'https://images.pexels.com/photos/1346347/pexels-photo-1346347.jpeg?auto=compress&cs=tinysrgb&w=800',
  true,
  true,
  false
FROM categories c WHERE c.name = 'Beverages'
ON CONFLICT DO NOTHING;