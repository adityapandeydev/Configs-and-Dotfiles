-- The desktop. ~/.config/hypr points here; scripts/switch.sh old goes back to the previous one.

local home    = os.getenv("HOME")
local testing = os.getenv("DESKTOP_TEST") == "1"
local root    = os.getenv("DESKTOP_ROOT") or (home .. "/Aditya/Configs-and-Dotfiles/desktop")
local shell   = "qs -n -p " .. root .. "/shell"
local mod     = testing and "ALT" or "SUPER"   -- the outer desktop owns SUPER while testing

local function ui(call) return hl.dsp.exec_cmd(shell .. " ipc call -- " .. call) end
local function run(cmd) return hl.dsp.exec_cmd(cmd) end

---------------- screen
if testing then
    hl.monitor({ output = "", mode = "1536x864", position = "0x0", scale = 1 })
else
    hl.monitor({ output = "eDP-1", mode = "1920x1080@144", position = "0x0", scale = 1.25 })
    hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
end

---------------- look
hl.config({
    general = {
        gaps_in = 5, gaps_out = 10, border_size = 2, layout = "dwindle",
        col = { active_border = "rgba(f2f3f566)", inactive_border = "rgba(ffffff14)" },
    },
    decoration = {
        rounding = 14,
        shadow = { enabled = true, range = 24, render_power = 3, color = "rgba(00000055)" },
        -- Frosted glass behind see-through windows, such as the terminal.
        blur = { enabled = true, size = 10, passes = 4, noise = 0.02, contrast = 0.9, brightness = 0.75, vibrancy = 0.2 },
    },
    dwindle = { preserve_split = true },
    animations = { enabled = true },
    misc = { allow_session_lock_restore = true,  -- hyprlock may take over if the lock crashes
        disable_hyprland_logo = true, force_default_wallpaper = 0 },
    binds = { workspace_back_and_forth = true, allow_workspace_cycles = true },
    input = {
        kb_layout = "us", numlock_by_default = true, follow_mouse = 1,
        natural_scroll = false,                  -- mouse wheel, like Windows
        touchpad = { natural_scroll = true },    -- touchpad, like Windows
    },
})

---------------- motion: one spring, everything enters from its edge
hl.curve("move",  { type = "spring", mass = 1, stiffness = 200, damping = 24 })
hl.curve("leave", { type = "bezier", points = { { 0.3, 0 }, { 0.6, 1 } } })
hl.curve("soft",  { type = "bezier", points = { { 0.2, 0.9 }, { 0.2, 1 } } })
hl.animation({ leaf = "global",     enabled = true, speed = 4, bezier = "soft" })
hl.animation({ leaf = "windows",    enabled = true, speed = 4, spring = "move" })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 4, spring = "move", style = "slide bottom" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.8, bezier = "leave", style = "slide bottom" })
hl.animation({ leaf = "fade",       enabled = true, speed = 2, bezier = "soft" })
hl.animation({ leaf = "border",     enabled = true, speed = 2, bezier = "soft" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, spring = "move", style = "slidevert" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4, spring = "move", style = "slidevert" })
-- The shell animates itself, so Hyprland must leave its surfaces alone.
hl.layer_rule({ name = "shell-own-motion", match = { namespace = "^desktop-.*" }, no_anim = true })

