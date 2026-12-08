{ lib, pkgs, ... }:

{
  imports = [
    ../../common/configuration.nix
    ./hardware.nix
    ./telemachos.nix
  ];

  networking.hostName = "desktop";

  programs.steam.enable = true;

  # Pin the Intel AX200 (iwlwifi cc-a0) firmware to linux-firmware 20261019.
  # 20261124 (fw 77.3cda2a2c.0) crashes repeatedly with ADVANCED_SYSASSERT 0x19D7,
  # and bursts of crashes make the driver reprobe the card, dropping the Wi-Fi.
  # Remove once a newer linux-firmware fixes it.
  hardware.firmware = [
    (lib.hiPrio (pkgs.runCommand "iwlwifi-cc-a0-77-pinned" { } ''
      install -Dm644 ${pkgs.fetchurl {
        url = "https://gitlab.com/kernel-firmware/linux-firmware/-/raw/20261019/intel/iwlwifi/iwlwifi-cc-a0-77.ucode";
        hash = "sha256-GGalih2u5WsSA2ISLV91SLRDtT0z8lWKfkQH1Y/Sfas=";
      }} $out/lib/firmware/iwlwifi-cc-a0-77.ucode
    ''))
  ];

  # The NixOS release this machine was installed with. Never copy to a new host.
  system.stateVersion = "26.05";
}
