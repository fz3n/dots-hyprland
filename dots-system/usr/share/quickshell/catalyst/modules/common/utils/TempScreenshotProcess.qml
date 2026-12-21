import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.common
import qs.modules.common.functions

// Freezes a screen into a temporary PNG. The region selector stays hidden until this
// finishes (so the capture doesn't include the selector), so it must be quick: -l 0 skips
// PNG compression, which takes most of grim's time on large screens. The file lives in
// $XDG_RUNTIME_DIR and is cropped and re-encoded before anything is saved or copied.
Process {
    id: screenshotProc
    running: true
    property string screenshotDir: Directories.screenshotTemp
    required property ShellScreen screen
    property string screenshotPath: `${screenshotDir}/image-${screen.name}`
    command: ["/usr/bin/bash", "-c", `/usr/bin/mkdir -p '${StringUtils.shellSingleQuoteEscape(screenshotDir)}' && /usr/bin/grim -l 0 -o '${StringUtils.shellSingleQuoteEscape(screen.name)}' '${StringUtils.shellSingleQuoteEscape(screenshotPath)}'`]
}
