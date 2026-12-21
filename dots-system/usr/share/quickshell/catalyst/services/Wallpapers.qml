import qs
import qs.modules.common
import qs.modules.common.models
import qs.modules.common.functions
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
pragma Singleton
pragma ComponentBehavior: Bound

/**
 * Provides a list of wallpapers and an "apply" action that calls the
 * switchwall.sh script. Pretty much a limited file browsing service.
 */
Singleton {
    id: root

    property string thumbgenScriptPath: `${FileUtils.trimFileProtocol(Directories.scriptPath)}/thumbnails/thumbgen.sh`
    property url defaultFolder: Qt.resolvedUrl(`${Directories.pictures}/Wallpapers`)
    property url directory: defaultFolder // The folder being browsed
    readonly property string effectiveDirectory: FileUtils.trimFileProtocol(root.directory.toString())
    // The folder is only listed once something needs it (the selector, a random pick),
    // not at startup. Null until then; call ensureFolderModel() to create it.
    property FolderListModelWithHistory folderModel: null
    property string searchQuery: ""
    readonly property list<string> extensions: [...Images.validImageExtensions, ...Images.validVideoExtensions]
    // The current wallpaper as an image: video wallpapers use their first frame
    readonly property bool currentIsVideo: Images.isValidVideoByName(Config.options.background.wallpaperPath)
    readonly property string currentImagePath: currentIsVideo ? Config.options.background.thumbnailPath : Config.options.background.wallpaperPath
    readonly property bool thumbnailGenerationRunning: thumbgenProc.running
    property real thumbnailGenerationProgress: 0

    signal changed()
    signal thumbnailGenerated(directory: string)
    signal thumbnailGeneratedFile(filePath: string)

    function ensureFolderModel() {
        if (!root.folderModel)
            root.folderModel = folderModelComponent.createObject(root, { "folder": root.directory });
        return root.folderModel;
    }
    onDirectoryChanged: {
        if (root.folderModel && root.folderModel.folder.toString() !== root.directory.toString())
            root.folderModel.folder = root.directory;
    }
    Connections {
        target: GlobalStates
        function onWallpaperSelectorOpenChanged() {
            if (GlobalStates.wallpaperSelectorOpen) root.ensureFolderModel();
        }
    }

    function openFallbackPicker(darkMode = Appearance.m3colors.darkmode) {
        root.runSwitchwall(["--mode", darkMode ? "dark" : "light"]);
    }

    function apply(path, darkMode = Appearance.m3colors.darkmode) {
        if (!path || path.length === 0) return;
        root.runSwitchwall(["--mode", darkMode ? "dark" : "light", "--image", path]);
        root.changed()
    }

    // Runs switchwall.sh with these arguments. Runs are queued so two never overlap;
    // if several are requested while one runs, only the latest runs next.
    // The scheme type is passed along because config.json is saved with a short delay, so
    // the script could still read the previous type there.
    function runSwitchwall(args) {
        if (switchwallProc.running) {
            switchwallProc.pendingArgs = args;
            return;
        }
        const typeArgs = Config.ready ? ["--type", Config.options.appearance.palette.type] : [];
        switchwallProc.exec([Directories.wallpaperSwitchScriptPath, ...typeArgs, ...args]);
    }

    // switchwall.sh doesn't write config.json. It prints "@set<TAB>key<TAB>value" lines
    // for the values below, and the shell saves them.
    function applySwitchwallSetting(line) {
        const parts = line.split("\t");
        if (parts.length !== 3 || parts[0] !== "@set") return;
        const value = parts[2];
        switch (parts[1]) {
            case "background.wallpaperPath":
                Config.options.background.wallpaperPath = value;
                break;
            case "background.thumbnailPath":
                Config.options.background.thumbnailPath = value;
                break;
            case "appearance.palette.accentColor":
                Config.options.appearance.palette.accentColor = value;
                break;
            default:
                console.warn("[Wallpapers] switchwall.sh asked to set an unknown key:", parts[1]);
        }
    }

    Process {
        id: switchwallProc
        property var pendingArgs: null
        stdout: SplitParser {
            onRead: line => root.applySwitchwallSetting(line)
        }
        onExited: (exitCode, exitStatus) => {
            if (pendingArgs === null) return;
            const args = pendingArgs;
            pendingArgs = null;
            root.runSwitchwall(args);
        }
    }

    Process {
        id: selectProc
        property string filePath: ""
        property bool darkMode: Appearance.m3colors.darkmode
        function select(filePath, darkMode = Appearance.m3colors.darkmode) {
            selectProc.filePath = filePath
            selectProc.darkMode = darkMode
            selectProc.exec(["/usr/bin/test", "-d", FileUtils.trimFileProtocol(filePath)])
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0) {
                setDirectory(selectProc.filePath);
                return;
            }
            root.apply(selectProc.filePath, selectProc.darkMode);
        }
    }

    function select(filePath, darkMode = Appearance.m3colors.darkmode) {
        selectProc.select(filePath, darkMode);
    }

    // Picks a random entry once the folder listing is ready
    property var pendingRandomDarkMode: undefined
    function randomFromCurrentFolder(darkMode = Appearance.m3colors.darkmode) {
        const model = root.ensureFolderModel();
        if (model.status !== FolderListModel.Ready) {
            root.pendingRandomDarkMode = darkMode;
            return;
        }
        if (model.count === 0) return;
        const randomIndex = Math.floor(Math.random() * model.count);
        const filePath = model.get(randomIndex, "filePath");
        root.select(filePath, darkMode);
    }

    // Opens a folder, or the folder that contains a file. Other paths are ignored.
    Process {
        id: validateDirProc
        property string nicePath: ""
        function setDirectoryIfValid(path) {
            validateDirProc.nicePath = FileUtils.trimFileProtocol(path).replace(/\/+$/, "")
            if (/^\/*$/.test(validateDirProc.nicePath)) validateDirProc.nicePath = "/";
            if (!validateDirProc.nicePath.startsWith("/")) return;
            // The path is always absolute, so find can't read it as an option. %y is "d" or "f".
            validateDirProc.exec(["/usr/bin/find", "-L", validateDirProc.nicePath, "-maxdepth", "0", "-printf", "%y"])
        }
        stdout: StdioCollector {
            onStreamFinished: {
                const type = text.trim()
                if (type === "d") {
                    root.directory = Qt.resolvedUrl(validateDirProc.nicePath)
                } else if (type === "f") {
                    root.directory = Qt.resolvedUrl(FileUtils.parentDirectory(validateDirProc.nicePath))
                }
            }
        }
    }
    function setDirectory(path) {
        validateDirProc.setDirectoryIfValid(path)
    }
    function navigateUp() {
        root.ensureFolderModel().navigateUp()
    }
    function navigateBack() {
        root.ensureFolderModel().navigateBack()
    }
    function navigateForward() {
        root.ensureFolderModel().navigateForward()
    }

    // Folder model
    Component {
        id: folderModelComponent
        FolderListModelWithHistory {
            caseSensitive: false
            nameFilters: root.extensions.map(ext => `*${root.searchQuery.split(" ").filter(s => s.length > 0).map(s => `*${s}*`)}*.${ext}`)
            showDirs: true
            showDotAndDotDot: false
            showOnlyReadable: true
            sortField: FolderListModel.Time
            sortReversed: false
            onFolderChanged: {
                if (root.directory.toString() !== folder.toString())
                    root.directory = folder;
            }
            onStatusChanged: {
                if (status !== FolderListModel.Ready || root.pendingRandomDarkMode === undefined) return;
                const darkMode = root.pendingRandomDarkMode;
                root.pendingRandomDarkMode = undefined;
                root.randomFromCurrentFolder(darkMode);
            }
        }
    }

    // Thumbnail generation
    function generateThumbnail(size: string) {
        if (!["normal", "large", "x-large", "xx-large"].includes(size)) throw new Error("Invalid thumbnail size");
        thumbgenProc.directory = root.directory
        thumbgenProc.running = false
        thumbgenProc.command = [thumbgenScriptPath, "--size", size, "-d", FileUtils.trimFileProtocol(root.directory)]
        // console.log("[Wallpapers] Updating thumbnails with command ", thumbgenProc.command.join(" "))
        root.thumbnailGenerationProgress = 0
        thumbgenProc.running = true
    }
    Process {
        id: thumbgenProc
        property string directory
        stdout: SplitParser {
            onRead: data => {
                // print("thumb gen proc:", data)
                let match = data.match(/PROGRESS (\d+)\/(\d+)/)
                if (match) {
                    const completed = parseInt(match[1])
                    const total = parseInt(match[2])
                    root.thumbnailGenerationProgress = completed / total
                }
                match = data.match(/FILE (.+)/)
                if (match) {
                    const filePath = match[1]
                    root.thumbnailGeneratedFile(filePath)
                }
            }
        }
        onExited: (exitCode, exitStatus) => {
            // print("[Wallpapers] Thumbnail generation completed with exit code", exitCode)
            root.thumbnailGenerated(thumbgenProc.directory)
        }
    }

    IpcHandler {
        target: "wallpapers"

        function apply(path: string): void {
            root.apply(path);
        }
    }
}