---------------- windows
hl.window_rule({ name = "no-app-maximise", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({ name = "float-terminal", match = { class = "^(com\\.mitchellh\\.ghostty\\.float)$" }, float = true, center = true, size = { 1200, 700 } })
hl.window_rule({ name = "xwayland-drag-fix", match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false }, no_focus = true })

hl.window_rule({ name = "float-files", match = { title = "^Files$", class = "^desktop\\.files$" }, float = true, center = true, size = { 1100, 660 } })

---------------- keys: shell
hl.bind(mod .. " + R",         ui("ui toggle launcher"))
hl.bind(mod .. " + D",         ui("dock toggle"))
hl.bind(mod .. " + C",         ui("ui toggle clipboard"))
hl.bind(mod .. " + O",         ui("ui toggle overview"))
hl.bind(mod .. " + N",         ui("ui toggle notifications"))
hl.bind(mod .. " + A",         ui("ui toggle controls"))
hl.bind(mod .. " + ESCAPE",    ui("ui toggle system"))
hl.bind(mod .. " + W",         ui("ui toggle wallpaper"))
hl.bind(mod .. " + SHIFT + D", ui("ui toggle dashboard"))
hl.bind(mod .. " + code:34",   ui("wallpaper prev"))
hl.bind(mod .. " + code:35",   ui("wallpaper next"))

---------------- keys: apps
hl.bind(mod .. " + RETURN",    run(home .. "/.config/Scripts/ghostty-launch.sh"))
hl.bind(mod .. " + E",         run("dolphin"))
hl.bind(mod .. " + SHIFT + E", ui("files open"))        -- new browser, look-only for now
hl.bind(mod .. " + B",         run("zen-browser"))
hl.bind(mod .. " + SHIFT + C", run("code"))
hl.bind(mod .. " + SHIFT + Z", run(home .. "/.local/bin/zed"))
hl.bind(mod .. " + G",         run(home .. "/.config/Scripts/lazygit-smart.sh"))
hl.bind(mod .. " + M",         run(root .. "/scripts/lock.sh"))
hl.bind("PRINT",               run([[mkdir -p ~/Pictures/Screenshots; f=~/Pictures/Screenshots/$(date +%F_%H-%M-%S).png; grim "$f" && notify-send -i "$f" Screenshot "Saved to Pictures/Screenshots"]]))
hl.bind("SHIFT + PRINT",       run([[mkdir -p ~/Pictures/Screenshots; f=~/Pictures/Screenshots/$(date +%F_%H-%M-%S).png; a=$(slurp) && grim -g "$a" "$f" && notify-send -i "$f" Screenshot "Saved to Pictures/Screenshots"]]))

---------------- keys: windows
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mod .. " + T", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + P", hl.dsp.window.pin())
hl.bind(mod .. " + V", hl.dsp.layout("togglesplit"))
hl.bind(mod .. " + X", hl.dsp.window.move({ workspace = "special:minimised", follow = false }))   -- click its dock icon to bring it back
local dirs = { H = { "left", -50, 0 }, J = { "down", 0, 50 }, K = { "up", 0, -50 }, L = { "right", 50, 0 } }
for key, d in pairs(dirs) do
    hl.bind(mod .. " + " .. key,           hl.dsp.focus({ direction = d[1] }))
    hl.bind(mod .. " + SHIFT + " .. key,   hl.dsp.window.move({ direction = d[1] }))
    hl.bind(mod .. " + CTRL + " .. key,    hl.dsp.window.resize({ x = d[2], y = d[3], relative = true }), { repeating = true })
end
hl.bind(mod .. " + TAB",         hl.dsp.window.cycle_next({ next = true }),  { repeating = true })
hl.bind(mod .. " + SHIFT + TAB", hl.dsp.window.cycle_next({ next = false }), { repeating = true })
hl.bind(mod .. " + mouse:272",   hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273",   hl.dsp.window.resize(), { mouse = true })

---------------- keys: workspaces
-- The shell turns a globe and switches behind it. Without the shell, switch directly.
local function globe(call, plain)
    return function()
        local up = #hl.get_layers({ namespace = "desktop-shell" }) > 0
        hl.dispatch(up and hl.dsp.event("globe " .. call) or plain)
    end
end
for i = 1, 10 do
    hl.bind(mod .. " + " .. i % 10,         globe("go " .. i, hl.dsp.focus({ workspace = i })))
    hl.bind(mod .. " + SHIFT + " .. i % 10, globe("take " .. i, hl.dsp.window.move({ workspace = i })))
end
if not testing then hl.bind("ALT + TAB", globe("go previous", hl.dsp.focus({ workspace = "previous" }))) end
hl.bind(mod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
for way, to in pairs({ up = "next", left = "next", down = "back", right = "back" }) do
    hl.gesture({ fingers = 3, direction = way, action = globe("go " .. to, hl.dsp.focus({ workspace = to == "next" and "r+1" or "r-1" })) })
end

---------------- keys: hardware
local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume",  run("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"), held)
hl.bind("XF86AudioLowerVolume",  run("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), held)
hl.bind("XF86AudioMute",         run("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute",      run("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp",   ui("brightness up"), held)
hl.bind("XF86MonBrightnessDown", ui("brightness down"), held)

hl.workspace_rule({ workspace = "2", persistent = true })
hl.workspace_rule({ workspace = "3", persistent = true })

---------------- startup
hl.on("hyprland.start", function()
    hl.exec_cmd(root .. "/scripts/shell.sh")
    if testing then return end
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("zen-browser", { workspace = "2 silent" })
    hl.exec_cmd("code", { workspace = "3 silent" })
end)
