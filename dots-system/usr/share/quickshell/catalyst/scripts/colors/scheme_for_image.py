#!/usr/bin/python3
"""Pick a Material scheme for a wallpaper: neutral for dull images, tonal-spot otherwise."""
import sys

import numpy as np
from PIL import Image


def image_colorfulness(rgb: np.ndarray) -> float:
    # Hasler and Süsstrunk's colorfulness metric
    r, g, b = (rgb[..., i].astype(np.float64) for i in range(3))
    rg = np.absolute(r - g)
    yb = np.absolute(0.5 * (r + g) - b)
    return float(np.sqrt(np.std(rg) ** 2 + np.std(yb) ** 2) + 0.3 * np.sqrt(np.mean(rg) ** 2 + np.mean(yb) ** 2))


def pick_scheme(colorfulness: float) -> str:
    return "scheme-neutral" if colorfulness < 40 else "scheme-tonal-spot"


def load_small(path: str, max_dim: int = 128):
    """The image as an RGB array, shrunk so its longest side is at most max_dim."""
    try:
        img = Image.open(path)
        img = img.convert("RGB")
    except OSError:
        return None
    w, h = img.size
    if max(w, h) > max_dim:
        scale = max_dim / max(w, h)
        img = img.resize((max(1, int(w * scale)), max(1, int(h * scale))), Image.Resampling.BOX)
    return np.asarray(img)


def main():
    # Prints the scheme for the image at argv[1]; tonal-spot (exit 1) when it can't be read
    rgb = load_small(sys.argv[1]) if len(sys.argv) > 1 else None
    if rgb is None:
        print("scheme-tonal-spot")
        sys.exit(1)
    print(pick_scheme(image_colorfulness(rgb)))


if __name__ == "__main__":
    main()
