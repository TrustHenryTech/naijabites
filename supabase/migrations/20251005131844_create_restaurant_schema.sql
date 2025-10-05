/*
  # Nigerian Restaurant E-commerce Database Schema

  ## Overview
  This migration creates the complete database schema for a Nigerian restaurant food ordering application.

  ## New Tables

  ### 1. menu_items
  - `id` (uuid, primary key) - Unique identifier for each menu item
  - `name` (text) - Name of the food/drink item
  - `description` (text) - Description of the item
  - `price` (numeric) - Price in Naira
  - `category` (text) - Either 'food' or 'drink'
  - `image_url` (text) - URL or path to item image
  - `available` (boolean) - Whether item is currently available
  - `created_at` (timestamptz) - Timestamp of creation

  ### 2. cart_items
  - `id` (uuid, primary key) - Unique identifier for cart item
  - `user_id` (uuid, foreign key) - Reference to auth.users
  - `menu_item_id` (uuid, foreign key) - Reference to menu_items
  - `quantity` (integer) - Number of items in cart
  - `created_at` (timestamptz) - When item was added to cart
  - `updated_at` (timestamptz) - Last update timestamp

  ### 3. orders
  - `id` (uuid, primary key) - Unique identifier for order
  - `user_id` (uuid, foreign key) - Reference to auth.users
  - `total_amount` (numeric) - Total order amount in Naira
  - `status` (text) - Order status (pending, completed, cancelled)
  - `created_at` (timestamptz) - Order creation timestamp

  ### 4. order_items
  - `id` (uuid, primary key) - Unique identifier for order item
  - `order_id` (uuid, foreign key) - Reference to orders
  - `menu_item_id` (uuid, foreign key) - Reference to menu_items
  - `quantity` (integer) - Quantity ordered
  - `price_at_purchase` (numeric) - Price at time of purchase
  - `created_at` (timestamptz) - Timestamp

  ## Security
  - Enable Row Level Security (RLS) on all tables
  - Users can only view and manage their own cart items
  - Users can only view their own orders
  - Menu items are publicly readable but only manageable by authenticated users
  - Order items are viewable only by the order owner

  ## Sample Data
  - Inserts sample Nigerian food and drink items with prices in Naira
*/

-- Create menu_items table
CREATE TABLE IF NOT EXISTS menu_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text DEFAULT '',
  price numeric NOT NULL CHECK (price >= 0),
  category text NOT NULL CHECK (category IN ('food', 'drink')),
  image_url text DEFAULT '',
  available boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

-- Create cart_items table
CREATE TABLE IF NOT EXISTS cart_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  menu_item_id uuid NOT NULL REFERENCES menu_items(id) ON DELETE CASCADE,
  quantity integer NOT NULL DEFAULT 1 CHECK (quantity > 0),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  UNIQUE(user_id, menu_item_id)
);

-- Create orders table
CREATE TABLE IF NOT EXISTS orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  total_amount numeric NOT NULL CHECK (total_amount >= 0),
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'completed', 'cancelled')),
  created_at timestamptz DEFAULT now()
);

-- Create order_items table
CREATE TABLE IF NOT EXISTS order_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  menu_item_id uuid NOT NULL REFERENCES menu_items(id),
  quantity integer NOT NULL CHECK (quantity > 0),
  price_at_purchase numeric NOT NULL CHECK (price_at_purchase >= 0),
  created_at timestamptz DEFAULT now()
);

-- Enable Row Level Security
ALTER TABLE menu_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE cart_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;

-- RLS Policies for menu_items
CREATE POLICY "Menu items are viewable by everyone"
  ON menu_items FOR SELECT
  USING (true);

CREATE POLICY "Authenticated users can insert menu items"
  ON menu_items FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update menu items"
  ON menu_items FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

-- RLS Policies for cart_items
CREATE POLICY "Users can view own cart items"
  ON cart_items FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own cart items"
  ON cart_items FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own cart items"
  ON cart_items FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own cart items"
  ON cart_items FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);

-- RLS Policies for orders
CREATE POLICY "Users can view own orders"
  ON orders FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create own orders"
  ON orders FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own orders"
  ON orders FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- RLS Policies for order_items
CREATE POLICY "Users can view own order items"
  ON order_items FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM orders
      WHERE orders.id = order_items.order_id
      AND orders.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can create order items for own orders"
  ON order_items FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM orders
      WHERE orders.id = order_items.order_id
      AND orders.user_id = auth.uid()
    )
  );

-- Insert sample menu items (Nigerian foods)
INSERT INTO menu_items (name, description, price, category, image_url) VALUES
  ('Jollof Rice', 'Nigerian spiced rice cooked in tomato sauce', 2500, 'food', 'https://images.pexels.com/photos/2673353/pexels-photo-2673353.jpeg?auto=compress&cs=tinysrgb&w=400'),
  ('Egusi Soup', 'Melon seed soup with vegetables and assorted meat', 3000, 'food', 'https://images.pexels.com/photos/5737423/pexels-photo-5737423.jpeg?auto=compress&cs=tinysrgb&w=400'),
  ('Pepper Soup', 'Spicy Nigerian soup with fish or meat', 2000, 'food', 'https://images.pexels.com/photos/539451/pexels-photo-539451.jpeg?auto=compress&cs=tinysrgb&w=400'),
  ('Suya', 'Spicy grilled meat skewers', 1500, 'food', 'https://images.pexels.com/photos/1863227/pexels-photo-1863227.jpeg?auto=compress&cs=tinysrgb&w=400'),
  ('Fried Rice', 'Nigerian style fried rice with vegetables', 2500, 'food', 'https://images.pexels.com/photos/2097090/pexels-photo-2097090.jpeg?auto=compress&cs=tinysrgb&w=400'),
  ('Pounded Yam', 'Smooth yam served with soup', 2800, 'food', 'https://images.pexels.com/photos/5591663/pexels-photo-5591663.jpeg?auto=compress&cs=tinysrgb&w=400');

-- Insert sample menu items (Drinks)
INSERT INTO menu_items (name, description, price, category, image_url) VALUES
  ('Beer', 'Cold Nigerian beer', 1000, 'drink', 'https://images.pexels.com/photos/1552630/pexels-photo-1552630.jpeg?auto=compress&cs=tinysrgb&w=400'),
  ('Fanta', 'Orange flavored soft drink', 700, 'drink', 'https://images.pexels.com/photos/50593/coca-cola-cold-drink-soft-drink-coke-50593.jpeg?auto=compress&cs=tinysrgb&w=400'),
  ('Pepsi', 'Cola soft drink', 700, 'drink', 'https://images.pexels.com/photos/50593/coca-cola-cold-drink-soft-drink-coke-50593.jpeg?auto=compress&cs=tinysrgb&w=400'),
  ('Zobo', 'Hibiscus drink', 500, 'drink', 'https://images.pexels.com/photos/1638280/pexels-photo-1638280.jpeg?auto=compress&cs=tinysrgb&w=400'),
  ('Chapman', 'Nigerian mixed fruit drink', 800, 'drink', 'https://images.pexels.com/photos/1283219/pexels-photo-1283219.jpeg?auto=compress&cs=tinysrgb&w=400'),
  ('Malt', 'Non-alcoholic malt drink', 600, 'drink', 'https://images.pexels.com/photos/1552630/pexels-photo-1552630.jpeg?auto=compress&cs=tinysrgb&w=400');

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_cart_items_user_id ON cart_items(user_id);
CREATE INDEX IF NOT EXISTS idx_orders_user_id ON orders(user_id);
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_menu_items_category ON menu_items(category);