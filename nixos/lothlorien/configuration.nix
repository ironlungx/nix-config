{
  lib,
  inputs,
  pkgs,
  ...
}:

let
  sd_port = "/sys/bus/usb/devices/2-0:1.0/usb2-port3/disable";
in
{
  imports = [
    ./hardware-configuration.nix
    inputs.musnix.nixosModules.musnix
  ];

  # Bootloader.
  # boot.loader.systemd-boot.enable = true;
  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    device = "nodev";
    theme = pkgs.catppuccin-grub;
  };

  boot.loader.efi.canTouchEfiVariables = true;
  boot.tmp.useTmpfs = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  boot.kernel.sysctl = {
    "vm.dirty_writeback_centisecs" = 1500;
  };

  fileSystems."/mnt/storage" = {
    device = "//u681484.your-storagebox.de/backup";
    fsType = "cifs";
    options = [
      "credentials=/etc/smb-secrets"
      "uid=1000"
      "gid=1000"
      "seal"
      "nofail"
      "x-systemd.automount"
      "x-systemd.automount"
      "x-systemd.idle-timeout=60"
      "noauto"
    ];
  };

  # musnix.enable = true;

  networking.hostName = "lothlorien"; # Define your hostname.

  # Enable networking
  networking.networkmanager.enable = true;
  services.fwupd.enable = true;
  services.resolved.enable = true;
  # Set your time zone.
  time.timeZone = "Europe/London";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_GB.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_GB.UTF-8";
    LC_IDENTIFICATION = "en_GB.UTF-8";
    LC_MEASUREMENT = "en_GB.UTF-8";
    LC_MONETARY = "en_GB.UTF-8";
    LC_NAME = "en_GB.UTF-8";
    LC_NUMERIC = "en_GB.UTF-8";
    LC_PAPER = "en_GB.UTF-8";
    LC_TELEPHONE = "en_GB.UTF-8";
    LC_TIME = "en_GB.UTF-8";
  };

  # Enable the KDE Plasma Desktop Environment.
  # services.displayManager.sddm.enable = true;
  # services.desktopManager.plasma6.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "gb";
    variant = "";
  };
  console.keyMap = "uk";

  # Ensure the uinput group exists
  users.groups.uinput = { };

  # Add the Kanata service user to necessary groups
  systemd.services.kanata-internalKeyboard.serviceConfig = {
    SupplementaryGroups = [
      "input"
      "uinput"
    ];
  };

  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
  };

  powerManagement.enable = true;
  powerManagement.powertop.enable = true;
  services.tlp.enable = true;
  # services.avahi = {
  #   enable = true;
  #   nssmdns = true; # printing
  #   openFirewall = true; # ensuring that firewall ports are open as needed
  #   publish = {
  #     enable = true;
  #     addresses = true;
  #     workstation = true;
  #     userServices = true;
  #     domain = true;
  #   };
  # };

  services.kanata = {
    enable = true;

    keyboards = {
      internalKeyboard = {
        devices = [
          "/dev/input/by-path/platform-i8042-serio-0-event-kbd"
        ];

        extraDefCfg = "process-unmapped-keys yes";

        config = ''
          (defsrc
               esc                      ins del
             grv 1 2 3 4 5 6 7 8 9 0 - =   bspc
                tab q w e r t y u i o p [ ]
                caps a s d f g h j k l ; ' f24 ret
                lsft \ z x c v b n m , . / rsft
                lctl lmeta lalt spc ralt rctl    pgup up pgdn
                                                 lft down rght
          )

          (defvar
            tap-time 185
            hold-time 170
          )

          (defalias
            caps esc
            lalt (layer-while-held nav)
            ralt bspc
            b (one-shot 500 (layer-while-held bb))

            toggle-plain (layer-switch plain)
            toggle-hmr (layer-switch base)
            toggle-blank (layer-switch blank)

            a (tap-hold $tap-time $hold-time a lmet)
            s (tap-hold $tap-time $hold-time s lalt)
            d (tap-hold $tap-time $hold-time d lsft)
            f (tap-hold $tap-time $hold-time f lctl)
            j (tap-hold $tap-time $hold-time j lctl)
            k (tap-hold $tap-time $hold-time k lsft)
            l (tap-hold $tap-time $hold-time l lalt)
            ; (tap-hold $tap-time $hold-time ; lmet)
            nav-h left
            nav-j down
            nav-k up
            nav-l right
            nav-del del
            q 1
            w 2
            e 3
            r 4
            t 5
            y 6
            u 7
            i 8
            o 9
            p 0

            bb_c (unicode U+2102)
            bb_r (unicode U+211D)
            bb_q (unicode U+211A)
            bb_z (unicode U+2124)
            bb_n (unicode U+2115)

          )

          (deflayer base
             _            @toggle-plain           @toggle-blank  
             _   _ _ _ _ _ _ _ _ _ _ _ _   _
                _   _  _  _  _  _  _  _  _  _  _  _  _
                @caps @a @s @d @f _ _ @j @k @l @; _ _ _
                _ _ _ _ _ _ _ _ _ _ _ _ _
                _ _ @lalt _ @ralt _    _ _ _
                                                 _ _ _
          )

          (deflayer plain
               _                        _  @toggle-hmr
             _ _ _ _ _ _ _ _ _ _ _ _ _   _
                _ _ _ _ _ _ _ _ _ _ _ _ _
                _ _ _ _ _ _ _ _ _ _ _ _ _ _
                _ _ _ _ _ _ _ _ _ _ _ _ _
                _ _ _ _ _ _    _ _ _
                                                 _ _ _
          )

          (deflayer blank
               XX                       XX  @toggle-hmr
             XX XX XX XX XX XX XX XX XX XX XX XX XX   XX
                XX XX XX XX XX XX XX XX XX XX XX XX XX
                XX XX XX XX XX XX XX XX XX XX XX XX XX XX
                XX XX XX XX XX XX XX XX XX XX XX XX XX
                XX XX XX XX XX XX    XX XX XX
                                                 XX XX XX
          )

          (deflayer nav
               _                        ins _
             _ @q @w @e @r @t @y @u @i @o @p _ _   _
                _   1 2 3 4 5 6 7 8 9 0  _  _
                _ @a @s @d @f _ @nav-h @nav-j @nav-k @nav-l _ _ _ _
                _ _ _ _ _ _ @b _ _ _ _ _ _
                _ _ _ _ @nav-del _    _ _ _
                                                 _ _ _
          )

          (deflayer bb
               esc                      ins del
             grv 1 2 3 4 5 6 7 8 9 0 - =   bspc
                tab @bb_q w e @bb_r t y u i o p [ ]
                caps a s d f g h j k l ; ' f24 ret
                lsft \ @bb_z x @bb_c v b @bb_n m , . / rsft
                lctl lmeta lalt spc ralt rctl    pgup up pgdn
                                                 lft down rght
          )

        '';
      };
    };
  };

  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
    settings = {
      General = {
        Experimental = true; # Shows battery charge of connected devices on supported
        FastConnectable = true;
      };
      Policy = {
        AutoEnable = false;
      };
    };
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      vpl-gpu-rt
    ];
  };

  security.wrappers.btop = {
    owner = "root";
    group = "root";
    source = "${pkgs.btop}/bin/btop";
    capabilities = "cap_perfmon+ep";
  };

  services.blueman.enable = true;
  hardware.enableRedistributableFirmware = true;
  hardware.enableAllFirmware = true;
  security.polkit.enable = true;
  security.sudo.extraConfig = ''
    Defaults pwfeedback
    Defaults insults
    Defaults timestamp_type=global
  '';

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."ironlung" = {
    isNormalUser = true;
    description = "ironlung";
    extraGroups = [
      "docker"
      "networkmanager"
      "wheel"
      "input"
      "uinput"
      "adbusers"
      "dialout"
      "audio"
      "video"
    ];
    packages = with pkgs; [ ];
    shell = pkgs.fish;
  };

  # idx man brightness doesn't seem to work without root without this
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="backlight", KERNEL=="intel_backlight", \
      MODE="0664", RUN+="${pkgs.coreutils}/bin/chmod g+w /sys/class/backlight/%k/brightness"
  '';

  services.udev.packages = with pkgs; [
    numworks-udev-rules
  ];

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-gnome
    ];
    config.common.default = [ "gtk" ];
    config.niri = lib.mkDefault {
      default = [
        "gtk"
      ];
      "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
      "org.freedesktop.impl.portal.ScreenCast" = [ "gnome" ];
      "org.freedesktop.impl.portal.Screenshot" = [ "gnome" ];
    };
  };

  environment.variables =
    let
      makePluginPath =
        format:
        (lib.makeSearchPath format [
          "$HOME/.nix-profile/lib"
          "/run/current-system/sw/lib"
          "/etc/profiles/per-user/$USER/lib"
        ])
        + ":$HOME/.${format}";
    in
    {
      DSSI_PATH = makePluginPath "dssi";
      LADSPA_PATH = makePluginPath "ladspa";
      LV2_PATH = makePluginPath "lv2";
      LXVST_PATH = makePluginPath "lxvst";
      VST_PATH = makePluginPath "vst";
      VST3_PATH = makePluginPath "vst3";
      CLAP_PATH = makePluginPath "clap";
    };

  environment.systemPackages =
    with pkgs;
    [
      vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
      neovim
      wget
      git
      gcc
      python3
      unzip
      android-tools
      usbutils
      tinymist
      websocat
      powertop
      man-pages
      man-pages-posix

      carla
      surge-xt
      vital
      dragonfly-reverb
      qdelay
      reaper
      wineWow64Packages.stable
      yabridge
      yabridgectl
      (pkgs.writeShellScriptBin "sd-on" ''
        echo 0 | sudo tee ${sd_port} >/dev/null
        echo "SD reader enabled."
      '')
      (pkgs.writeShellScriptBin "sd-off" ''
        echo 1 | sudo tee ${sd_port} >/dev/null
        echo "SD reader disabled."
      '')
    ]
    ++ (with pkgs.gst_all_1; [
      gst-libav
      gst-plugins-bad
      gst-plugins-base
      gst-plugins-good
      gst-plugins-ugly
      gstreamer
    ]);

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;
  services.udisks2.enable = true;
  services.tailscale.enable = true;
  networking.nftables.enable = true;
  networking.interfaces.tailscale0.useDHCP = false;
  networking.firewall.checkReversePath = "loose";
  networking.firewall.trustedInterfaces = [ "tailscale0" ];

  systemd.services.disable-sd-reader = {
    description = "Disable internal SD card reader USB port (slow resume)";
    wantedBy = [ "multi-user.target" ];
    unitConfig.ConditionPathExists = sd_port;
    serviceConfig.Type = "oneshot";
    script = "echo 1 > ${sd_port}";
  };

  powerManagement.powerDownCommands = ''
    [ -e ${sd_port} ] && echo 1 > ${sd_port} || true
  '';

  systemd.services.tailscaled.serviceConfig.Environment = [
    "TS_DEBUG_FIREWALL_MODE=nftables"
  ];

  systemd.sleep.settings.Sleep = {
    HibernateDelaySec = "1h";
  };
  systemd.services.kbd-grab = {
    description = "Disable internal laptop keyboard";
    wantedBy = [ ];
    serviceConfig = {
      ExecStart = "${pkgs.evtest}/bin/evtest --grab /dev/input/event15";
      Restart = "no";
      Type = "simple";
    };
  };

  stylix.enable = true;
  stylix.autoEnable = false;
  stylix.base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-frappe.yaml";

  stylix.targets = {
    gnome.enable = true;
  };

  programs.nh = {
    enable = true;
    clean.enable = true;
    flake = "/home/ironlung/nix-config/";
  };
  programs.fish.enable = true;
  programs.dconf.enable = true;
  programs.niri.enable = true;
  programs.gnupg.agent.enable = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?

}
