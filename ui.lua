local _G = _G or getfenv(0)

local resizes = {
  MainMenuBar, MainMenuExpBar, MainMenuBarMaxLevelBar,
  ReputationWatchBar, ReputationWatchStatusBar,
}

local frames = {
  BonusActionBarTexture0, BonusActionBarTexture1,
  ShapeshiftBarLeft, ShapeshiftBarMiddle, ShapeshiftBarRight,
  MainMenuMaxLevelBar2, MainMenuMaxLevelBar3,
}

local textures = {
  MainMenuBarTexture0, MainMenuBarTexture1,
  MainMenuXPBarTexture2, MainMenuXPBarTexture3,
  ReputationWatchBarTexture2, ReputationWatchBarTexture3,
  ReputationXPBarTexture2, ReputationXPBarTexture3,
  SlidingActionBarTexture0, SlidingActionBarTexture1,
}

local normtextures = {
  ShapeshiftButton1, ShapeshiftButton2,
  ShapeshiftButton3, ShapeshiftButton4,
  ShapeshiftButton5, ShapeshiftButton6,
}

-- general function to hide textures and frames
local function hide(frame, texture)
  if not frame then return end

  if texture and texture == 1 and frame.SetTexture then
    frame:SetTexture("")
  elseif texture and texture == 2 and frame.SetNormalTexture then
    frame:SetNormalTexture("")
  else
    frame:ClearAllPoints()
    frame.Show = function() return end
    frame:Hide()
  end
end

-- reduce actionbar size
for id, frame in pairs(resizes) do frame:SetWidth(488) end

  -- hide reduced frames
for id, frame in pairs(frames) do hide(frame) end

-- clear reduced textures
for id, frame in pairs(textures) do hide(frame, 1) end

-- clear some button textures
for id, frame in pairs(normtextures) do hide(frame, 2) end

-- create a jump button
ActionButtonJmp = CreateFrame("CheckButton", "ActionButtonJmp", MainMenuBarArtFrame, "ActionButtonTemplate")

-- raise the default mouseover tooltip (~189px) vertical
local tooltip_default_anchor = GameTooltip_SetDefaultAnchor
-- override default tooltip anchor to keep it above the action buttons
function GameTooltip_SetDefaultAnchor(tooltip, parent)
  tooltip_default_anchor(tooltip, parent)
  tooltip:ClearAllPoints()
  tooltip:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT",
    -CONTAINER_OFFSET_X - 13,
    CONTAINER_OFFSET_Y + 189)
end

-- main controller UI frame
local ui = CreateFrame("Frame", "WoWControllerUI", UIParent)
-- forward declaration: the on-screen keyboard is created further below
local kb
ui:RegisterEvent("PLAYER_ENTERING_WORLD")
-- hook frame position management once the player enters the world
ui:SetScript("OnEvent", function()
  -- update ui when frame positions get managed
  ui.manage_positions_hook = UIParent_ManageFramePositions
  UIParent_ManageFramePositions = ui.manage_positions
  ui:UnregisterAllEvents()
end)

-- run one initial layout pass, then stop updating
ui:SetScript("OnUpdate", function()
  -- update ui once the first frame is shown
  UIParent_ManageFramePositions()
  ui.chat_layout_normal()
  this:Hide()
end)

local actionhide = CreateFrame("Frame", "WoWControllerActionHide", BonusActionBarFrame)
actionhide.buttons = {}

-- show bonus/normal action buttons when the bonus bar is shown
actionhide:SetScript("OnShow", function()
  for button, bonus in pairs(this.buttons) do
    if button:GetID() ~= 0 then
      button:EnableMouse(bonus)
      button:SetAlpha(bonus)
    end
  end
end)

-- restore normal/bonus button visibility when the bonus bar is hidden
actionhide:SetScript("OnHide", function()
  for button, bonus in pairs(this.buttons) do
    if button:GetID() ~= 0 then
      button:EnableMouse(bonus == 0 and 1 or 0)
      button:SetAlpha(bonus == 0 and 1 or 0)
    end
  end
end)

-- reposition and skin a single action button (or resolve id to normal+bonus)
ui.manage_button = function(self, frame, pos, x, y, image, bonus)
  if frame and tonumber(frame) then
    self:manage_button(_G["ActionButton" .. frame], pos, x, y, image)
    self:manage_button(_G["BonusActionButton" .. frame], pos, x, y, image, true)
    return
  end

  if pos == "DISABLED" then
    frame.Show = function() return end
    frame:ClearAllPoints()
    frame:Hide()
    return
  end

  -- add button to actionhide registry
  actionhide.buttons[frame] = bonus and 1 or 0

  -- set button scale and set position
  local scale = image == "" and 1 or 1.2
  local revscale = scale == 1 and 1.2 or 1
  frame:SetScale(scale)
  frame:ClearAllPoints()
  frame:SetPoint("CENTER", UIParent, pos, x*revscale, y*revscale)

  -- hide keybind text
  _G[frame:GetName().."HotKey"]:Hide()

  -- add keybind icon
  if not frame.keybind_icon then
    frame.keybind_icon = CreateFrame("Frame", nil, frame)
    frame.keybind_icon:SetFrameLevel(255)
    frame.keybind_icon:SetAllPoints(frame)

    frame.keybind_icon.tex = frame.keybind_icon:CreateTexture(nil, "OVERLAY")
    frame.keybind_icon.tex:SetTexture(image)
    frame.keybind_icon.tex:SetPoint("TOPRIGHT", frame.keybind_icon, "TOPRIGHT", 0, 0)
    frame.keybind_icon.tex:SetWidth(16)
    frame.keybind_icon.tex:SetHeight(16)

    -- handle out of range as desaturation of keybind and icon
    _G[frame:GetName().."HotKey"].SetVertexColor = function(self, r, g, b, a)
      if r == 1.0 and g == 0.1 and b == 0.1 then
        _G[frame:GetName().."Icon"]:SetDesaturated(true)
        frame.keybind_icon.tex:SetDesaturated(true)
      else
        _G[frame:GetName().."Icon"]:SetDesaturated(false)
        frame.keybind_icon.tex:SetDesaturated(false)
      end
    end
  end
