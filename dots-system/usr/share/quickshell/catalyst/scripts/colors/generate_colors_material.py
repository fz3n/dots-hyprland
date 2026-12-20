#!/usr/bin/python3
"""Print a Material You color scheme as SCSS variables, from an image or a color."""
import argparse
import importlib
import json
import math

from PIL import Image
from materialyoucolor.quantize import QuantizeCelebi
from materialyoucolor.score.score import Score
from materialyoucolor.hct import Hct
from materialyoucolor.dynamiccolor.material_dynamic_colors import MaterialDynamicColors
from materialyoucolor.utils.color_utils import rgba_from_argb, argb_from_rgb
from materialyoucolor.utils.math_utils import sanitize_degrees_double, difference_degrees, rotation_direction

# Longest side of the downscaled image used to pick the source color
BITMAP_SIZE = 128

# --scheme value -> (module, class) in materialyoucolor.scheme
SCHEMES = {
    "scheme-content": ("scheme_content", "SchemeContent"),
    "scheme-expressive": ("scheme_expressive", "SchemeExpressive"),
    "scheme-fidelity": ("scheme_fidelity", "SchemeFidelity"),
    "scheme-fruit-salad": ("scheme_fruit_salad", "SchemeFruitSalad"),
    "scheme-monochrome": ("scheme_monochrome", "SchemeMonochrome"),
    "scheme-neutral": ("scheme_neutral", "SchemeNeutral"),
    "scheme-rainbow": ("scheme_rainbow", "SchemeRainbow"),
    "scheme-tonal-spot": ("scheme_tonal_spot", "SchemeTonalSpot"),
    "scheme-vibrant": ("scheme_vibrant", "SchemeVibrant"),
}
DEFAULT_SCHEME = "scheme-tonal-spot"

# Extra "success" colors that Material You doesn't define
SUCCESS_COLORS = {
    True: {"success": "#B5CCBA", "onSuccess": "#213528", "successContainer": "#374B3E", "onSuccessContainer": "#D1E9D6"},
    False: {"success": "#4F6354", "onSuccess": "#FFFFFF", "successContainer": "#D1E8D5", "onSuccessContainer": "#0C1F13"},
}


def rgba_to_hex(rgba) -> str:
    return "#{:02X}{:02X}{:02X}".format(rgba[0], rgba[1], rgba[2])


def argb_to_hex(argb: int) -> str:
    return "#{:02X}{:02X}{:02X}".format(*map(round, rgba_from_argb(argb)))


def hex_to_argb(hex_code: str) -> int:
    return argb_from_rgb(int(hex_code[1:3], 16), int(hex_code[3:5], 16), int(hex_code[5:7], 16))


def calculate_optimal_size(width: int, height: int, bitmap_size: int) -> tuple[int, int]:
    image_area = width * height
    bitmap_area = bitmap_size ** 2
    scale = math.sqrt(bitmap_area / image_area) if image_area > bitmap_area else 1
    return max(1, round(width * scale)), max(1, round(height * scale))


def harmonize(design_color: int, source_color: int, threshold: float, harmony: float) -> int:
    from_hct = Hct.from_int(design_color)
    to_hct = Hct.from_int(source_color)
    rotation_degrees = min(difference_degrees(from_hct.hue, to_hct.hue) * harmony, threshold)
    output_hue = sanitize_degrees_double(
        from_hct.hue + rotation_degrees * rotation_direction(from_hct.hue, to_hct.hue)
    )
    return Hct.from_hct(output_hue, from_hct.chroma, from_hct.tone).to_int()


def boost_chroma_tone(argb: int, chroma: float = 1, tone: float = 1) -> int:
    hct = Hct.from_int(argb)
    return Hct.from_hct(hct.hue, hct.chroma * chroma, hct.tone * tone).to_int()


