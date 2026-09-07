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
      systemd.enable = true;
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
    kernelPackages =
      inputs.nixpkgs-rt.legacyPackages.${pkgs.stdenv.hostPlatform.system}.linuxPackages_latest;
    kernelPatches = [
      {
        name = "preempt-rt";
        patch = null;

        structuredExtraConfig = with lib.kernel; {
          EXPERT = yes;
          PREEMPT_RT = yes;

          DRM_I915_GVT = lib.mkForce unset;
          DRM_I915_GVT_KVMGT = lib.mkForce unset;
        };
      }
    ];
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

  specialisation."linux-zen".configuration = {
    boot = {
      kernelPackages = lib.mkForce pkgs.linuxPackages_zen;
      kernelPatches = lib.mkForce [ ];
    };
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

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
