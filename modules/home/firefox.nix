{ config, pkgs, lib, stylix, ... }:

{
  # Forțează backend-ul nativ Wayland pentru Firefox (inclusiv în sesiunile Sway)
  home.sessionVariables = {
    MOZ_ENABLE_WAYLAND = "1";
    MOZ_USE_XINPUT2 = "1"; # Scroll fluid pe touchpad-ul Framework 13
    BROWSER = "firefox";
  };

  programs.firefox = {
    enable = true;

    # Politici la nivel de aplicație (Enterprise Policies)
    policies = {
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      DisablePocket = true;
      DisableFirefoxAccounts = false;
      DisableFirefoxScreenshots = false;
      OverrideFirstRunPage = "";
      OverridePostUpdatePage = "";
      DontCheckDefaultBrowser = true;
      DisplayBookmarksToolbar = "never";

      # Dezactivează managerul nativ de parole pentru a evita conflictele cu Proton Pass
      OfferToSaveLogins = false;
      PasswordManagerEnabled = false;

      # Curăță pagina New Tab de conținut sponsorizat
      FirefoxHome = {
        Search = true;
        TopSites = true;
        SponsoredTopSites = false;
        Highlights = false;
        Pocket = false;
        SponsoredPocket = false;
        Snippets = false;
        Locked = true;
      };

      # Instalare declarativă a extensiilor direct din AMO (addons.mozilla.org)
      ExtensionSettings = {
        "*".installation_mode = "allowed";

        # uBlock Origin
        "uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "force_installed";
          private_browsing = true;
        };

        # Proton Pass
        "78272b6fa58f4a1abaac99321d503a20@proton.me" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/proton-pass/latest.xpi";
          installation_mode = "force_installed";
          private_browsing = true;
        };

        # Read on reMarkable (unofficial) - trimite articole web ca EPUB pe reMarkable 2
        "remarkable-firefox@lilleengen.io" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/read-on-remarkable-unofficial/latest.xpi";
          installation_mode = "force_installed";
          private_browsing = false;
        };
      };
    };

    profiles.default = {
      id = 0;
      name = "default";
      isDefault = true;

      settings = {
        # --- Accelerare hardware AMD (Radeon gfx1150) & Wayland ---
        "gfx.webrender.all" = true;
        "media.ffmpeg.vaapi.enabled" = true;
        "media.rdd-ffmpeg.enabled" = true;
        "widget.dmabuf.force-enabled" = true;

        # --- Confidențialitate și eliminare telemetrie reziduală ---
        "toolkit.telemetry.enabled" = false;
        "toolkit.telemetry.unified" = false;
        "toolkit.telemetry.archive.enabled" = false;
        "toolkit.telemetry.newProfilePing.enabled" = false;
        "toolkit.telemetry.shutdownPingSender.enabled" = false;
        "toolkit.telemetry.updatePing.enabled" = false;
        "toolkit.telemetry.bhrPing.enabled" = false;
        "toolkit.telemetry.firstShutdownPing.enabled" = false;
        "datareporting.healthreport.uploadEnabled" = false;
        "datareporting.policy.dataSubmissionEnabled" = false;
        "app.shield.optoutstudies.enabled" = false;
        "app.normandy.enabled" = false;
        "breakpad.reportURL" = "";
        "browser.tabs.crashReporting.sendReport" = false;

        # --- Securitate & Anti-tracking ---
        "browser.contentblocking.category" = "strict";
        "dom.security.https_only_mode" = true;
        "privacy.trackingprotection.enabled" = true;
        "privacy.trackingprotection.socialtracking.enabled" = true;
        "beacon.enabled" = false;
        "browser.send_pings" = false;

        # --- Dezactivare funcții AI / reclame în bara de adrese ---
        "browser.ml.chat.enabled" = false;
        "browser.urlbar.suggest.quicksuggest.sponsored" = false;
        "browser.urlbar.suggest.quicksuggest.nonsponsored" = false;
        "browser.newtabpage.activity-stream.feeds.section.topstories" = false;
        "browser.newtabpage.activity-stream.showSponsored" = false;
        "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;

        # --- UX & Integrare desktop ---
        "browser.aboutConfig.showWarning" = false;
        "browser.startup.page" = 3;
        "widget.use-xdg-desktop-portal.file-picker" = 1;
        "signon.rememberSignons" = false;

        # --- Downloads ---
        # Cere întotdeauna locația de salvare la descărcare
        "browser.download.useDownloadDir" = false;
        # Opțional: setează ultimul director folosit sau un director implicit de pornire pentru dialog
        "browser.download.folderList" = 2; # 0 = Desktop, 1 = Downloads, 2 = Ultimul folder utilizat
      };
    };
  };
  stylix.targets.firefox.profileNames = [ "default" ];
}
