{
  imports = [
    ./terminals
    ./starship
    ./libskk
    ./localfont
    ./programs
    ./gui
    ./niri
    ./umbriel
    ./input
    ./noctalia
    ./firefox
    ./nixcord
    ./nvimx
    ./fish
    ./obs
    ./scripts
    ./yazi
    ./hyprland
    ./herdr
    ./vivaldi
  ];

  home = {
    username = "mashu";
    homeDirectory = "/home/mashu";
    stateVersion = "26.05";
  };

  programs.home-manager.enable = true;
}
