#!/usr/bin/python3
"""Pick a Material scheme for a wallpaper: neutral for dull images, tonal-spot otherwise."""
import sys
import cv2
import numpy as np

def image_colorfulness(image):
    # Based on Hasler and Süsstrunk's colorfulness metric
    (B, G, R) = cv2.split(image.astype("float"))
    rg = np.absolute(R - G)
    yb = np.absolute(0.5 * (R + G) - B)
    std_rg = np.std(rg)
    std_yb = np.std(yb)
    mean_rg = np.mean(rg)
    mean_yb = np.mean(yb)
    colorfulness = np.sqrt(std_rg ** 2 + std_yb ** 2) + (0.3 * np.sqrt(mean_rg ** 2 + mean_yb ** 2))
    return colorfulness

# Dull images get scheme-neutral, everything else scheme-tonal-spot
def pick_scheme(colorfulness):
    if colorfulness < 40:
        return "scheme-neutral"
    else:
        return "scheme-tonal-spot"

def load_and_resize_image(img_path, max_dim=128):
    img = cv2.imread(img_path)
    if img is None:
        return None
    h, w = img.shape[:2]
    if max(h, w) > max_dim:
        scale = max_dim / max(h, w)
        img = cv2.resize(img, (int(w * scale), int(h * scale)), interpolation=cv2.INTER_AREA)
    return img

def main():
    # Prints the scheme for the image at argv[1]; tonal-spot (exit 1) when it can't be read
    img = load_and_resize_image(sys.argv[1]) if len(sys.argv) > 1 else None
    if img is None:
        print("scheme-tonal-spot")
        sys.exit(1)
    print(pick_scheme(image_colorfulness(img)))

if __name__ == "__main__":
    main()
