-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

hl.on("hyprland.start", function()
    -- Daemons and background services
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("/home/adityapandey/.config/Scripts/wallpaper-init.sh")
    hl.exec_cmd("env OMARCHY_PATH=/home/adityapandey/Aditya/Configs-and-Dotfiles/omarchy quickshell -p /home/adityapandey/Aditya/Configs-and-Dotfiles/omarchy/shell")
    hl.exec_cmd("wayle panel start")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("blueman-applet")
    
    -- Authentication agent
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    
    -- Clipboard history
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    
    -- Idle inhibitor
    hl.exec_cmd("hypridle")
    
    -- Default workspaces startup
    hl.exec_cmd("zen-browser", { workspace = "2 silent" })
    hl.exec_cmd("code", { workspace = "3 silent" })
end)