end

-- style the dedicated jump action button
ui.manage_jump_button = function(self, frame)
  local icon = _G[frame:GetName().."Icon"]
  local name = _G[frame:GetName().."Name"]

  icon:Show()
  icon:SetTexture("Interface\\Icons\\inv_gizmo_rocketboot_01")
  icon.SetTexture = function() return end
  icon.Hide = function() return end

  name:SetPoint("BOTTOM", 0, 5)
  name:SetText("Jump")
  name.SetText = function() return end

  frame:Show()
  frame.Hide = function() return end
  frame.GetID = function() return 0 end
end

local buttonmap = {
   -- dummy jump button
   { ActionButtonJmp, "BOTTOMRIGHT", -220,  45, "Interface\\AddOns\\WoWController\\img\\a" },

   -- right controls
   { 1, "BOTTOMRIGHT", -220, 135, "Interface\\AddOns\\WoWController\\img\\y" },
   { 2, "BOTTOMRIGHT", -265,  90, "Interface\\AddOns\\WoWController\\img\\x" },
   { 3, "BOTTOMRIGHT", -175,  90, "Interface\\AddOns\\WoWController\\img\\b" },
   { 4, "BOTTOMRIGHT", -220,  90, "" },

   -- left controls
   { 5, "BOTTOMLEFT",  220, 135, "Interface\\AddOns\\WoWController\\img\\up" },
   { 6, "BOTTOMLEFT",  220,  90, "" },
   { 7, "BOTTOMLEFT", 265,  90, "Interface\\AddOns\\WoWController\\img\\right" },
   { 8, "BOTTOMLEFT", 220,  45, "Interface\\AddOns\\WoWController\\img\\down" },
   { 9, "BOTTOMLEFT", 175,  90, "Interface\\AddOns\\WoWController\\img\\left" },

   -- disabled
   { 10, "DISABLED" },
   { 11, "DISABLED" },
   { 12, "DISABLED" },
}

-- snapshot a frame's current anchors/scale/size
-- save a frame's position/size/scale so it can be restored later
ui.chat_save_position = function(frame)
  local saved = { points = {}, scale = frame:GetScale(), width = frame:GetWidth(), height = frame:GetHeight() }
  local n = frame:GetNumPoints()
  for i = 1, n do
    local point, relativeTo, relativePoint, x, y = frame:GetPoint(i)
    table.insert(saved.points, { point = point, relativeTo = relativeTo or "UIParent", relativePoint = relativePoint or point, x = x or 0, y = y or 0 })
  end
  return saved
end

-- restore a snapshot made by ui.chat_save_position
-- restore a previously saved frame position/size/scale
ui.chat_restore_position = function(frame, saved)
  if not saved then return end
  frame:ClearAllPoints()
  for i = 1, table.getn(saved.points) do
    local p = saved.points[i]
    frame:SetPoint(p.point, p.relativeTo, p.relativePoint, p.x, p.y)
  end
  if saved.scale then frame:SetScale(saved.scale) end
  if saved.width then frame:SetWidth(saved.width) end
  if saved.height then frame:SetHeight(saved.height) end
end

-- scroll buttons for fullscreen chat
local chatScrollUp = CreateFrame("Button", "WoWControllerChatScrollUp", UIParent, "UIPanelButtonTemplate")
chatScrollUp:SetWidth(80)
chatScrollUp:SetHeight(40)
chatScrollUp:SetPoint("RIGHT", UIParent, "RIGHT", -20, -149)
chatScrollUp:SetText("Up")
chatScrollUp:SetFrameStrata("FULLSCREEN")
chatScrollUp:SetFrameLevel(60)
chatScrollUp:Hide()
chatScrollUp:SetScript("OnClick", function() ChatFrame1:ScrollUp() end)

local chatScrollDown = CreateFrame("Button", "WoWControllerChatScrollDown", UIParent, "UIPanelButtonTemplate")
chatScrollDown:SetWidth(80)
chatScrollDown:SetHeight(40)
chatScrollDown:SetPoint("RIGHT", UIParent, "RIGHT", -20, -199)
chatScrollDown:SetText("Down")
chatScrollDown:SetFrameStrata("FULLSCREEN")
chatScrollDown:SetFrameLevel(60)
chatScrollDown:Hide()
chatScrollDown:SetScript("OnClick", function() ChatFrame1:ScrollDown() end)

-- chat window layout: 5cm inset from the right edge, above the right action buttons
-- apply the normal (non-fullscreen) chat layout
ui.chat_layout_normal = function()
  ChatFrameEditBox:ClearAllPoints()
  ChatFrameEditBox:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -189, 426)
  ChatFrameEditBox:SetWidth(300)
  ChatFrameEditBox:SetScale(1)

  if ChatFrame1.oskSavedPos then
    -- restore the position it had just before maximizing
    ui.chat_restore_position(ChatFrame1, ChatFrame1.oskSavedPos)
    ChatFrame1.oskSavedPos = nil
  elseif not ChatFrame1.oskNormalApplied then
    ChatFrame1:SetScale(1)
    ChatFrame1:ClearAllPoints()
    ChatFrame1:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -189, 246)
    ChatFrame1:SetWidth(300)
    ChatFrame1:SetHeight(180)
  end
  ChatFrame1.oskNormalApplied = 1

  -- keep the keyboard visible while it is being used by a non-chat edit box
  if kb and kb.mode ~= "generic" and WoWControllerKeyboard then
    WoWControllerKeyboard:Hide()
  end
  if chatScrollUp then chatScrollUp:Hide() end
  if chatScrollDown then chatScrollDown:Hide() end
