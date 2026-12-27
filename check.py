"""Fails if a file of the catalog is missing or doesn't match its checksum, so a broken copy never replaces a good one."""
import hashlib, json, pathlib, sys

root = pathlib.Path(sys.argv[1])
count = 0

def check(path, sha256):
    global count
    if hashlib.sha256(path.read_bytes()).hexdigest() != sha256:
        sys.exit(f"{path} has the wrong checksum")
    count += 1

for package in json.loads((root / "index.json").read_text())["packages"]:
    folder = root / package["uid"]
    check(folder / "index.json", package["sha256"])
    for version in json.loads((folder / "index.json").read_text())["versions"]:
        check(folder / (version["version"] + ".json"), version["sha256"])
print(count, "files are fine")
