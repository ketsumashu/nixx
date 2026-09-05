{
  config,
  lib,
  modulesPath,
  pkgs,
  ...
}:
let
  realGcc = lib.getExe pkgs.stdenv.cc.cc;

  kernelCcacheGcc = pkgs.writeShellScript "kernel-ccache-gcc" ''
    export CCACHE_COMPRESS=1
    export CCACHE_SLOPPINESS=random_seed
    export CCACHE_DIR=/var/cache/ccache
    export CCACHE_UMASK=007

    # Linux Kconfig probes the assembler through:
    #
    #   $CC -Wa,--version -c -x assembler ...
    #
    # Let the real compiler handle this probe directly.
    for arg in "$@"; do
      if [ "$arg" = "-Wa,--version" ]; then
        exec ${realGcc} "$@"
      fi
    done

    exec ${lib.getExe pkgs.ccache} ${realGcc} "$@"
  '';
in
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
      grub = {
        enable = true;
        efiSupport = true;
        device = "nodev";
        useOSProber = true;
        gfxmodeEfi = "2560x1440x32";
        theme = "${pkgs.kdePackages.breeze-grub}/grub/themes/breeze";
      };
      efi.canTouchEfiVariables = true;
      timeout = 1;
    };

    kernelModules = [
      "kvm-amd"
      "v4l2loopback"
      "ntsync"
    ];

    supportedFilesystems = [ "ntfs" ];
    blacklistedKernelModules = [ "k10temp" ];

    kernelPackages = pkgs.linuxKernel.packagesFor (
      pkgs.linuxPackages_latest.kernel.override (old: {
        extraMakeFlags = (old.extraMakeFlags or [ ]) ++ [
          "CC=${kernelCcacheGcc}"
        ];
      })
    );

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
