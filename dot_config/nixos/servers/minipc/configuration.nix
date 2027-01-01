{ ... }:

{
  # Headless, so this does not import common/configuration.nix (Plasma, audio,
  # printing). flake.nix builds it from nixpkgs-stable, without home-manager.
  imports = [
    ./hardware.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos-minipc";
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Berlin";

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

  console.keyMap = "de";

  nixpkgs.config.allowUnfree = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  # Accept unsigned store paths built on another machine and pushed with
  # `nixos-rebuild --target-host`. Equivalent to root for these users.
  nix.settings.trusted-users = [ "root" "julian" ];

  # 4 GB of RAM and no swap partition.
  zramSwap.enable = true;

  services.openssh.enable = true;

  users.users."julian" = {
    isNormalUser = true;
    description = "julian";
    extraGroups = [ "networkmanager" "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEQlCpvX3YyjjlCMcchg8o7MX1yZuglLLWYQAiJ80L7M"
    ];
  };

  # The NixOS release this machine was installed with. Never copy to a new host.
  system.stateVersion = "26.05";
}
