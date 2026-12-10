{ pkgs, ... }:
let
  fix-wifi = pkgs.writeShellScriptBin "fix-wifi" ''
    set -euo pipefail

    if [[ $(whoami) != "root" ]]; then
      echo "This script should be run as sudo. Exiting..."
      exit 1
    fi

    echo "Restarting wifi module..."
    modprobe -r b43 && modprobe -r bcma && modprobe -r wl && modprobe wl
    echo "Restarted wifi!"
  '';

  change-wallpaper = pkgs.writeShellScriptBin "change-wallpaper" ''
    set -euxo pipefail

    script_path="$HOME/.config/hypr/wallpaper.sh"
    if [[ ! -f $script_path ]]; then 
      echo "Wallpaper script not found. Exiting..."
      exit 1
    fi

    exec $script_path && "Changed wallpaper"
  '';

in
{
  environment.sessionVariables = {
    # If your cursor becomes invisible
    WLR_NO_HARDWARE_CURSORS = "1";

    # Hint electron apps to use wayland
    NIXOS_OZONE_WL = "1";

    # Let GDM find gnome-session https://github.com/NixOS/nixpkgs/issues/523332#issuecomment-4528189167
    XDG_DATA_DIRS = [ "${pkgs.gdm}/share" ];

    # For Vaultwarden
    DATA_FOLDER = "/home/alec/vw-data";

    BROWSER = "google-chrome-stable";

    # XDG Base Directories
    XDG_CONFIG_HOME = "$HOME/.config";
    XDG_DATA_HOME = "$HOME/.local/share";
    XDG_STATE_HOME = "$HOME/.local/state";
    XDG_CACHE_HOME = "$HOME/.cache";
    XDG_SCREENSHOTS_DIR = "$HOME/Pictures/Screenshots";

    # Path modifications - now as a string
    # PATH = "$HOME/.local/bin:$HO../bin:$PATH";

    # Wayland and Hyprland specific
    JAVA_AWT_WM_NOREPARENTING = 1;
    XDG_SESSION_TYPE = "wayland";
    XDG_CURRENT_DESKTOP = "Hyprland";
    XDG_SESSION_DESKTOP = "Hyprland";

  };

  # System packages that only work on NixOS and not on a Darwin flake
  environment.systemPackages = with pkgs; [
    # Streaming
    # stremio # NOTE(alec): Removed as it uses qt-5 which nix does't build nicely anymore

    # Browsers
    google-chrome

    # Socials
    discord
    slack

    # Editing
    # gimp-with-plugins
    # libreoffice-qt

    # Desktop-specific
    change-wallpaper
    fix-wifi

    # Miscellaneous
    tuigreet
    qt5.qtgraphicaleffects
    kdePackages.dolphin
    kdePackages.kio
    kdePackages.kio-extras
    kdePackages.breeze-icons
    kdePackages.dolphin-plugins
    kdePackages.kdesdk-thumbnailers
    kdePackages.kdegraphics-thumbnailers
    kdePackages.kdegraphics-mobipocket
    kdePackages.kimageformats
    # kdePackages.calligra
    kdePackages.qtimageformats
    kdePackages.ffmpegthumbs
    kdePackages.taglib
    kdePackages.baloo
    kdePackages.baloo-widgets
    kdePackages.qtsvg # To make file icons appear in Dolphin

    rofi
    (import ../../scripts/rofi-launcher.nix { inherit pkgs; })

    # Windows emulation
    # wine # 32-bit, use wine64 for 64-bit

    # Wine - for https://nixos.wiki/wiki/Battle.net
    # (wineWow64Packages.full.override {
    #   wineRelease = "staging";
    #   mingwSupport = true;
    # })
    # winetricks

    # Wayland-specific
    hyprshot
    hypridle
    grim
    slurp
    waybar
    dunst
    wl-clipboard
    swaynotificationcenter
    hyprpaper # Background image
    change-wallpaper
    wayle # Top bar
  ];
}