end

-- chat window layout: enlarged for the on-screen keyboard
-- apply the fullscreen/zoomed chat layout and show the OSK
ui.chat_layout_zoom = function()
  ui.chat_save_layers()
  if ui.osk_restore_target then ui.osk_restore_target() end
  if ui.osk_keyboard_bottom then ui.osk_keyboard_bottom() end
  if not ChatFrame1.oskSavedPos then
    ChatFrame1.oskSavedPos = ui.chat_save_position(ChatFrame1)
  end
  ChatFrame1.oskNormalApplied = nil
  ChatFrameEditBox:ClearAllPoints()
  ChatFrameEditBox:SetPoint("TOP", UIParent, "TOP", 0, -10)
  ChatFrameEditBox:SetWidth(300)
  ChatFrameEditBox:SetScale(2)

  ChatFrame1:SetScale(2)
  ChatFrame1:ClearAllPoints()
  ChatFrame1:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 0, 0)
  ChatFrame1:SetPoint("BOTTOMRIGHT", UIParent, "RIGHT", 0, -14)

  if WoWControllerKeyboard then
    WoWControllerKeyboard:Show()
    WoWControllerKeyboard:SetFrameLevel(50)
    WoWControllerKeyboard:Raise()
  end
  if chatScrollUp then chatScrollUp:Show() end
  if chatScrollDown then chatScrollDown:Show() end
end

-- remember the default draw order so the zoom can be undone
-- save chat frame strata/levels before raising them for fullscreen mode
ui.chat_save_layers = function()
  if ChatFrame1.oskStrata then return end

  ChatFrame1.oskStrata = ChatFrame1:GetFrameStrata()
  ChatFrame1.oskLevel = ChatFrame1:GetFrameLevel()
  ChatFrame1Tab.oskStrata = ChatFrame1Tab:GetFrameStrata()
  ChatFrame1Tab.oskLevel = ChatFrame1Tab:GetFrameLevel()
  ChatFrameEditBox.oskStrata = ChatFrameEditBox:GetFrameStrata()
  ChatFrameEditBox.oskLevel = ChatFrameEditBox:GetFrameLevel()
  ChatFrame1.oskHelper.oskStrata = ChatFrame1.oskHelper:GetFrameStrata()
  ChatFrame1.oskHelper.oskLevel = ChatFrame1.oskHelper:GetFrameLevel()
  if QuestLogFrame then
    QuestLogFrame.oskStrata = QuestLogFrame:GetFrameStrata()
    QuestLogFrame.oskLevel = QuestLogFrame:GetFrameLevel()
  end
  for i = 1, 5 do
    local bag = _G["ContainerFrame" .. i]
    if bag then
      bag.oskStrata = bag:GetFrameStrata()
      bag.oskLevel = bag:GetFrameLevel()
    end
  end
  for i = 1, 4 do
    local popup = _G["StaticPopup" .. i]
    if popup then
      popup.oskStrata = popup:GetFrameStrata()
      popup.oskLevel = popup:GetFrameLevel()
    end
  end
end

-- lift the chat above the normal UI while the keyboard is open
-- raise chat-related frames above normal UI for fullscreen mode
ui.chat_raise = function()
  -- FULLSCREEN is above DIALOG/HIGH/MEDIUM/BACKGROUND, tooltips stay on top
  ChatFrame1:SetFrameStrata("FULLSCREEN")
  ChatFrame1:SetFrameLevel(20)
  ChatFrame1:Raise()

  ChatFrame1Tab:SetFrameStrata("FULLSCREEN")
  ChatFrame1Tab:SetFrameLevel(ChatFrame1:GetFrameLevel() + 1)

  ChatFrameEditBox:SetFrameStrata("FULLSCREEN")
  ChatFrameEditBox:SetFrameLevel(ChatFrame1:GetFrameLevel() + 2)
  ChatFrameEditBox:Raise()

  ChatFrame1.oskHelper:SetFrameStrata("FULLSCREEN")
  ChatFrame1.oskHelper:SetFrameLevel(ChatFrame1:GetFrameLevel() - 1)

  if QuestLogFrame then
    QuestLogFrame:SetFrameStrata("FULLSCREEN")
    QuestLogFrame:Raise()
  end
  for i = 1, 5 do
    local bag = _G["ContainerFrame" .. i]
    if bag then
      bag:SetFrameStrata("FULLSCREEN")
      bag:Raise()
    end
  end
  for i = 1, 4 do
    local popup = _G["StaticPopup" .. i]
    if popup then
      popup:SetFrameStrata("FULLSCREEN")
      popup:Raise()
    end
  end
  if chatScrollUp then chatScrollUp:Raise() end
  if chatScrollDown then chatScrollDown:Raise() end
end

-- restore chat frame strata/levels after leaving fullscreen mode
ui.chat_restore_layers = function()
  if not ChatFrame1.oskStrata then return end

  ChatFrame1:SetFrameStrata(ChatFrame1.oskStrata)
  ChatFrame1:SetFrameLevel(ChatFrame1.oskLevel)
  ChatFrame1Tab:SetFrameStrata(ChatFrame1Tab.oskStrata)
  ChatFrame1Tab:SetFrameLevel(ChatFrame1Tab.oskLevel)
  ChatFrameEditBox:SetFrameStrata(ChatFrameEditBox.oskStrata)
  ChatFrameEditBox:SetFrameLevel(ChatFrameEditBox.oskLevel)
  ChatFrame1.oskHelper:SetFrameStrata(ChatFrame1.oskHelper.oskStrata)
  ChatFrame1.oskHelper:SetFrameLevel(ChatFrame1.oskHelper.oskLevel)
  if QuestLogFrame and QuestLogFrame.oskStrata then
    QuestLogFrame:SetFrameStrata(QuestLogFrame.oskStrata)
    QuestLogFrame:SetFrameLevel(QuestLogFrame.oskLevel)
    QuestLogFrame.oskStrata = nil
    QuestLogFrame.oskLevel = nil
  end
  for i = 1, 5 do
    local bag = _G["ContainerFrame" .. i]
    if bag and bag.oskStrata then
      bag:SetFrameStrata(bag.oskStrata)
      bag:SetFrameLevel(bag.oskLevel)
      bag.oskStrata = nil
      bag.oskLevel = nil
    end
  end
  for i = 1, 4 do
    local popup = _G["StaticPopup" .. i]
    if popup and popup.oskStrata then
      popup:SetFrameStrata(popup.oskStrata)
      popup:SetFrameLevel(popup.oskLevel)
      popup.oskStrata = nil
      popup.oskLevel = nil
    end
  end
