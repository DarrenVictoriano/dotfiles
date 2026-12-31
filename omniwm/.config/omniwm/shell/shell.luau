return {
    profiles = {
        default = {
            theme = "tokyo-night",
            workspaceBar = {
                fullWidth = false,
                showFloatingWindows = true,
                deduplicateAppIcons = false,
                hideEmptyWorkspaces = false,
                revealModifier = "off",
                showItemBackgrounds = false,
                position = "overlappingMenuBar",
                windowLevel = "popup",
                notchMode = "off",
            },
            center = {},
            leading = {
                "workspaces",
                "scratchpads",
            },
            trailing = {
                "system-stats",
            },
            widgets = {
                ["status-item"] = {
                    bundleID = "org.hammerspoon.Hammerspoon",
                    ordinal = 0.0,
                },
                ["status-item@hammerspoon"] = {
                    bundleID = "org.hammerspoon.Hammerspoon",
                    display = "themed",
                    ordinal = 0.0,
                },
                ["status-item@hammerspoon-2"] = {
                    bundleID = "org.hammerspoon.Hammerspoon",
                    display = "themed",
                    ordinal = 0.0,
                    hideWhenInactive = true,
                },
                ["status-item@homerow"] = {
                    bundleID = "com.dexterleng.Homerow",
                    display = "themed",
                    ordinal = 0.0,
                    hideWhenInactive = true,
                },
                ["status-item@itsycal"] = {
                    bundleID = "com.mowglii.ItsycalApp",
                    display = "themed",
                    ordinal = 0.0,
                },
                ["status-item@kensingtonkonductor-tb"] = {
                    bundleID = "com.kensington.konductor2",
                    display = "themed",
                    ordinal = 0.0,
                    hideWhenInactive = true,
                },
                ["status-item@lulu"] = {
                    bundleID = "com.objective-see.lulu.app",
                    display = "themed",
                    ordinal = 0.0,
                    clickMode = "menu",
                    hideWhenInactive = true,
                },
                ["status-item@monitorcontrol"] = {
                    bundleID = "app.monitorcontrol.MonitorControl",
                    display = "themed",
                    ordinal = 0.0,
                    clickMode = "menu",
                    hideWhenInactive = true,
                },
                ["status-item@raycast"] = {
                    bundleID = "com.raycast.macos",
                    display = "themed",
                    ordinal = 0.0,
                    hideWhenInactive = true,
                },
                ["status-item@rex"] = {
                    bundleID = "com.superlogical.rex",
                    display = "themed",
                    ordinal = 0.0,
                    hideWhenInactive = true,
                },
                ["status-item@itsycal-2"] = {
                    bundleID = "com.mowglii.ItsycalApp",
                    display = "themed",
                    ordinal = 0.0,
                    hideWhenInactive = true,
                },
                clock = {
                    icon = false,
                },
            },
            hiddenBar = {
                enabled = false,
            },
        },
    },
}
