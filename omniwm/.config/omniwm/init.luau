--!strict
local wm = omniwm

-- AeroSpace-style resize on both layout engines.
local function resize(chord: string, axis: "horizontal" | "vertical", operation: "grow" | "shrink")
    wm.keymap.set(chord, function(ctx: ConfigContext)
        if ctx.layout == "dwindle" then
            wm.dispatch(wm.cmd.resize(axis, operation))
        else
            local change = "-5%"
            if operation == "grow" then
                change = "+5%"
            end
            if axis == "horizontal" then
                wm.dispatch(wm.cmd.setContainerPrimarySpan(change))
            else
                wm.dispatch(wm.cmd.setWindowSecondarySpan(change))
            end
        end
    end)
end

resize("Command+Option+Shift+H", "horizontal", "shrink")
resize("Command+Option+Shift+L", "horizontal", "grow")
resize("Command+Option+Shift+J", "vertical", "grow")
resize("Command+Option+Shift+K", "vertical", "shrink")

-- AeroSpace "layout tiles" equivalent: return to Dwindle and balance sizes.
wm.keymap.set("Option+Slash", function(ctx: ConfigContext)
    if ctx.layout ~= "dwindle" then
        wm.dispatch(wm.cmd.setWorkspaceLayout("dwindle"))
    end
    wm.dispatch(wm.cmd.balanceSizes())
end)

-- Cycle through the floating windows on the focused workspace.
local returnTile: string? = nil
wm.keymap.set("Option+Tab", function(ctx: ConfigContext)
    local windows, current = ctx.workspaceWindows, ctx.windowId
    if not windows or (ctx.truncated and ctx.truncated.workspaceWindows) then return end
    local floating: { string } = {}
    local tiled: { [string]: boolean } = {}
    local position: number? = nil
    for _, window in windows do
        if window.minimized then continue end
        if window.floating then
            table.insert(floating, window.id)
            if window.id == current then position = #floating end
        else
            tiled[window.id] = true
        end
    end
    if #floating == 0 then return end
    if position == nil then
        returnTile = if current and tiled[current] then current else nil
        wm.dispatch("window", "focus", floating[1])
    elseif position < #floating then
        wm.dispatch("window", "focus", floating[position + 1])
    elseif returnTile and tiled[returnTile] then
        wm.dispatch("window", "focus", returnTile)
    else
        wm.dispatch("window", "focus", floating[1])
    end
end, { reads = { "workspaceWindows" } })
