# Tiny test helpers for the sh test files. Source it, call the checks,
# then `finish` (exits 1 if anything failed).

passed=0
failures=0

ok() {
  passed=$((passed + 1))
  printf '  ok    %s\n' "$1"
}

fail() {
  failures=$((failures + 1))
  printf '  FAIL  %s\n' "$1"
  if [ -n "$2" ]; then printf '%s\n' "$2" | sed 's/^/        /'; fi
}

# check NAME COMMAND...: passes if COMMAND exits 0
check() {
  name=$1
  shift
  if out=$("$@" 2>&1); then ok "$name"; else fail "$name" "$out"; fi
}

# contains NAME TEXT NEEDLE: passes if NEEDLE appears in TEXT
contains() {
  case $2 in
    *"$3"*) ok "$1" ;;
    *) fail "$1" "expected to find: $3
in:
$2" ;;
  esac
}

# lacks NAME TEXT NEEDLE: passes if NEEDLE does not appear in TEXT
lacks() {
  case $2 in
    *"$3"*) fail "$1" "did not expect: $3
in:
$2" ;;
    *) ok "$1" ;;
  esac
}

# same NAME ACTUAL EXPECTED
same() {
  if [ "$2" = "$3" ]; then ok "$1"; else fail "$1" "expected:
$3
got:
$2"; fi
}

finish() {
  printf '  %d passed, %d failed\n' "$passed" "$failures"
  [ "$failures" -eq 0 ]
}
