{
  pkgs,
  lib,
  config,
  utils,
  ...
}: let
  cfg = config.universe.sunshine;

  monitorName = "sunshine";
  outputName = "Virtual-${monitorName}";
  vncPort = 5999;
  # Sunshine only binds its control port while a client is connected.
  controlPort = config.services.sunshine.settings.port + 10;

  krfb = lib.getExe' pkgs.kdePackages.krfb "krfb-virtualmonitor";
  systemctl = lib.getExe' config.systemd.package "systemctl";

  scaleCases = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (resolution: scale: "${resolution}) scale=${toString scale} ;;") cfg.scales
  );

  sunshine-display = pkgs.writeShellApplication {
    name = "sunshine-display";
    runtimeInputs = [
      config.systemd.package
      pkgs.coreutils
      pkgs.jq
      pkgs.kdePackages.libkscreen
      pkgs.util-linux
    ];
    text = ''
      state="$XDG_RUNTIME_DIR/sunshine-display"
      umask 077
      mkdir -p "$state"

      outputs() {
        timeout 5 kscreen-doctor --json
      }

      doctor() {
        timeout 5 kscreen-doctor "$@" || echo "kscreen-doctor $* failed" >&2
      }

      lock_session() {
        busctl --user --timeout=5 call \
          org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver Lock ||
          echo "could not lock the session" >&2
      }

      active() {
        [ -e "$state/physical" ]
      }

      # Physical outputs come back before the virtual one goes away, so that
      # KWin always has at least one output.
      restore() {
        active || return 0
        while read -r name; do
          doctor "output.$name.enable"
        done <"$state/physical"
        systemctl --user stop sunshine-virtual-display.service || true
        doctor --dpms on
        rm -f "$state/physical" "$state/env"
      }

      virtual_output_exists() {
        outputs | jq -e 'any(.outputs[]; .name == "${outputName}")' >/dev/null
      }

      start() {
        width="''${SUNSHINE_CLIENT_WIDTH:?}"
        height="''${SUNSHINE_CLIENT_HEIGHT:?}"
        fps="''${SUNSHINE_CLIENT_FPS:?}"

        restore
        doctor --dpms on

        physical="$(outputs | jq -r '.outputs[] | select(.connected and .enabled) | .name')"
        echo "$physical" >"$state/physical"
        trap restore EXIT

        cat >"$state/env" <<EOF
      RESOLUTION=''${width}x''${height}
      PASSWORD=$(head -c 6 /dev/urandom | base64 --wrap=0 | tr '+/' 'ab')
      EOF
        systemctl --user start sunshine-virtual-display.service

        for _ in $(seq 50); do
          if virtual_output_exists; then break; fi
          sleep 0.2
        done
        virtual_output_exists

        mode="''${width}x''${height}@''${fps}"
        if ! outputs | jq -e --argjson w "$width" --argjson h "$height" --argjson fps "$fps" '
          any(.outputs[] | select(.name == "${outputName}") | .modes[];
            .size.width == $w and .size.height == $h and (.refreshRate | round) == $fps)
        ' >/dev/null; then
          doctor "output.${outputName}.addCustomMode.$width.$height.$((fps * 1000)).full"
        fi

        scale=1
        case "''${width}x''${height}" in
        ${scaleCases}
        esac

        # Separate calls: a refresh rate KWin rejects should not cost us the rest.
        doctor "output.${outputName}.mode.$mode"
        doctor "output.${outputName}.scale.$scale" "output.${outputName}.primary"

        while read -r name; do
          doctor "output.$name.disable"
        done <"$state/physical"
        trap - EXIT
      }

      restart_sunshine() {
        systemctl --user reset-failed sunshine.service || true
        systemctl --user restart sunshine.service
      }

      exec 9>"$state/lock"
      flock 9

      case "''${1:-}" in
      start)
        start
        ;;
      stop)
        if active; then
          lock_session
          restore
        fi
        ;;
      panic)
        restore
        flock --unlock 9
        restart_sunshine
        ;;
      expire)
        lock_session
        restore
        flock --unlock 9
        restart_sunshine
        ;;
      *)
        echo "usage: sunshine-display start|stop|panic|expire" >&2
        exit 2
        ;;
      esac
    '';
  };

  watchdog = pkgs.writeShellApplication {
    name = "sunshine-watchdog";
    runtimeInputs = [
      config.systemd.package
      pkgs.coreutils
      pkgs.iproute2
    ];
    text = ''
      last_seen=$SECONDS
      while sleep 5; do
        if [ -n "$(ss --no-header --listening --udp --numeric "sport = :${toString controlPort}")" ]; then
          last_seen=$SECONDS
        elif ((SECONDS - last_seen >= ${toString cfg.disconnectTimeout})); then
          echo "no client for ${toString cfg.disconnectTimeout}s, ending the session"
          systemctl --user start --no-block sunshine-expire.service
          exit 0
        fi
      done
    '';
  };

  displayCommand = lib.getExe sunshine-display;
