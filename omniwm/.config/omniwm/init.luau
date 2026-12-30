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

-- Hyprland fullscreen and group toggle chords.
wm.keymap.set("Option+Command+O", wm.cmd.toggleFullscreen())
wm.keymap.set("Option+Command+Semicolon", wm.cmd.toggleColumnTabbed())

-- AeroSpace "layout tiles" equivalent: return to Dwindle and balance sizes.
wm.keymap.set("Option+Slash", function(ctx: ConfigContext)
    if ctx.layout ~= "dwindle" then
        wm.dispatch(wm.cmd.setWorkspaceLayout("dwindle"))
    end
    wm.dispatch(wm.cmd.balanceSizes())
end)
