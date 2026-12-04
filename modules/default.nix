{ ... }:
{
  imports = [
    ./github-key-sync.nix
    ./he-ddns.nix
    ./lanzaboote-memtest86.nix
    ./zfs-tpm-unlock
    ./kernel-fix
    ./btrfs-auto-snapshot.nix
    ./zfs-disable-tmpfile
    ./home-assistant-declarative
  ];
}