end

-- hook a frame's OnShow to raise it above fullscreen chat when needed
local function hook_frame_raise(frame)
  if not frame or frame.oskHooked then return end
  frame.oskHooked = 1
  local old = frame:GetScript("OnShow")
  frame:SetScript("OnShow", function()
    if old then old() end
    if ChatFrame1.oskHelper and ChatFrame1.oskHelper.state == 1 then
      if not frame.oskStrata then
        frame.oskStrata = frame:GetFrameStrata()
        frame.oskLevel = frame:GetFrameLevel()
      end
      frame:SetFrameStrata("FULLSCREEN")
      frame:Raise()
    end
  end)
end

-- install fullscreen-chat overlay hooks for quest log, bags, and popups
local function hook_chat_overlay_frames()
  hook_frame_raise(QuestLogFrame)
  for i = 1, 5 do
    hook_frame_raise(_G["ContainerFrame" .. i])
  end
  for i = 1, 4 do
    hook_frame_raise(_G["StaticPopup" .. i])
  end
end

hook_chat_overlay_frames()
local overlayHook = CreateFrame("Frame")
overlayHook:RegisterEvent("ADDON_LOADED")
-- retry overlay hooks when relevant Blizzard addons load
overlayHook:SetScript("OnEvent", function()
  if arg1 == "Blizzard_QuestLog" then hook_chat_overlay_frames() end
end)

-- click anywhere on the chat window to toggle the on-screen keyboard
ChatFrame1.oskHelper = CreateFrame("Button", nil, UIParent)
ChatFrame1.oskHelper:SetFrameStrata("BACKGROUND")
ChatFrame1.oskHelper:SetAllPoints(ChatFrame1)
-- toggle chat edit box visibility when clicking the chat area
ChatFrame1.oskHelper:SetScript("OnClick", function()
  if not ChatFrameEditBox:IsVisible() then
    ChatFrameEditBox:Show()
    ChatFrameEditBox:Raise()
  else
    ChatFrameEditBox:Hide()
  end
end)

-- watch chat edit box visibility to enter/exit fullscreen chat mode
ChatFrame1.oskHelper:SetScript("OnUpdate", function()
  if ChatFrameEditBox:IsVisible() then
    if this.state ~= 1 then
      -- chat takes over from any generic edit box
      kb.pending = nil
      kb.target = ChatFrameEditBox or ChatFrame1EditBox
      kb.mode = "chat"

      ui.chat_save_layers()
      ui.chat_layout_zoom()

      FCF_SetWindowColor(ChatFrame1, 0,0,0)
      FCF_SetWindowAlpha(ChatFrame1, .5)

      ui.chat_raise()
      this.state = 1

      -- hand keyboard input to the on-screen keyboard
      if kb.controller_mode and kb.target then kb.target:ClearFocus() end
    end
  elseif this.state ~= 0 then
    ui.chat_restore_layers()
    ui.chat_layout_normal()

    FCF_SetWindowColor(ChatFrame1, 0,0,0)
    FCF_SetWindowAlpha(ChatFrame1, 0)

    this.state = 0
    if kb.mode == "chat" then
      kb.target = nil
      kb.mode = nil
      if WoWControllerKeyboard then WoWControllerKeyboard:Hide() end
      if kb.highlight then kb.highlight:Hide() end
    end
  end
end)

-- on-screen keyboard shown when chat is zoomed/fullscreen
local KB_BOTTOM_OFFSET = -66

kb = CreateFrame("Frame", "WoWControllerKeyboard", UIParent)
kb:SetFrameStrata("FULLSCREEN")
kb:SetWidth(912)
kb:SetHeight(200)
kb:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, KB_BOTTOM_OFFSET)
kb:SetFrameLevel(10)
kb.bg = CreateFrame("Frame", nil, UIParent)
kb.bg:SetFrameStrata("FULLSCREEN")
kb.bg:SetFrameLevel(1)
kb.bg.tex = kb.bg:CreateTexture(nil, "BACKGROUND")
kb.bg.tex:SetAllPoints(kb.bg)
kb.bg.tex:SetTexture(0.08, 0.08, 0.08, 0.95)
kb.bg:SetPoint("TOPLEFT", kb, "TOPLEFT", 0, 192)
kb.bg:SetPoint("BOTTOMRIGHT", kb, "BOTTOMRIGHT", 0, 192)
kb.bg:Hide()
kb:EnableKeyboard(true)
kb:Hide()
kb.keys = {}
kb.selected = 1
kb.columns = 10
kb.controller_mode = true

kb.highlight = CreateFrame("Frame", nil, kb)
kb.highlight:SetFrameLevel(60)
kb.highlight:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 8, insets = { left = 0, right = 0, top = 0, bottom = 0 } })
kb.highlight:SetBackdropColor(1, 1, 0, 0.45)
kb.highlight:SetBackdropBorderColor(1, 1, 1, 1)
kb.highlight:Hide()

-- anchor the keyboard at the bottom of the screen (the chat layout)
ui.osk_keyboard_bottom = function()
  if not WoWControllerKeyboard then return end
  WoWControllerKeyboard:ClearAllPoints()
  WoWControllerKeyboard:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, KB_BOTTOM_OFFSET)
