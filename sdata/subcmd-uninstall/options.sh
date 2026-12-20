# Handle args for subcmd: uninstall
# shellcheck shell=bash

showhelp(){
echo -e "Syntax: $0 uninstall [OPTIONS]...

Uninstall dots.

Options:
  -h, --help       Show this help message
"
}
# `man getopt` to see more
if ! para=$(getopt \
  -o h \
  -l help \
  -n "$0" -- "$@"); then
  echo "$0: Error when getopt, please recheck parameters."
  exit 1
fi
#####################################################################################
## getopt Phase 1
# ignore parameter's order, execute options below first
eval set -- "$para"
while true ; do
  case "$1" in
    -h|--help) showhelp;exit;;
    --) break ;;
    *) shift ;;
  esac
done