def source_color_from_image(path: str) -> int:
    image = Image.open(path)
    # Animated GIFs: use the second frame. Single-frame GIFs have no second frame.
    if image.format == "GIF" and getattr(image, "n_frames", 1) > 1:
        image.seek(1)
    # The quantizer expects RGB or RGBA pixels; grayscale, palette, 16-bit, CMYK
    # and other modes are converted first.
    if image.mode not in ("RGB", "RGBA"):
        image = image.convert("RGB")
    width, height = image.size
    new_width, new_height = calculate_optimal_size(width, height, BITMAP_SIZE)
    if new_width < width or new_height < height:
        image = image.resize((new_width, new_height), Image.Resampling.BICUBIC)
    colors = QuantizeCelebi(list(image.get_flattened_data()), 128)
    return Score.score(colors)[0]


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("--path", help="generate the scheme from this image")
    source.add_argument("--color", help="generate the scheme from this color (#RRGGBB)")
    parser.add_argument("--mode", choices=["dark", "light"], default="dark", help="dark or light mode")
    parser.add_argument("--scheme", default=DEFAULT_SCHEME,
                        help=f"material scheme to use (unknown names use {DEFAULT_SCHEME})")
    parser.add_argument("--termscheme", help="JSON file with the terminal colors to harmonize")
    parser.add_argument("--harmony", type=float, default=0.8, help="(0-1) terminal hue shift towards the accent")
    parser.add_argument("--harmonize_threshold", type=float, default=100,
                        help="(0-180) max angle of the terminal hue shift")
    parser.add_argument("--term_fg_boost", type=float, default=0.35,
                        help="make terminal foregrounds more different from the background")
    parser.add_argument("--blend_bg_fg", action="store_true",
                        help="take the terminal background and foreground from the scheme")
    parser.add_argument("--cache", help="file to write the source color to (image mode only)")
    args = parser.parse_args()

    darkmode = args.mode == "dark"

    if args.path is not None:
        argb = source_color_from_image(args.path)
        if args.cache is not None:
            with open(args.cache, "w") as file:
                file.write(argb_to_hex(argb))
    else:
        argb = hex_to_argb(args.color)

    module_name, class_name = SCHEMES.get(args.scheme, SCHEMES[DEFAULT_SCHEME])
    Scheme = getattr(importlib.import_module(f"materialyoucolor.scheme.{module_name}"), class_name)
    scheme = Scheme(Hct.from_int(argb), darkmode, 0.0)

    material_colors = {}
    for name in vars(MaterialDynamicColors).keys():
        dynamic_color = getattr(MaterialDynamicColors, name)
        if hasattr(dynamic_color, "get_hct"):
            material_colors[name] = rgba_to_hex(dynamic_color.get_hct(scheme).to_rgba())
    material_colors.update(SUCCESS_COLORS[darkmode])

    term_colors = {}
    if args.termscheme is not None:
        with open(args.termscheme) as f:
            term_source_colors = json.load(f)["dark" if darkmode else "light"]
        primary_color_argb = hex_to_argb(material_colors["primary_paletteKeyColor"])
        tone_boost = 1 + args.term_fg_boost * (1 if darkmode else -1)
        for name, value in term_source_colors.items():
            if args.blend_bg_fg and name == "term0":
                harmonized = boost_chroma_tone(hex_to_argb(material_colors["surfaceContainerLow"]), 1.2, 0.95)
            elif args.blend_bg_fg and name == "term15":
                harmonized = boost_chroma_tone(hex_to_argb(material_colors["onSurface"]), 3, 1)
            else:
                harmonized = harmonize(hex_to_argb(value), primary_color_argb, args.harmonize_threshold, args.harmony)
                harmonized = boost_chroma_tone(harmonized, 1, tone_boost)
            term_colors[name] = argb_to_hex(harmonized)

    print(f"$darkmode: {darkmode};")
    for name, code in material_colors.items():
        print(f"${name}: {code};")
    for name, code in term_colors.items():
        print(f"${name}: {code};")


if __name__ == "__main__":
    main()