end

-- climb to the top-level window that owns an edit box
ui.osk_top_level = function(frame)
  local f = frame
  while f do
    local parent = f:GetParent()
    if not parent or parent == UIParent or parent == WorldFrame then
      return f
    end
    f = parent
  end
  return frame
end

-- save only the anchors of a window. unlike chat_save_position this does not
-- record size/scale, which may be managed by the window itself.
ui.osk_save_window = function(frame)
  local saved = { points = {} }
  local n = frame:GetNumPoints()
  for i = 1, n do
    local point, relativeTo, relativePoint, x, y = frame:GetPoint(i)
    table.insert(saved.points, {
      point = point,
      relativeTo = relativeTo or "UIParent",
      relativePoint = relativePoint or point,
      x = x or 0,
      y = y or 0,
    })
  end
  return saved
end

-- restore a window shifted out of the keyboard's way
ui.osk_restore_target = function()
  local top = kb.shift_frame
  if top and top.oskGenSaved then
    ui.chat_restore_position(top, top.oskGenSaved)
    top.oskGenSaved = nil
  end
  kb.shift_frame = nil
end

-- lift a window by re-applying its saved anchors with a higher y offset. this
-- keeps opposing anchors (and therefore the frame size) intact.
ui.osk_shift_target = function(eb, need)
  local top = ui.osk_top_level(eb)
  if not top or top == UIParent then return end
  if need <= 0 then return end

  if kb.shift_frame and kb.shift_frame ~= top then
    ui.osk_restore_target()
  end
  if not top.oskGenSaved then
    top.oskGenSaved = ui.osk_save_window(top)
  end
  kb.shift_frame = top

  local saved = top.oskGenSaved
  if table.getn(saved.points) == 0 then
    kb.shift_frame = nil
    return
  end
  top:ClearAllPoints()
  for i = 1, table.getn(saved.points) do
    local p = saved.points[i]
    top:SetPoint(p.point, p.relativeTo, p.relativePoint, p.x, (p.y or 0) + need)
  end
end

-- keep the focused field visible: lift the window just enough to clear the
-- keyboard. the keyboard itself always stays anchored at the bottom.
ui.osk_position_keyboard = function(eb)
  ui.osk_restore_target()
  ui.osk_keyboard_bottom()
  if not eb or not kb.bg then return end

  -- kb.bg sits just above the keys and is a good proxy for the keyboard top
  local kbTop = kb.bg:GetTop()
  local ebBottom = eb:GetBottom()
  if not kbTop or not ebBottom then return end
  if ebBottom >= kbTop + 12 then return end

  local top = ui.osk_top_level(eb)
  if not top or top == UIParent then return end

  local need = kbTop + 12 - ebBottom
  local topTop = top:GetTop()
  local screenH = UIParent:GetTop() or GetScreenHeight()
  if topTop and screenH then
    local room = screenH - topTop
    if need > room then need = room end
  end
  ui.osk_shift_target(eb, need)
end

-- defer opening until the next frame: opening the keyboard from inside an
-- OnShow/SetFocus handler made StaticPopups unresponsive in 1.12
ui.osk_focus_gained = function(eb)
  if not eb then return end
  if eb == ChatFrameEditBox or eb == ChatFrame1EditBox then return end
  kb.pending = eb
end

-- return the edit box currently targeted by the on-screen keyboard
local function kb_editbox()
  return kb.target
end

-- restore focus behavior after OSK input (clear in controller mode)
local function kb_refocus(eb)
  if not eb then return end
  if kb.controller_mode then eb:ClearFocus() else eb:SetFocus() end
end

-- append text to an edit box, respecting its maximum length
local function append_text(eb, text)
  local value = (eb:GetText() or "") .. text
  local max = eb.GetMaxLetters and eb:GetMaxLetters()
  if max and max > 0 and string.len(value) > max then
    value = string.sub(value, 1, max)
  end
  eb:SetText(value)
end

-- insert text into the targeted edit box
local function key_insert(text)
  local eb = kb_editbox()
  if not eb then return end

  -- numeric edit boxes (money, levels, amounts) only accept digits
  if eb.IsNumeric and eb:IsNumeric() and not string.find(text, "^%d+$") then
    kb_refocus(eb)
    return
  end

  -- vanilla has no cursor API, so input is always appended at the end
  append_text(eb, text)
  kb_refocus(eb)
end

-- remove the last character from the targeted edit box
local function key_backspace()
  local eb = kb_editbox()
  if not eb then return end
  eb:SetText(string.sub(eb:GetText() or "", 1, -2))
  kb_refocus(eb)
end

-- clear the targeted edit box
local function key_clear()
  local eb = kb_editbox()
  if not eb then return end
  eb:SetText("")
  kb_refocus(eb)
end

-- call a script handler of an edit box (vanilla passes the frame via 'this')
local function call_script(eb, name)
  local handler = eb:GetScript(name)
  if not handler then return end
  local prev_this = this
  this = eb
  local ok, err = pcall(handler)
  this = prev_this
  if not ok then error(err) end
end

-- move to the next field through the edit box's own tab handler
local function key_tab()
  local eb = kb_editbox()
  if not eb then return end
  call_script(eb, "OnTabPressed")
end

-- forward escape to the field (dismiss popups, leave the field) and close
local function key_escape()
  local eb = kb_editbox()
  if eb then call_script(eb, "OnEscapePressed") end
  ui.osk_close()
end

