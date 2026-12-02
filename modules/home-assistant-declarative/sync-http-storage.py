from datetime import datetime, timezone
import ipaddress
import json
import os
import sys
import tempfile

STORAGE_VERSION = 3
STORAGE_MINOR_VERSION = 1

MANAGED_KEYS = {
    "server_host",
    "server_port",
    "ssl_certificate",
    "ssl_peer_certificate",
    "ssl_key",
    "cors_allowed_origins",
    "use_x_forwarded_for",
    "trusted_proxies",
    "login_attempts_threshold",
    "ip_ban_enabled",
    "ssl_profile",
    "use_x_frame_options",
}


def main() -> None:
    if len(sys.argv) != 3:
        raise SystemExit(f"Usage: {sys.argv[0]} <storage_path> <desired_json>")

    storage_path = sys.argv[1]
    desired_path = sys.argv[2]

    with open(desired_path, "r", encoding="utf-8") as f:
        desired = json.load(f)

    if "trusted_proxies" in desired:
        desired["trusted_proxies"] = [
            str(ipaddress.ip_network(proxy, strict=True))
            for proxy in desired["trusted_proxies"]
        ]

    storage_dir = os.path.dirname(storage_path)
    os.makedirs(storage_dir, mode=0o700, exist_ok=True)

    existing_raw = None
    out_minor_version = STORAGE_MINOR_VERSION
    existing_data: dict = {}
    existing_stable: dict = {}

    if os.path.exists(storage_path):
        try:
            with open(storage_path, "r", encoding="utf-8") as f:
                existing_raw = json.load(f)
        except (OSError, json.JSONDecodeError) as err:
            raise SystemExit(
                f"Refusing to modify {storage_path}: failed to read/parse JSON ({err})"
            ) from err

        if not isinstance(existing_raw, dict):
            raise SystemExit(
                f"Refusing to modify {storage_path}: expected JSON object at top level"
            )

        if existing_raw.get("key") != "http":
            raise SystemExit(
                f"Refusing to modify {storage_path}: expected key 'http', "
                f"got {existing_raw.get('key')!r}"
            )

        raw_version = existing_raw.get("version")
        if (
            isinstance(raw_version, bool)
            or not isinstance(raw_version, int)
            or raw_version not in (1, 2, STORAGE_VERSION)
        ):
            raise SystemExit(
                f"Refusing to modify {storage_path}: expected storage version "
                f"1, 2, or {STORAGE_VERSION}, got {raw_version!r}"
            )

        raw_minor_version = existing_raw.get("minor_version", 1)
        min_minor_version = (
            STORAGE_MINOR_VERSION if raw_version == STORAGE_VERSION else 1
        )
        if (
            isinstance(raw_minor_version, bool)
            or not isinstance(raw_minor_version, int)
            or raw_minor_version < min_minor_version
        ):
            raise SystemExit(
                f"Refusing to modify {storage_path}: unexpected minor_version "
                f"{raw_minor_version!r} (expected >= {min_minor_version})"
            )
        out_minor_version = (
            raw_minor_version
            if raw_version == STORAGE_VERSION
            else STORAGE_MINOR_VERSION
        )

        raw_data = existing_raw.get("data")
        if not isinstance(raw_data, dict):
            raise SystemExit(
                f"Refusing to modify {storage_path}: expected 'data' to be a JSON object"
            )
        existing_data = raw_data

        if raw_version == 1:
            existing_stable = {k: v for k, v in raw_data.items() if k != "base_url"}
        else:
            raw_stable = existing_data.get("stable")
            if not isinstance(raw_stable, dict):
                raise SystemExit(
                    f"Refusing to modify {storage_path}: expected 'data.stable' to be a JSON object"
                )
            existing_stable = raw_stable

    new_stable = {
        k: v
        for k, v in existing_stable.items()
        if k not in MANAGED_KEYS and k not in ("created_at", "error", "error_message")
    }
    new_stable.update(desired)
    new_stable["error"] = None
    new_stable["error_message"] = None

    def strip_created_at(d: dict) -> dict:
        return {k: v for k, v in d.items() if k != "created_at"}

    unchanged = (
        existing_raw is not None
        and existing_raw.get("version") == STORAGE_VERSION
        and existing_raw.get("minor_version", 1) == out_minor_version
        and existing_data.get("pending") is None
        and existing_data.get("yaml_migration_done") is True
        and isinstance(existing_stable.get("created_at"), str)
        and strip_created_at(existing_stable) == strip_created_at(new_stable)
    )
    if unchanged:
        return

    if isinstance(existing_stable.get("created_at"), str) and strip_created_at(
        existing_stable
    ) == strip_created_at(new_stable):
        new_stable["created_at"] = existing_stable["created_at"]
    else:
        new_stable["created_at"] = datetime.now(timezone.utc).isoformat()

    payload = {
        "version": STORAGE_VERSION,
        "minor_version": out_minor_version,
        "key": "http",
        "data": {
            "stable": new_stable,
            "pending": None,
            "yaml_migration_done": True,
        },
    }

    tmp_path = None
    try:
        with tempfile.NamedTemporaryFile(
            mode="w",
            encoding="utf-8",
            dir=storage_dir,
            prefix=".http.",
            delete=False,
        ) as tmp:
            tmp_path = tmp.name
            os.chmod(tmp_path, 0o600)
            json.dump(payload, tmp, indent=2)
            tmp.write("\n")
            tmp.flush()
            os.fsync(tmp.fileno())
        os.replace(tmp_path, storage_path)
    except Exception:
        if tmp_path is not None and os.path.exists(tmp_path):
            os.unlink(tmp_path)
        raise


if __name__ == "__main__":
    main()
