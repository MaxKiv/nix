{pkgs, ...}: {
  imports = [
    # ./bitwarden
    ./chromium
    ./deluge
    ./discord
    # ./dolphin
    ./element
    ./firefox
    ./freecad
    ./general
    ./kicad
    ./libreoffice
    ./ltspice
    ./mpd
    ./mumble
    ./nautilus
    # ./nordvpn
    ./obsidian
    ./protonvpn
    ./signal
    ./slack
    ./spicetify
    # ./ventoy
    ./vlc
    ./appimage
  ];

  environment.systemPackages = with pkgs; [
    krita
    kdePackages.kleopatra
    tor-browser
    monero-gui
  ];
}
