#!/usr/bin/python3
"""Find the least (or most) busy area of a wallpaper, for placing a background widget.

The wallpaper is scaled to fill the screen and center-cropped, as it is shown. Then
every region of the given size (every --stride pixels, inside the padding) is scored
by the variance of its brightness. Prints JSON with the region's center, its size,
its variance and its dominant color.
"""
import argparse
import json
import sys

import numpy as np
from PIL import Image


def load_as_shown(image_path: str, screen_width: int, screen_height: int) -> Image.Image:
    """Decode the image, scale it to fill the screen and crop the middle."""
    try:
        img = Image.open(image_path)
        img = img.convert("RGB")
    except OSError:
        sys.exit(f"Could not read image: {image_path}")
    w, h = img.size
    scale = max(screen_width / w, screen_height / h)
    img = img.resize((int(w * scale), int(h * scale)), Image.Resampling.LANCZOS)
    w, h = img.size
    x1 = max(0, (w - screen_width) // 2)
    y1 = max(0, (h - screen_height) // 2)
    return img.crop((x1, y1, min(w, x1 + screen_width), min(h, y1 + screen_height)))


def integral(arr: np.ndarray) -> np.ndarray:
    """Integral image with a zero first row and column."""
    out = np.zeros((arr.shape[0] + 1, arr.shape[1] + 1), dtype=np.float64)
    out[1:, 1:] = arr.cumsum(axis=0).cumsum(axis=1)
    return out


def window_sums(ii: np.ndarray, region_w: int, region_h: int) -> np.ndarray:
    """Sum of every region_w x region_h window, from an integral image."""
    return ii[region_h:, region_w:] - ii[region_h:, :-region_w] - ii[:-region_h, region_w:] + ii[:-region_h, :-region_w]


def find_region(gray: np.ndarray, region_w: int, region_h: int, stride: int,
                h_padding: int, v_padding: int, busiest: bool):
    """Return ((x, y), region_w, region_h, variance) of the chosen region's top-left corner."""
    h, w = gray.shape
    # Shrink the padding, then the region, until a region fits
    h_padding = max(0, min(h_padding, (w - 1) // 2))
    v_padding = max(0, min(v_padding, (h - 1) // 2))
    region_w = min(region_w, w - 2 * h_padding)
    region_h = min(region_h, h - 2 * v_padding)

    arr = gray.astype(np.float64)
    sums = window_sums(integral(arr), region_w, region_h)
    sums_sq = window_sums(integral(arr ** 2), region_w, region_h)
    # Top-left corners inside the padding, every `stride` pixels
    ys = slice(v_padding, h - region_h - v_padding + 1, stride)
    xs = slice(h_padding, w - region_w - h_padding + 1, stride)
    area = region_w * region_h
    mean = sums[ys, xs] / area
    variance = sums_sq[ys, xs] / area - mean ** 2

    index = np.argmax(variance) if busiest else np.argmin(variance)
    row, col = np.unravel_index(index, variance.shape)
    x = h_padding + col * stride
    y = v_padding + row * stride
    return (int(x), int(y)), region_w, region_h, float(variance[row, col])


def dominant_color(region: Image.Image) -> str:
    """Most common of 3 k-means colors, ignoring near-black pixels when there are others."""
    pixels = np.asarray(region).reshape(-1, 3)
    non_black = pixels[np.any(pixels > 10, axis=1)]
    if non_black.shape[0] > 0:
        pixels = non_black
    pixels = pixels[::max(1, pixels.shape[0] // 50000)].astype(np.float64)
    if pixels.shape[0] < 3:
        r, g, b = (int(c) for c in pixels.mean(axis=0))
        return f"#{r:02x}{g:02x}{b:02x}"
    # k-means, started from a median-cut palette so the result is the same every run
    strip = Image.fromarray(np.ascontiguousarray(pixels.reshape(-1, 1, 3).astype(np.uint8)), "RGB")
    palette = strip.quantize(colors=3, method=Image.Quantize.MEDIANCUT).getpalette()[:9]
    centers = np.array(palette, dtype=np.float64).reshape(-1, 3)
    for _ in range(10):
        labels = ((pixels[:, None, :] - centers[None, :, :]) ** 2).sum(axis=2).argmin(axis=1)
        for k in range(len(centers)):
            members = pixels[labels == k]
            if members.shape[0] > 0:
                centers[k] = members.mean(axis=0)
    r, g, b = (int(c) for c in centers[np.bincount(labels, minlength=len(centers)).argmax()])
    return f"#{r:02x}{g:02x}{b:02x}"


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("image_path", help="wallpaper image")
    parser.add_argument("--width", type=int, default=300, help="region width")
    parser.add_argument("--height", type=int, default=200, help="region height")
    parser.add_argument("--screen-width", type=int, default=1920, help="screen width")
    parser.add_argument("--screen-height", type=int, default=1080, help="screen height")
    parser.add_argument("--stride", type=int, default=10, help="step between regions (higher is faster, less precise)")
    parser.add_argument("--horizontal-padding", type=int, default=50, help="minimum distance from the left and right edges")
    parser.add_argument("--vertical-padding", type=int, default=50, help="minimum distance from the top and bottom edges")
    parser.add_argument("--busiest", action="store_true", help="find the busiest region instead")
    args = parser.parse_args()

    img = load_as_shown(args.image_path, args.screen_width, args.screen_height)
    gray = np.asarray(img.convert("L"))
    (x, y), region_w, region_h, variance = find_region(
        gray, args.width, args.height, max(1, args.stride),
        args.horizontal_padding, args.vertical_padding, args.busiest,
    )
    print(json.dumps({
        "center_x": x + region_w // 2,
        "center_y": y + region_h // 2,
        "width": region_w,
        "height": region_h,
        "variance": variance,
        "dominant_color": dominant_color(img.crop((x, y, x + region_w, y + region_h))),
    }))


if __name__ == "__main__":
    main()
