{ config, pkgs, ... }:

{
  imports = [
    ./chromium.nix
  ];

  # Hardware scan and system.stateVersion are per host; see hosts/<host>/default.nix.

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  boot.tmp.useTmpfs = true;

  # No host has a swap partition, so without this a memory spike (such as a big
  # local compile during a rebuild) goes straight to the OOM killer.
  zramSwap.enable = true;

  hardware.bluetooth.enable = true;

  # Hostname is set per host (see hosts/<host>/default.nix).
  networking.networkmanager.enable = true;

  # The home server (servers/minipc). The router's DNS only knows it as
  # nixos-minipc; this adds the short name. Needs a fixed IPv4 in the Fritz!Box.
  networking.hosts."192.168.178.32" = [ "minipc" "nixos-minipc" ];

  # Set your time zone.
  time.timeZone = "Europe/Berlin";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_DE.UTF-8";
    LC_IDENTIFICATION = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_NAME = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "de";
    variant = "";
  };

  console.keyMap = "de";

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.displayManager.sddm.wayland.enable = true;
  services.desktopManager.plasma6.enable = true;
  services.displayManager.defaultSession = "plasma";
  # Qt's QML cache keys on path + mtime, and Nix store files all share mtime 1,
  # so a Plasma upgrade otherwise leaves SDDM running the previous theme.
  systemd.services.display-manager.preStart = "rm -rf /var/lib/sddm/.cache";

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # nixpkgs trails claude-code's releases by days, so build its package from
  # Anthropic's own release manifest (version and hashes). `just update` refreshes it.
  nixpkgs.overlays = [
    (final: prev: {
      claude-code = prev.claude-code.override {
        manifest = prev.lib.importJSON ./claude-manifest.json;
      };
    })
  ];

  nix.settings.experimental-features = ["nix-command" "flakes"];

  # List packages installed in system profile.
  environment.systemPackages = with pkgs; [
    vim
    git
    unzip
    curl
    wget
    docker-compose
  ];
  
  environment.plasma6.excludePackages = [
    pkgs.kdePackages.elisa
  ];

  # plasma6 enables the KDE PIM suite (KMail, Kontact, Merkuro, Akonadi) by
  # default; it installs via systemPackages, so excludePackages can't drop it.
  programs.kde-pim.enable = false;

  fonts.packages = with pkgs; [
    noto-fonts
    ibm-plex
    (iosevka-bin.override { variant = "SS13"; })
  ];

  users.defaultUserShell = pkgs.zsh;

  # Canon PIXMA TS3500 on the home Wi-Fi (joined via WPS). Over the network it
  # speaks IPP Everywhere/AirPrint (pwg-raster, urf) and eSCL, so no Canon
  # driver is needed. CUPS turns the printer's DNS-SD advertisement into a
  # temporary driverless queue by itself; no hardware.printers.ensurePrinters,
  # whose `-m everywhere` would query the printer in cups.service's postStart
  # and fail the unit whenever the printer is off or the laptop is away.
  services.printing.enable = true;
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
  # Scanning over eSCL via sane-airscan, found through the same mDNS records.
  hardware.sane = {
    enable = true;
    extraBackends = [ pkgs.sane-airscan ];
  };

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  virtualisation.docker.enable = true;

  # Run arm64-only images (docker run --platform linux/arm64) through qemu-user.
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];
  # Kernel preloads a static qemu (fix-binary), so it works inside containers,
  # where the /nix/store interpreter path does not exist.
  boot.binfmt.preferStaticEmulators = true;

  users.users."julian" = {
    isNormalUser = true;
    description = "Julian";
    extraGroups = [ "networkmanager" "wheel" "docker" "scanner" "lp" ];
    shell = pkgs.zsh;
  };

  programs.zsh.enable = true;
  # home-manager already runs compinit in ~/.zshrc; the global call in
  # /etc/zshrc ran its ~25ms security audit a second time on every shell start.
  # Completions (nix-zsh-completions, /share/zsh linking) stay enabled.
  programs.zsh.enableGlobalCompInit = false;

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
    silent = true;
  };

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc.lib
    zlib
    openssl
  ];

}
