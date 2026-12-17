#!/usr/bin/env python3
"""PT-05B / ART-08 Checkpoint A Asset Audit & SHA-256 Verification."""
import hashlib, json, struct, wave
from pathlib import Path
from PIL import Image


def main() -> int:
    root = Path(r"D:\Block_Puzzle_Game_AG\art_source")
    report = []
    for art_dir in sorted(root.iterdir()):
        if not art_dir.is_dir():
            continue
        sha_ok = 0
        sha_fail = 0
        for sf in art_dir.rglob("SHA256SUMS.txt"):
            base = sf.parent
            for line in sf.read_text(encoding="utf-8", errors="ignore").splitlines():
                parts = line.strip().split(None, 1)
                if len(parts) != 2:
                    continue
                exp, rel = parts[0].lower(), parts[1].lstrip("*")
                fp = base / rel
                if fp.exists():
                    got = hashlib.sha256(fp.read_bytes()).hexdigest().lower()
                    if got == exp:
                        sha_ok += 1
                    else:
                        sha_fail += 1
                else:
                    sha_fail += 1
        pngs = []
        for p in sorted(art_dir.rglob("*.png")):
            with Image.open(p) as im:
                has_a = im.mode in ("RGBA", "LA") or ("transparency" in im.info)
                transp_pct = 0.0
                if im.mode == "RGBA":
                    alpha = im.getchannel("A")
                    hist = alpha.histogram()
                    transp_pct = round(100.0 * sum(hist[:250]) / max(1, im.width * im.height), 1)
                pngs.append({
                    "file": str(p.relative_to(art_dir)),
                    "size": f"{im.width}x{im.height}",
                    "mode": im.mode,
                    "alpha": has_a,
                    "transp_pct": transp_pct,
                })
        wavs = []
        for w in sorted(art_dir.rglob("*.wav")):
            with wave.open(str(w), "rb") as wf:
                nch, sw, fr, nf = wf.getnchannels(), wf.getsampwidth(), wf.getframerate(), wf.getnframes()
                raw = wf.readframes(nf)
                peak = 0.0
                if sw == 2 and raw:
                    samples = struct.unpack("<" + "h" * (len(raw) // 2), raw)
                    peak = round(max(abs(s) for s in samples) / 32768.0, 3)
                wavs.append({
                    "file": str(w.relative_to(art_dir)),
                    "ch": nch,
                    "rate": fr,
                    "dur_ms": round(1000 * nf / max(1, fr)),
                    "peak": peak,
                })
        docs = [str(d.relative_to(art_dir)) for d in sorted(art_dir.rglob("*")) if d.suffix.lower() in (".md", ".txt", ".json") and d.name != "SHA256SUMS.txt"]
        report.append({
            "dir": art_dir.name,
            "sha_ok": sha_ok,
            "sha_fail": sha_fail,
            "docs": docs,
            "png_count": len(pngs),
            "wav_count": len(wavs),
            "pngs": pngs,
            "wavs": wavs,
        })
        print(f"{art_dir.name}: sha_ok={sha_ok} sha_fail={sha_fail} pngs={len(pngs)} wavs={len(wavs)} docs={docs}")

    out = Path(r"C:\Users\derma\.gemini\antigravity\brain\f1bd02bd-84fe-4573-99a3-70604ffa36e7\scratch\pt05b_art_audit.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(report, indent=2), encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
