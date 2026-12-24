# Temporary workarounds for upstream bugs. Each entry says when it can go and
# warns on rebuild once that point is reached.
#
# To clean up: delete the entry. If it was the last one, delete this file and its
# import in ./configuration.nix, then run `chezmoi forget` on this file and
# `chezmoi add` on configuration.nix.
{ lib, pkgs, ... }:
let
  # libinput 1.33.0 aborts KWin, and with it the whole session, on some touchpad
  # input: "tp_tap_handle_state: Assertion `tp->tap.nfingers_down <=
  # tp->nfingers_down' failed". First hit 2026-12-24.
  #   Bug: https://gitlab.freedesktop.org/libinput/libinput/-/work_items/1396
  #   Fix: 1.33.1, in nixpkgs via https://github.com/NixOS/nixpkgs/pull/603775
  # Remove when: `pkgs.libinput.version` is no longer 1.33.0.
  libinputAffected = pkgs.libinput.version == "1.33.0";
  libinputFixed = pkgs.libinput.overrideAttrs {
    version = "1.33.1";
    src = pkgs.fetchFromGitLab {
      domain = "gitlab.freedesktop.org";
      owner = "libinput";
      repo = "libinput";
      tag = "1.33.1";
      hash = "sha256-LwAxnx+/nnWavsEXnmYxHkxHukm/wvupmS5enK2ShaA=";
    };
  };
in
{
  # Swaps the library into the finished system, so Qt and KWin are not rebuilt.
  # It is in the `out` output; plain `pkgs.libinput` would be `bin`.
  system.replaceDependencies.replacements = lib.optional libinputAffected {
    oldDependency = pkgs.libinput.out;
    newDependency = libinputFixed.out;
  };

  warnings = lib.optional (!libinputAffected)
    "hosts/t480/workaround.nix: nixpkgs now has libinput ${pkgs.libinput.version}, so the 1.33.0 workaround can be deleted.";
}
