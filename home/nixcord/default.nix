{ inputs, ... }: {
  imports = [ inputs.nixcord.homeModules.nixcord ];

  programs.nixcord = {
    enable = true;
    discord.phoenix = {
      enable = true;
      #krisp.enable = true;
      #clientMod = "vencord";
      clientMod = "sunbird";
      openASAR.enable = false;
    };
    quickCss = ''
      * {
        font-family: "PlemolJP35 Console HS", monospace !important;
      }
    '';
    config = {
      useQuickCss = true;
      enabledThemes = [
        "noctalia.theme.css"
      ];
    };
  };
}
