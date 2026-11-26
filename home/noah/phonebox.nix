# PhoneBox: altes Android-Handy als Schreibtisch-Panel (https://github.com/ersinkoc/phonebox)
#
# Der Agent ist ein fertiges .NET-Binary aus dem GitHub-Release. Es liegt schreibgeschützt im
# Nix-Store, damit es sich nicht selbst aktualisieren kann. Update: `version` und `hash` anpassen
# (Hash steht in SHA256SUMS-<version>.txt im Release), dann rebuild.
#
# Das Binary ist nicht für NixOS gebaut und läuft über nix-ld (modules/nixos/nix.nix). Die
# Bibliotheken, die es zusätzlich braucht, bekommt nur dieser Dienst über NIX_LD_LIBRARY_PATH.
#
# Einstellungen (inkl. Kopplungs-Schlüssel) liegen in ~/.config/PhoneBox/config.json und gehören
# NICHT ins Repo. Bearbeiten unter http://127.0.0.1:8765.
# Wi-Fi-Port 8766 wird in modules/nixos/networking.nix geöffnet.
{ pkgs, lib, ... }:
let
  version = "0.9.30";

  phonebox-agent = pkgs.stdenvNoCC.mkDerivation {
    pname = "phonebox-agent";
    inherit version;
    src = pkgs.fetchurl {
      url = "https://github.com/ersinkoc/phonebox/releases/download/v${version}/PhoneBoxAgent-${version}-linux-x64.zip";
      hash = "sha256-jwxoCflihaXhQ26FepZj/+fT8W7kpzVw5zG3Ve95JjI=";
    };
    nativeBuildInputs = [ pkgs.unzip ];
    unpackPhase = "unzip -q $src";
    # Single-File-Binary von .NET: nicht patchen (patchelf würde das angehängte Bundle zerstören)
    dontPatchELF = true;
    dontStrip = true;
    dontFixup = true;
    installPhase = ''
      mkdir -p $out/lib/phonebox
      cp -r . $out/lib/phonebox/
      chmod +x $out/lib/phonebox/PhoneBoxAgent
    '';
  };
in
{
  systemd.user.services.phonebox = {
    Unit = {
      Description = "PhoneBox agent (Schreibtisch-Panel auf dem alten Handy)";
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${phonebox-agent}/lib/phonebox/PhoneBoxAgent";
      Restart = "on-failure";
      RestartSec = 5;
      Environment = [
        "NIX_LD_LIBRARY_PATH=${
          lib.makeLibraryPath [
            pkgs.stdenv.cc.cc.lib
            pkgs.icu
            pkgs.openssl
            pkgs.zlib
          ]
        }"
        # adb für die USB-Verbindung, curl für den Claude-Code-Hook, Rest für Systemwerte
        "PATH=${
          lib.makeBinPath [
            pkgs.android-tools
            pkgs.curl
            pkgs.coreutils
            pkgs.procps
            pkgs.iproute2
            pkgs.playerctl
            pkgs.wireplumber
          ]
        }:/run/current-system/sw/bin"
      ];
    };
    Install.WantedBy = [ "default.target" ];
  };
}
