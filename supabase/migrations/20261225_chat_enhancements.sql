-- Chat Module Enhancements
-- Adds message status tracking and conversation metadata

-- Add message status columns
ALTER TABLE public.messages 
ADD COLUMN IF NOT EXISTS delivered_at TIMESTAMPTZ,
ADD COLUMN IF NOT EXISTS read_at TIMESTAMPTZ;

-- Add conversation metadata columns
ALTER TABLE public.conversations 
ADD COLUMN IF NOT EXISTS last_message TEXT,
ADD COLUMN IF NOT EXISTS last_message_at TIMESTAMPTZ,
ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();

-- Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_messages_conversation_created 
  ON public.messages(conversation_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_messages_sender 
  ON public.messages(sender_id);

CREATE INDEX IF NOT EXISTS idx_messages_unread 
  ON public.messages(conversation_id, read_at) 
  WHERE read_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_conversations_buyer_updated 
  ON public.conversations(buyer_id, updated_at DESC);

CREATE INDEX IF NOT EXISTS idx_conversations_seller_updated 
  ON public.conversations(seller_id, updated_at DESC);

CREATE INDEX IF NOT EXISTS idx_conversations_listing 
  ON public.conversations(listing_id);

-- Function to update conversation metadata on new message
CREATE OR REPLACE FUNCTION update_conversation_on_message()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE public.conversations 
  SET last_message = NEW.text,
      last_message_at = NEW.created_at,
      updated_at = NEW.created_at
  WHERE id = NEW.conversation_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger to automatically update conversation
DROP TRIGGER IF EXISTS messages_update_conversation ON public.messages;
CREATE TRIGGER messages_update_conversation
  AFTER INSERT ON public.messages
  FOR EACH ROW 
  EXECUTE FUNCTION update_conversation_on_message();

-- Function to get unread count for a user
CREATE OR REPLACE FUNCTION get_unread_count(user_uuid UUID)
RETURNS INTEGER AS $$
  SELECT COUNT(*)::INTEGER
  FROM public.messages m
  INNER JOIN public.conversations c ON m.conversation_id = c.id
  WHERE (c.buyer_id = user_uuid OR c.seller_id = user_uuid)
    AND m.sender_id != user_uuid
    AND m.read_at IS NULL;
$$ LANGUAGE sql SECURITY DEFINER;

-- Function to mark conversation messages as read
CREATE OR REPLACE FUNCTION mark_conversation_read(conv_id UUID, user_uuid UUID)
RETURNS VOID AS $$
  UPDATE public.messages
  SET read_at = NOW()
  WHERE conversation_id = conv_id
    AND sender_id != user_uuid
    AND read_at IS NULL;
$$ LANGUAGE sql SECURITY DEFINER;

-- Function to get unread counts by conversation for a user
CREATE OR REPLACE FUNCTION get_unread_counts_by_conversation(user_uuid UUID)
RETURNS TABLE(conversation_id UUID, count BIGINT) AS $$
  SELECT m.conversation_id, COUNT(*)
  FROM public.messages m
  INNER JOIN public.conversations c ON m.conversation_id = c.id
  WHERE (c.buyer_id = user_uuid OR c.seller_id = user_uuid)
    AND m.sender_id != user_uuid
    AND m.read_at IS NULL
  GROUP BY m.conversation_id;
$$ LANGUAGE sql SECURITY DEFINER;

COMMENT ON FUNCTION update_conversation_on_message() IS 'Updates conversation last_message and timestamp when new message is inserted';
COMMENT ON FUNCTION get_unread_count(UUID) IS 'Returns total unread message count for a user across all conversations';
COMMENT ON FUNCTION get_unread_counts_by_conversation(UUID) IS 'Returns unread message count per conversation for a user';
COMMENT ON FUNCTION mark_conversation_read(UUID, UUID) IS 'Marks all messages in a conversation as read for the given user';
