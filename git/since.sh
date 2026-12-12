#!/bin/sh
# git since <when> [diff flags]
# Everything changed since a point in time, up to now (uncommitted edits
# included), shown with view.sh.
#
# git reads <when> loosely and silently skips words it doesn't know:
# "banana" means now, "5 min ago" means the 5th of this month ("min" isn't
# a word git knows, so only the 5 is left). So every word is checked first
# against the ones git does understand, and anything else is refused.
# Check what git makes of a phrase yourself with:
#   git rev-parse --since="2 hours ago"     (prints --max-age=<unix time>)

suggest() {
  cat >&2 <<'EOF'
TRY:   git since "2 hours ago"       git since yesterday        git since noon
       git since "30 minutes ago"    git since "3 days ago"     git since midnight
       git since "last monday"       git since "2 weeks ago"    git since 9am
       git since 2026-12-01          git since "2026-12-11 09:00"
Write units in full (minutes, not min). Check a phrase with:
       git rev-parse --since="2 hours ago"
EOF
}

if [ -z "$1" ]; then
  echo 'usage: git since <when> [diff flags]' >&2
  suggest
  exit 1
fi
when=$1
shift

# known WORD: succeeds if git's date parser understands WORD.
known() {
  case $1 in
    *[!0-9:/-]*) ;;          # has letters: check the word lists below
    *) return 0 ;;           # numbers, dates (2026-12-01, 12/01), times (09:00)
  esac
  case $1 in
    [0-9]*am|[0-9]*pm)       # 9am, 10:30pm
      case ${1%??} in *[!0-9:]*) return 1 ;; esac
      return 0 ;;
    ago|last|now|noon|midnight|tea|yesterday|am|pm) return 0 ;;
    second|seconds|minute|minutes|hour|hours|day|days) return 0 ;;
    week|weeks|month|months|year|years) return 0 ;;
    one|two|three|four|five|six|seven|eight|nine|ten) return 0 ;;
    jan|january|feb|february|mar|march|apr|april|may|jun|june) return 0 ;;
    jul|july|aug|august|sep|september|oct|october|nov|november|dec|december) return 0 ;;
    mon|monday|tue|tuesday|wed|wednesday|thu|thursday) return 0 ;;
    fri|friday|sat|saturday|sun|sunday) return 0 ;;
  esac
  return 1
}

# Lowercase, and split on dots and commas too (git accepts 2.weeks.ago).
bad=
for word in $(printf '%s' "$when" | tr 'A-Z.,' 'a-z  '); do
  known "$word" || bad="$bad \"$word\""
done
if [ -n "$bad" ]; then
  echo "BAD INPUT: git since \"$when\"" >&2
  echo "git doesn't understand:$bad (it would silently ignore it)" >&2
  echo >&2
  suggest
  exit 1
fi

base=$(git rev-list -1 --before="$when" HEAD)
if [ -z "$base" ]; then
  echo "no commit before \"$when\": this repo's history starts later" >&2
  exit 1
fi

label=$(printf '%s' "$when" | tr -c 'A-Za-z0-9' '-')
exec "$(dirname "$0")/view.sh" "since-$label" diff \
  --log "$base..HEAD" git diff "$base" "$@"
