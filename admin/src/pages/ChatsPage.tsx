import { useEffect, useState } from 'react';
import { supabase } from '../lib/supabase';
import type { ConversationWithDetails, ChatActivityStats } from '../lib/chatTypes';
import { Loading } from '../components/Loading';

export function ChatsPage() {
  const [conversations, setConversations] = useState<ConversationWithDetails[]>([]);
  const [stats, setStats] = useState<ChatActivityStats | null>(null);
  const [loading, setLoading] = useState(true);
  const [filter, setFilter] = useState<'all' | 'active' | 'today'>('all');
  const [searchQuery, setSearchQuery] = useState('');

  useEffect(() => {
    loadData();
  }, []);

  async function loadData() {
    setLoading(true);
    try {
      await Promise.all([loadConversations(), loadStats()]);
    } catch (error) {
      console.error('Error loading chat data:', error);
    } finally {
      setLoading(false);
    }
  }

  async function loadConversations() {
    const { data, error } = await supabase
      .from('conversations')
      .select(`
        id,
        listing_id,
        buyer_id,
        seller_id,
        created_at,
        last_message_at,
        updated_at,
        listing:listings!inner(id, title, price, listing_type),
        buyer:profiles!conversations_buyer_id_fkey(id, full_name, phone, is_verified),
        seller:profiles!conversations_seller_id_fkey(id, full_name, shop_name, phone, is_verified)
      `)
      .order('updated_at', { ascending: false, nullsFirst: false })
      .order('created_at', { ascending: false });

    if (error) throw error;

    // Count messages for each conversation
    const conversationsWithCounts = await Promise.all(
      (data || []).map(async (conv: any) => {
        const { count } = await supabase
          .from('messages')
          .select('*', { count: 'exact', head: true })
          .eq('conversation_id', conv.id);

        return {
          ...conv,
          message_count: count || 0,
        } as ConversationWithDetails;
      })
    );

    setConversations(conversationsWithCounts);
  }

  async function loadStats() {
    const now = new Date();
    const todayStart = new Date(now.getFullYear(), now.getMonth(), now.getDate()).toISOString();
    const weekStart = new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000).toISOString();

    const [totalConvs, activeToday, activeWeek, messagesToday] = await Promise.all([
      supabase.from('conversations').select('*', { count: 'exact', head: true }),
      supabase
        .from('conversations')
        .select('*', { count: 'exact', head: true })
        .gte('last_message_at', todayStart),
      supabase
        .from('conversations')
        .select('*', { count: 'exact', head: true })
        .gte('last_message_at', weekStart),
      supabase
        .from('messages')
        .select('*', { count: 'exact', head: true })
        .gte('created_at', todayStart),
    ]);

    setStats({
      total_conversations: totalConvs.count || 0,
      active_today: activeToday.count || 0,
      active_this_week: activeWeek.count || 0,
      total_messages_today: messagesToday.count || 0,
    });
  }

  function getFilteredConversations() {
    let filtered = conversations;

    // Apply time filter
    if (filter === 'today') {
      const todayStart = new Date();
      todayStart.setHours(0, 0, 0, 0);
      filtered = filtered.filter((c) => {
        if (!c.last_message_at) return false;
        return new Date(c.last_message_at) >= todayStart;
      });
    } else if (filter === 'active') {
      const weekStart = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000);
      filtered = filtered.filter((c) => {
        if (!c.last_message_at) return false;
        return new Date(c.last_message_at) >= weekStart;
      });
    }

    // Apply search
    if (searchQuery.trim()) {
      const q = searchQuery.toLowerCase();
      filtered = filtered.filter((c) => {
        const buyerName = c.buyer.full_name?.toLowerCase() || '';
        const sellerName = c.seller.full_name?.toLowerCase() || c.seller.shop_name?.toLowerCase() || '';
        const listingTitle = c.listing.title.toLowerCase();
        return buyerName.includes(q) || sellerName.includes(q) || listingTitle.includes(q);
      });
    }

    return filtered;
  }

  function formatDate(dateStr: string | null) {
    if (!dateStr) return 'Never';
    const date = new Date(dateStr);
    const now = new Date();
    const diff = now.getTime() - date.getTime();

    if (diff < 60000) return 'Just now';
    if (diff < 3600000) return `${Math.floor(diff / 60000)}m ago`;
    if (diff < 86400000) return `${Math.floor(diff / 3600000)}h ago`;
    if (diff < 604800000) return `${Math.floor(diff / 86400000)}d ago`;

    return date.toLocaleDateString();
  }

  if (loading) return <Loading message="Loading chat data..." />;

  const filteredConversations = getFilteredConversations();

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 24 }}>
        <h1 style={{ margin: 0 }}>Chat Monitoring</h1>
        <button onClick={loadData} style={{ padding: '8px 16px' }}>
          Refresh
        </button>
      </div>

      {/* Stats Cards */}
      {stats && (
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))', gap: 16, marginBottom: 24 }}>
          <div style={{ padding: 20, border: '1px solid #ddd', borderRadius: 8, background: '#f9f9f9' }}>
            <div style={{ fontSize: 14, color: '#666', marginBottom: 4 }}>Total Conversations</div>
            <div style={{ fontSize: 32, fontWeight: 600, color: '#2c3e75' }}>{stats.total_conversations}</div>
          </div>
          <div style={{ padding: 20, border: '1px solid #ddd', borderRadius: 8, background: '#f9f9f9' }}>
            <div style={{ fontSize: 14, color: '#666', marginBottom: 4 }}>Active Today</div>
            <div style={{ fontSize: 32, fontWeight: 600, color: '#27ae60' }}>{stats.active_today}</div>
          </div>
          <div style={{ padding: 20, border: '1px solid #ddd', borderRadius: 8, background: '#f9f9f9' }}>
            <div style={{ fontSize: 14, color: '#666', marginBottom: 4 }}>Active This Week</div>
            <div style={{ fontSize: 32, fontWeight: 600, color: '#f39c12' }}>{stats.active_this_week}</div>
          </div>
          <div style={{ padding: 20, border: '1px solid #ddd', borderRadius: 8, background: '#f9f9f9' }}>
            <div style={{ fontSize: 14, color: '#666', marginBottom: 4 }}>Messages Today</div>
            <div style={{ fontSize: 32, fontWeight: 600, color: '#3498db' }}>{stats.total_messages_today}</div>
          </div>
        </div>
      )}

      {/* Filters */}
      <div style={{ display: 'flex', gap: 16, marginBottom: 16, flexWrap: 'wrap' }}>
        <input
          type="text"
          placeholder="Search by buyer, seller, or listing..."
          value={searchQuery}
          onChange={(e) => setSearchQuery(e.target.value)}
          style={{ flex: 1, minWidth: 250, padding: '8px 12px', border: '1px solid #ddd', borderRadius: 4 }}
        />
        <div style={{ display: 'flex', gap: 8 }}>
          <button
            onClick={() => setFilter('all')}
            style={{
              padding: '8px 16px',
              background: filter === 'all' ? '#2c3e75' : 'white',
              color: filter === 'all' ? 'white' : '#333',
              border: '1px solid #ddd',
              borderRadius: 4,
              cursor: 'pointer',
            }}
          >
            All
          </button>
          <button
            onClick={() => setFilter('active')}
            style={{
              padding: '8px 16px',
              background: filter === 'active' ? '#2c3e75' : 'white',
              color: filter === 'active' ? 'white' : '#333',
              border: '1px solid #ddd',
              borderRadius: 4,
              cursor: 'pointer',
            }}
          >
            Active (7d)
          </button>
          <button
            onClick={() => setFilter('today')}
            style={{
              padding: '8px 16px',
              background: filter === 'today' ? '#2c3e75' : 'white',
              color: filter === 'today' ? 'white' : '#333',
              border: '1px solid #ddd',
              borderRadius: 4,
              cursor: 'pointer',
            }}
          >
            Today
          </button>
        </div>
      </div>

      {/* Privacy Notice */}
      <div
        style={{
          padding: 16,
          background: '#fff3cd',
          border: '1px solid #ffc107',
          borderRadius: 4,
          marginBottom: 16,
          display: 'flex',
          alignItems: 'center',
          gap: 8,
        }}
      >
        <span style={{ fontSize: 20 }}>🔒</span>
        <div>
          <strong>Privacy Protected:</strong> Message content is not visible to admins. You can only see who is chatting about which listing.
        </div>
      </div>

      {/* Conversations Table */}
      <div style={{ background: 'white', border: '1px solid #ddd', borderRadius: 8, overflow: 'hidden' }}>
        <table style={{ width: '100%', borderCollapse: 'collapse' }}>
          <thead>
            <tr style={{ background: '#f5f5f5', borderBottom: '2px solid #ddd' }}>
              <th style={{ padding: 12, textAlign: 'left', fontWeight: 600 }}>Listing</th>
              <th style={{ padding: 12, textAlign: 'left', fontWeight: 600 }}>Buyer</th>
              <th style={{ padding: 12, textAlign: 'left', fontWeight: 600 }}>Seller</th>
              <th style={{ padding: 12, textAlign: 'center', fontWeight: 600 }}>Messages</th>
              <th style={{ padding: 12, textAlign: 'left', fontWeight: 600 }}>Last Activity</th>
              <th style={{ padding: 12, textAlign: 'left', fontWeight: 600 }}>Created</th>
            </tr>
          </thead>
          <tbody>
            {filteredConversations.length === 0 ? (
              <tr>
                <td colSpan={6} style={{ padding: 40, textAlign: 'center', color: '#999' }}>
                  No conversations found
                </td>
              </tr>
            ) : (
              filteredConversations.map((conv) => (
                <tr key={conv.id} style={{ borderBottom: '1px solid #eee' }}>
                  <td style={{ padding: 12 }}>
                    <div style={{ fontWeight: 500 }}>{conv.listing.title}</div>
                    <div style={{ fontSize: 12, color: '#666' }}>
                      PKR {conv.listing.price.toLocaleString()} • {conv.listing.listing_type || 'sale'}
                    </div>
                  </td>
                  <td style={{ padding: 12 }}>
                    <div>{conv.buyer.full_name || 'Unknown'}</div>
                    {conv.buyer.is_verified && (
                      <span style={{ fontSize: 12, color: '#27ae60' }}>✓ Verified</span>
                    )}
                  </td>
                  <td style={{ padding: 12 }}>
                    <div>{conv.seller.full_name || conv.seller.shop_name || 'Unknown'}</div>
                    {conv.seller.is_verified && (
                      <span style={{ fontSize: 12, color: '#27ae60' }}>✓ Verified</span>
                    )}
                  </td>
                  <td style={{ padding: 12, textAlign: 'center' }}>
                    <span
                      style={{
                        display: 'inline-block',
                        padding: '4px 12px',
                        background: '#e3f2fd',
                        color: '#1976d2',
                        borderRadius: 12,
                        fontSize: 14,
                        fontWeight: 500,
                      }}
                    >
                      {conv.message_count}
                    </span>
                  </td>
                  <td style={{ padding: 12 }}>{formatDate(conv.last_message_at)}</td>
                  <td style={{ padding: 12, fontSize: 14, color: '#666' }}>
                    {new Date(conv.created_at).toLocaleDateString()}
                  </td>
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>

      <div style={{ marginTop: 16, padding: 12, background: '#f9f9f9', borderRadius: 4, fontSize: 14, color: '#666' }}>
        Showing {filteredConversations.length} of {conversations.length} conversations
      </div>
    </div>
  );
}
