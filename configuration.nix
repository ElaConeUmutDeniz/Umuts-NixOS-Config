{
  pkgs,
  inputs,
  ...
}: {
  imports = [
    ./hardware-configuration.nix
  ];
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 10d";
  };
  fileSystems = {
    "/" = {
      options = ["compress=zstd"];
    };

    "/home" = {
      options = ["compress=zstd"];
    };

    "/nix" = {
      options = ["compress=zstd" "noatime"];
    };

    "/persist" = {
      device = "/dev/disk/by-uuid/4d5a4ac0-5a24-46d0-8a6a-f2a52c27a966";
      fsType = "btrfs";
      options = [
        "subvol=@persist"
        "compress=zstd"
        "noatime"
      ];
      neededForBoot = true;
    };
  };
  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = ["nix-command" "flakes"];
  nixpkgs.overlays = [
    inputs.nix-vscode-extensions.overlays.default
  ];
  programs.zsh.enable = true;
  programs.niri.enable = true;
  programs.appimage = {
    enable = true;
    binfmt = true;
  };
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.timeout = 0;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.tmp.cleanOnBoot = true;
  boot.kernelPackages = pkgs.linuxPackages_zen;
  networking.hostName = "umut-nixos";
  networking.networkmanager.enable = true;
  networking.nameservers = [
    "9.9.9.9"
    "149.112.112.112"
    "2620:fe::fe"
    "2620:fe::9"
  ];
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;

    settings = {
      General = {
        Experimental = true;
        FastConnectable = true;
      };
      Policy = {
        AutoEnable = true;
      };
    };
  };
  services.blueman.enable = true;
  services.earlyoom.enable = true;
  services.displayManager.regreet.enable = true;
  services.xserver.desktopManager.xfce.enable = true;
  services.xserver.desktopManager.xfce.enableWaylandSession = true;
  time.timeZone = "Europe/Istanbul";
  i18n.defaultLocale = "tr_TR.UTF-8";
  console = {
    font = "Lat2-Terminus16";
    keyMap = "trq";
  };
  services.xserver.xkb.layout = "tr";
  services.printing = {
    enable = true;
    drivers = [pkgs.epson-escpr];
  };
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };
  users.users.umut = {
    isNormalUser = true;
    shell = pkgs.zsh;
    home = "/home/umut";
    extraGroups = ["wheel"];
    packages = with pkgs; [
      swayimg
      mpv
      mcat
      typescript
      librewolf
      wf-recorder
      slurp
      cmatrix
      pipes-rs
      polkit_gnome
      proton-vpn
      gh
    ];
  };
  users.users.hayat = {
    isNormalUser = true;
    home = "/home/hayat";
    packages = with pkgs; [
      google-chrome
      papirus-icon-theme
      xfce4-appfinder
      xfce4-docklike-plugin
      xfce4-session
      xfce4-settings
      xfce4-whiskermenu-plugin
    ];
  };
  environment.systemPackages = with pkgs; [
    micro
    wget
    tree
    kitty
    nixd
    alejandra
    git
    file-roller
    libreoffice
  ];
  fonts.packages = with pkgs; [
    iosevka
    montserrat
    noto-fonts-color-emoji
    nerd-fonts.symbols-only
  ];
  system.stateVersion = "26.05";
}
