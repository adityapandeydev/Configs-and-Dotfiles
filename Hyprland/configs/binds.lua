local vars = require("configs/variables")
local mainMod = vars.mainMod
local terminal = vars.terminal
local fileManager = vars.fileManager
local browser = vars.browser
local menu = vars.menu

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
hl.bind("ALT + TAB", hl.dsp.focus({ workspace = "previous" }), { repeat_ = true, locked = true })

-- Applications
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("env OMARCHY_PATH=/home/adityapandey/Aditya/Configs-and-Dotfiles/omarchy /home/adityapandey/Aditya/Configs-and-Dotfiles/omarchy/bin/omarchy-shell shell summon omarchy.menu '{\"menu\":\"apps\"}'"))

-- Window Management
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("/home/adityapandey/.config/Scripts/toggle-float.sh"))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("hyprlock"))

-- Window Focus Navigation
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))

hl.bind(mainMod .. " + TAB", function() hl.dispatch("cyclenext") end, { repeat_ = true })
hl.bind(mainMod .. " + SHIFT + TAB", function() hl.dispatch("cyclenext", "prev") end, { repeat_ = true })

-- Window Movement
hl.bind(mainMod .. " + SHIFT + H", function() hl.dispatch("movewindow", "l") end)
hl.bind(mainMod .. " + SHIFT + J", function() hl.dispatch("movewindow", "d") end)
hl.bind(mainMod .. " + SHIFT + K", function() hl.dispatch("movewindow", "u") end)
hl.bind(mainMod .. " + SHIFT + L", function() hl.dispatch("movewindow", "r") end)

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })

-- Window Resize
hl.bind(mainMod .. " + CTRL + H", function() hl.dispatch("resizeactive", "-50 0") end, { repeat_ = true })
hl.bind(mainMod .. " + CTRL + L", function() hl.dispatch("resizeactive", "50 0") end, { repeat_ = true })
hl.bind(mainMod .. " + CTRL + K", function() hl.dispatch("resizeactive", "0 -50") end, { repeat_ = true })
hl.bind(mainMod .. " + CTRL + J", function() hl.dispatch("resizeactive", "0 50") end, { repeat_ = true })

hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Audio Controls
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"), { repeat_ = true, locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { repeat_ = true, locked = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { repeat_ = true, locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { repeat_ = true, locked = true })

-- Brightness Controls
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+"), { repeat_ = true, locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { repeat_ = true, locked = true })

-- Clipboard history picker
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("env OMARCHY_PATH=/home/adityapandey/Aditya/Configs-and-Dotfiles/omarchy /home/adityapandey/Aditya/Configs-and-Dotfiles/omarchy/bin/omarchy-shell shell summon omarchy.clipboard"))

-- Screenshots
hl.bind("PRINT", hl.dsp.exec_cmd("grim ~/Pictures/Screenshots/$(date +'%Y-%m-%d_%H-%M-%S').png && notify-send 'Screenshot' 'Saved to ~/Pictures/Screenshots'"))
hl.bind("SHIFT + PRINT", hl.dsp.exec_cmd("grim -g \"$(slurp)\" ~/Pictures/Screenshots/$(date +'%Y-%m-%d_%H-%M-%S').png && notify-send 'Screenshot' 'Area screenshot saved'"))

-- Wallpaper change
hl.bind(mainMod .. " + code:34", hl.dsp.exec_cmd("/home/adityapandey/.config/Scripts/wallpaper-prev.sh"), { repeat_ = true })
hl.bind(mainMod .. " + code:35", hl.dsp.exec_cmd("/home/adityapandey/.config/Scripts/wallpaper-next.sh"), { repeat_ = true })

-- Developer Keybindings
hl.bind(mainMod .. " + G", hl.dsp.exec_cmd("/home/adityapandey/.config/Scripts/lazygit-smart.sh"))
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pin())
hl.bind(mainMod .. " + V", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("code"))
hl.bind(mainMod .. " + SHIFT + Z", hl.dsp.exec_cmd("/home/adityapandey/.local/bin/zed"))
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("killall wayle || wayle panel start"))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("env OMARCHY_PATH=/home/adityapandey/Aditya/Configs-and-Dotfiles/omarchy /home/adityapandey/Aditya/Configs-and-Dotfiles/omarchy/bin/omarchy-shell shell summon omarchy.menu '{\"menu\":\"style.theme\"}'"))