{ config, pkgs, ...}:
let 
 
in
{
  services.zapret2 = {
    enable = false;
    profiles = {
        # default.parameters = [
        #   "--lua-desync=fake:blob=fake_default_tls:tcp_md5:tcp_seq=-10000:repeats=6"
        #   "--lua-desync=multidisorder:pos=midsld"
        #
        # ];
        default.parameters = [
          "--filter-tcp=443"
          "--payload=tls_client_hello"
          "--lua-desync=hostfakesplit:disorder_after:tcp_md5:repeats=1"
        ];
      # https.parameters = [
      #   "--filter-tcp=443"
      #   "--payload=tls_client_hello"
      #   "--lua-desync=fake:blob=fake_default_tls:tcp_ts=-1000:repeats=1"
      #   "--lua-desync=fakedsplit:pos=1,midsld:tcp_ts=-1000"
      # ];
    };
  };

  services.cloudflare-warp = {
    enable = true;
  };

  # ─── Tailscale ─────────────────────────────────────────────
  services.tailscale.enable = true;
  networking.nftables.enable = true;
  networking.firewall = {
    enable = true;
    trustedInterfaces = [ config.services.tailscale.interfaceName ];
    allowedUDPPorts = [ config.services.tailscale.port ];
  };
  systemd.services.tailscaled.serviceConfig.Environment = [
    "TS_DEBUG_FIREWALL_MODE=nftables"
  ];
  systemd.network.wait-online.enable = false;
  boot.initrd.systemd.network.wait-online.enable = false;

  services.flatpak = {
    enable = true;
  };

  services.logmein-hamachi = {
    enable = true;
  };

  services.ratbagd = {
    enable = true;
  };
  services.input-remapper = {
    enable = true;
    enableUdevRules = true;
  };

}
