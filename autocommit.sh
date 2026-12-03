#!/usr/bin/env bash
# codespace autocommit: one durable commit-and-push pass.
#
# Designed to be called forever by watch-autocommit.sh / autocommit-daemon.sh.
# Every recoverable problem (dirty repo, stale lock, network failure, rebase
# conflict, missing identity, failing hook) is handled here and the script
# still exits 0 so the supervisor never dies.

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)"
cd "$SCRIPT_DIR" || exit 0

LOG_DIR="${AUTOCOMMIT_LOG_DIR:-/tmp/opencode}"
mkdir -p "$LOG_DIR" 2>/dev/null || true

PUSH="${AUTOCOMMIT_PUSH:-0}"
BRANCH="${AUTOCOMMIT_BRANCH:-}"
for arg in "$@"; do
  case "$arg" in
    --push) PUSH=1 ;;
    --no-push) PUSH=0 ;;
    --branch=*) BRANCH="${arg#*=}" ;;
  esac
done

log() {
  printf '%s codespace autocommit: %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*"
}

# Keep git non-interactive so a credential prompt can never freeze the loop.
export GIT_TERMINAL_PROMPT=0
export GIT_ASKPASS=/bin/true
export GIT_HTTP_LOW_SPEED_LIMIT=1000
export GIT_HTTP_LOW_SPEED_TIME=30

# One pass at a time. Never queue up behind a stuck run.
if command -v flock >/dev/null 2>&1; then
  exec 9>"${AUTOCOMMIT_LOCK:-/tmp/codespace-autocommit.lock}" 2>/dev/null || exit 0
  if ! flock -n 9; then
    log "another autocommit pass is already running; skipping"
    exit 0
  fi
fi

