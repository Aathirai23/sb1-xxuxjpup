import { Plus, Leaf, Flame } from 'lucide-react';
import type { MenuItem } from '../lib/types';

interface MenuItemCardProps {
  item: MenuItem;
  onAddToCart: (item: MenuItem) => void;
}

export default function MenuItemCard({ item, onAddToCart }: MenuItemCardProps) {
  return (
    <div className="bg-white rounded-xl shadow-md overflow-hidden hover:shadow-xl transition-all duration-300 transform hover:-translate-y-1">
      <div className="relative h-48 overflow-hidden bg-gray-200">
        <img
          src={item.image_url}
          alt={item.name}
          className="w-full h-full object-cover"
        />
        <div className="absolute top-2 right-2 flex space-x-1">
          {item.is_vegetarian && (
            <span className="bg-green-500 text-white p-1.5 rounded-full">
              <Leaf className="w-4 h-4" />
            </span>
          )}
          {item.is_spicy && (
            <span className="bg-red-500 text-white p-1.5 rounded-full">
              <Flame className="w-4 h-4" />
            </span>
          )}
        </div>
      </div>

      <div className="p-4">
        <h3 className="text-lg font-bold text-gray-900 mb-1">{item.name}</h3>
        <p className="text-sm text-gray-600 mb-3 line-clamp-2">{item.description}</p>

        <div className="flex items-center justify-between">
          <span className="text-2xl font-bold text-orange-600">
            ${item.price.toFixed(2)}
          </span>
          <button
            onClick={() => onAddToCart(item)}
            disabled={!item.is_available}
            className={`flex items-center space-x-1 px-4 py-2 rounded-lg font-medium transition-colors ${
              item.is_available
                ? 'bg-orange-600 text-white hover:bg-orange-700'
                : 'bg-gray-300 text-gray-500 cursor-not-allowed'
            }`}
          >
            <Plus className="w-4 h-4" />
            <span>{item.is_available ? 'Add' : 'Unavailable'}</span>
          </button>
        </div>
      </div>
    </div>
  );
}
