# SOURCE: https://github.com/NixOS/nixos-hardware/issues/521

# Fingerprint reader for ThinkPad T470s / X270 etc.: Validity/Synaptics 138a:0097.
# Uses the community driver python-validity with open-fprintd (fprintd-compatible D-Bus API).
# Do NOT enable services.fprintd at the same time.
# Enroll: fprintd-enroll    Verify: fprintd-verify
{
  config,
  pkgs,
  lib,
  ...
}:

let
  py = pkgs.python313Packages;

  # Sensor firmware extension, extracted from Lenovo's Windows driver package.
  validityFirmware = pkgs.stdenvNoCC.mkDerivation {
    pname = "validity-sensor-firmware-138a-0097";
    version = "nz3gf07w";
    src = pkgs.fetchurl {
      url = "https://download.lenovo.com/pccbbs/mobiles/nz3gf07w.exe";
      sha512 = "a4a4e6058b1ea8ab721953d2cfd775a1e7bc589863d160e5ebbb90344858f147d695103677a8df0b2de0c95345df108bda97196245b067f45630038fb7c807cd";
      curlOptsList = [
        "-e"
        "https://download.lenovo.com/pccbbs/mobiles/nz3gf07w.exe"
        "-A"
        "Mozilla/5.0 (X11; U; Linux)"
      ];
    };
    nativeBuildInputs = [ pkgs.innoextract ];
    dontUnpack = true;
    installPhase = ''
      innoextract --output-dir extracted --include 6_07f_lenovo_mis_qm.xpfwext "$src"
      install -Dm644 "$(find extracted -name 6_07f_lenovo_mis_qm.xpfwext | head -1)" \
        "$out/6_07f_lenovo_mis_qm.xpfwext"
    '';
  };

  python-validity = py.buildPythonPackage {
    pname = "python-validity";
    version = "0.15-unstable-2025-06-10";
    pyproject = true;
    build-system = [ py.setuptools ];

    src = pkgs.fetchFromGitHub {
      owner = "uunicorn";
      repo = "python-validity";
      rev = "a6bbc21dce7b8b3c3cd92378a0b2579a2fb45920";
      sha256 = "1jw4ixpy3lbi5791z8wx8hslc9b6ldwqf9hg99lmsxx7xvnmgya5";
    };

    nativeBuildInputs = [
      pkgs.wrapGAppsNoGuiHook
      pkgs.gobject-introspection
    ];
    dependencies = with py; [
      cryptography
      pyusb
      pyyaml
      dbus-python
      pygobject3
    ];

    dontWrapGApps = true;
    preFixup = ''
      makeWrapperArgs+=("''${gappsWrapperArgs[@]}")
    '';
    postFixup = ''
      wrapPythonProgramsIn "$out/lib/python-validity" "$out ''${pythonPath[*]}"
    '';

    doCheck = false;
    pythonImportsCheck = [ "validitysensor" ];
  };
in
{
  environment.systemPackages = [
    pkgs.fprintd # only for the fprintd-enroll / -verify / -list clients
    python-validity
  ];

  services.dbus.packages = [
    pkgs.open-fprintd
    python-validity
  ];
  systemd.packages = [ pkgs.open-fprintd ];

  # [Install] sections of packaged units are ignored on NixOS; wire them up here.
  systemd.services.open-fprintd = {
    wantedBy = [ "multi-user.target" ];
    serviceConfig.ExecStart = [
      ""
      "${pkgs.open-fprintd}/lib/open-fprintd/open-fprintd"
    ]; # drop --debug
  };
  systemd.services.open-fprintd-suspend.wantedBy = [
    "suspend.target"
    "hibernate.target"
    "hybrid-sleep.target"
    "suspend-then-hibernate.target"
  ];
  systemd.services.open-fprintd-resume.wantedBy = [
    "suspend.target"
    "hibernate.target"
    "hybrid-sleep.target"
    "suspend-then-hibernate.target"
  ];

  # The sensor re-enumerates on USB after deep sleep; tie the driver to the device so
  # systemd stops it when the sensor disappears and starts a fresh one when it returns.
  # Must be ACTION!="remove": with add|change, the following "bind" event drops the
  # systemd tag and the service gets stopped again immediately.
  services.udev.extraRules = ''
    ACTION!="remove", SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="06cb", ATTR{idProduct}=="009a", ATTR{power/control}="auto", TAG+="systemd", ENV{SYSTEMD_ALIAS}="/dev/validityfp", ENV{SYSTEMD_WANTS}+="python3-validity.service"
  '';

  systemd.services.python3-validity = {
    description = "python-validity fingerprint driver D-Bus service";
    bindsTo = [ "dev-validityfp.device" ];
    after = [
      "open-fprintd.service"
      "dev-validityfp.device"
    ];
    wants = [ "open-fprintd.service" ];
    wantedBy = [ "dev-validityfp.device" ];
    # python-validity looks for the firmware in /var/run/python-validity (tmpfs).
    preStart = ''
      mkdir -p /run/python-validity
      cp -f ${validityFirmware}/6_07f_lenovo_mis_qm.xpfwext /run/python-validity/
    '';
    serviceConfig = {
      Type = "simple";
      ExecStart = "${python-validity}/lib/python-validity/dbus-service";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };

  # Fingerprint for sudo, polkit and the Plasma lock screen (password still works).
  # Left off for SDDM/"kde" on purpose, see nixpkgs#239770.
  security.pam.services = {
    sudo.fprintAuth = true;
    polkit-1.fprintAuth = true;
    kde-fingerprint = {
      fprintAuth = true;
      p11Auth = false;
    };
  };
}
