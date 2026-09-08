{ pkgs, ... }:
{
  services.gnome.gnome-keyring.enable = true;

  environment.systemPackages = with pkgs; [
    gcr_4
    libsecret
    seahorse
  ];
}
