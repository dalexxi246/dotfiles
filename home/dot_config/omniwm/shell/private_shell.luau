return {
    profiles = {
        default = {
            workspaceBar = {
                position = "bottom",
                fullWidth = true,
                windowLevel = "popup",
                yOffset = 0,
                fullWidthIgnoresDock = false,
                backgroundOpacity = 0,
                transparentBackground = false,
                showItemBackgrounds = false,
                solidBlackBackground = false,
                notificationBadges = "text",
                showFloatingWindows = true,
                hideInNativeFullscreen = true,
            },
            center = {
            },
            leading = {
                "apple-menu",
                "app-menu",
                "omniwm",
                "workspaces",
                "scratchpads",
                "active-window",
            },
            trailing = {
                "media",
                "notifications",
                "volume",
                "wifi",
                "battery-details",
                "control-center",
                "system-stats",
                "clock",
            },
            hiddenBar = {
                enabled = true,
            },
        },
    },
}