in {
  options.universe.sunshine = {
    enable = lib.mkEnableOption "Sunshine streaming on a per-client virtual Plasma output";

    user = lib.mkOption {
      type = lib.types.str;
      example = "aurelia";
      description = "User to log in automatically. The session starts locked.";
    };

    panicKey = lib.mkOption {
      type = lib.types.str;
      default = "F13";
      description = "Key that ends the stream and restores the physical displays, named as in linux/input-event-codes.h without the KEY_ prefix.";
    };

    disconnectTimeout = lib.mkOption {
      type = lib.types.ints.positive;
      default = 120;
      description = "Seconds without a connected client before the session is ended and locked.";
    };

    idleTimeout = lib.mkOption {
      type = lib.types.ints.positive;
      default = 45 * 60;
      description = "Seconds without input before a connected session is ended and locked. Applications that inhibit idling pause this.";
    };

    scales = lib.mkOption {
      type = lib.types.attrsOf lib.types.number;
      default = {
        "3024x1890" = 2;
        "3024x1964" = 2;
        "3456x2160" = 2;
        "3456x2234" = 2;
        "3840x2160" = 1.5;
      };
      description = "Display scale by client resolution. Unlisted resolutions use 1.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.universe.desktop-plasma.enable;
        message = "universe.sunshine requires universe.desktop-plasma.";
      }
    ];

    services.sunshine = {
      enable = true;
      settings = {
        capture = "kwin";
        # The Vulkan encoder sends black frames on Mesa 26.3:
        # https://github.com/SunshineStream/Sunshine/pull/6156
        encoder = "vaapi";
        output_name = outputName;
        global_prep_cmd = builtins.toJSON [
          {
            do = "${displayCommand} start";
            undo = "${displayCommand} stop";
          }
        ];
      };
    };

    systemd.user.services = {
      sunshine.serviceConfig = {
        ExecStopPost = "-${displayCommand} stop";
        TimeoutStopSec = 20;
      };

      sunshine-virtual-display = {
        description = "Virtual display for Sunshine";
        wants = ["sunshine-watchdog.service" "sunshine-idle.service"];
        onFailure = ["sunshine-panic.service"];
        serviceConfig = {
          Type = "exec";
          EnvironmentFile = "%t/sunshine-display/env";
          ExecStart = "${krfb} --name ${monitorName} --resolution \${RESOLUTION} --password \${PASSWORD} --port ${toString vncPort}";
        };
      };

      sunshine-watchdog = {
        description = "End Sunshine sessions without a client";
        bindsTo = ["sunshine-virtual-display.service"];
        after = ["sunshine-virtual-display.service"];
        serviceConfig.ExecStart = lib.getExe watchdog;
      };

      sunshine-idle = {
        description = "End idle Sunshine sessions";
        bindsTo = ["sunshine-virtual-display.service"];
        after = ["sunshine-virtual-display.service"];
        path = [pkgs.bash];
        serviceConfig.ExecStart = utils.escapeSystemdExecArgs [
          (lib.getExe pkgs.swayidle)
          "-w"
          "timeout"
          (toString cfg.idleTimeout)
          "${systemctl} --user start --no-block sunshine-expire.service"
        ];
      };

      sunshine-panic = {
        description = "End the Sunshine session and restore physical displays";
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${displayCommand} panic";
        };
      };

      sunshine-expire = {
        description = "End the Sunshine session, restore physical displays and lock";
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${displayCommand} expire";
        };
      };
    };

    # Reads evdev directly, so it works on the lock screen and with displays off.
    services.triggerhappy = {
      enable = true;
      user = "root";
      bindings = [
        {
          keys = [cfg.panicKey];
          cmd = "${systemctl} --user --machine=${cfg.user}@.host start --no-block sunshine-panic.service";
        }
      ];
    };

    # krfb listens on all interfaces and the tailnet is trusted.
    networking.nftables.tables.sunshine-vnc = {
      family = "inet";
      content = ''
        chain input {
          type filter hook input priority filter - 10; policy accept;
          iifname != "lo" tcp dport ${toString vncPort} drop
        }
      '';
    };

    services.displayManager.autoLogin = {
      enable = true;
      inherit (cfg) user;
    };
    environment.etc = {
      "xdg/kscreenlockerrc".text = lib.generators.toINI {} {
        Daemon.LockOnStart = true;
      };
      "xdg/powerdevilrc".text = ''
        [AC][SuspendAndShutdown]
        AutoSuspendAction=0
      '';
    };
    # Autologin has no password to unlock the keyring with, the lock screen does.
    security.pam.services.kde.enableGnomeKeyring = true;
  };
}
