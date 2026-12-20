import QtQuick
import Quickshell
import qs.modules.common
import qs.modules.common.functions

// From https://github.com/caelestia-dots/shell with modifications.
// License: GPLv3

StyledImage {
    id: root
    required property var fileModelData
    asynchronous: true
    fillMode: Image.PreserveAspectFit

    // Icon by extension. This used to run `file --mime` once per file shown.
    readonly property var mimeIconByExtension: ({
        "gif": "image-gif",
        "mp4": "video-mp4",
        "webm": "video-webm",
        "mkv": "video-x-matroska",
        "avi": "video-x-msvideo",
        "mov": "video-quicktime"
    })

    source: {
        if (!fileModelData.fileIsDir) {
            const name = fileModelData.fileName.toLowerCase();
            if (Images.isValidImageByName(name))
                return fileModelData.fileUrl;
            const extension = name.includes(".") ? name.split(".").pop() : "";
            return Quickshell.iconPath(root.mimeIconByExtension[extension] ?? "application-octet-stream", "image-missing");
        }

        if ([Directories.documents, Directories.downloads, Directories.music, Directories.pictures, Directories.videos].some(dir => FileUtils.trimFileProtocol(dir) === fileModelData.filePath))
            return Quickshell.iconPath(`folder-${fileModelData.fileName.toLowerCase()}`);

        return Quickshell.iconPath("inode-directory");
    }

    onStatusChanged: {
        if (status === Image.Error)
            source = Quickshell.iconPath("error");
    }
}
