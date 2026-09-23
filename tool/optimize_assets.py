"""Optimasi aset gambar Monseeva.

- Logo 2000x2000 RGB -> 512x512 (cukup untuk app icon & UI).
- Quantize ke palet (logo minimal warna) supaya ukuran file turun drastis
  tanpa perubahan visual yang terlihat.

Jalankan: python tool/optimize_assets.py
"""

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"


def optimize_logo() -> None:
    src = ASSETS / "monseeva_logo.png"
    if not src.exists():
        print(f"[skip] {src} tidak ditemukan")
        return

    before = src.stat().st_size
    im = Image.open(src).convert("RGB")

    # Resize 2000x2000 -> 512x512 (Lanczos = kualitas terbaik).
    im = im.resize((512, 512), Image.LANCZOS)

    # Logo hanya punya sedikit warna solid -> quantize ke palet 64 warna.
    # Hasilnya PNG-8 yang jauh lebih kecil, tapi tetap tajam.
    im_q = im.quantize(colors=64, method=Image.MEDIANCUT, dither=Image.NONE)
    im_q.save(src, format="PNG", optimize=True)

    after = src.stat().st_size
    print(
        f"[logo]  {before/1024:.1f} KB -> {after/1024:.1f} KB "
        f"({100 - after / before * 100:.1f}% lebih kecil) 512x512"
    )


def report_assets() -> None:
    print("\nRekap aset:")
    total = 0
    for f in sorted(ASSETS.rglob("*")):
        if f.is_file():
            kb = f.stat().st_size / 1024
            total += kb
            rel = f.relative_to(ROOT)
            print(f"  {rel}  {kb:.1f} KB")
    print(f"  TOTAL: {total:.1f} KB")


if __name__ == "__main__":
    optimize_logo()
    report_assets()
