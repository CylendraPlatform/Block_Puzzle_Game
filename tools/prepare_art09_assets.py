import shutil
from pathlib import Path
from PIL import Image

REPO = Path(r"D:\Block_Puzzle_Game_AG")
SRC9 = REPO / "art_source" / "ART-09"
DST = REPO / "assets" / "art08"

def copy_dir(src_dir: Path, dst_dir: Path) -> int:
    dst_dir.mkdir(parents=True, exist_ok=True)
    n = 0
    for p in sorted(src_dir.glob("*.png")):
        shutil.copy2(p, dst_dir / p.name)
        n += 1
    return n

def main() -> None:
    count = 0
    count += copy_dir(SRC9 / "assets/AR-01_boosters", DST / "boosters")
    count += copy_dir(SRC9 / "assets/AR-02_timer", DST / "timer")
    count += copy_dir(SRC9 / "assets/AR-03_gates/horizontal", DST / "gates/horizontal")
    count += copy_dir(SRC9 / "assets/AR-03_gates/vertical", DST / "gates/vertical")
    count += copy_dir(SRC9 / "drafts/AR-04_haptics", DST / "ui/icons")

    # bloki_victory downscaled to 512px max width
    with Image.open(SRC9 / "assets/AR-05_bloki/bloki_victory.png") as im:
        w, h = im.size
        if w > 512:
            im = im.resize((512, round(h * 512 / w)), Image.Resampling.LANCZOS)
        (DST / "brand").mkdir(parents=True, exist_ok=True)
        im.save(DST / "brand/bloki_victory.png", format="PNG", optimize=True)
        count += 1

    # confetti (ART-09) — and remove rejected ART-07 confetti_chip.png
    shutil.copy2(SRC9 / "assets/AR-06_confetti/confetti.png", DST / "vfx/confetti.png")
    count += 1
    rejected = DST / "vfx/confetti_chip.png"
    if rejected.exists():
        rejected.unlink()
        print("Removed rejected ART-07 confetti_chip.png")

    print(f"Prepared {count} ART-09 runtime assets into {DST}")

if __name__ == "__main__":
    main()
