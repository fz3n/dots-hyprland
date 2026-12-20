HOME = os.getenv("HOME")

-- This user's Hyprland config folder: $XDG_CONFIG_HOME/hypr, or ~/.config/hypr when
-- XDG_CONFIG_HOME is unset. Hyprland loads hyprland.lua from here, and the shell writes
-- shellOverrides/main.lua here, so every per-user path is built from this.
local xdg_config_home = os.getenv("XDG_CONFIG_HOME")
if xdg_config_home == nil or xdg_config_home == "" then
   xdg_config_home = HOME .. "/.config"
end
HYPR_CONFIG_DIR = xdg_config_home .. "/hypr"

-- Quote a string for /bin/sh so it is passed as one literal argument
function shell_quote(str)
   return "'" .. string.gsub(str, "'", "'\\''") .. "'"
end

function is_file_exists(name)
   local f = io.open(name, "r")
   if f ~= nil then
      io.close(f)
      return true
   else
      return false
   end
end

function create_if_not_exists(path)
   if not is_file_exists(path) then
      local dir = string.match(path, "^(.*)/[^/]*$")
      os.execute("/usr/bin/mkdir -p -- " .. shell_quote(dir))
      local f = io.open(path, "w")
      if f == nil then
         return false
      end
      f:write("-- This file will not be overwritten across dots-hyprland updates.\n"
         .. "-- The file name is for the sake of organization and does not matter\n"
         .. "-- See the corresponding files in /usr/share/illogical-impulse/hypr/hyprland for examples\n")
      f:close()
      return true
   end
   return false
end

function workspace_in_group(i)
    local curr = hl.get_active_workspace().id
    local newVal = math.floor((curr - 1) / workspaceGroupSize) * workspaceGroupSize + i
    -- hl.notification.create({ text = "curr " .. curr .. " floor " .. math.floor(curr / 10) .. " new " .. newVal, duration = 5000 })
    return newVal
end
