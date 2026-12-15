# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, ... }:
# let
#   unstable = import <unstable> { config.allowUnfree = true; };
#   heroic = unstable.heroic.override {
#     extraPkgs = p: [
#       p.mangohud
#       p.gamescope
#       p.gamemode
#     ];
#   };
# in
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./bundle.nix
    ];

  # Use the systemd-boot EFI boot loader.
  # boot.loader.systemd-boot.enable = true;
  # boot.loader.efi.canTouchEfiVariables = true;

  boot.loader.systemd-boot.enable = false;
  boot.loader = {
    grub = {
      enable = true;
      device = "nodev";
      efiSupport = true;
      useOSProber = true;
      # extraPrepareConfig = ''
      # export PATH=${pkgs.btrfs-progs}/bin:$PATH
      # '';
      extraEntries = ''
      menuentry "Sslqqr" {
        insmod part_gpt
        insmod btrfs
        search --no-floppy --fs-uuid --set=root 2c0b3213-0db5-4d46-84b5-65b54d50a6f3
        linux /@/boot/vmlinuz-linux root=/dev/nvme0n1p2
        initrd /@/boot/initramfs-linux.img
      }
      '';
    };
    efi.canTouchEfiVariables = true;
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 100;
  };

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  # networking.networkmanager.enable = true;
  networking = {
    networkmanager = {
     enable = true;
     wifi.powersave = false;
    };
  };

  # Set your time zone.
  time.timeZone = "Europe/Moscow";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "ru_RU.UTF-8";
    LC_IDENTIFICATION = "ru_RU.UTF-8";
    LC_MEASUREMENT = "ru_RU.UTF-8";
    LC_MONETARY = "ru_RU.UTF-8";
    LC_NAME = "ru_RU.UTF-8";
    LC_NUMERIC = "ru_RU.UTF-8";
    LC_PAPER = "ru_RU.UTF-8";
    LC_TELEPHONE = "ru_RU.UTF-8";
    LC_TIME = "ru_RU.UTF-8";
  };

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  security.sudo.enable = true;
  networking.firewall.checkReversePath = false;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  services.xserver.xkb.extraLayouts.betterDvorak = {
    description = "Programmer dvorak with better symbol row";
    languages = ["eng"];
    symbolsFile = /etc/nixos/betterDvorak;
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
    options = "grp:alt_shift_toggle";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    # jack.enable = true;
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  services.udev.packages = with pkgs; [
    vial
  ];

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."meras" = {
    isNormalUser = true;
    description = "meras";
    extraGroups = [ "networkmanager" "wheel" "docker" "vboxusers" ];
    packages = with pkgs; [
      kdePackages.kate
    #  thunderbird
    ];
  };

  virtualisation = {
    docker = {
      enable = true;
    };
    virtualbox = {
      host = {
        enable = true;
      };
    };
  };


  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  nixpkgs.overlays = [
  (final: prev: {
    logmein-hamachi = (import (fetchTarball
      "https://nixos.org/channels/nixos-26.05/nixexprs.tar.xz") {
        config.allowUnfree = true;
        inherit (prev.stdenv.hostPlatform) system;
      }).logmein-hamachi;
  })
];

  environment.sessionVariables = {
    DOTNET_ROOT = "${pkgs.dotnet-sdk_10}/share/dotnet";
    RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    wget
    git
    foot
    vivaldi
    brave
    (btop.override {
      cudaSupport = true;
    })
    fastfetch
    wl-clipboard
    v2rayn
    xray
    sing-box
    telegram-desktop
    discord
    heroic
    cloudflare-warp
    bat
    mangohud
    pciutils
    usbutils
    zip
    unzip
    curl
    tree-sitter
    r2modman
    amnezia-vpn
    protonup-qt
    umu-launcher
    vlc
    steam-run
    btrfs-progs
    rar
    unrar
    p7zip
    gcc
    dotnet-sdk_10
    (python3.withPackages (python-pkgs: with python-pkgs; [
      torch
      pip
      # openai-whisper
      # srt
      # vosk
      # pandas
      # requests
    ]))
    openssh
    (unityhub.override {
      extraPkgs = p: [p.git p.git-lfs p.openssh];
    })
    teamspeak6-client
    wineWow64Packages.stable
    piper
    libratbag
    inetutils
    apacheHttpd
    go
    gccgo
    yazi
    dbeaver-bin
    dig
    qbittorrent
    vial
    yt-dlp
    youtube-tui
    ffmpeg
    mpv
    rustc
    cargo
    rustfmt
    rust-analyzer
    rustPlatform.rustcSrc
    clippy
    motrix
    #lastPackage
  ];

  xdg.portal = {
      enable = true;
      extraPortals = [ pkgs.xdg-desktop-portal-gtk ]; # Or -gnome / -kde depending on your DE
    };

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    liberation_ttf
    fira-code
    fira-code-symbols
    mplus-outline-fonts.githubRelease
    dina-font
    proggyfonts

    nerd-fonts.fira-code
    nerd-fonts.droid-sans-mono
    nerd-fonts.symbols-only
    nerd-fonts.jetbrains-mono
  ];


  documentation.nixos = {
    enable = true;
  };

  security.wrappers.btop = {
    enable = true;
    owner = "root";
    group = "root";
    source = "${(pkgs.btop.override {cudaSupport = true; })}/bin/btop";
    capabilities = "cap_perfmon=ep";
  };

  hardware.nvidia = {
    modesetting.enable = true;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.latest;

    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
    intelBusId = "PCI:0:2:0";
    nvidiaBusId = "PCI:1:0:0";
    };
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;

    extraPackages32 = [
      config.hardware.nvidia.package.lib32
    ];
  };

  services.xserver.videoDrivers = ["modesetting" "nvidia"];

  services.cloudflare-warp = {
    enable = true;
  };

  users.defaultUserShell = pkgs.zsh;
  users.users.meras.useDefaultShell = true;

  xdg.mime.defaultApplications = {
    "text/html" = "firefox.desktop";
    "x-scheme-handler/http" = "firefox.desktop";
    "x-scheme-handler/https" = "firefox.desktop";
    "x-scheme-handler/about" = "firefox.desktop";
    "x-scheme-handler/unknown" = "firefox.desktop";
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;
  networking.nftables.enable = true;


    # systemd.user.tmpfiles.rules = [
    #   "d %h/.local/share/v2rayN/bin 0755 - - - -"
    #   "d %h/.local/share/v2rayN/bin/xray 0755 - - - -"
    #   "d %h/.local/share/v2rayN/bin/sing_box 0755 - - - -"
    #   "L+ %h/.local/share/v2rayN/bin/xray/xray - - - - ${pkgs.xray}/bin/xray"
    #   "L+ %h/.local/share/v2rayN/bin/sing_box/sing-box - - - - ${pkgs.sing-box}/bin/sing-box"
    #   "L+ %h/.local/share/v2rayN/bin/geoip.dat - - - - ${pkgs.v2ray-geoip}/share/v2ray/geoip.dat"
    #   "L+ %h/.local/share/v2rayN/bin/geosite.dat - - - - ${pkgs.v2ray-domain-list-community}/share/v2ray/geosite.dat"
    # ];

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

}
