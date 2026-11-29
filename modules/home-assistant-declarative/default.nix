{
  config,
  pkgs,
  lib,
  ...
}:
let
  haCfg = config.services.home-assistant;
  cfg = haCfg.declarative;
  httpCfg = cfg.settings.http;

  jsonFormat = pkgs.formats.json { };

  haVersion = lib.getVersion haCfg.package;

  desiredHttpSettings = lib.filterAttrs (_: v: v != null) (
    httpCfg
    // {
      trusted_proxies = if httpCfg.trusted_proxies == [ ] then null else httpCfg.trusted_proxies;
      ssl_profile = "intermediate_v6";
    }
  );

  desiredHttpConfigFile = jsonFormat.generate "home-assistant-http.json" desiredHttpSettings;
in
{
  options.services.home-assistant.declarative = {
    enable = lib.mkEnableOption "declarative Home Assistant configuration via storage";

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Whether to open the configured HTTP server port in the firewall.
      '';
    };

    settings = lib.mkOption {
      default = { };
      description = ''
        Declarative settings by writing to Home Assistant's `.storage/` files.
      '';
      type = lib.types.submodule {
        options = {
          http = lib.mkOption {
            default = { };
            description = ''
              Declarative HTTP integration settings.

              See <https://www.home-assistant.io/integrations/http/> for details.
            '';
            type = lib.types.submodule {
              freeformType = jsonFormat.type;
              options = {
                server_host = lib.mkOption {
                  type = lib.types.nullOr (
                    lib.types.coercedTo lib.types.str lib.singleton (lib.types.nonEmptyListOf lib.types.str)
                  );
                  default = null;
                  example = [
                    "127.0.0.1"
                    "::1"
                  ];
                  description = ''
                    Only listen to incoming requests on specific IP/host addresses.
                    If `null`, Home Assistant binds to all interfaces (`0.0.0.0` and `::`).
                  '';
                };

                server_port = lib.mkOption {
                  type = lib.types.port;
                  default = 8123;
                  description = ''
                    Port to listen on for incoming HTTP requests.
                  '';
                };

                ssl_certificate = lib.mkOption {
                  type = lib.types.nullOr (lib.types.coercedTo lib.types.path toString lib.types.str);
                  default = null;
                  example = "/var/lib/acme/example.com/fullchain.pem";
                  description = ''
                    Path to your TLS/SSL certificate to serve Home Assistant over HTTPS.
                  '';
                };

                ssl_peer_certificate = lib.mkOption {
                  type = lib.types.nullOr (lib.types.coercedTo lib.types.path toString lib.types.str);
                  default = null;
                  description = ''
                    Path to the TLS/SSL certificate authority for client certificate verification.
                  '';
                };

                ssl_key = lib.mkOption {
                  type = lib.types.nullOr (lib.types.coercedTo lib.types.path toString lib.types.str);
                  default = null;
                  example = "/var/lib/acme/example.com/key.pem";
                  description = ''
                    Path to your TLS/SSL private key to serve Home Assistant over HTTPS.
                  '';
                };

                cors_allowed_origins = lib.mkOption {
                  type = lib.types.listOf lib.types.str;
                  default = [ "https://cast.home-assistant.io" ];
                  description = ''
                    A list of origin domain names to allow CORS requests from.
                  '';
                };

                use_x_forwarded_for = lib.mkOption {
                  type = lib.types.nullOr lib.types.bool;
                  default = null;
                  example = true;
                  description = ''
                    Enable parsing of the `X-Forwarded-For`, `X-Forwarded-Proto`, and
                    `X-Forwarded-Host` headers from trusted reverse proxies.
                  '';
                };

                trusted_proxies = lib.mkOption {
                  type = lib.types.coercedTo lib.types.str lib.singleton (lib.types.listOf lib.types.str);
                  default = [ ];
                  example = [
                    "127.0.0.1"
                    "::1"
                  ];
                  description = ''
                    List of trusted proxies, consisting of IP addresses or networks,
                    that are allowed to set the `X-Forwarded-For` header.
                  '';
                };

                login_attempts_threshold = lib.mkOption {
                  type = lib.types.addCheck lib.types.int (x: x == -1 || x > 0) // {
                    description = "positive integer or -1 to disable";
                  };
                  default = -1;
                  description = ''
                    Number of failed login attempts from a single IP before it is banned,
                    or `-1` to disable.
                  '';
                };

                ip_ban_enabled = lib.mkOption {
                  type = lib.types.bool;
                  default = true;
                  description = ''
                    Flag indicating whether additional IP filtering is enabled.
                  '';
                };

                use_x_frame_options = lib.mkOption {
                  type = lib.types.bool;
                  default = true;
                  description = ''
                    Controls the `X-Frame-Options` header to help prevent clickjacking.
                  '';
                };
              };
            };
          };
        };
      };
    };
  };

  config = lib.mkIf (cfg.enable && haCfg.enable) {
    assertions = [
      {
        assertion = lib.versionAtLeast haVersion "2026.11.0";
        message = "`services.home-assistant.declarative` requires Home Assistant >= 2026.11.0 (got ${haVersion}).";
      }
      {
        assertion = httpCfg.use_x_forwarded_for == true -> httpCfg.trusted_proxies != [ ];
        message = "`services.home-assistant.declarative.settings.http.trusted_proxies` must not be empty when `use_x_forwarded_for` is enabled.";
      }
      {
        assertion = httpCfg.trusted_proxies != [ ] -> httpCfg.use_x_forwarded_for != null;
        message = "`services.home-assistant.declarative.settings.http.use_x_forwarded_for` must be explicitly set (e.g. `true`) when `trusted_proxies` is non-empty.";
      }
      {
        assertion = httpCfg.ssl_key != null -> httpCfg.ssl_certificate != null;
        message = "`services.home-assistant.declarative.settings.http.ssl_key` requires `services.home-assistant.declarative.settings.http.ssl_certificate` to be set.";
      }
    ];

    networking.firewall.allowedTCPPorts = lib.mkIf cfg.openFirewall [ httpCfg.server_port ];

    systemd.services.home-assistant.preStart = lib.mkAfter ''
      ${lib.getExe pkgs.python3} ${./sync-http-storage.py} \
        ${lib.escapeShellArg "${haCfg.configDir}/.storage/http"} \
        ${desiredHttpConfigFile}
    '';
  };
}
