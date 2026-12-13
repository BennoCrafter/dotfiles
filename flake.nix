# macOS settings + apps. Apply: sudo darwin-rebuild switch --flake ~/dotfiles#mac
# Find a new setting's key: sh scripts/defaults.sh, change it in System Settings, run again, git diff defaults/changed.txt
# Named options: https://nix-darwin.github.io/nix-darwin/manual/ — anything else goes in CustomUserPreferences
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { nix-darwin, nixpkgs, ... }: {
    darwinConfigurations.mac = nix-darwin.lib.darwinSystem {
      modules = [ ({ lib, ... }: {
        nixpkgs.hostPlatform = "aarch64-darwin";
        nix.enable = false; # Determinate Nix manages itself
        system.stateVersion = 6;
        system.primaryUser = "benno";

        # apps stay in the Brewfile so scripts/update.sh keeps working
        homebrew.enable = true;
        homebrew.extraConfig = builtins.readFile ./Brewfile;

        system.defaults = {
          NSGlobalDomain = {
            AppleInterfaceStyle = "Dark";
            "com.apple.swipescrolldirection" = false; # natural scrolling off
            # trackpad, global side of the settings below
            "com.apple.mouse.tapBehavior" = 1;
            "com.apple.trackpad.enableSecondaryClick" = false;
            "com.apple.trackpad.trackpadCornerClickBehavior" = 1;
          };

          controlcenter.BatteryShowPercentage = true;

          # right click = click in bottom right corner (built-in and Bluetooth trackpads)
          trackpad = {
            Clicking = true; # tap to click
            TrackpadRightClick = false;
            TrackpadCornerSecondaryClick = 2;
          };

          dock = {
            autohide = true;
            autohide-delay = 0.0;
            autohide-time-modifier = 0.7;
            show-recents = false;
            tilesize = 67;
            # dock-apps.txt is refreshed by scripts/update.sh
            persistent-apps = lib.filter (p: p != "") (lib.splitString "\n" (builtins.readFile ./dock-apps.txt));
          };

          WindowManager = {
            GloballyEnabled = true; # Stage Manager
            AppWindowGroupingBehavior = true; # show all windows of an app at once
            HideDesktop = true;
            EnableTiledWindowMargins = false;
          };

          finder = {
            NewWindowTarget = "Home";
            FXPreferredViewStyle = "Nlsv"; # list view
            ShowPathbar = true;
            ShowStatusBar = false;
            ShowHardDrivesOnDesktop = false;
            ShowExternalHardDrivesOnDesktop = false;
            ShowRemovableMediaOnDesktop = true;
            FXRemoveOldTrashItems = true; # empty trash after 30 days
          };

          screencapture = {
            location = "~/mac-screenshots";
            target = "file";
          };

          menuExtraClock = {
            ShowAMPM = true;
            ShowDayOfWeek = true;
          };

          # settings without a nix-darwin option: domain = { key = value; }
          CustomUserPreferences = {
            NSGlobalDomain = {
              AppleMiniaturizeOnDoubleClick = false; # double-click title bar zooms
              NSGlassTintAmount = 0.52; # Liquid Glass tint slider
            };
            "com.apple.TextInputMenu".visible = false; # no keyboard layout in menu bar
            "com.apple.screencapture".style = "selection";

            "com.apple.Terminal" = {
              "Default Window Settings" = "Clear Dark";
              "Startup Window Settings" = "Clear Dark";
            };

            "io.tailscale.ipn.macsys".HideDockIcon = true;

            # menu bar: CPU + fan only
            "eu.exelban.Stats" = {
              CPU_state = true;
              CPU_widget = "mini";
              CPU_mini_color = "utilization";
              Sensors_state = true;
              Sensors_widget = "mini";
              Sensors_mini_color = "utilization";
              Sensors_sensor = "Fastest fan";
              Sensors_fanValue = "percentage";
              "sensor_Fastest fan" = true;
              RAM_state = false;
              GPU_state = false;
              Disk_state = false;
              Network_state = false;
              Battery_state = false;
              Bluetooth_state = false;
              Clock_state = false;
            };

            # notch app
            "com.Ebullioscopic.Atoll" = {
              enableMinimalisticUI = true;
              enableClipboardManager = true;
              enableColorPickerFeature = true;
              enableScreenAssistant = true;
              enableStatsFeature = true;
              enableSystemHUD = true;
              enableTerminalFeature = true;
              enableTimerFeature = true;
              enableHaptics = true;
              enableCircularHUD = false;
              enableCustomOSD = false;
              enableLyrics = false;
              enableLockSounds = false;
              enableLockScreenWeatherWidget = false;
              showOnAllDisplays = true;
              showDownloadSpeed = true;
              showMirror = false;
              menubarIcon = false;
              mediaController = "Apple Music";
              openNotchWidth = 690.0;
            };
          };
        };
      }) ];
    };
  };
}