-- confirm input: send chat, add a newline, or forward enter to the field
local function key_enter()
  local eb = kb_editbox()
  if not eb then return end

  if eb == ChatFrameEditBox or eb == ChatFrame1EditBox then
    if ChatEdit_SendText then ChatEdit_SendText(eb, 1) end
    eb:SetText("")
    ui.osk_close()
    return
  end

  -- multiline fields get a line break instead of a submit
  if eb.IsMultiLine and eb:IsMultiLine() then
    append_text(eb, "\n")
    kb_refocus(eb)
    return
  end

  local target = eb
  call_script(eb, "OnEnterPressed")

  -- handlers such as the mail recipient move focus to the next field;
  -- that request is queued and must keep the keyboard open
  if kb.pending and kb.pending ~= target then return end

  if kb.target == target then
    ui.osk_close()
  end
end

-- create an OSK button and register it in the keyboard grid
local function make_key(text, w, h, x, y, onclick, zone, row, col)
  local b = CreateFrame("Button", nil, kb, "UIPanelButtonTemplate")
  b:SetWidth(w)
  b:SetHeight(h)
  b:SetPoint("TOPLEFT", kb, "TOPLEFT", x, y)
  b:SetText(text)
  local action = onclick or function() key_insert(text) end
  b.osk_action = action
  b.osk_zone = zone
  b.osk_row = row
  b.osk_col = col
  b:SetScript("OnClick", action)
  table.insert(kb.keys, b)
  return b
end

local keyW, keyH, pad = 60, 44, 4
local leftKeyW = 96
local leftX = pad
local rightX = pad + leftKeyW * 2 + pad * 2

local left_rows = {
  { { "say", function() key_insert("/say ") end }, { "party", function() key_insert("/p ") end } },
  { { "raid", function() key_insert("/raid ") end }, { "guild", function() key_insert("/guild ") end } },
}
for r = 1, table.getn(left_rows) do
  local row = left_rows[r]
  for c = 1, table.getn(row) do
    local lk = row[c]
    local x = leftX + (c - 1) * (leftKeyW + pad)
    local y = pad + (r - 1) * (keyH + pad)
    make_key(lk[1], leftKeyW, keyH, x, y, lk[2], "left", r, c)
  end
end

local kb_rows = {
  {"z","x","c","v","b","n","m",",",".","/","!"},
  {"a","s","d","f","g","h","j","k","l",";","?"},
  {"q","w","e","r","t","y","u","i","o","p","_"},
  {"1","2","3","4","5","6","7","8","9","0","="},
}

for r = 1, table.getn(kb_rows) do
  local row = kb_rows[r]
  for c = 1, table.getn(row) do
    local k = row[c]
    local x = rightX + (c - 1) * (keyW + pad)
    local y = pad + (r - 1) * (keyH + pad)
    make_key(k, keyW, keyH, x, y, function() key_insert(k) end, "right", r, c)
  end
end

local rightBottomY = pad + table.getn(kb_rows) * (keyH + pad)
local rightTotalW = table.getn(kb_rows[1]) * (keyW + pad) - pad
local bottomKeys = {
  { "Backspace", key_backspace },
  { "Space", function() key_insert(" ") end },
  { "Clear", key_clear },
  { "Tab", key_tab },
  { "Enter", key_enter },
  { "Close", function() ui.osk_cancel() end },
}
local bottomKeyW = math.floor((rightTotalW - (table.getn(bottomKeys) - 1) * pad) / table.getn(bottomKeys))
for i = 1, table.getn(bottomKeys) do
  local bk = bottomKeys[i]
  local x = rightX + (i - 1) * (bottomKeyW + pad)
  make_key(bk[1], bottomKeyW, keyH, x, rightBottomY, bk[2], "right", 5, i)
end

kb:SetWidth(rightX + table.getn(kb_rows[1]) * (keyW + pad) + pad)
kb:SetHeight(pad + (table.getn(kb_rows) + 1) * (keyH + pad))

-- update the OSK selection highlight to the currently selected key
ui.osk_update_highlight = function()
  local b = kb.keys[kb.selected]
  if not b then kb.highlight:Hide() return end
  kb.highlight:ClearAllPoints()
  kb.highlight:SetAllPoints(b)
  kb.highlight:SetFrameLevel(60)
  kb.highlight:Show()
end

-- move OSK selection by direction across left/right zones
ui.osk_move = function(dx, dy)
  local n = table.getn(kb.keys)
  if n == 0 then return end
  local cur = kb.keys[kb.selected]
  if not cur or not cur.osk_zone then
    kb.selected = 1
    ui.osk_update_highlight()
    return
  end

  local zone, row, col = cur.osk_zone, cur.osk_row, cur.osk_col
  local leftCols, leftMaxRow = 2, 2
  local rightCols, rightMaxRow, rightBottomCols = 11, 5, 6

  local function rightColsForRow(r)
    if r == 5 then return rightBottomCols end
    return rightCols
  end

  if dx == 1 then
    if zone == "left" then
      if col < leftCols then
        col = col + 1
      else
        zone = "right"
        col = 1
        if row > 4 then row = 4 end
      end
    elseif zone == "right" then
      if col < rightColsForRow(row) then col = col + 1 end
    end
  elseif dx == -1 then
    if zone == "right" then
      if col > 1 then
        col = col - 1
      else
        zone = "left"
        col = leftCols
        if row > leftMaxRow then row = leftMaxRow end
      end
    elseif zone == "left" then
      if col > 1 then col = col - 1 end
    end
  elseif dy == 1 then
    if zone == "left" then
      if row < leftMaxRow then row = row + 1 end
    elseif zone == "right" then
      if row < 4 then
        row = row + 1
      elseif row == 4 then
        row = 5
        col = math.floor((col - 1) * rightBottomCols / rightCols) + 1
      end
    end
  elseif dy == -1 then
    if zone == "left" then
      if row > 1 then row = row - 1 end
    elseif zone == "right" then
      if row > 1 and row <= 4 then
        row = row - 1
      elseif row == 5 then
        row = 4
        col = math.floor((col - 1) * rightCols / rightBottomCols) + 1
      end
    end
  end

  for i = 1, n do
    local b = kb.keys[i]
    if b.osk_zone == zone and b.osk_row == row and b.osk_col == col then
      kb.selected = i
      ui.osk_update_highlight()
      return
    end
  end
  ui.osk_update_highlight()
