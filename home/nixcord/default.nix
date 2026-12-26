{ inputs, ... }: {
  imports = [ inputs.nixcord.homeModules.nixcord ];

  programs.nixcord = {
    enable = true;
    discord.phoenix = {
      enable = true;
      #clientMod = "sunbird";
    };
    quickCss = ''
      * {
        font-family: "PlemolJP35 Console HS", monospace !important;
      }
    '';
    config = {
      #useQuickCss = true;
      #enabledThemes = [
      #  "noctalia.theme.css"
      #];
      #plugins.sunbird = {
      #  native-titlebar.enable = true;
      #};
    };
  };
}
