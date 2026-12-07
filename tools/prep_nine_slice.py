#!/usr/bin/env python3
from __future__ import annotations
"""Prepare an AI-generated flat square UI frame for Godot StyleBoxTexture (9-slice).

Features:
  1. Outer flood-fill background removal (preserves bright interior parchment).
  2. Optional interior white-gap tinting (for open-work borders with white gaps).
  3. Tight crop to square bounding box + high-quality Lanczos resize.
  4. Optional soft drop shadow outside the frame.
"""
import argparse
from collections import deque
import numpy as np
from PIL import Image, ImageFilter


def flood_outer_white(rgb: np.ndarray, threshold: int = 238) -> np.ndarray:
    """Return boolean mask of outer white background reachable from image edges."""
    h, w, _ = rgb.shape
    is_white = (rgb[:, :, 0] >= threshold) & (rgb[:, :, 1] >= threshold) & (rgb[:, :, 2] >= threshold)
    visited = np.zeros((h, w), dtype=bool)
    q = deque()
    for x in range(w):
        if is_white[0, x]:
            visited[0, x] = True
            q.append((0, x))
        if is_white[h - 1, x]:
            visited[h - 1, x] = True
            q.append((h - 1, x))
    for y in range(h):
        if is_white[y, 0] and not visited[y, 0]:
            visited[y, 0] = True
            q.append((y, 0))
        if is_white[y, w - 1] and not visited[y, w - 1]:
            visited[y, w - 1] = True
            q.append((y, w - 1))
    while q:
        y, x = q.popleft()
        for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
            if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx] and is_white[ny, nx]:
                visited[ny, nx] = True
                q.append((ny, nx))
    return visited


def process_frame(
    src_path: str,
    dst_path: str,
    size: int = 400,
    white_thresh: int = 236,
    tint_inner_white: tuple[int, int, int, int] | None = None,
    shadow_pad: int = 0,
) -> None:
    im = Image.open(src_path).convert("RGBA")
    arr = np.array(im)
    rgb = arr[:, :, :3]

    outer_bg = flood_outer_white(rgb, threshold=white_thresh)
    alpha = np.where(outer_bg, 0, 255).astype(np.uint8)

    # Anti-alias 1px outer fringe: pixels adjacent to outer_bg that are very bright get soft alpha
    if white_thresh > 180:
        from PIL import ImageChops
        mask_im = Image.fromarray(alpha)
        eroded = mask_im.filter(ImageFilter.MinFilter(3))
        edge = np.array(ImageChops.subtract(mask_im, eroded)) > 0
        lum = rgb.mean(axis=2)
        soft = np.clip((252.0 - lum) / 48.0, 0.0, 1.0) * 255.0
        alpha = np.where(edge & (lum > 204), soft.astype(np.uint8), alpha)

    arr[:, :, 3] = alpha

    # Optionally tint stark inner white gaps (e.g. between open-work border and center paper)
    if tint_inner_white is not None:
        tr, tg, tb, ta = tint_inner_white
        inside = ~outer_bg
        lum = rgb.mean(axis=2)
        sat = rgb.max(axis=2) - rgb.min(axis=2)
        inner_white = inside & (lum > 244) & (sat < 12)
        # Smooth blend for pixels near white
        blend = np.clip((lum - 236.0) / 16.0, 0.0, 1.0) * np.clip((18.0 - sat) / 14.0, 0.0, 1.0)
        blend = np.where(inside, blend, 0.0)
        for c, tv in enumerate((tr, tg, tb)):
            arr[:, :, c] = np.clip(arr[:, :, c] * (1.0 - blend) + tv * blend, 0, 255).astype(np.uint8)
        arr[:, :, 3] = np.where(inner_white, ta, arr[:, :, 3])

    # Crop tightly to non-transparent bounding box
    ys, xs = np.where(arr[:, :, 3] > 16)
    y0, y1 = int(ys.min()), int(ys.max()) + 1
    x0, x1 = int(xs.min()), int(xs.max()) + 1
    cropped = Image.fromarray(arr[y0:y1, x0:x1], "RGBA")

    # Resize to target square size
    resized = cropped.resize((size, size), Image.Resampling.LANCZOS)

    if shadow_pad > 0:
        canvas = Image.new("RGBA", (size + shadow_pad * 2, size + shadow_pad * 2), (0, 0, 0, 0))
        shadow = Image.new("RGBA", resized.size, (38, 28, 16, 70))
        shadow.putalpha(resized.split()[3].point(lambda p: int(p * 0.28)))
        canvas.paste(shadow, (shadow_pad, shadow_pad + 3))
        canvas = canvas.filter(ImageFilter.GaussianBlur(radius=shadow_pad * 0.45))
        canvas.alpha_composite(resized, (shadow_pad, shadow_pad))
        out = canvas
    else:
        out = resized

    out.save(dst_path, "PNG")
    print(f"Saved {dst_path}: {out.size} (cropped from {x1-x0}x{y1-y0})")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("src")
    ap.add_argument("dst")
    ap.add_argument("--size", type=int, default=400)
    ap.add_argument("--white-thresh", type=int, default=236)
    ap.add_argument("--tint-inner-white", default="", help="R,G,B,A for inner white gaps")
    ap.add_argument("--shadow-pad", type=int, default=0)
    args = ap.parse_args()
    tint = tuple(int(v) for v in args.tint_inner_white.split(",")) if args.tint_inner_white else None
    process_frame(args.src, args.dst, args.size, args.white_thresh, tint, args.shadow_pad)


if __name__ == "__main__":
    main()
