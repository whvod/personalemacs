#!/bin/sh
# Code Composer Studio from the command line: for Emacs's ide-mode
# (SPC a i b builds, SPC a i r builds, loads and runs) and for Claude.
#
#   ide/ccs.sh build [PROJECT_DIR] [CONFIG]  build the project (CONFIG: Debug)
#   ide/ccs.sh load  [PROJECT_DIR] [CONFIG]  load CONFIG's .out onto the board
#                                            and run it (needs the debug probe)
#
# PROJECT_DIR is the folder with .ccsproject (default: the one this command
# is run in, or above it). CCS is looked for in $CCS_ROOT, ~/ti/ccs1281 and
# /opt/ti/ccs1281. Builds use their own workspace, ~/.cache/ccs-headless, so
# they work while the CCS window is open; the project is added to it the
# first time. The output lands in PROJECT_DIR/CONFIG/, as in CCS.
# Compiler messages look like
#   "../src/main.c", line 12: error #20: identifier "x" is undefined
# with paths relative to PROJECT_DIR/CONFIG/.

usage() {
  sed -n '4,7p' "$0" | sed 's/^# \{0,1\}//' >&2
  exit 2
}

action=$1
[ "$action" = build ] || [ "$action" = load ] || usage
config=${3:-Debug}

if [ -n "$2" ]; then
  dir=$(cd "$2" && pwd) || exit 1
else
  dir=$(pwd)
  while [ "$dir" != / ] && [ ! -f "$dir/.ccsproject" ]; do
    dir=$(dirname "$dir")
  done
fi
if [ ! -f "$dir/.ccsproject" ]; then
  echo "ccs.sh: no CCS project here (no .ccsproject in ${2:-this folder or above})" >&2
  exit 1
fi

ccs=
for d in "$CCS_ROOT" "$HOME/ti/ccs1281" /opt/ti/ccs1281; do
  if [ -n "$d" ] && [ -x "$d/ccs/eclipse/eclipse" ]; then ccs=$d/ccs; break; fi
done
if [ -z "$ccs" ]; then
  echo "ccs.sh: Code Composer Studio not found; set CCS_ROOT (e.g. ~/ti/ccs1281)," >&2
  echo "        or install it: python3 ~/git/personalemacs/setup/setup.py --only ccs" >&2
  exit 1
fi

# Run "$@", dropping Java's SLF4J chatter, keeping the exit status.
quiet() {
  status=$(mktemp)
  { "$@" 2>&1; echo $? >"$status"; } | grep --line-buffered -v '^SLF4J'
  code=$(cat "$status")
  rm -f "$status"
  return "$code"
}

case $action in
  build)
    name=$(sed -n 's:.*<name>\(.*\)</name>.*:\1:p' "$dir/.project" | head -n 1)
    [ -n "$name" ] || { echo "ccs.sh: no project name in $dir/.project" >&2; exit 1; }
    ws=${CCS_HEADLESS_WS:-$HOME/.cache/ccs-headless}
    if [ ! -d "$ws/.metadata/.plugins/org.eclipse.core.resources/.projects/$name" ]; then
      echo "Adding \"$name\" to the build workspace ($ws)..."
      quiet "$ccs/eclipse/eclipse" -noSplash -data "$ws" \
        -application com.ti.ccstudio.apps.projectImport -ccs.location "$dir" || exit 1
    fi
    quiet "$ccs/eclipse/eclipse" -noSplash -data "$ws" \
      -application com.ti.ccstudio.apps.projectBuild \
      -ccs.projects "$name" -ccs.configuration "$config"
    ;;
  load)
    ccxml=$(ls "$dir"/targetConfigs/*.ccxml 2>/dev/null | head -n 1)
    out=$(ls -t "$dir/$config"/*.out 2>/dev/null | head -n 1)
    [ -n "$ccxml" ] || { echo "ccs.sh: no targetConfigs/*.ccxml in $dir" >&2; exit 1; }
    [ -n "$out" ] || { echo "ccs.sh: nothing built yet: no $config/*.out (ide/ccs.sh build first)" >&2; exit 1; }
    echo "Loading $(basename "$out") with $(basename "$ccxml"), then running it..."
    # -r reset, -a run and leave it running (don't wait for main to return)
    quiet "$ccs/ccs_base/scripting/examples/loadti/loadti.sh" -r -a -c "$ccxml" "$out"
    ;;
esac
