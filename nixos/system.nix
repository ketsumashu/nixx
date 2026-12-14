{
  config,
  inputs,
  lib,
  modulesPath,
  pkgs,
  ...
}:
{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

  boot = {
    initrd = {
      availableKernelModules = [
        "nvme"
        "xhci_pci"
        "ahci"
        "usbhid"
        "usb_storage"
        "sd_mod"
      ];
      kernelModules = [ ];
    };
    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 5;
        consoleMode = "max";
      };
      efi.canTouchEfiVariables = true;
      timeout = 5;
    };
    kernelModules = [
      "kvm-amd"
      "v4l2loopback"
      "ntsync"
    ];
    supportedFilesystems = [ "ntfs" ];
    blacklistedKernelModules = [ "k10temp" ];
    kernelPackages = pkgs.linuxPackages_latest;
    tmp.cleanOnBoot = true;
    extraModulePackages = with config.boot.kernelPackages; [
      zenpower
      v4l2loopback
    ];
    extraModprobeConfig = ''
      options v4l2loopback devices=1 video_nr=1 card_label="OBS Cam" exclusive_caps=1
    '';
    kernelParams = [
      "amdgpu.dcfeaturemask=0x402"
    ];
  };

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/1f97ab8a-6326-464c-bb68-b1ce6cefd75e";
    fsType = "ext4";
  };
  fileSystems."/home/mashu/data" = {
    device = "/dev/disk/by-uuid/4deb919e-8d75-4ed0-b146-a7c14952f0f8";
    fsType = "ext4";
  };
  fileSystems."/home/mashu/game" = {
    device = "/dev/disk/by-uuid/4120c184-02bc-4d35-a325-824269c260e0";
    fsType = "ext4";
  };
  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/E58F-0428";
    fsType = "vfat";
    options = [
      "fmask=0022"
      "dmask=0022"
    ];
  };

  swapDevices = [ ];

  networking = {
    useDHCP = false;
    hostName = "mashu-nix-101";
    useNetworkd = true;
    firewall.allowedUDPPorts = [ ];
  };

  systemd.network = {
    networks."10-wired" = {
      matchConfig.Name = "enp4s0";
      networkConfig.DHCP = "yes";
    };
  };

  services.sunshine = {
    enable = true;
    autoStart = false;
    openFirewall = true;
    settings = {
      capture = "wlr";
      output_name = "iphone-duo";
      origin_web_ui_allowed = "pc";
    };
    applications.apps = [
      {
        name = "iPhone Duo";
        image-path = "desktop.png";
      }
    ];
  };

  systemd.user.services.sunshine =
    let
      umbrielConfig = config.home-manager.users.mashu.programs.umbriel;
      umbriel = lib.getExe umbrielConfig.package;
      output = config.services.sunshine.settings.output_name;
      mode = umbrielConfig.settings.output.${output}.mode;
    in
    {
      wantedBy = [ "umbriel-session.target" ];
      after = [ "umbriel.service" ];
      partOf = [ "umbriel-session.target" ];
      serviceConfig.ExecStartPre = pkgs.writeShellScript "create-iphone-duo-output" ''
        set -eu
        outputs="$(${umbriel} outputs --json)"
        if printf '%s\n' "$outputs" | ${lib.getExe pkgs.jq} -e --arg name ${lib.escapeShellArg output} \
          'any(.[]; .name == $name and .enabled)' >/dev/null; then
          exit 0
        fi
        exec ${umbriel} output-create ${lib.escapeShellArg output} ${lib.escapeShellArg mode}
      '';
    };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
