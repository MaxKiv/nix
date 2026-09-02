{
  pkgs,
  libs,
  inputs,
  username,
  ...
}: {
  imports = [
    ../components/wofi
    ../components/clipman
    # ../components/clipvault
    ../components/swappy
    # ../components/xdg-portals
    ../components/playerctld
    ../components/tumbler
    ../components/mako
    ../components/waybar
    ../components/kanshi/kanshi_hyprland.nix
    ../components/walker
    ../components/rbw
  ];

  environment.systemPackages = with pkgs; [
    wev # wayland event viewer (find out key names)
    notify-desktop # provides the notify-send binary to trigger mako
    grim # screenshot functionality
    slurp # screenshot functionality
    wl-clipboard-rs # wl-copy and wl-paste for copy/paste from stdin / stdout
    brightnessctl # CLI to control brightness
    networkmanager # Manage wireless networks
    pulsemixer # CLI to control puleaudio
    alsa-utils # for amixer to mute mic
    wdisplays # xrandr type gui to mess with monitor placement
    libinput # Handles input devices in Wayland compositors
    libinput-gestures # Gesture mapper for libinput
    tesseract # OCR engine
    hyprshade # hyprland shader frontend, used for blue light filter
  ];

  programs.hyprland = {
    enable = true;
    package = inputs.hyprland.packages."${pkgs.stdenv.hostPlatform.system}".hyprland;
    portalPackage =
      inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
  };

  # Hint electron apps to use wayland:
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # use greetd with tuigreet as login manager
  services.greetd = {
    enable = true;
    restart = true;
    # vt = 2;
    settings = rec {
      initial_session = {
        command = "${inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland}/bin/start-hyprland";
        user = username;
      };
      default_session = initial_session;
      # default_session = {
      #   command = "${pkgs.tuigreet}/bin/tuigreet --remember --time --cmd hyprland";
      #   user = "greeter";
      # };
    };
  };

  # Plumb hyprlock to PAM
  security = {
    polkit.enable = true;
    pam.services = {
      hyprlock = {};
    };
    pam.services.swaylock = {
      text = ''
        auth include login
      '';
    };
  };

  services = {
    gnome = {
      gnome-keyring.enable = true;
    };

    pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };

    # Automount sd cards backend
    udisks2.enable = true;

    # Frontend for udisks2 sd/usb automount
    # Automount "devices"
    devmon.enable = true;

    # Set up upower to be able to get battery levels of connected devices.
    upower.enable = true;

    # Filesystem interface implemented by local/remote fileSystems: Mount, trash, and other functionalities for file explorer
    gvfs.enable = true;
  };

  home-manager.users.${username} = {
    config,
    pkgs,
    ...
  }: {
    services = {
      hyprpolkitagent.enable = true;

      # Automount sd/usb
      udiskie = {
        enable = true;
        tray = "always";
      };
    };

    wayland.windowManager.hyprland = let
      terminal = "alacritty";
      browser = "firefox";
      # menu = "wofi --show drun --prompt search";
      launcher = "nc -U /run/user/1000/walker/walker.sock";
      emoji = "walker -m symbols";
      diacritics = "sh -c 'echo -n \"$(wofi --dmenu -p \"Pick a symbol\" < ~/.config/wofi/diacritics.txt | cut -d \" \" -f 1)\" | wl-copy'";
      yazi = "alacritty -e yazi";
      explorer = "nautilus";
      top = "htop";
      system = "alacritty -e zellij attach nix";
      notes = "alacritty -e zellij attach notes";
      slack = "slack";
      lock = "hyprlock";
      clip = "clipman pick -t wofi --histpath=\"~/.local/share/clipman.json\"";
      screenshot = "grim -g \"$(slurp -d)\" - | wl-copy";
      screenshot-edit = "grim -g \"$(slurp)\" - | swappy -f -";
      screenshot-ocr = "grim -g \"$(slurp -d)\" - | tee /tmp/ocr.png | tesseract stdin stdout | wl-copy";

      lua = pkgs.lib.generators.mkLuaInline;
      exec_dsp = cmd: ''hl.dsp.exec_cmd([[${cmd}]])'';
      exec = cmd: ''hl.exec_cmd([[${cmd}]])'';
      mvws = ws: ''hl.dsp.focus({ workspace = "${ws}"})'';
      mvwd = ws: ''hl.dsp.window.move({ workspace = "${ws}", follow = false})'';
      mvwddr = dr: ''hl.dsp.window.move({ direction = "${dr}"})'';
      fs = mode: action: ''hl.dsp.window.fullscreen({ mode = "${mode}", action = "${action}"})'';
      focusdr = dr: ''hl.dsp.focus({ direction = "${dr}"})'';
      bind = key: action: {
        _args = [
          key
          (lua action)
        ];
      };
      bindf = key: action: flags: {
        _args = [
          key
          (lua action)
          (lua flags)
        ];
      };
      on = event: body: {
        _args = [
          event
          (lua ''function() ${body} end'')
        ];
      };
    in {
      configType = "lua";
      enable = true;
      # set the flake package
      package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
      portalPackage = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;

      # import system environment in systemd
      systemd.variables = ["--all"];

      settings = {
        # env = [
        #   "LIBVA_DRIVER_NAME , nvidia"
        #   "__GLX_VENDOR_LIBRARY_NAME, nvidia"
        #   "ELECTRON_OZONE_PLATFORM_HINT, auto"
        #   "CLUTTER_BACKEND, wayland"
        #   "GDK_QPA_PLATFORM, wayland;xcb"
        #   "SDL_VIDEODRIVER, wayland"
        #   "XDG_SESSION_TYPE, wayland"
        # ];

        animation = [
          {
            leaf = "global";
            enabled = false;
          }
        ];

        ####################
        # Monitors (native replacement for kanshi)
        ####################
        monitor = [
          {
            output = "desc:Philips Consumer Electronics Company 25M2N3200W UK02314010834";
            mode = "1920x1080@240.006";
            position = "auto";
            scale = 1;
          }
          {
            output = "";
            mode = "preferred";
            position = "auto";
            scale = 1;
          }
        ];

        ####################
        # General layout
        ####################
        config = {
          ecosystem = {
            no_update_news = true;
            no_donation_nag = true;
          };

          debug = {
            disable_logs = false;
            enable_stdout_logs = true;
          };

          general = {
            layout = "dwindle";
            gaps_in = 2;
            gaps_out = 1;
            border_size = 0;
            no_focus_fallback = true;
          };

          decoration = {
            rounding = 10;
            dim_inactive = true;
            dim_strength = 0.2;
            shadow = {
              enabled = true;
            };
            blur = {
              enabled = false;
            };
          };

          misc = {
            disable_hyprland_logo = true;
            focus_on_activate = true;
          };

          ####################
          # Input
          ####################
          input = {
            repeat_delay = 250;
            repeat_rate = 75;

            follow_mouse = 2;
            # float_switch_override_focus = 0;

            accel_profile = "flat";
            sensitivity = 0;

            touchpad = {
              natural_scroll = true;
              tap_to_click = true;
              disable_while_typing = false;
            };
          };

          cursor = {
            inactive_timeout = 20;
          };
        };

        ####################
        # Keybindings
        ####################
        bind = [
          #launch applications
          (bind "SUPER + RETURN" (exec_dsp terminal))
          (bind "SUPER + D" (exec_dsp launcher))
          (bind "SUPER + E" (exec_dsp explorer))
          (bind "SUPER + Y" (exec_dsp yazi))
          (bind "SUPER + B" (exec_dsp browser))
          (bind "SUPER + I" (exec_dsp system))
          (bind "SUPER + N" (exec_dsp notes))
          (bind "SUPER + S" (exec_dsp slack))
          (bind "SUPER + period" (exec_dsp emoji))
          (bind "SUPER + comma" (exec_dsp diacritics))
          (bind "SUPER + CONTROL + L" (exec_dsp lock))
          (bind "SUPER + V" (exec_dsp clip))
          (bind "CONTROL + SHIFT + ESCAPE" (exec_dsp top))
          (bind "SUPER + SHIFT + S" (exec_dsp screenshot))
          (bind "SUPER + CTRL + S" (exec_dsp screenshot-edit))
          (bind "SUPER + SHIFT + T" (exec_dsp screenshot-ocr))

          # Lifecycle
          (bind "SUPER + Q" "hl.dsp.window.close()")
          (bind "SUPER + SHIFT + R" (exec_dsp "hyprctl reload"))

          # Layout / state
          (bind "SUPER + F" (fs "fullscreen" "toggle"))
          (bind "SUPER + SPACE" "function()
              hl.dispatch(hl.dsp.window.cycle_next())   -- Change focus to another window
              hl.dispatch(hl.dsp.window.bring_to_top()) -- Bring it to the top
          end")
          (bind "SUPER + SHIFT + SPACE" "function()
              hl.dispatch(hl.dsp.window.float({ action = 'toggle'}))   -- toggle float
          end")
          (bind "SUPER + mouse:272" "hl.dsp.window.drag()") # drag on LMB
          (bind "SUPER + mouse:273" "hl.dsp.window.resize()") # resize RMB

          # Focus (hjkl)
          (bind "SUPER + H" (focusdr "left"))
          (bind "SUPER + K" (focusdr "up"))
          (bind "SUPER + J" (focusdr "down"))
          (bind "SUPER + L" (focusdr "right"))

          # Move windows
          (bind "SUPER + SHIFT + H" (mvwddr "left"))
          (bind "SUPER + SHIFT + J" (mvwddr "up"))
          (bind "SUPER + SHIFT + K" (mvwddr "down"))
          (bind "SUPER + SHIFT + L" (mvwddr "right"))
          (bind "SUPER + SHIFT + C" "hl.dsp.window.center()")

          # Workspaces
          (bind "SUPER + 1" (mvws "1"))
          (bind "SUPER + 2" (mvws "2"))
          (bind "SUPER + 3" (mvws "3"))
          (bind "SUPER + 4" (mvws "4"))
          (bind "SUPER + 5" (mvws "5"))
          (bind "SUPER + 6" (mvws "6"))
          (bind "SUPER + 7" (mvws "7"))
          (bind "SUPER + 8" (mvws "8"))
          (bind "SUPER + 9" (mvws "9"))
          (bind "SUPER + 0" (mvws "10"))
          (bind "SUPER + F1" (mvws "11"))
          (bind "SUPER + F2" (mvws "12"))
          (bind "SUPER + F3" (mvws "13"))
          (bind "SUPER + F4" (mvws "14"))
          (bind "SUPER + F5" (mvws "15"))
          (bind "SUPER + F6" (mvws "16"))
          (bind "SUPER + F7" (mvws "17"))
          (bind "SUPER + F8" (mvws "18"))
          (bind "SUPER + F9" (mvws "19"))
          (bind "SUPER + F10" (mvws "20"))

          (bind "SUPER + SHIFT + 1" (mvwd "1"))
          (bind "SUPER + SHIFT + 2" (mvwd "2"))
          (bind "SUPER + SHIFT + 3" (mvwd "3"))
          (bind "SUPER + SHIFT + 4" (mvwd "4"))
          (bind "SUPER + SHIFT + 5" (mvwd "5"))
          (bind "SUPER + SHIFT + 6" (mvwd "6"))
          (bind "SUPER + SHIFT + 7" (mvwd "7"))
          (bind "SUPER + SHIFT + 8" (mvwd "8"))
          (bind "SUPER + SHIFT + 9" (mvwd "9"))
          (bind "SUPER + SHIFT + 0" (mvwd "10"))
          (bind "SUPER + SHIFT + F1" (mvwd "11"))
          (bind "SUPER + SHIFT + F2" (mvwd "12"))
          (bind "SUPER + SHIFT + F3" (mvwd "13"))
          (bind "SUPER + SHIFT + F4" (mvwd "14"))
          (bind "SUPER + SHIFT + F5" (mvwd "15"))
          (bind "SUPER + SHIFT + F6" (mvwd "16"))
          (bind "SUPER + SHIFT + F7" (mvwd "17"))
          (bind "SUPER + SHIFT + F8" (mvwd "18"))
          (bind "SUPER + SHIFT + F9" (mvwd "19"))
          (bind "SUPER + SHIFT + F10" (mvwd "20"))

          (bindf "SUPER + CTRL + SHIFT + H" "hl.dsp.window.resize({ x = -10, y = 0, relative = true})" "{repeating = true}")
          (bindf "SUPER + CTRL + SHIFT + J" "hl.dsp.window.resize({ x = 0, y = 10, relative = true})" "{repeating = true}")
          (bindf "SUPER + CTRL + SHIFT + K" "hl.dsp.window.resize({ x = 0, y = -10, relative = true})" "{repeating = true}")
          (bindf "SUPER + CTRL + SHIFT + L" "hl.dsp.window.resize({ x = 10, y = 0, relative = true})" "{repeating = true}")
          (bind "SUPER + O" "hl.dsp.focus({ workspace = 'previous'})")
          (bind "SUPER + TAB" "hl.dsp.focus({ workspace = 'e+1',  repeating = true })")
          (bind "SUPER + SHIFT + TAB" "hl.dsp.focus({ workspace = 'e-1', repeating = true })")

          # Brightness
          (bind "XF86MonBrightnessUp" (exec_dsp "brightnessctl set 5%+"))
          (bind "SUPER + XF86MonBrightnessUp" (exec_dsp "brightnessctl set 100%"))
          (bind "XF86MonBrightnessDown" (exec_dsp "brightnessctl set 5%-"))
          (bind "SUPER + XF86MonBrightnessDown" (exec_dsp "brightnessctl set 1%"))

          ####################
          # Audio
          ####################
          (bind "XF86AudioRaiseVolume" (exec_dsp "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+ -l 1"))
          (bind "XF86AudioLowerVolume" (exec_dsp "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- -l 1"))
          (bind "XF86AudioMute" (exec_dsp "pulsemixer --toggle-mute"))
          (bind "XF86AudioMicMute" (exec_dsp "amixer set Capture toggle"))
          (bind "XF86AudioPlay" (exec_dsp "playerctl play-pause"))
          (bind "XF86AudioNext" (exec_dsp "playerctl next"))
          (bind "XF86AudioPrev" (exec_dsp "playerctl previous"))
        ];

        on = [
          (
            on "hyprland.start" ''
              ${exec "waybar"}
              ${exec "nm-applet --indicator"}
              ${exec "blueman-applet"}
            ''
            # on "window.title" ''
            #   if w ~= nil and w.title == "foo" then
            #     hl.dispatch(hl.dsp.window.float({action = "set"))
            #   end
            # ''
          )
        ];
      };

      ####################
      # Window rules
      ####################
      # windowrule = float on, size 960 540, match:class ^(blueman-manager)$
      # windowrule = float on, size 1280 1024, match:class ^(com.gabm.satty)$
      # windowrule = float on, size 1280 1024, match:class ^(swappy)$
      # windowrule = float on, match:title ^(.*Bitwarden.*)$
      # windowrule = workspace 8, match:class ^(signal)$
      # windowrule = workspace 7, match:class ^(discord)$
      # windowrule = workspace 7, match:class ^(Slack)$
      # windowrule = workspace 6, match:class ^(spotify)$
      extraConfig = ''
        hl.window_rule({ match = { class = "^(blueman-manager)$" }, float = true, size = {960, 540} })
        hl.window_rule({ match = { class = "^(com.gabm.satty)$" }, float = true, size = {1280, 1024} })
        hl.window_rule({ match = { class = "^(swappy)$" }, float = true, size = {1280, 1024} })
        hl.window_rule({ match = { title = "^(.*Bitwarden.*)$" }, float = true })
        hl.window_rule({ match = { class = "^(signal)$" }, workspace = 8 })
        hl.window_rule({ match = { class = "^(discord)$" }, workspace = 7 })
        hl.window_rule({ match = { class = "^(Slack)$" }, workspace = 7 })
        hl.window_rule({ match = { class = "^(spotify)$" }, workspace = 6 })
      '';
    };

    # Hyprland lockscreen utility
    programs.hyprlock = {
      enable = true;
    };
  };
}
