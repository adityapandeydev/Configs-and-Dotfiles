#!/bin/bash

# Directories
THEMES_DIR="$HOME/Aditya/Configs-and-Dotfiles/themes"
WAYLE_CONFIG="$HOME/Aditya/Configs-and-Dotfiles/wayle/config.toml"
STARSHIP_CONFIG="$HOME/Aditya/Configs-and-Dotfiles/shell/Starship/starship.toml"
STARSHIP_CATPPUCCIN="$HOME/Aditya/Configs-and-Dotfiles/shell/Starship/starship.catppuccin.toml"

if [ -n "$1" ]; then
    selected_theme="$1"
else
    # Get theme list
    themes=$(ls "$THEMES_DIR")
    # Select theme with rofi
    selected_theme=$(echo "$themes" | rofi -dmenu -p "Select Theme:")
fi

if [ -z "$selected_theme" ]; then
    exit 0
fi

colors_file="$THEMES_DIR/$selected_theme/colors.toml"

if [ ! -f "$colors_file" ]; then
    echo "No colors.toml found for $selected_theme"
    exit 1
fi

# Parse colors
bg=$(grep -E '^background ' "$colors_file" | cut -d'"' -f2)
surface=$(grep -E '^lighter_background ' "$colors_file" | cut -d'"' -f2)
elevated=$(grep -E '^selection ' "$colors_file" | cut -d'"' -f2)
fg=$(grep -E '^foreground ' "$colors_file" | cut -d'"' -f2)
fg_muted=$(grep -E '^dark_foreground ' "$colors_file" | cut -d'"' -f2)
primary=$(grep -E '^accent ' "$colors_file" | cut -d'"' -f2)
red=$(grep -E '^red ' "$colors_file" | cut -d'"' -f2)
yellow=$(grep -E '^yellow ' "$colors_file" | cut -d'"' -f2)
green=$(grep -E '^green ' "$colors_file" | cut -d'"' -f2)
blue=$(grep -E '^blue ' "$colors_file" | cut -d'"' -f2)
magenta=$(grep -E '^magenta ' "$colors_file" | cut -d'"' -f2)

# Handle cases where some might be missing
[ -z "$surface" ] && surface="$bg"
[ -z "$elevated" ] && elevated="$bg"
[ -z "$primary" ] && primary="$blue"

if [[ "$selected_theme" == "catppuccin" ]]; then
    bg="#11111b"
    surface="#181825"
    elevated="#1e1e2e"
    fg="#cdd6f4"
    fg_muted="#bac2de"
    primary="#b4befe"
    red="#f38ba8"
    yellow="#f9e2af"
    green="#a6e3a1"
    blue="#74c7ec"
    
    # Restore exact catppuccin colors for Wayle modules
    sed -i '/inactive-color/d' "$WAYLE_CONFIG"
    sed -i 's/active-color = .*/active-color = "#fab387"/' "$WAYLE_CONFIG"
    sed -i '/\[modules.microphone\]/,/scroll-up/ s/border-color = .*/border-color = "#fab387"/' "$WAYLE_CONFIG"
    sed -i '/\[modules.microphone\]/,/scroll-up/ s/icon-bg-color = .*/icon-bg-color = "#fab387"/' "$WAYLE_CONFIG"
    sed -i '/\[modules.microphone\]/,/scroll-up/ s/label-color = .*/label-color = "#fab387"/' "$WAYLE_CONFIG"
    
    sed -i '/\[modules.volume\]/,/scroll-up/ s/border-color = .*/border-color = "#fab387"/' "$WAYLE_CONFIG"
    sed -i '/\[modules.volume\]/,/scroll-up/ s/icon-bg-color = .*/icon-bg-color = "#fab387"/' "$WAYLE_CONFIG"
    sed -i '/\[modules.volume\]/,/scroll-up/ s/label-color = .*/label-color = "#fab387"/' "$WAYLE_CONFIG"
else
    # Use dynamic palette colors for other themes (like Everforest) so they remain visible
    # Delete inactive-color first to prevent it from stacking indefinitely!
    sed -i '/inactive-color/d' "$WAYLE_CONFIG"
    sed -i 's/active-color = .*/active-color = "primary"\ninactive-color = "fg-muted"/' "$WAYLE_CONFIG"
    sed -i '/\[modules.microphone\]/,/scroll-up/ s/border-color = .*/border-color = "yellow"/' "$WAYLE_CONFIG"
    sed -i '/\[modules.microphone\]/,/scroll-up/ s/icon-bg-color = .*/icon-bg-color = "yellow"/' "$WAYLE_CONFIG"
    sed -i '/\[modules.microphone\]/,/scroll-up/ s/label-color = .*/label-color = "yellow"/' "$WAYLE_CONFIG"
    
    sed -i '/\[modules.volume\]/,/scroll-up/ s/border-color = .*/border-color = "yellow"/' "$WAYLE_CONFIG"
    sed -i '/\[modules.volume\]/,/scroll-up/ s/icon-bg-color = .*/icon-bg-color = "yellow"/' "$WAYLE_CONFIG"
    sed -i '/\[modules.volume\]/,/scroll-up/ s/label-color = .*/label-color = "yellow"/' "$WAYLE_CONFIG"
fi

# Update Neovim Theme (LazyVim colorscheme)
if [[ -f "$THEMES_DIR/$selected_theme/neovim.lua" ]]; then
    cp "$THEMES_DIR/$selected_theme/neovim.lua" "$HOME/Aditya/Configs-and-Dotfiles/nvim/lua/plugins/theme.lua"
else
    # If the theme doesn't have a Neovim config, remove the file so it falls back to default!
    rm -f "$HOME/Aditya/Configs-and-Dotfiles/nvim/lua/plugins/theme.lua"
