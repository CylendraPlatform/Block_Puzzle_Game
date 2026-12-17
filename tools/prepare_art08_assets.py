import json
import shutil
from pathlib import Path
from PIL import Image

REPO = Path(r"D:\Block_Puzzle_Game_AG")
SRC = REPO / "art_source"
DST = REPO / "assets" / "art08"
AUDIO_DST = REPO / "assets" / "audio" / "art08"


def downscale_png(src_path: Path, dst_path: Path, max_w: int) -> dict:
    dst_path.parent.mkdir(parents=True, exist_ok=True)
    with Image.open(src_path) as im:
        w, h = im.size
        if w > max_w:
            nh = max(1, round(h * (max_w / w)))
            out = im.resize((max_w, nh), Image.Resampling.LANCZOS)
        else:
            out = im.copy()
        out.save(dst_path, format="PNG", optimize=True)
        return {"src": str(src_path.relative_to(REPO)), "dst": str(dst_path.relative_to(REPO)), "size": list(out.size), "mode": out.mode}


def copy_file(src_path: Path, dst_path: Path) -> dict:
    dst_path.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src_path, dst_path)
    info = {"src": str(src_path.relative_to(REPO)), "dst": str(dst_path.relative_to(REPO))}
    if dst_path.suffix.lower() == ".png":
        with Image.open(dst_path) as im:
            info["size"] = list(im.size)
            info["mode"] = im.mode
    return info


def slice_atlas(sheet: Image.Image, box: tuple[int, int, int, int], dst_path: Path, pad: int = 8) -> dict:
    dst_path.parent.mkdir(parents=True, exist_ok=True)
    x0, y0, x1, y1 = box
    w, h = sheet.size
    crop = sheet.crop((max(0, x0 - pad), max(0, y0 - pad), min(w, x1 + pad), min(h, y1 + pad)))
    bbox = crop.split()[3].getbbox()
    if bbox:
        crop = crop.crop(bbox)
    crop.save(dst_path, format="PNG", optimize=True)
    return {"src": "art_source/ART-03/assets/map_ui/glossy_blockscapes_map_asset_sheet.png", "dst": str(dst_path.relative_to(REPO)), "size": list(crop.size), "mode": crop.mode}


def main() -> None:
    manifest = []

    # ART-01
    manifest.append(downscale_png(SRC / "ART-01/assets/brand/blockscapes_logo.png", DST / "brand/blockscapes_logo.png", 1086))
    manifest.append(downscale_png(SRC / "ART-01/assets/characters/bloki_hero.png", DST / "brand/bloki_hero.png", 512))
    manifest.append(downscale_png(SRC / "ART-01/assets/icons/app_icon_master.png", DST / "brand/app_icon_512.png", 512))

    # ART-02
    manifest.append(downscale_png(SRC / "ART-02/assets/backgrounds/workshop_backdrop.png", DST / "backgrounds/workshop_backdrop.png", 768))
    manifest.append(downscale_png(SRC / "ART-02/assets/backgrounds/workshop_frame_rgba.png", DST / "backgrounds/workshop_frame_rgba.png", 768))

    # ART-03 Worlds + Atlas slices
    manifest.append(downscale_png(SRC / "ART-03/assets/worlds/sunlit_workshop_floating_island.png", DST / "worlds/world1_workshop.png", 768))
    manifest.append(downscale_png(SRC / "ART-03/assets/worlds/colorful_puzzle_harbor_island_diorama.png", DST / "worlds/world2_harbor.png", 768))
    manifest.append(downscale_png(SRC / "ART-03/assets/worlds/twilight_observatory_floating_puzzle_island.png", DST / "worlds/world3_observatory.png", 768))

    with Image.open(SRC / "ART-03/assets/map_ui/glossy_blockscapes_map_asset_sheet.png").convert("RGBA") as sheet:
        slices = {
            "node_1.png": (480, 688, 652, 812),
            "node_2.png": (668, 684, 840, 808),
            "node_3.png": (856, 684, 1032, 808),
            "node_4.png": (1048, 680, 1228, 808),
            "banner_sm.png": (48, 272, 240, 388),
            "banner_md.png": (296, 272, 624, 388),
            "banner_lg.png": (676, 272, 1208, 388),
            "portal.png": (504, 884, 728, 1112),
        }
        for name, box in slices.items():
            manifest.append(slice_atlas(sheet, box, DST / "map" / name))

    # ART-04 Board
    for p in sorted((SRC / "ART-04/assets/pieces").glob("unit_*.png")):
        manifest.append(copy_file(p, DST / "board" / p.name))
    for sub in ("materials", "blockers", "gates"):
        for p in sorted((SRC / "ART-04/assets" / sub).glob("*.png")):
            manifest.append(copy_file(p, DST / "board" / sub / p.name))

    # ART-05 UI
    for sub in ("controls", "hud", "icons", "panels"):
        for p in sorted((SRC / "ART-05/assets" / sub).glob("*.png")):
            manifest.append(copy_file(p, DST / "ui" / sub / p.name))

    # ART-06 Rewards & Celebration
    for sub in ("celebration", "currency", "stars"):
        for p in sorted((SRC / "ART-06/assets" / sub).glob("*.png")):
            manifest.append(copy_file(p, DST / "ui" / sub / p.name))

    # ART-07 VFX + Audio
    for p in sorted((SRC / "ART-07/assets/vfx").glob("*.png")):
        manifest.append(copy_file(p, DST / "vfx" / p.name))
    for p in sorted((SRC / "ART-07/assets/audio").glob("*.wav")):
        manifest.append(copy_file(p, AUDIO_DST / p.name))

    out_manifest = DST / "RUNTIME_MANIFEST.json"
    out_manifest.write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    print(f"Prepared {len(manifest)} runtime assets -> {DST} & {AUDIO_DST}")


if __name__ == "__main__":
    main()
