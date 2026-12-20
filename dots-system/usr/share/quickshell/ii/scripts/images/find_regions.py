#!/usr/bin/python3
"""Find rectangles of interest in a screenshot with OpenCV selective search, as JSON."""
import argparse
import json
import sys

import cv2


def iou(box_a, box_b) -> float:
    """Intersection over union of two boxes."""
    x_a = max(box_a["x"], box_b["x"])
    y_a = max(box_a["y"], box_b["y"])
    x_b = min(box_a["x"] + box_a["width"], box_b["x"] + box_b["width"])
    y_b = min(box_a["y"] + box_a["height"], box_b["y"] + box_b["height"])
    inter = max(0, x_b - x_a) * max(0, y_b - y_a)
    union = box_a["width"] * box_a["height"] + box_b["width"] * box_b["height"] - inter
    return inter / union if union > 0 else 0


def non_max_suppression(regions, iou_threshold=0.7):
    """Keep the largest of each group of heavily overlapping regions."""
    regions = sorted(regions, key=lambda r: r["width"] * r["height"], reverse=True)
    keep = []
    while regions:
        current = regions.pop(0)
        keep.append(current)
        regions = [r for r in regions if iou(current, r) < iou_threshold]
    return keep


def find_regions(image_path, min_width, min_height, max_width, max_height, k, min_size, sigma, resize_factor):
    image = cv2.imread(image_path)
    if image is None:
        print(f"Error: Could not load image {image_path}", file=sys.stderr)
        sys.exit(1)
    if resize_factor != 1.0:
        orig_h, orig_w = image.shape[:2]
        image = cv2.resize(image, (int(orig_w * resize_factor), int(orig_h * resize_factor)),
                           interpolation=cv2.INTER_AREA)
    small_h, small_w = image.shape[:2]
    ss = cv2.ximgproc.segmentation.createSelectiveSearchSegmentation()
    ss.setBaseImage(image)
    ss.switchToSelectiveSearchFast(k, min_size, sigma)
    regions = []
    for (x, y, w, h) in ss.process():
        # Skip the region that is the whole image (compared before scaling back up)
        if x == 0 and y == 0 and w == small_w and h == small_h:
            continue
        # Scale back to the original image size
        x, y, w, h = (int(v / resize_factor) for v in (x, y, w, h))
        if w > min_width and h > min_height \
                and (max_width is None or w < max_width) and (max_height is None or h < max_height):
            regions.append({"x": x, "y": y, "width": w, "height": h})
    return non_max_suppression(regions, iou_threshold=0.7)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.ArgumentDefaultsHelpFormatter)
    parser.add_argument("-i", "--image", required=True, help="input image")
    parser.add_argument("--min-width", type=int, default=200, help="minimum region width")
    parser.add_argument("--min-height", type=int, default=100, help="minimum region height")
    parser.add_argument("--max-width", type=int, help="maximum region width")
    parser.add_argument("--max-height", type=int, help="maximum region height")
    parser.add_argument("--k", type=int, default=3000, help="segmentation parameter k")
    parser.add_argument("--min-size", type=int, default=50, help="segmentation parameter min_size")
    parser.add_argument("--sigma", type=float, default=0.6, help="segmentation parameter sigma")
    parser.add_argument("--resize-factor", type=float, default=0.1, help="scale the image by this before searching")
    parser.add_argument("--hyprctl", action="store_true",
                        help='print regions like hyprctl windows: {"at": [x, y], "size": [w, h]}')
    args = parser.parse_args()

    regions = find_regions(args.image, args.min_width, args.min_height, args.max_width, args.max_height,
                           args.k, args.min_size, args.sigma, args.resize_factor)
    if args.hyprctl:
        regions = [{"at": [r["x"], r["y"]], "size": [r["width"], r["height"]]} for r in regions]
    print(json.dumps(regions))


if __name__ == "__main__":
    main()
