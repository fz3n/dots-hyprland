# Handle args for subcmd: resetfirstrun
# shellcheck shell=bash

showhelp(){
echo -e "Syntax: $0 resetfirstrun [OPTIONS]

Reset firstrun state.

Options:
  -h, --help       Show this help message and exit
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
eval set -- "$para"
while true ; do
  case "$1" in
    -h|--help) showhelp;exit;;
    --) shift;break ;;
    *) echo -e "$0: Wrong parameters.";exit 1;;
  esac
done
