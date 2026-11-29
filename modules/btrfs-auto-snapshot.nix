{
  config,
  lib,
  ...
}:
let
  cfg = config.services.btrfs.autoSnapshot;
in
{
  options = {
    services.btrfs.autoSnapshot = {
      enable = lib.mkOption {
        default = false;
        type = lib.types.bool;
        description = ''
          Enable the BTRFS auto-snapshotting service.

          Subvolumes being snapshotted should be specified via `subvolumes` option.
        '';
      };

      subvolumes = lib.mkOption {
        default = [ ];
        type = lib.types.listOf lib.types.path;
        description = ''
          Mount path to BTRFS subvolumes to be snapshotted.
        '';
      };

      frequent = lib.mkOption {
        default = 4;
        type = lib.types.int;
        description = ''
          Number of frequent (15-minute) auto-snapshots that you wish to keep.
        '';
      };

      hourly = lib.mkOption {
        default = 24;
        type = lib.types.int;
        description = ''
          Number of hourly auto-snapshots that you wish to keep.
        '';
      };

      daily = lib.mkOption {
        default = 7;
        type = lib.types.int;
        description = ''
          Number of daily auto-snapshots that you wish to keep.
        '';
      };

      weekly = lib.mkOption {
        default = 4;
        type = lib.types.int;
        description = ''
          Number of weekly auto-snapshots that you wish to keep.
        '';
      };

      monthly = lib.mkOption {
        default = 12;
        type = lib.types.int;
        description = ''
          Number of monthly auto-snapshots that you wish to keep.
        '';
      };
    };
  };

  config = lib.mkIf (cfg.enable && cfg.subvolumes != [ ]) {
    services.btrbk.instances.auto-snapshot = {
      onCalendar = "*:0/15";
      snapshotOnly = true;
      settings = {
        timestamp_format = "long";
        snapshot_dir = ".btrfs";
        snapshot_preserve_min = "${toString ((cfg.frequent * 15 + 59) / 60)}h";
        snapshot_preserve = "${toString cfg.hourly}h ${toString cfg.daily}d ${toString cfg.weekly}w ${toString cfg.monthly}m";
        volume = lib.listToAttrs (
          map (subvol: {
            name = toString subvol;
            value.subvolume."." = { };
          }) cfg.subvolumes
        );
      };
    };

    systemd.tmpfiles.rules = map (
      subvol: "d ${toString subvol}/.btrfs 0755 root root -"
    ) cfg.subvolumes;

    systemd.timers.btrbk-auto-snapshot.timerConfig.AccuracySec = lib.mkForce "1min";
  };
}
