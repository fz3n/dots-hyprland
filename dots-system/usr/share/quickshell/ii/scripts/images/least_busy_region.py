#!/usr/bin/python3
"""Find the least (or most) busy area of a wallpaper, for placing a background widget.

The wallpaper is scaled to fill the screen and center-cropped, as it is shown. Then
every region of the given size (every --stride pixels, inside the padding) is scored
by the variance of its brightness. Prints JSON with the region's center, its size,
its variance and its dominant color.
"""
import argparse
import json
import os

os.environ["OPENCV_LOG_LEVEL"] = "SILENT"
import cv2  # noqa: E402
import numpy as np  # noqa: E402


def load_as_shown(image_path: str, flags: int, screen_width: int, screen_height: int) -> np.ndarray:
    """Decode the image, scale it to fill the screen and crop the middle."""
    img = cv2.imread(image_path, flags)
    if img is None:
        raise SystemExit(f"Could not read image: {image_path}")
    h, w = img.shape[:2]
    scale = max(screen_width / w, screen_height / h)
    img = cv2.resize(img, (int(w * scale), int(h * scale)), interpolation=cv2.INTER_LANCZOS4)
    h, w = img.shape[:2]
    x1 = max(0, (w - screen_width) // 2)
    y1 = max(0, (h - screen_height) // 2)
    return img[y1:y1 + screen_height, x1:x1 + screen_width]


def window_sums(integral: np.ndarray, region_w: int, region_h: int) -> np.ndarray:
    """Sum of every region_w x region_h window, from an integral image with a zero first row and column."""
    return (integral[region_h:, region_w:] - integral[region_h:, :-region_w]
            - integral[:-region_h, region_w:] + integral[:-region_h, :-region_w])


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
    sums = window_sums(cv2.integral(arr, sdepth=cv2.CV_64F), region_w, region_h)
    sums_sq = window_sums(cv2.integral(arr ** 2, sdepth=cv2.CV_64F), region_w, region_h)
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


def dominant_color(img: np.ndarray) -> str:
    """Most common of 3 k-means colors, ignoring near-black pixels when there are others."""
    pixels = img.reshape((-1, 3))
    non_black = pixels[np.any(pixels > 10, axis=1)]
    if non_black.shape[0] > 0:
        pixels = non_black
    pixels = np.float32(pixels)
    if pixels.shape[0] < 3:
        b, g, r = (int(c) for c in np.mean(pixels, axis=0))
    else:
        criteria = (cv2.TERM_CRITERIA_EPS + cv2.TERM_CRITERIA_MAX_ITER, 10, 1.0)
        _, labels, centers = cv2.kmeans(pixels, 3, None, criteria, 10, cv2.KMEANS_RANDOM_CENTERS)
        b, g, r = (int(c) for c in centers[np.argmax(np.bincount(labels.flatten()))])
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

    # The decoder's own grayscale is used for the busyness score; converting the color
    # image instead gives slightly different values and can move the widget.
    gray = load_as_shown(args.image_path, cv2.IMREAD_GRAYSCALE, args.screen_width, args.screen_height)
    img = load_as_shown(args.image_path, cv2.IMREAD_COLOR, args.screen_width, args.screen_height)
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
        "dominant_color": dominant_color(img[y:y + region_h, x:x + region_w]),
    }))


if __name__ == "__main__":
    main()
