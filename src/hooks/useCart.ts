import { useState, useEffect } from 'react';
import { supabase, CartItem, MenuItem } from '../lib/supabase';
import { useAuth } from '../contexts/AuthContext';

export const useCart = () => {
  const { user } = useAuth();
  const [cartItems, setCartItems] = useState<(CartItem & { menu_items: MenuItem })[]>([]);
  const [loading, setLoading] = useState(true);

  const fetchCart = async () => {
    if (!user) {
      setCartItems([]);
      setLoading(false);
      return;
    }

    const { data, error } = await supabase
      .from('cart_items')
      .select(`
        *,
        menu_items (*)
      `)
      .eq('user_id', user.id);

    if (!error && data) {
      setCartItems(data as any);
    }
    setLoading(false);
  };

  useEffect(() => {
    fetchCart();
  }, [user]);

  const addToCart = async (menuItemId: string) => {
    if (!user) {
      alert('Please log in to add items to cart');
      return;
    }

    const existingItem = cartItems.find(item => item.menu_item_id === menuItemId);

    if (existingItem) {
      const { error } = await supabase
        .from('cart_items')
        .update({ quantity: existingItem.quantity + 1, updated_at: new Date().toISOString() })
        .eq('id', existingItem.id);

      if (!error) {
        await fetchCart();
      }
    } else {
      const { error } = await supabase
        .from('cart_items')
        .insert({
          user_id: user.id,
          menu_item_id: menuItemId,
          quantity: 1
        });

      if (!error) {
        await fetchCart();
      }
    }
  };

  const updateQuantity = async (cartItemId: string, quantity: number) => {
    if (quantity <= 0) {
      await removeFromCart(cartItemId);
      return;
    }

    const { error } = await supabase
      .from('cart_items')
      .update({ quantity, updated_at: new Date().toISOString() })
      .eq('id', cartItemId);

    if (!error) {
      await fetchCart();
    }
  };

  const removeFromCart = async (cartItemId: string) => {
    const { error } = await supabase
      .from('cart_items')
      .delete()
      .eq('id', cartItemId);

    if (!error) {
      await fetchCart();
    }
  };

  const clearCart = async () => {
    if (!user) return;

    const { error } = await supabase
      .from('cart_items')
      .delete()
      .eq('user_id', user.id);

    if (!error) {
      await fetchCart();
    }
  };

  const getCartTotal = () => {
    return cartItems.reduce((total, item) => {
      return total + (item.menu_items.price * item.quantity);
    }, 0);
  };

  const getCartCount = () => {
    return cartItems.reduce((count, item) => count + item.quantity, 0);
  };

  return {
    cartItems,
    loading,
    addToCart,
    updateQuantity,
    removeFromCart,
    clearCart,
    getCartTotal,
    getCartCount,
    refreshCart: fetchCart
  };
};
