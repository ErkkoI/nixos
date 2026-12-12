{ lib, ... }:
{
  services.caddy = {
    enable = true;
    openFirewall = true;
    enableReload = false;
    email = "business@erkkoihalainen.fi";
    globalConfig = ''
      admin off
    '';
  };

  # Drop CAP_NET_ADMIN inherited from upstream caddy.service and tighten sandboxing.
  systemd.services.caddy.serviceConfig = {
    AmbientCapabilities = [
      ""
      "CAP_NET_BIND_SERVICE"
    ];
    CapabilityBoundingSet = [ "CAP_NET_BIND_SERVICE" ];
    LockPersonality = true;
    MemoryDenyWriteExecute = true;
    ProtectClock = true;
    ProtectControlGroups = true;
    ProtectHostname = true;
    ProtectKernelLogs = true;
    ProtectKernelModules = true;
    ProtectKernelTunables = true;
    ProtectProc = "invisible";
    ProtectSystem = lib.mkForce "strict";
    RestrictAddressFamilies = [
      "AF_UNIX"
      "AF_INET"
      "AF_INET6"
    ];
    RestrictNamespaces = true;
    RestrictRealtime = true;
    RestrictSUIDSGID = true;
    SystemCallArchitectures = "native";
    UMask = "0077";
  };
}
