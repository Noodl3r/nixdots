{
  config,
  lib,
  pkgs,
  host,
  ...
}:
{
  imports = [
    /etc/nixos/hardware-configuration.nix
    ./modules/nvf.nix
  ];
  boot = {
    extraModprobeConfig = ''
      options snd-hda-intel model=thinkpad
    '';

    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
      systemd-boot.configurationLimit = 15;
    };
  };

  networking.hostName = host;
  networking.networkmanager.enable = true;
  networking.networkmanager.plugins = with pkgs; [
    networkmanager-openconnect
  ];

  time.timeZone = "America/New_York";
  services = {
    openssh.enable = true;
    displayManager.ly.enable = true;
    dbus.enable = true;
    usbmuxd = {
      enable = true;
      package = pkgs.usbmuxd2;
    };
    xserver = {
      enable = true;
      autoRepeatDelay = 200;
      autoRepeatInterval = 35;
      windowManager.i3.enable = true;
    };
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
    tailscale = {
      enable = true;
      useRoutingFeatures = "both";
    };
    tlp = {
      enable = true;
      settings = {
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
        CPU_SCALING_GOVERNOR_ON_AC = "powersave";
        CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
        CPU_MAX_PERF_ON_BAT = 80;
      };
    };
  };
  security.rtkit.enable = true;

  users.users.noodl3 = {
    isNormalUser = true;
    shell = pkgs.fish;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "audio"
      "input"
      "storage"
      "disk"
    ];
    packages = with pkgs; [
      tree
    ];
  };
  programs = {
    fish.enable = true;
    steam = {
      enable = true;
      remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
      dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
      localNetworkGameTransfers.openFirewall = true; # Open ports in the firewall for Steam Local Network Game Transfers
    };
  };

  nixpkgs.config.allowUnfree = true;
  environment = {
    systemPackages = with pkgs; [
      curl
      wget
      fd
      xinit
      brightnessctl
      pulseaudio
      bluez
      fish
      ripgrep
      bat
      zip
      unzip
      xz
      p7zip
      file
      man
      man-pages
      man-pages-posix
      openconnect
      networkmanagerapplet
      networkmanager-openconnect
      libimobiledevice
      ifuse
    ];

    variables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    corefonts
    iosevka-comfy.comfy
    nerd-fonts.symbols-only
    symbola
  ];

  hardware = {
    bluetooth.enable = true;
    enableAllFirmware = true;
    logitech.wireless = {
      enable = true;
      enableGraphical = true;
    };
  };

  documentation.man.cache.enable = false;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
    keep-outputs = true;
    keep-derivations = true;
  };

  system.stateVersion = "26.05";
}
