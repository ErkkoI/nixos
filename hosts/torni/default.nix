{
  pkgs,
  lib,
  ...
}:
{
  imports = [
    ./auto-upgrade.nix
    ./disk-config.nix
    ./hardware-configuration.nix
    ./t3code-nightly.nix
    ./wireguard.nix
  ];
  time.timeZone = "Europe/Helsinki";
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocales = [
      "fi_FI.UTF-8/UTF-8"
    ];
  };
  i18n.extraLocaleSettings = {
    LC_CTYPE = "en_US.UTF-8";
    LC_ADDRESS = "fi_FI.UTF-8";
    LC_MEASUREMENT = "fi_FI.UTF-8";
    LC_MESSAGES = "en_US.UTF-8";
    LC_MONETARY = "fi_FI.UTF-8";
    LC_NAME = "fi_FI.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "fi_FI.UTF-8";
    LC_TELEPHONE = "fi_FI.UTF-8";
    LC_TIME = "fi_FI.UTF-8";
    LC_COLLATE = "fi_FI.UTF-8";
  };
  services.xserver.xkb = {
    layout = "fi";
  };
  console.keyMap = "fi";
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    open = false;
    powerManagement.enable = true;
    branch = "legacy_580";
  };
  boot = {
    loader.systemd-boot = {
      enable = true;
      editor = false;
      configurationLimit = 6;
    };
  };
  security = {
    allowSimultaneousMultithreading = false;
    rtkit.enable = true;
  };
  services.journald.settings.Journal = {
    SystemMaxUse = "500M";
  };
  networking = {
    hostName = "torni";
    networkmanager = {
      enable = true;
      wifi.powersave = false;
    };
  };
  programs.ssh = {
    startAgent = true;
    enableAskPassword = true;
    askPassword = "${pkgs.kdePackages.ksshaskpass}/bin/ksshaskpass";
    knownHosts."erkkoihalainen.fi".publicKey =
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIm93qernemJYeypgIbqxVzYY2ki9FH57L2rL2K5qa6L";
  };
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      libGL
      mesa
      libxkbcommon
      wayland
      xorg.libX11
      xorg.libXext
      xorg.libXrandr
      xorg.libXcursor
      xorg.libXi
      xorg.libXinerama
      xorg.libXScrnSaver
    ];
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set fish_greeting
    '';
  };
  programs.steam.enable = true;
  programs.firefox = {
    enable = true;
    preferences = {
      "widget.use-xdg-desktop-portal.file-picker" = 1;
      "privacy.resistFingerprinting" = true;
      "dom.security.https_only_mode" = true;
    };
    policies = {
      # Updates & Background Services
      AppAutoUpdate = false;
      BackgroundAppUpdate = false;

      # Feature Disabling
      DisableFirefoxStudies = true;
      DisableFirefoxAccounts = true;
      DisableFirefoxScreenshots = true;
      DisableForgetButton = true;
      DisableMasterPasswordCreation = true;
      DisableProfileImport = true;
      DisableProfileRefresh = true;
      DisableSetDesktopBackground = true;
      DisablePocket = true;
      DisableTelemetry = true;
      DisableFormHistory = true;
      DisablePasswordReveal = true;

      # Access Restrictions
      BlockAboutConfig = false;
      BlockAboutProfiles = true;

      # UI and Behavior
      DisplayMenuBar = "never";
      DontCheckDefaultBrowser = true;
      OfferToSaveLogins = false;
      ExtensionSettings =
        let
          moz = short: "https://addons.mozilla.org/firefox/downloads/latest/${short}/latest.xpi";
        in
        {
          "*".installation_mode = "blocked";
          "uBlock0@raymondhill.net" = {
            install_url = moz "ublock-origin";
            installation_mode = "force_installed";
          };
          "keepassxc-browser@keepassxc.org" = {
            install_url = moz "keepassxc-browser";
            installation_mode = "force_installed";
          };
        };

      "3rdparty".Extensions = {
        "uBlock0@raymondhill.net".adminSettings = {
          userSettings = {
            uiTheme = "dark";
            uiAccentCustom = true;
            uiAccentCustom0 = "#8300ff";
            cloudStorageEnabled = lib.mkForce false;
          };
        };
      };
    };
  };
  users.users.erkkoi.extraGroups = [ "networkmanager" ];
  services = {
    desktopManager.plasma6.enable = true;
    displayManager = {
      plasma-login-manager.enable = true;
      autoLogin.user = "erkkoi";
    };
  };
  systemd.services.plasmalogin.serviceConfig.KeyringMode = "inherit";
  security.pam.services.plasmalogin-autologin.rules.auth = {
    systemd_loadkey = {
      order = 0;
      control = "optional";
      modulePath = "${pkgs.systemd}/lib/security/pam_systemd_loadkey.so";
    };
    plasmalogin = {
      order = 1;
      control = "include";
      modulePath = "plasmalogin";
    };
  };
  programs.git = {
    enable = true;
  };
  environment.etc = {
    "xdg/autostart/org.keepassxc.KeePassXC.desktop".source =
      "${pkgs.keepassxc}/share/applications/org.keepassxc.KeePassXC.desktop";
    "xdg/autostart/opencloud.desktop".text = ''
      [Desktop Entry]
      Name=OpenCloud Desktop
      GenericName=File Synchronizer
      Exec=${pkgs.opencloud-desktop}/bin/opencloud
      Terminal=false
      Icon=opencloud
      Categories=Network;
      Type=Application
      StartupNotify=false
      X-GNOME-Autostart-Delay=10
    '';
  };
  environment.systemPackages = with pkgs; [
    keepassxc
    opencloud-desktop
    github-cli
    helix
    musescore
    spotify
    (pkgs.prismlauncher.override {
      jdks = [ jdk25 ];
    })
    telegram-desktop
  ];
}
