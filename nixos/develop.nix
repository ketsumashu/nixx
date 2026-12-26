{ pkgs, ... }:
{
  environment.systemPackages = [
    (pkgs.devenv.override {
      # devenv's Nix 2.35 fork still uses the libgit2 1.x API.
      nixVersions = pkgs.nixVersions // {
        nixComponents_git = pkgs.nixVersions.nixComponents_git.overrideScope (_: _: {
          inherit (pkgs) libgit2;
        });
      };
    })
  ];

  virtualisation.podman.enable = true;
  virtualisation.virtualbox.host = {
    enable = true;
    addNetworkInterface = false;
  };
}
