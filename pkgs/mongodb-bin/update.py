#!/usr/bin/env python3
import base64
import gzip
import re
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

NIX_FILE = Path("pkgs/mongodb-bin/default.nix")
BASE_URL = "https://repo.mongodb.org/yum/redhat/9/mongodb-org/7.0"
ARCHES = {
    "x86_64-linux": "x86_64",
    "aarch64-linux": "aarch64",
}
NS = {"r": "http://linux.duke.edu/metadata/common"}


def fetch_packages(arch: str) -> dict[tuple[int, ...], tuple[str, str, str]]:
    url = f"{BASE_URL}/{arch}/repodata/primary.xml.gz"
    with urllib.request.urlopen(url, timeout=30) as resp:
        xml_bytes = gzip.decompress(resp.read())
    root = ET.fromstring(xml_bytes)
    versions: dict[tuple[int, ...], tuple[str, str, str]] = {}
    for pkg in root.findall("r:package", NS):
        if pkg.findtext("r:name", None, NS) != "mongodb-org-server":
            continue
        ver_el = pkg.find("r:version", NS)
        checksum_el = pkg.find("r:checksum", NS)
        loc_el = pkg.find("r:location", NS)
        if ver_el is None or checksum_el is None or loc_el is None:
            continue
        ver = ver_el.attrib["ver"]
        if not ver.startswith("7.0."):
            continue
        ver_tuple = tuple(int(part) for part in ver.split("."))
        sri = "sha256-" + base64.b64encode(bytes.fromhex(checksum_el.text)).decode()
        pkg_url = f"{BASE_URL}/{arch}/{loc_el.attrib['href']}"
        # Keep the latest release revision if multiple exist for the same ver
        versions[ver_tuple] = (ver, pkg_url, sri)
    return versions


def main() -> None:
    by_arch = {nix_sys: fetch_packages(rpm_arch) for nix_sys, rpm_arch in ARCHES.items()}
    common_versions = set.intersection(*(set(pkgs.keys()) for pkgs in by_arch.values()))
    if not common_versions:
        raise SystemExit("No common MongoDB 7.0 version found across architectures")

    latest_tuple = max(common_versions)
    latest_ver = by_arch["x86_64-linux"][latest_tuple][0]

    text = NIX_FILE.read_text()
    m = re.search(r'version\s*=\s*"([^"]+)";', text)
    if not m:
        raise SystemExit("Could not find version in pkgs/mongodb-bin.nix")
    old_ver = m.group(1)

    if old_ver == latest_ver:
        print(f"mongodb-bin-7_0: already at {old_ver}")
        return

    print(f"mongodb-bin-7_0: updating {old_ver} -> {latest_ver}")
    text = re.sub(
        r'(version\s*=\s*")[^"]+(";)',
        rf"\g<1>{latest_ver}\g<2>",
        text,
        count=1,
    )
    for nix_sys in ARCHES:
        _, new_url, new_sri = by_arch[nix_sys][latest_tuple]
        text = re.sub(
            rf'({re.escape(nix_sys)}\s*=\s*")https://[^"]+(";)',
            rf"\g<1>{new_url}\g<2>",
            text,
            count=1,
        )
        text = re.sub(
            rf'({re.escape(nix_sys)}\s*=\s*")sha256-[^"]+(";)',
            rf"\g<1>{new_sri}\g<2>",
            text,
            count=1,
        )

    NIX_FILE.write_text(text)


if __name__ == "__main__":
    main()
