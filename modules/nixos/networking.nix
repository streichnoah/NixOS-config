{ ... }:
{
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;

  # PhoneBox (home/noah/phonebox.nix): Schreibtisch-Handy verbindet sich per WLAN.
  # Nur auf der WLAN-Schnittstelle geöffnet; TLS mit gepinntem Zertifikat + Kopplungs-Schlüssel.
  networking.firewall.interfaces."wlp10s0".allowedTCPPorts = [ 8766 ];

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  services.blueman.enable = true;
}
