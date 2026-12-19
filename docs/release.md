# Release checklist

Run every command from the repository root.

## 1 Tree state

| Command | Expected |
|---|---|
| `git status --porcelain \| wc -l` | `0` |
| `git ls-files --eol \| grep -c crlf` | `0` |

## 2 Toolchain

| Command | Expected |
|---|---|
| `bash tools/fetch-zig.sh` | `0.18.0-dev.828+9da287565` |
| `zig version` | `0.18.0-dev.828+9da287565` |

The official builds URL has pruned this nightly. The script tries the official builds URL, then the official community mirror list, and checks sha256 `c373b28bf1fb56e1b0f5e706b5a984c35503ea4f0fd36638bdd81ea8c4c47095` before it extracts.

## 3 Pin check

| Command | Expected |
|---|---|
| `bash scripts/check-zig-pin.sh` | `PASS: zig pin 0.18.0-dev.828+9da287565 sha c373b28bf1fb` |

## 4 Gate and fuzz

| Command | Expected |
|---|---|
| `bash scripts/gate.sh` | `binary=zig-out/bin/arrowlane-zig bytes=<N>`, N at most 8388608, exit 0 |
| `zig build fuzz` | exit 0 |

## 5 Golden json payload

```bash
./zig-out/bin/arrowlane-zig pack --lane json --rows 3 --out /tmp/fixture.aln
python3 - <<'EOF'
import hashlib, struct
b = open("/tmp/fixture.aln", "rb").read()
header_len = struct.unpack_from("<H", b, 36)[0]
payload = b[38 + header_len:]
print("payload_len", len(payload))
print("sha256", hashlib.sha256(payload).hexdigest())
EOF
```

Expected: `payload_len 606` and `sha256 4d0de5db74e8693d12fa14a7ed38f78cc6440232f94adb847c55143d254cc1b8`.

## 6 Version and tag

| Command | Expected |
|---|---|
| `./zig-out/bin/arrowlane-zig version` | `arrowlane-zig 0.3.1` |
| `./zig-out/bin/arrowlane-zig --version` | `arrowlane-zig 0.3.1` |
| `git describe --tags` | `v0.3.1` |

## 7 C ABI check

Run `zig build -Doptimize=ReleaseSafe` first so `zig-out/lib/libarrowlane_zig.so` exists. The check needs the python `arrowlane` package and `pyarrow`. If they are absent, record "unmeasured" and say why.

```bash
python interop/check_zig_ffi.py --lib zig-out/lib/libarrowlane_zig.so
```

Expected: `version 0.3.1` and `OK: C ABI select, inspect, repack and free`.

## 8 CI

CI installs the pinned nightly with `mlugg/setup-zig@v2` and the mirror `https://pkg.alexrp.com/zig`. The action verifies the minisign signature. The mirror covers all five triples: x86_64-linux, aarch64-linux, x86_64-macos, aarch64-macos, x86_64-windows.

## 9 Publish

Do not push a tag or merge the release branch without Kennedy's go-ahead.
