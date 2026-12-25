export type ConversationRow = {
  id: string;
  listing_id: string;
  buyer_id: string;
  seller_id: string;
  created_at: string;
  last_message: string | null;
  last_message_at: string | null;
  updated_at: string | null;
};

export type ConversationWithDetails = {
  id: string;
  listing_id: string;
  buyer_id: string;
  seller_id: string;
  created_at: string;
  last_message_at: string | null;
  updated_at: string | null;
  listing: {
    id: string;
    title: string;
    price: number;
    listing_type: 'sale' | 'rent' | null;
  };
  buyer: {
    id: string;
    full_name: string | null;
    phone: string | null;
    is_verified: boolean;
  };
  seller: {
    id: string;
    full_name: string | null;
    shop_name: string | null;
    phone: string | null;
    is_verified: boolean;
  };
  message_count?: number;
};

export type ChatActivityStats = {
  total_conversations: number;
  active_today: number;
  active_this_week: number;
  total_messages_today: number;
};