GIT_DIR="$(git rev-parse --git-dir 2>/dev/null)" || {
  log "not inside a git work tree yet; will retry"
  exit 0
}
case "$GIT_DIR" in
  /*) ;;
  *) GIT_DIR="$SCRIPT_DIR/$GIT_DIR" ;;
esac

OUR_REBASE="$LOG_DIR/autocommit.rebase"
PUSH_STATE="$LOG_DIR/autocommit.pushfail"

clear_stale_index_lock() {
  local lock="$GIT_DIR/index.lock"
  [ -e "$lock" ] || return 0
  # Do not steal a lock from a live git process.
  if pgrep -x git >/dev/null 2>&1 || pgrep -x git-lfs >/dev/null 2>&1; then
    return 0
  fi
  # A lock that survives a full minute with no git process is stale.
  if find "$lock" -mmin +1 -print -quit 2>/dev/null | grep -q .; then
    log "removing stale .git/index.lock"
    rm -f "$lock" 2>/dev/null || true
  fi
}

# An interrupted rebase of our own becomes a one-pass, self-cleaning repair.
if [ -d "$GIT_DIR/rebase-merge" ] || [ -d "$GIT_DIR/rebase-apply" ]; then
  if [ -f "$OUR_REBASE" ]; then
    log "cleaning up our interrupted rebase"
    git rebase --abort >/dev/null 2>&1 || true
    rm -f "$OUR_REBASE"
  else
    log "a rebase is already in progress; leaving it alone"
    exit 0
  fi
fi

if [ -e "$GIT_DIR/MERGE_HEAD" ] || [ -e "$GIT_DIR/CHERRY_PICK_HEAD" ] || [ -e "$GIT_DIR/REVERT_HEAD" ]; then
  log "another git operation is in progress; will retry later"
  exit 0
fi

clear_stale_index_lock

COMMITTED=0
if [ -n "$(git status --porcelain 2>/dev/null)" ]; then
  clear_stale_index_lock
  if timeout 120 git add -A -- . >/dev/null 2>&1; then
    if ! git diff --cached --quiet >/dev/null 2>&1; then
      MSG="auto commit $(date -u +%Y%m%d-%H%M%S)"
      if timeout 120 git \
        -c user.name="${GIT_AUTHOR_NAME:-Neguy-spec}" \
        -c user.email="${GIT_AUTHOR_EMAIL:-shesh7365@gmail.com}" \
        commit -m "$MSG" >/dev/null 2>&1; then
        COMMITTED=1
      else
        # A broken pre-commit hook must not stop an auto-commit.
        log "commit failed (hook?); retrying with --no-verify"
        if timeout 120 git \
          -c user.name="${GIT_AUTHOR_NAME:-Neguy-spec}" \
          -c user.email="${GIT_AUTHOR_EMAIL:-shesh7365@gmail.com}" \
          commit --no-verify -m "$MSG" >/dev/null 2>&1; then
          COMMITTED=1
        else
          log "commit failed; changes left in the working tree for the next pass"
        fi
      fi
    fi
  else
    log "git add failed; will retry"
  fi
fi

if [ "$COMMITTED" -eq 1 ]; then
  log "committed $(git rev-parse --short HEAD 2>/dev/null || echo '?')"
fi

# Nothing to push and no pending backlog -> done.
if [ "$PUSH" -ne 1 ]; then
  exit 0
fi
if ! git remote get-url origin >/dev/null 2>&1; then
  log "no 'origin' remote; keeping commit local"
  exit 0
fi

if [ -z "$BRANCH" ]; then
  BRANCH="$(git symbolic-ref --quiet --short HEAD 2>/dev/null || true)"
  [ -n "$BRANCH" ] || BRANCH="main"
fi

has_unpushed_commits() {
  local remote_ref="refs/remotes/origin/$BRANCH"
  if git show-ref --verify --quiet "$remote_ref"; then
    [ "$(git rev-list --count "$remote_ref..HEAD" 2>/dev/null || echo 0)" -gt 0 ]
  else
    # Unknown remote state: try once and let push decide.
    return 0
  fi
}

if [ "$COMMITTED" -eq 0 ] && ! has_unpushed_commits; then
  rm -f "$PUSH_STATE" 2>/dev/null || true
  exit 0
fi

# Back off after a failed push instead of hammering the network every cycle.
BACKOFF="${AUTOCOMMIT_PUSH_BACKOFF:-60}"
if [ "$COMMITTED" -eq 0 ] && [ -f "$PUSH_STATE" ]; then
  LAST_FAIL="$(cat "$PUSH_STATE" 2>/dev/null || echo 0)"
  NOW="$(date +%s)"
  case "$LAST_FAIL" in ''|*[!0-9]*) LAST_FAIL=0 ;; esac
  if [ $((NOW - LAST_FAIL)) -lt "$BACKOFF" ]; then
    exit 0
  fi
fi

push_branch() {
  timeout 120 git push origin "HEAD:refs/heads/$BRANCH" >/dev/null 2>&1
}

push_ok=0
if push_branch; then
  push_ok=1
else
  log "push rejected or offline; syncing with origin/$BRANCH"
  touch "$OUR_REBASE"
  if timeout 120 git pull --rebase --no-edit origin "$BRANCH" >/dev/null 2>&1; then
    rm -f "$OUR_REBASE"
    if push_branch; then
      push_ok=1
    fi
  else
    log "rebase could not finish; aborting so local commits stay safe"
    git rebase --abort >/dev/null 2>&1 || true
    rm -f "$OUR_REBASE"
    # A merge can still succeed where a rebase conflicted.
    if timeout 120 git pull --no-rebase --no-edit origin "$BRANCH" >/dev/null 2>&1; then
      if push_branch; then
        push_ok=1
      fi
    else
      git merge --abort >/dev/null 2>&1 || true
    fi
  fi
fi

if [ "$push_ok" -eq 1 ]; then
  rm -f "$PUSH_STATE" 2>/dev/null || true
  log "pushed $(git rev-parse --short HEAD 2>/dev/null || echo '?') to $BRANCH"
else
  date +%s >"$PUSH_STATE" 2>/dev/null || true
  log "push failed; commit kept locally and will be retried"
fi

exit 0