end

-- activate the currently selected OSK key
ui.osk_pick = function()
  local b = kb.keys[kb.selected]
  if not b or not b.osk_action then return end
  b.osk_action()
  if WoWControllerKeyboard and WoWControllerKeyboard:IsVisible() then
    ui.osk_update_highlight()
  end
end

-- open the OSK for any edit box (chat is handled by the chat visibility poll)
ui.osk_open_for = function(eb)
  if not eb or not eb:IsVisible() then return end
  if eb == ChatFrameEditBox or eb == ChatFrame1EditBox then return end

  -- already showing the keyboard for this field
  if kb.target == eb and kb.mode == "generic" and WoWControllerKeyboard and WoWControllerKeyboard:IsVisible() then
    if kb.controller_mode then eb:ClearFocus() end
    return
  end

  -- leaving chat: closing the chat field lets the normal chat layout return
  if ChatFrameEditBox and ChatFrameEditBox:IsVisible() then
    ChatFrameEditBox:Hide()
  end

  kb.target = eb
  kb.mode = "generic"
  kb.selected = 1

  if WoWControllerKeyboard then
    WoWControllerKeyboard:Show()
    WoWControllerKeyboard:SetFrameLevel(50)
    WoWControllerKeyboard:Raise()
  end

  -- keep the focused field visible; only move the keyboard or window when needed
  ui.osk_position_keyboard(eb)
  if ui.osk_update_highlight then ui.osk_update_highlight() end

  -- controller mode: hand keyboard input to the on-screen keyboard
  if kb.controller_mode then eb:ClearFocus() end
end

-- chain the focus-gained script so any edit box opens the OSK
ui.hook_editbox = function(eb)
  if not eb or eb.oskHooked then return end
  if eb == ChatFrameEditBox or eb == ChatFrame1EditBox then return end
  eb.oskHooked = 1

  local gained = eb.GetScript and eb:GetScript("OnEditFocusGained")
  local wrapper = function()
    if gained then gained() end
    ui.osk_focus_gained(eb)
  end
  eb.oskGainedWrapper = wrapper
  eb:SetScript("OnEditFocusGained", wrapper)
end

-- find and hook every edit box, including ones created later
ui.scan_editboxes = function()
  if not EnumerateFrames then return end
  local frame = EnumerateFrames()
  while frame do
    if frame.IsObjectType and frame:IsObjectType("EditBox") then
      ui.hook_editbox(frame)
    end
    frame = EnumerateFrames(frame)
  end
end

-- close the on-screen keyboard and restore the previous layout
ui.osk_close = function()
  local mode = kb.mode
  local eb = kb.target

  kb.pending = nil
  if eb then eb:ClearFocus() end
  kb.target = nil
  kb.mode = nil
  if kb.highlight then kb.highlight:Hide() end
  if WoWControllerKeyboard then WoWControllerKeyboard:Hide() end
  if ui.osk_restore_target then ui.osk_restore_target() end
  if ui.osk_keyboard_bottom then ui.osk_keyboard_bottom() end

  if mode == "chat" then
    if eb then eb:Hide() end
    if ChatFrame1 and ChatFrame1.oskHelper then ChatFrame1.oskHelper.state = 0 end
    if ui.chat_restore_layers then ui.chat_restore_layers() end
    if ui.chat_layout_normal then ui.chat_layout_normal() end
  end
end

-- close the OSK/chat fullscreen mode without sending input
ui.osk_cancel = function()
  ui.osk_close()
end

-- scan for edit boxes at login and whenever an addon (re)loads
local editboxScan = CreateFrame("Frame", nil, UIParent)
editboxScan:RegisterEvent("PLAYER_LOGIN")
editboxScan:RegisterEvent("PLAYER_ENTERING_WORLD")
editboxScan:RegisterEvent("ADDON_LOADED")
editboxScan.elapsed = 0
editboxScan.nextScan = 0
editboxScan:Show()
editboxScan:SetScript("OnEvent", function()
  ui.scan_editboxes()
end)
editboxScan:SetScript("OnUpdate", function()
  -- open the keyboard outside the edit box's own focus/OnShow handler
  if kb.pending then
    local eb = kb.pending
    kb.pending = nil
    ui.osk_open_for(eb)
  end

  this.elapsed = this.elapsed + arg1
  if this.elapsed < this.nextScan then return end
  this.nextScan = this.elapsed + 5
  ui.scan_editboxes()
end)

-- initialize OSK state when shown
kb:SetScript("OnShow", function()
  if kb.bg then kb.bg:Show() end
  kb.selected = 1
  if kb.target then kb.target:ClearFocus() end
  if ui.osk_update_highlight then ui.osk_update_highlight() end
end)
kb:SetScript("OnHide", function()
  if kb.bg then kb.bg:Hide() end
end)

-- close the OSK when the targeted field disappears
kb:SetScript("OnUpdate", function()
  if kb.target and not kb.target:IsVisible() then
    -- another field already took focus: let the pending open replace it
    if kb.pending and kb.pending ~= kb.target then return end
    ui.osk_close()
  end
end)

-- handle keyboard/controller key presses for OSK navigation and actions
kb:SetScript("OnKeyDown", function()
  if not WoWControllerKeyboard:IsVisible() then return end
  local key = arg1
  if key == "LEFT" then ui.osk_move(-1, 0)
  elseif key == "RIGHT" then ui.osk_move(1, 0)
  elseif key == "UP" then ui.osk_move(0, 1)
  elseif key == "DOWN" then ui.osk_move(0, -1)
  elseif key == "ENTER" then ui.osk_pick()
  elseif key == "BACKSPACE" then key_backspace()
  --elseif key == "2" then key_insert(" ")
  --elseif key == "1" then key_backspace()
  elseif key == "ESCAPE" or key == "3" then key_escape()
  end
end)

