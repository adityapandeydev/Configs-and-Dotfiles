local vars = require("configs/variables")
local mainMod = vars.mainMod
local terminal = vars.terminal
local fileManager = vars.fileManager
local browser = vars.browser

-- Workspace behavior configuration
hl.config({
    binds = {
        workspace_back_and_forth = true,
        allow_workspace_cycles = true,
    }
})

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Move between recent workspaces
hl.bind("ALT + TAB", hl.dsp.focus({ workspace = "previous" }), { repeating = true, locked = true })

-- Applications
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("/home/adityapandey/Aditya/Configs-and-Dotfiles/Scripts/quickshell-ipc.sh shell summon omarchy.appcenter"))

-- Window Management
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("/home/adityapandey/.config/Scripts/toggle-float.sh"))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("pidof hyprlock || hyprlock"))

-- Window Focus Navigation
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))

hl.bind(mainMod .. " + TAB", hl.dsp.window.cycle_next({ next = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + TAB", hl.dsp.window.cycle_next({ next = false }), { repeating = true })

-- Window Movement
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.move({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.move({ direction = "right" }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })

-- Window Resize
hl.bind(mainMod .. " + CTRL + H", hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + L", hl.dsp.window.resize({ x = 50, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + K", hl.dsp.window.resize({ x = 0, y = -50, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + J", hl.dsp.window.resize({ x = 0, y = 50, relative = true }), { repeating = true })

hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Audio Controls
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"), { repeating = true, locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { repeating = true, locked = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })

-- Brightness Controls
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+"), { repeating = true, locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { repeating = true, locked = true })

-- Clipboard history picker
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("/home/adityapandey/Aditya/Configs-and-Dotfiles/Scripts/quickshell-ipc.sh shell summon omarchy.clipboard"))

-- Screenshots
hl.bind("PRINT", hl.dsp.exec_cmd("grim ~/Pictures/Screenshots/$(date +'%Y-%m-%d_%H-%M-%S').png && notify-send 'Screenshot' 'Saved to ~/Pictures/Screenshots'"))
hl.bind("SHIFT + PRINT", hl.dsp.exec_cmd("area=$(slurp) && grim -g \"$area\" ~/Pictures/Screenshots/$(date +'%Y-%m-%d_%H-%M-%S').png && notify-send 'Screenshot' 'Area screenshot saved'"))

-- Wallpaper change
hl.bind(mainMod .. " + code:34", hl.dsp.exec_cmd("/home/adityapandey/.config/Scripts/wallpaper-prev.sh"), { repeating = true })
hl.bind(mainMod .. " + code:35", hl.dsp.exec_cmd("/home/adityapandey/.config/Scripts/wallpaper-next.sh"), { repeating = true })

-- Developer Keybindings
hl.bind(mainMod .. " + G", hl.dsp.exec_cmd("/home/adityapandey/.config/Scripts/lazygit-smart.sh"))
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pin())
hl.bind(mainMod .. " + V", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("code"))
hl.bind(mainMod .. " + SHIFT + Z", hl.dsp.exec_cmd("/home/adityapandey/.local/bin/zed"))
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("killall wayle || wayle panel start"))
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd("/home/adityapandey/Aditya/Configs-and-Dotfiles/Scripts/quickshell-ipc.sh shell summon omarchy.menu '{\"menu\":\"style.theme\"}'"))