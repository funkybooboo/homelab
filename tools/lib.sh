# Shared helpers for the scripts in tools/. Source this file; never
# execute it directly.
#
# Every script that sources this gets:
#   REPO_ROOT  -- absolute path to the repo, regardless of the caller's cwd
#                (safe to invoke from anywhere, including other worktrees)
#   step/note/die -- logging helpers (all output is plain ASCII)
#
# Ported from the template repo's tools/lib.sh (v1.0.0) by OPS-75.

TOOLS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$TOOLS_DIR/.." && pwd)"

# The repo's devenv profile, self-sourced: the guards run from any
# shell -- the operator's, an agent session's, a bare CI step -- so
# when the profile exists, its pinned tools (gitleaks, ansible-core)
# are on PATH before anything else is judged. A fresh clone builds
# it with one `devenv shell` (OPS-76).
if [ -d "$REPO_ROOT/.devenv/profile/bin" ]; then
    case ":$PATH:" in
    *":$REPO_ROOT/.devenv/profile/bin:"*) ;;
    *) PATH="$REPO_ROOT/.devenv/profile/bin:$PATH" && export PATH ;;
    esac
fi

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
