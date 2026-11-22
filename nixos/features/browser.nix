{
  # Firefox hardened per PG, plus LibreWolf and Mullvad Browser.
  flake.nixosModules.browser = {
    inputs,
    pkgs,
    ...
  }: let
    # LibreWolf: same sidebar prefs via its own wrapper.
    librewolfVerticalTabs = pkgs.librewolf.override {
      extraPolicies = {
        Preferences = {
          "sidebar.revamp" = {
            Value = true;
            Status = "locked";
          };
          "sidebar.verticalTabs" = {
            Value = true;
            Status = "locked";
          };
        };
      };
    };

    # Mullvad Browser: repackaged binary, inject prefs via autoconfig.
    mullvadBrowser = pkgs.mullvad-browser.override {
      extraPrefs = ''
        pref("sidebar.revamp", true);
        pref("sidebar.verticalTabs", true);
      '';
    };
  in {
    programs.firefox = {
      enable = true;
      policies = {
        DisableTelemetry = true;
        DisableFirefoxStudies = true;
        DisablePocket = true;
        EnableTrackingProtection = {
          Value = true;
          Locked = true;
          Cryptomining = true;
          Fingerprinting = true;
        };
        HttpsOnlyMode = "force_enabled";
        SanitizeOnShutdown = {
          Cache = true;
          Cookies = true;
        };
        Preferences = {
          "privacy.trackingprotection.socialtracking.enabled" = {
            Value = true;
            Status = "locked";
          };
          "privacy.trackingprotection.tracking_content.enabled" = {
            Value = true;
            Status = "locked";
          };
          "browser.urlbar.suggest.searches" = {
            Value = false;
            Status = "locked";
          };
          "browser.urlbar.suggest.quicksuggest.sponsored" = {
            Value = false;
            Status = "locked";
          };
          "browser.urlbar.suggest.quicksuggest.nonsponsored" = {
            Value = false;
            Status = "locked";
          };
          "browser.urlbar.quicksuggest.enabled" = {
            Value = false;
            Status = "locked";
          };
          # Vertical tabs forced; locked wins over prior profile state.
          "sidebar.revamp" = {
            Value = true;
            Status = "locked";
          };
          "sidebar.verticalTabs" = {
            Value = true;
            Status = "locked";
          };
        };
        ExtensionSettings = {
          "uBlock0@raymondhill.net" = {
            install_url = "https://download.mozilla.org/?lang=en-US&product=uBlock0@raymondhill.net";
            installation_mode = "force_installed";
          };
        };
        SearchEngines = {
          Add = [
            {
              Name = "DuckDuckGo";
              URLTemplate = "https://duckduckgo.com/?q={searchTerms}";
              Method = "GET";
              IconURL = "https://icons.duckduckgo.com/ip3/duckduckgo.com.ico";
            }
          ];
          Default = "DuckDuckGo";
        };
      };
    };

    environment.systemPackages = with pkgs; [
      firefox
      librewolfVerticalTabs
      mullvadBrowser
      (inputs.nixpkgs-unstable.legacyPackages.${stdenv.hostPlatform.system}.brave)
    ];

    # Brave managed policies for work use.
    # Check brave://policy after applying to confirm names are valid.
    environment.etc."brave/policies/managed/privacy.json".text = builtins.toJSON {
      # Disable features not needed for work.
      BraveRewardsDisabled = true;
      BraveWalletDisabled = true;
      BraveVPNDisabled = 1;
      BraveAIChatEnabled = false;
      TorDisabled = true;

      # Reduce telemetry.
      MetricsReportingEnabled = false;

      # Enable standard safe browsing.
      SafeBrowsingProtectionLevel = 1;
    };
  };
}
