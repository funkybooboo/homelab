# Shared helpers for the scripts in tools/. Source this file; never
# execute it directly.
#
# Every script that sources this gets:
#   REPO_ROOT  -- absolute path to the repo, regardless of the caller's cwd
#                (safe to invoke from anywhere, including other worktrees)
#   step/note/die -- logging helpers (all output is plain ASCII)
#
# Ported from the template repo's tools/lib.sh (v1.0.0) by OPS-75.

_devenv_profile_bin="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/.devenv/profile/bin"

# The pinned bash: when a caller's shell started this script under
# another bash, re-exec under the locked one. A sentinel variable
# guards the loop -- after exec the running bash's $BASH differs
# from the profile symlink, so comparing paths would spin; the
# sentinel survives the exec and stops it.
if [ -z "${_PINNED_BASH:-}" ] && [ -x "$_devenv_profile_bin/bash" ]; then
    export _PINNED_BASH=1
    exec "$_devenv_profile_bin/bash" "$0" "$@"
fi

# The repo's devenv profile, self-sourced: the guards run from any
# shell -- the operator's, an agent session's, a bare CI step -- so
# when the profile exists, its pinned tools are on PATH before
# anything else is judged. A fresh clone builds it with one
# `devenv shell`.
if [ -d "$_devenv_profile_bin" ]; then
    case ":$PATH:" in
    *":$_devenv_profile_bin:"*) ;;
    *) PATH="$_devenv_profile_bin:$PATH" && export PATH ;;
    esac
fi

TOOLS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$TOOLS_DIR/.." && pwd)"

# Section header.
step() {
    printf '==> %s\n' "$*"
}

# Indented detail line.
note() {
    printf '    %s\n' "$*"
}

# Fatal error: print message to stderr and exit 1.
die() {
    printf 'ERROR: %s\n' "$*" >&2
    exit 1
}

# Run a command with the repo root as cwd.
from_root() {
    (cd "$REPO_ROOT" && "$@")
}
