-- ==============================================================
-- OXI E16 Remote Codec for Reason — Version 1.4
--
-- SCENE SWITCHING MECHANISM:
--   remote_set_state() fires whenever items change, including on
--   scope activation. We loop changed_items (ipairs array) looking
--   for any Scene PC item (indices 17–32). For each one found, we
--   call remote.get_item_state() and check is_enabled. If enabled,
--   that scope is now active — we store the pending PC number.
--
--   remote_deliver_midi() then sends the PC once and clears the
--   pending value, following the canonical SDK "machine state"
--   pattern (same as the LCD example in the SDK docs).
--
-- E16 HARDWARE SETUP:
--   Conf > MIDI > PC Channel = 8  (zero-indexed: 7)
--   PC receive port          = USB1
--   Encoders                 = CC 1–16, MIDI Channel 1
-- ==============================================================

E16_PC_CHANNEL  = 7   -- Channel 8, zero-indexed
ENCODER_CHANNEL = 0   -- Channel 1, zero-indexed
ENCODER_CC = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16 }

-- Item index ranges (1-based):
--   1–16  : Encoder 1–16  (input + output, 0–127)
--   17–32 : Scene 1–16 PC (output only, min=max=N-1)
SCENE_ITEM_BASE = 17   -- index of "Scene 1 PC"


-- ==============================================================
-- ITEMS
-- ==============================================================

ITEMS = {}

for i = 1, 16 do
  ITEMS[i] = {
    name   = "Encoder " .. i,
    input  = "value",
    output = "value",
    min    = 0,
    max    = 127
  }
end

for i = 1, 16 do
  local pc_value = i - 1  -- Scene 1 = PC 0, Scene 2 = PC 1, etc.
  ITEMS[SCENE_ITEM_BASE - 1 + i] = {
    name   = "Scene " .. i .. " PC",
    output = "value",
    min    = pc_value,
    max    = pc_value
  }
end


-- ==============================================================
-- AUTO_INPUTS
-- ==============================================================

AUTO_INPUTS = {}

for i = 1, 16 do
  AUTO_INPUTS[i] = {
    pattern = string.format("b%x %02x xx", ENCODER_CHANNEL, ENCODER_CC[i]),
    name    = "Encoder " .. i,
    value   = "x"
  }
end


-- ==============================================================
-- remote_init
-- ==============================================================

function remote_init(manufacturer, model)
  remote.define_items(ITEMS)
  remote.define_auto_inputs(AUTO_INPUTS)
  -- No AUTO_OUTPUTS: we handle PC output manually in remote_deliver_midi
end


-- ==============================================================
-- STATE GLOBALS
-- g_pending_pc  : PC number (0–15) waiting to be sent, or -1 if none
-- g_sent_pc     : last PC we actually sent (to avoid re-sending)
-- ==============================================================

g_pending_pc = -1
g_sent_pc    = -1


-- ==============================================================
-- remote_prepare_for_use
-- Called once on controller enable. Reset state.
-- ==============================================================

function remote_prepare_for_use()
  g_pending_pc = -1
  g_sent_pc    = -1
  return {}
end


-- ==============================================================
-- remote_set_state(changed_items)
--
-- SDK: changed_items is an ipairs-iterable array of item indices.
-- Called regularly — including on scope activation — even when
-- no items changed (called with empty table in that case).
--
-- We look for Scene PC items (indices 17–32). When one appears
-- in changed_items and its is_enabled == true, that scope is now
-- active. We store the corresponding PC number as g_pending_pc.
-- ==============================================================

function remote_set_state(changed_items)
  for i, item_index in ipairs(changed_items) do
    if item_index >= SCENE_ITEM_BASE and item_index <= SCENE_ITEM_BASE + 15 then
      local state = remote.get_item_state(item_index)
      if state ~= nil and state.is_enabled then
        -- PC number = scene index - 1  (Scene 1 PC → PC 0, Scene 2 PC → PC 1, …)
        g_pending_pc = item_index - SCENE_ITEM_BASE
      end
    end
  end
end


-- ==============================================================
-- remote_deliver_midi(max_bytes, port)
--
-- SDK: called by Reason when it's time to send MIDI output.
-- We send g_pending_pc if it differs from the last sent value,
-- then clear the pending state (canonical "machine state" pattern).
-- ==============================================================

function remote_deliver_midi(max_bytes, port)
  local events = {}

  if g_pending_pc >= 0 and g_pending_pc ~= g_sent_pc then
    table.insert(events, { 0xC0 + E16_PC_CHANNEL, g_pending_pc })
    g_sent_pc    = g_pending_pc
    g_pending_pc = -1
  end

  return events
end


-- ==============================================================
-- remote_release_from_use
-- ==============================================================

function remote_release_from_use()
  return {}
end
