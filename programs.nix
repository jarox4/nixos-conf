{ config, pkgs, lib, ... }:
let

in
{
  # Install firefox.
  programs.firefox.enable = true;
  programs.firefox.policies = {
    Proxy = {
      Mode = "manual"; # or "autoConfig", "system", etc.
      Locked = false;
      HTTPProxy = "127.0.0.1:10808";
      SSLProxy = "127.0.0.1:10808";
      SOCKSProxy = "127.0.0.1:10808";
      SOCKSVersion = 5;
      NoProxyFor = "localhost, 127.0.0.1";
    };
  };
  # ─── AppImage (Amnezia VPN) ────────────────────────────────
  programs.appimage = {
    enable = true;
    binfmt = true;
    package = pkgs.appimage-run.override {
      extraPkgs = pkgs: with pkgs; [
        libgpg-error
        libgcrypt
        libwebp
        libavif
        lz4
        systemd
        libepoxy
        zstd
        gst_all_1.gstreamer
        gst_all_1.gst-plugins-base   # appsink
        gst_all_1.gst-plugins-good   # autoaudiosink
        gst_all_1.gst-plugins-bad
        gst_all_1.gst-plugins-ugly
        gst_all_1.gst-libav
        webkitgtk_4_1
        libsoup_3
        glib-networking
        xdg-utils              # open folder/links
        zenity                 # file dialogs fallback
        gsettings-desktop-schemas
        shared-mime-info
      ];
    };
  };

  # ─── Gaming ────────────────────────────────────────────────
  programs.gamemode.enable = true;
  programs.gamescope.enable = true;

  programs.steam = {
    enable = true;
    dedicatedServer.openFirewall = true;
  };

  # ─── Neovim ────────────────────────────────────────────────
  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };

  # ─── Shell ─────────────────────────────────────────────────
  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zsh = {
    enable = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
    shellAliases = {
      rebuild = "sudo nixos-rebuild switch";
      ni = "sudo -E nvim /etc/nixos/configuration.nix";
      teas = "sudo nixos-rebuild test";
    };
    ohMyZsh = {
      enable = true;
      theme = "robbyrussell";
      plugins = [ "git" "sudo" "history" ];
    };
  };

  programs.throne = {
    enable = true;
    tunMode.enable = true;
  };


  programs.haguichi = {
    enable = true;
  };

  programs.java = {
    enable = true;
    package = pkgs.jdk25;
  };

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      sqlite
      alsa-lib
      libxkbcommon
      libxcb
      wayland
      libGL
      vulkan-loader
      stdenv.cc.cc.lib
      zlib
      openssl
      icu
      fontconfig
      freetype
      libgpg-error
    ];
  };
}
