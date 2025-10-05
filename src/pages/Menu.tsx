import React, { useEffect, useState } from 'react';
import { useParams } from 'react-router-dom';
import { supabase, MenuItem as MenuItemType } from '../lib/supabase';
import { MenuItem } from '../components/MenuItem';
import { Loader2 } from 'lucide-react';

export const Menu: React.FC = () => {
  const { category } = useParams<{ category: 'food' | 'drinks' }>();
  const [items, setItems] = useState<MenuItemType[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchMenuItems = async () => {
      setLoading(true);
      const { data, error } = await supabase
        .from('menu_items')
        .select('*')
        .eq('category', category === 'drinks' ? 'drink' : 'food')
        .order('name');

      if (!error && data) {
        setItems(data);
      }
      setLoading(false);
    };

    fetchMenuItems();
  }, [category]);

  const title = category === 'drinks' ? 'Drinks Menu' : 'Food Menu';
  const description = category === 'drinks'
    ? 'Refresh yourself with our selection of beverages'
    : 'Discover our delicious Nigerian dishes';

  if (loading) {
    return (
      <div className="min-h-screen bg-gradient-to-br from-orange-50 to-red-50 flex items-center justify-center">
        <Loader2 className="h-12 w-12 text-orange-600 animate-spin" />
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gradient-to-br from-orange-50 to-red-50">
      <div className="max-w-7xl mx-auto px-4 py-12">
        <div className="text-center mb-12">
          <h1 className="text-5xl font-bold text-gray-900 mb-4">{title}</h1>
          <p className="text-xl text-gray-600">{description}</p>
        </div>

        {items.length === 0 ? (
          <div className="text-center py-12">
            <p className="text-gray-600 text-lg">No items available at the moment.</p>
          </div>
        ) : (
          <div className="grid md:grid-cols-2 lg:grid-cols-3 gap-8">
            {items.map((item) => (
              <MenuItem key={item.id} item={item} />
            ))}
          </div>
        )}
      </div>
    </div>
  );
};
