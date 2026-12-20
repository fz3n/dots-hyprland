-- Default variables
-- Override any of these in ~/.config/hypr/custom/variables.lua to make changes in a dotfiles-update-friendly manner

-- The folder within ~/.config/quickshell containing the config
hl.env("qsConfig", "ii")

-- Apps
-- Set your own choices in ~/.config/hypr/custom/variables.lua; it is loaded after this file.
terminal = "kitty -1"
fileManager = "dolphin"
browser = "firefox"
codeEditor = "kitty -1 vim"
officeSoftware = "libreoffice"
textEditor = "kitty -1 vim"
volumeMixer = "pavucontrol-qt"
settingsApp = "XDG_CURRENT_DESKTOP=gnome qs -p ~/.config/quickshell/$qsConfig/settings.qml"
taskManager = "kitty -1 btop"

workspaceGroupSize = 10
