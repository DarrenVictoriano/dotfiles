-- Sessions
rex.bind("ctrl+space>shift+c", "session.new")
rex.bind("ctrl+space>shift+x", "session.close")
rex.bind("ctrl+space>shift+4", "session.rename")
rex.bind("ctrl+space>space", "session.switch")
-- rex.bind("ctrl+space>shift+9", "session.previous")
-- rex.bind("ctrl+space>shift+0", "session.next")

-- Clients
rex.bind("ctrl+space>shift+/", "client.key_hints.show")
rex.bind("ctrl+space>g", "client.palette.toggle")
rex.bind("ctrl+space>shift+r", "client.config.reload")
rex.bind("ctrl+space>n", "client.tab.next")
rex.bind("ctrl+space>b", "client.tab.previous")
rex.bind("ctrl+space>c", "client.tab.new")
rex.bind("ctrl+space>,", "client.tab.rename")
rex.bind("ctrl+space>x", "client.close")

-- Panes
rex.bind("ctrl+space>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+space>-", "pane.split", { direction = "down" })
rex.bind("ctrl+space>z", "pane.zoom")
rex.bind("ctrl+space>shift+1", "pane.move_to_new_tab") -- this is prefix + !
rex.bind("ctrl+space>w", "pane.go_to")
rex.bind("ctrl+space>[", "pane.copy_mode.enter")
rex.bind("ctrl+space>p", "pane.paste")
-- pass through the ctrl + space if pressed twice
rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" })

-- Pane Navigations
rex.bind("ctrl+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+l", "pane.focus", { direction = "right" })