-- reposition UI elements after Blizzard manages frame positions
ui.manage_positions = function(a1, a2, a3)
  -- run original function first
  ui.manage_positions_hook(a1, a2, a3)

  -- reapply the chat layout after Blizzard repositions the frames
  if ChatFrame1.oskHelper.state == 1 then
    ui.chat_layout_zoom()
  else
    ui.chat_layout_normal()
  end

  -- move and skin all buttons
  for id, button in pairs(buttonmap) do
    ui:manage_button(unpack(button))
  end

  -- skin jump button
  ui:manage_jump_button(ActionButtonJmp)

  -- move pet action bar
  local anchor = MainMenuBarArtFrame
  anchor = MultiBarBottomLeft:IsVisible() and MultiBarBottomLeft or anchor
  anchor = MultiBarBottomRight:IsVisible() and MultiBarBottomRight or anchor
  anchor = ShapeshiftBarFrame:IsVisible() and ShapeshiftBarFrame or anchor
  PetActionBarFrame:ClearAllPoints()
  PetActionBarFrame:SetPoint("BOTTOM", anchor, "TOP", 0, 3)

  -- move shapeshift bar
  local anchor = MainMenuBarArtFrame
  anchor = MultiBarBottomLeft:IsVisible() and MultiBarBottomLeft or anchor
  anchor = MultiBarBottomRight:IsVisible() and MultiBarBottomRight or anchor
  ShapeshiftBarFrame:ClearAllPoints()
  ShapeshiftBarFrame:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", 15, -5)

  -- move normal action bars
  MultiBarBottomLeft:ClearAllPoints()
  MultiBarBottomLeft:SetPoint("BOTTOM", MainMenuBar, "TOP", 0, 20)

  MultiBarBottomRight:ClearAllPoints()
  MultiBarBottomRight:SetPoint("BOTTOM", MultiBarBottomLeft, "TOP", 0, 5)

  -- experience bar
  MainMenuXPBarTexture0:SetPoint("LEFT", MainMenuExpBar, "LEFT")
  MainMenuXPBarTexture1:SetPoint("RIGHT", MainMenuExpBar, "RIGHT")

  -- reputation bar
  ReputationWatchBar:SetPoint("BOTTOM", MainMenuExpBar, "TOP", 0, 0)
  ReputationWatchBarTexture0:SetPoint("LEFT", ReputationWatchBar, "LEFT")
  ReputationWatchBarTexture1:SetPoint("RIGHT", ReputationWatchBar, "RIGHT")

  -- cast bar
  if CastingBarFrame then
    CastingBarFrame:ClearAllPoints()
    CastingBarFrame:SetPoint("BOTTOM", UIParent, "BOTTOM", 200, 200)
  end

  -- move elements for reduced actionbar size
  MainMenuMaxLevelBar0:SetPoint("LEFT", MainMenuBarArtFrame, "LEFT")
  MainMenuBarTexture2:SetPoint("LEFT", MainMenuBarArtFrame, "LEFT")
  MainMenuBarTexture3:SetPoint("RIGHT", MainMenuBarArtFrame, "RIGHT")

  ActionBarDownButton:SetPoint("BOTTOMLEFT", MainMenuBarArtFrame, "BOTTOMLEFT", -5, -5)
  ActionBarUpButton:SetPoint("TOPLEFT", MainMenuBarArtFrame, "TOPLEFT", -5, -5)
  MainMenuBarPageNumber:SetPoint("LEFT", MainMenuBarArtFrame, "LEFT", 25, -5)
  CharacterMicroButton:SetPoint("LEFT", MainMenuBarArtFrame, "LEFT", 38, 0)

  MainMenuBarLeftEndCap:SetPoint("RIGHT", MainMenuBarArtFrame, "LEFT", 30, 0)
  MainMenuBarRightEndCap:SetPoint("LEFT", MainMenuBarArtFrame, "RIGHT", -30, 0)

  -- keep aura/buff frame above action bars
  if BuffFrame then
    BuffFrame:SetFrameStrata("HIGH")
    BuffFrame:Raise()
  end

  -- move pfQuest arrow if existing
  if pfQuest and pfQuest.route and pfQuest.route.arrow then
    pfQuest.route.arrow:SetPoint("CENTER", 0, -120)
  end
end

-- save to main frame
WoWController.ui = ui

-- diagnostics: /wcdbg reports how many edit boxes were found and hooked
ui.osk_debug = function()
  local scanned, hooked = 0, 0
  if EnumerateFrames then
    local frame = EnumerateFrames()
    while frame do
      if frame.IsObjectType and frame:IsObjectType("EditBox") then
        scanned = scanned + 1
        if frame.oskGainedWrapper then hooked = hooked + 1 end
      end
      frame = EnumerateFrames(frame)
    end
  end

  local target = kb and kb.target
  local name = target and target:GetName() or "nil"
  local top = target and ui.osk_top_level and ui.osk_top_level(target)
  local topName = top and top:GetName() or "nil"
  local shifted = "no"
  if top and top.oskGenSaved then shifted = "yes" end
  DEFAULT_CHAT_FRAME:AddMessage(string.format(
    "|cffffcc00WoWController|r editboxes: %d scanned / %d hooked | target: %s | window: %s (moved: %s) | mode: %s",
    scanned, hooked, tostring(name), tostring(topName), shifted, tostring(kb and kb.mode)))
end

SLASH_WOWCONTROLLERDBG1 = "/wcdbg"
SlashCmdList["WOWCONTROLLERDBG"] = function()
  if WoWController.ui and WoWController.ui.osk_debug then
    WoWController.ui.osk_debug()
  else
    DEFAULT_CHAT_FRAME:AddMessage("|cffffcc00WoWController|r ui.lua did not load")
  end
end
