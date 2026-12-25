# ⚠️ CRITICAL: Apply Database Migration for Chat

## Why This Is Needed
The chat feature won't work without these database changes. The errors you see are because the new columns don't exist yet.

---

## 📋 Step-by-Step Guide

### Step 1: Open Supabase Dashboard
1. Go to: https://supabase.com/dashboard
2. Log in to your account
3. Select your **Agriwheel** project

### Step 2: Open SQL Editor
1. Click on **"SQL Editor"** in the left sidebar (icon looks like </> or database symbol)
2. Click **"+ New Query"** button at the top

### Step 3: Copy This SQL Code

**COPY THE ENTIRE CODE BELOW** (click the code block and press Ctrl+A, then Ctrl+C):

```sql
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
```

### Step 4: Paste and Run
1. **Paste** the code into the SQL Editor (Ctrl+V)
2. Click the **"Run"** button (or press Ctrl+Enter)
3. Wait for the success message

### Step 5: Verify Success
You should see a message like:
- ✅ "Success. No rows returned"
- Or a list of successful commands

If you see any errors, **copy the error message and send it to me**.

### Step 6: Restart the App
1. Close the app on your phone completely (swipe it away from recent apps)
2. Open it again
3. The chat feature should now work!

---

## ✅ What This Migration Does

1. **Adds message tracking columns**: `delivered_at`, `read_at`
2. **Adds conversation metadata**: `last_message`, `last_message_at`, `updated_at`
3. **Creates performance indexes**: Makes queries faster
4. **Adds helper functions**: For unread counts and marking messages as read
5. **Creates automatic trigger**: Updates conversation when new message arrives

---

## 🚨 If You See Errors

**Common Error 1**: "column already exists"
- **Solution**: This is OK! It means the migration was already partially applied. Continue to the next line.

**Common Error 2**: "permission denied"
- **Solution**: Make sure you're logged in as the project owner/admin

**Common Error 3**: "relation does not exist"
- **Solution**: The conversations or messages table might not exist. Send me a screenshot.

---

## 📸 Need Help?

If you see any errors:
1. Take a screenshot of the error
2. Copy the error text
3. Send it to me and I'll help you fix it

---

**Once this migration is applied, the chat will work properly - messages will sync between buyer and seller in real-time!**
