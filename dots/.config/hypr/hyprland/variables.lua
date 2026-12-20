-- Default variables
-- Override any of these in ~/.config/hypr/custom/variables.lua to make changes in a dotfiles-update-friendly manner

-- The folder within ~/.config/quickshell containing the config
hl.env("qsConfig", "ii")

-- Apps
-- Set your own choices in ~/.config/hypr/custom/variables.lua; it is loaded after this file.
terminal = "/usr/bin/kitty -1"
fileManager = "/usr/bin/dolphin"
browser = "/usr/bin/firefox"
codeEditor = "/usr/bin/kitty -1 /usr/bin/vim"
officeSoftware = "/usr/bin/libreoffice"
textEditor = "/usr/bin/kitty -1 /usr/bin/vim"
volumeMixer = "/usr/bin/pavucontrol-qt"
settingsApp = "XDG_CURRENT_DESKTOP=gnome /usr/bin/qs -p ~/.config/quickshell/$qsConfig/settings.qml"
taskManager = "/usr/bin/kitty -1 /usr/bin/btop"

workspaceGroupSize = 10