fi

# Update Wayle Config
sed -i "s/^bg = \".*\"/bg = \"$bg\"/" "$WAYLE_CONFIG"
sed -i "s/^surface = \".*\"/surface = \"$surface\"/" "$WAYLE_CONFIG"
sed -i "s/^elevated = \".*\"/elevated = \"$elevated\"/" "$WAYLE_CONFIG"
sed -i "s/^fg = \".*\"/fg = \"$fg\"/" "$WAYLE_CONFIG"
sed -i "s/^fg-muted = \".*\"/fg-muted = \"$fg_muted\"/" "$WAYLE_CONFIG"
sed -i "s/^primary = \".*\"/primary = \"$primary\"/" "$WAYLE_CONFIG"
sed -i "s/^red = \".*\"/red = \"$red\"/" "$WAYLE_CONFIG"
sed -i "s/^yellow = \".*\"/yellow = \"$yellow\"/" "$WAYLE_CONFIG"
sed -i "s/^green = \".*\"/green = \"$green\"/" "$WAYLE_CONFIG"
sed -i "s/^blue = \".*\"/blue = \"$blue\"/" "$WAYLE_CONFIG"

# Update Starship Config
if [[ "$selected_theme" == "catppuccin"* ]]; then
    cp "$STARSHIP_CATPPUCCIN" "$STARSHIP_CONFIG"
else
    cat > "$STARSHIP_CONFIG" <<EOF
"\$schema" = 'https://starship.rs/config-schema.json'

format = """
[]($red)\\
\$os\\
\$username\\
[](bg:$yellow fg:$red)\\
\$directory\\
[](bg:$green fg:$yellow)\\
\$git_branch\\
\$git_status\\
[](fg:$green bg:$blue)\\
\$c\\
\$rust\\
\$golang\\
\$nodejs\\
\$python\\
[](fg:$blue bg:$magenta)\\
\$time\\
[ ](fg:$magenta)\\
\$line_break\$character"""

[os]
disabled = false
style = "bg:$red fg:$bg"

[os.symbols]
Windows = ""
Ubuntu = "󰕈"
SUSE = ""
Raspbian = "󰐿"
Mint = "󰣭"
Macos = "󰀵"
Manjaro = ""
Linux = "󰌽"
Gentoo = "󰣨"
Fedora = "󰣛"
Alpine = ""
Amazon = ""
Android = ""
Arch = "󰣇"
CachyOS = "󰣇"
Artix = "󰣇"
CentOS = ""
Debian = "󰣚"
Redhat = "󱄛"
RedHatEnterprise = "󱄛"

[username]
show_always = true
style_user = "bg:$red fg:$bg"
style_root = "bg:$red fg:$bg"
format = '[ \$user ](\$style)'

[directory]
style = "fg:$bg bg:$yellow"
format = "[ \$path ](\$style)"

[git_branch]
style = "bg:$green fg:$bg"
format = '[[  \$branch ](fg:$bg bg:$green)](\$style)'

[git_status]
disabled = false
style = "bg:$green fg:$bg"
format = '[[(\$all_status\$ahead_behind )](fg:$bg bg:$green)](\$style)'
up_to_date = '[ ✓](bg:$green fg:$bg)'
untracked = '[?(\$count)](bg:$green fg:$bg)'
stashed = '[\$](bg:$green fg:$bg)'
modified = '[!(\$count)](bg:$green fg:$bg)'
renamed = '[»(\$count)](bg:$green fg:$bg)'
deleted = '[✘(\$count)](bg:$green fg:$bg)'
staged = '[++(\$count)](bg:$green fg:$bg)'
ahead = '[⇡(\$count)](bg:$green fg:$bg)'
diverged = '⇕[(bg:$green fg:$bg)[⇡(\$ahead_count)](bg:$green fg:$bg)[⇣(\$behind_count)](bg:$green fg:$bg)](bg:$green fg:$bg)'
behind = '[⇣(\$count)](bg:$green fg:$bg)'

[time]
disabled = false
time_format = "%R"
style = "bg:$magenta fg:$bg"
format = '[[  \$time ](fg:$bg bg:$magenta)](\$style)'

[character]
disabled = false
success_symbol = '[[➜](bold fg:$primary) ❯]($primary)'
error_symbol = '[[➜](bold fg:$red) ❯]($primary)'

[c]
symbol = ""
style = "bg:$blue"
format = '[[ \$symbol( \$version) ](fg:$bg bg:$blue)](\$style)'

[rust]
symbol = ""
style = "bg:$blue"
format = '[[ \$symbol( \$version) ](fg:$bg bg:$blue)](\$style)'

[golang]
symbol = ""
style = "bg:$blue"
format = '[[ \$symbol( \$version) ](fg:$bg bg:$blue)](\$style)'

[nodejs]
symbol = ""
style = "bg:$blue"
format = '[[ \$symbol( \$version) ](fg:$bg bg:$blue)](\$style)'

[python]
symbol = ""
style = "bg:$blue"
format = '[[ \$symbol( \$version) ](fg:$bg bg:$blue)](\$style)'

EOF
fi

# Update Quickshell Theme
colors_b64=$(base64 -w 0 "$colors_file")
"$HOME/Aditya/Configs-and-Dotfiles/Scripts/quickshell-ipc.sh" shell applyTheme "$colors_b64" ""

# Save theme for Quickshell restarts
mkdir -p "$HOME/.local/state/omarchy/current"
ln -sfn "$THEMES_DIR/$selected_theme" "$HOME/.local/state/omarchy/current/theme"

# Restart Wayle
killall wayle || true
nohup wayle panel start >/dev/null 2>&1 &
