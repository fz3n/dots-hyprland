pragma Singleton

import Quickshell

Singleton {
    // Formats the wallpaper selector lists and thumbnails (scripts/thumbnails/thumbgen.sh).
    // Videos play with mpvpaper (scripts/colors/switchwall.sh has the same list).
    readonly property list<string> validImageExtensions: ["jpg", "jpeg", "png", "webp", "avif", "bmp", "tif", "tiff", "svg"]
    readonly property list<string> validVideoExtensions: ["mp4", "webm", "mkv", "avi", "mov"]

    function extensionOf(name: string): string {
        const lower = name.toLowerCase();
        const dot = lower.lastIndexOf(".");
        return dot < 0 ? "" : lower.slice(dot + 1);
    }
    function isValidImageByName(name: string): bool {
        return validImageExtensions.includes(extensionOf(name));
    }
    function isValidVideoByName(name: string): bool {
        return validVideoExtensions.includes(extensionOf(name));
    }

    // Thumbnails
    // https://specifications.freedesktop.org/thumbnail-spec/latest/directory.html
    readonly property var thumbnailSizes: ({
        "normal": 128,
        "large": 256,
        "x-large": 512,
        "xx-large": 1024
    })
    function thumbnailSizeNameForDimensions(width: int, height: int): string {
        const sizeNames = Object.keys(thumbnailSizes);
        for(let i = 0; i < sizeNames.length; i++) {
            const sizeName = sizeNames[i];
            const maxSize = thumbnailSizes[sizeName];
            if (width <= maxSize && height <= maxSize) return sizeName;
        }
        return "xx-large";
    }
}
