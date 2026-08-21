require("configs/variables")
require("configs/startup")
require("configs/binds")

-- Monitor Configuration
-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
hl.monitor({
    output   = "eDP-1",
    mode     = "1920x1080@144",
    position = "0x0",
    scale    = "1.25",
})

-- Look & Feel Configuration
-- See https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
    general = {
        gaps_in = 2,
        gaps_out = 3,
        border_size = 0,
        layout = "dwindle",
    },
    decoration = {
        rounding = 2,
        blur = {
            enabled = true,
            size = 4,
            passes = 2,
        }
    },
    input = {
        numlock_by_default = true,
    },
    dwindle = {
        preserve_split = true,
    },
    animations = {
        enabled = true,
    }
})

-- Custom Bézier Curves
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("bounce", { type = "bezier", points = { {0.5, 1.5}, {0.5, 1} } })

-- Custom Animations
hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "bounce", style = "popin 50%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 4, bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "fade", enabled = true, speed = 4, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "bounce", style = "slide" })

-- Window Rules
-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
hl.window_rule({
    name = "my-ghostty-rule",
    match = { class = "^(com\\.mitchellh\\.ghostty\\.float)$" },
    float = true,
    center = true,
    size = { 1200, 700 },
})

-- Layer Rules
-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/#layer-rules
hl.layer_rule({
    name = "rofi-blur",
    match = { namespace = "rofi" },
    blur = true,
})

-- Persistent Workspaces
-- See https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
hl.workspace_rule({
    workspace = "2",
    persistent = true,
})
hl.workspace_rule({
    workspace = "3",
    persistent = true,
})