-- Pane Resize Mode
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+space>r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("repeat/h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("repeat/j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("repeat/k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("repeat/l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("repeat/shift+h", "pane.resize", { amount = 15, direction = "left" })
rex.bind("repeat/shift+j", "pane.resize", { amount = 15, direction = "down" })
rex.bind("repeat/shift+k", "pane.resize", { amount = 15, direction = "up" })
rex.bind("repeat/shift+l", "pane.resize", { amount = 15, direction = "right" })
rex.bind("repeat/=", "pane.balance")

-- Font Resize Mode
rex.mode("font", { exclusive = true })
rex.bind("ctrl+space>t", "client.mode.enter", { name = "font" })
rex.bind("font/enter", "client.mode.exit")
rex.bind("font/escape", "client.mode.exit")
rex.bind("font/shift+=", "client.font.increase")
rex.bind("font/-", "client.font.decrease")
rex.bind("font/0", "client.font.reset")

-- iTerm2 sends EOT on Forward Delete, not on Backspace.
rex.bind("delete", "pane.send_key", { key = "ctrl+d" })

-- Custom Actions
rex.bind("cmd+k", "search_keybindings")
rex.bind("ctrl+space>s", "toggle_session")
rex.bind("ctrl+space>f", "toggle_floating")

-- Toggle Session Action
rex.action({
	name = "toggle_session",
	title = "Toggle Last Session",
	run = function(ctx)
		-- Start from current focus each time, skipping panes in this session.
		local last = assert(rex.call("focus_history.reverse", { not_session_id = ctx.session_id }))
		if last.reversed then
			rex.client.queue("session.select", { session_id = last.session_id })
		end
	end,
})

-- Toggle Floating Action
rex.action({
	name = "toggle_floating",
	title = "Toggle Floating Pane",
	run = function()
		local view = assert(rex.session.view({}))
		local active
		for _, window in ipairs(view.windows or {}) do
			if window.window_id == view.active_window_id then
				active = window
				break
			end
		end
		if not active then
			return
		end

		-- Layers are ordered back to front, so keep the topmost minimized one.
		local hidden
		for _, layer in ipairs(active.layers or {}) do
			if layer.state == "minimized" then
				hidden = layer.layer_id
			elseif layer.kind == "floating" then
				for _, block in ipairs(layer.blocks or {}) do
					if block.block_id == active.focused_block_id then
						-- Hide and Restore session
						assert(rex.session.set_layer_state({ layer_id = layer.layer_id, state = "minimized" }))

						-- Close and recreate session
						-- assert(rex.session.close_layer({ layer_id = layer.layer_id }))
						return
					end
				end
			end
		end

		if hidden then
			assert(rex.session.set_layer_state({ layer_id = hidden, state = "normal", focus = true }))
		else
			rex.client.queue("pane.new_floating")
		end
	end,
})

-- Keep this index after the bindings: rex.bindings() sees keys registered so far.
local titles = {
	search_keybindings = "Search Keybindings",
	["client.palette.toggle"] = "Command Palette",
	["client.key_hints.show"] = "Show Prefix Hints",
	["session.switch"] = "Session Picker",
	toggle_session = "Toggle Last Session",
	["session.new"] = "New Session",
	["session.close"] = "Close Session",
	["session.rename"] = "Rename Session",
	["client.config.reload"] = "Reload Configuration",
	["client.tab.next"] = "Next Tab",
	["client.tab.previous"] = "Previous Tab",
	["client.tab.new"] = "New Tab",
	["client.tab.rename"] = "Rename Tab",
	["client.close"] = "Close Pane, Tab or Window",
	["pane.split"] = "Split Pane",
	toggle_floating = "Toggle Floating Pane",
	["pane.zoom"] = "Toggle Pane Zoom",
	["pane.move_to_new_tab"] = "Move Pane to New Tab",
	["pane.go_to"] = "Go to Anything",
	["pane.copy_mode.enter"] = "Enter Copy Mode",
	["pane.paste"] = "Paste",
	["pane.focus"] = "Focus Pane",
	["pane.resize"] = "Resize",
	["pane.balance"] = "Balance Splits",
	["pane.send_key"] = "Send",
	["client.font.increase"] = "Increase Font Size",
	["client.font.decrease"] = "Decrease Font Size",
	["client.font.reset"] = "Reset Font Size",
}

local modeTitles = { ["repeat"] = "Resize", font = "Font" }
local shifted = { ["1"] = "!", ["4"] = "$", ["9"] = "(", ["0"] = ")", ["/"] = "?", ["\\"] = "|", ["="] = "+" }
local function shortcut(key)
	key = key:gsub("^ctrl%+space>", "Prefix + ")
	key = key:gsub("shift%+(.)$", function(k)
		return shifted[k] or k:upper()
	end)
	key = key:gsub("ctrl%+", "Ctrl+"):gsub("cmd%+", "Cmd+")
	key = key:gsub("%+([a-z])$", function(k)
		return "+" .. k:upper()
	end)
	return (key:gsub("%a%a+", function(word)
		return word:gsub("^%l", string.upper)
	end))
end

local items = {}
for i, binding in ipairs(rex.bindings()) do
	local args = binding.args or {}
	local action = binding.action or "Custom Function"
	local label = titles[action] or action:gsub("[._]", " ")
	local key = shortcut(binding.key)
	if binding.mode then
		key = (modeTitles[binding.mode] or binding.mode) .. " > " .. key
	end
	if action == "client.mode.enter" or action == "client.mode.exit" then
		local mode = args.name or binding.mode
		label = (args.name and "Enter " or "Exit ") .. (modeTitles[mode] or mode) .. " Mode"
	end
	if args.direction then
		label = label .. " " .. args.direction:gsub("^%l", string.upper)
	end
	if args.amount then
		label = label .. " (" .. args.amount .. ")"
	end
	if action == "pane.send_key" then
		label = label .. " " .. shortcut(args.key)
	end
	items[i] = { id = tostring(i), title = label .. "    " .. key }
end

-- Search Bindings Action
rex.action({
	name = "search_keybindings",
	title = "Search Keybindings",
	run = function()
		-- Reference only: never dispatch the selected action.
		rex.ui.pick({
			title = "Custom Keybindings",
			placeholder = "Search actions or shortcuts (Prefix = Ctrl+Space)",
			items = items,
		})
	end,
})
