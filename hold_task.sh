#!/usr/bin/env bash
# hold_task_final.sh
# Usage:
#   ./hold_task_final.sh "Task Title" "Owner" --summary "Short summary" --resume "steps to resume" [--commit] [--slack-url "https://..."] [--force"]
#
# Behavior:
# - Best-effort script; logs errors to hold_task.log instead of failing.
# - Works in folders without git.
# - Secure temp file and cleanup on exit.

# ---------- Safety flags ----------
# Do NOT set -e: we want best-effort behavior.
set -u -o pipefail

# ---------- Basic options ----------
COMMIT=false
SLACK_URL=""
FORCE=false
TIMESTAMP="$(date -u '+%Y-%m-%d %H:%M:%SZ')"
WORKDIR="$(pwd)"
LOG_FILE="${WORKDIR}/hold_task.log"

# Ensure log file exists and is writable
: > "${LOG_FILE}" 2>/dev/null || { printf '%s %s\n' "${TIMESTAMP}" "Cannot write to ${LOG_FILE}" >&2; }

# ---------- Helpers ----------
cleanup() {
  # Remove temp diff file if present
  if [ -n "${DIFF_SUMMARY:-}" ] && [ -f "${DIFF_SUMMARY}" ]; then
    rm -f "${DIFF_SUMMARY}" 2>/dev/null || true
  fi
}

# make trap after DIFF_SUMMARY creation below (we set it later)

usage() {
  cat <<EOF
Usage:
  $0 "Task Title" "Owner" --summary "Short summary" --resume "How to resume" [--commit] [--slack-url "<webhook>"] [--force]

Options:
  --summary    Short one-line summary of current work / what's left
  --resume     Steps/commands to resume from where you left
  --commit     If present, will git add/commit files (only if git repo available)
  --slack-url  Optional Slack webhook to post a notification
  --force      Overwrite existing HOLD/README files if present
EOF
  exit 1
}

# Safe runner that logs stdout+stderr with timestamps and never fails the script
safe_cmd() {
  local ts
  ts="$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
  {
    printf '%s RUN: %s\n' "${ts}" "$*"
    "$@" 2>&1 | sed "s/^/${ts} OUT: /"
  } >> "${LOG_FILE}" || true
}

# ---------- Parse args ----------
if [ "$#" -lt 3 ]; then usage; fi
TITLE="$1"
OWNER="$2"
shift 2

SUMMARY="(no summary provided)"
RESUME="(no resume steps provided)"
while [ "$#" -gt 0 ]; do
  case "$1" in
    --summary) SUMMARY="$2"; shift 2;;
    --resume) RESUME="$2"; shift 2;;
    --commit) COMMIT=true; shift 1;;
    --slack-url) SLACK_URL="$2"; shift 2;;
    --force) FORCE=true; shift 1;;
    *) printf '%s %s\n' "${TIMESTAMP}" "Unknown arg: $1" >> "${LOG_FILE}"; usage;;
  esac
done

# ---------- File paths ----------
HOLD_FILE="${WORKDIR}/HOLD_TASK.md"
README_FILE="${WORKDIR}/README_RESUME.md"

# Create a secure temporary file (mktemp portable fallback)
if command -v mktemp >/dev/null 2>&1; then
  DIFF_SUMMARY="$(mktemp -t hold_diff.XXXXXX 2>/dev/null)" || DIFF_SUMMARY="${WORKDIR}/hold_diff.$$"
else
  DIFF_SUMMARY="${WORKDIR}/hold_diff.$$"
fi

# Now that DIFF_SUMMARY exists (or at least variable set), register cleanup
trap 'cleanup' EXIT

# Avoid overwriting unless forced
if [ -e "${HOLD_FILE}" ] && [ "${FORCE}" != true ]; then
  n=1
  while [ -e "${WORKDIR}/HOLD_TASK.${n}.md" ]; do n=$((n+1)); done
  HOLD_FILE="${WORKDIR}/HOLD_TASK.${n}.md"
fi
if [ -e "${README_FILE}" ] && [ "${FORCE}" != true ]; then
  n=1
  while [ -e "${WORKDIR}/README_RESUME.${n}.md" ]; do n=$((n+1)); done
  README_FILE="${WORKDIR}/README_RESUME.${n}.md"
fi

# ---------- Git info (best-effort) ----------
GIT_AVAILABLE=false
GIT_BRANCH="n/a"
GIT_LAST_COMMIT="n/a"
GIT_STATUS="n/a"
GIT_UNTRACKED="n/a"

if command -v git >/dev/null 2>&1; then
  if git rev-parse --git-dir >/dev/null 2>&1; then
    GIT_AVAILABLE=true
    GIT_BRANCH="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo 'unknown')"
    GIT_LAST_COMMIT="$(git log -1 --pretty=format:'%h %ad %s' --date=short 2>/dev/null || echo 'none')"
    GIT_STATUS="$(git status --porcelain 2>/dev/null || echo '')"
    GIT_UNTRACKED="$(git ls-files --others --exclude-standard 2>/dev/null || echo '')"
    if [ -n "${GIT_STATUS}" ]; then
      git --no-pager diff --name-status > "${DIFF_SUMMARY}" 2>/dev/null || printf '%s\n' "diff failed" > "${DIFF_SUMMARY}"
    else
      printf '%s\n' "No local changes" > "${DIFF_SUMMARY}"
    fi
  fi
fi

# ---------- Other environment info (best-effort, portable) ----------
DOCKER_PS="$(command -v docker >/dev/null 2>&1 && docker ps --format '{{.Names}} ({{.Image}}) - {{.Status}}' 2>/dev/null || echo '')"
TMUX_SESSIONS="$(command -v tmux >/dev/null 2>&1 && tmux ls 2>/dev/null || echo '')"

# Processes referencing working dir (portable fallback)
PS_MATCHES="$(ps -eo pid,cmd 2>/dev/null | grep -F "${WORKDIR}" | grep -v grep || true)"

# ---------- Write HOLD file ----------
cat > "${HOLD_FILE}" <<EOF
# HOLD: ${TITLE}

**Owner / Requester:** ${OWNER}
**Timestamp (UTC):** ${TIMESTAMP}
**Project path:** ${WORKDIR}

**Short summary:**
${SUMMARY}

**Why on hold:**
- Put on hold by ${OWNER} at ${TIMESTAMP} UTC.

**Current git branch:** ${GIT_BRANCH}
**Last commit:** ${GIT_LAST_COMMIT}

**Files changed (git status):**
\`\`\`
${GIT_STATUS:-(none)}
\`\`\`

**Untracked files:**
\`\`\`
${GIT_UNTRACKED:-(none)}
\`\`\`

**Quick notes for agent:**
- Please do not modify files unless instructed.
- For details & resume steps see ${README_FILE##*/}.
EOF

# ---------- Write README_RESUME ----------
cat > "${README_FILE}" <<EOF
# How to resume: ${TITLE}

**Owner / Requester:** ${OWNER}
**Hold timestamp (UTC):** ${TIMESTAMP}
**Project path:** ${WORKDIR}

## Short summary of work done so far
${SUMMARY}

## Where to start (high-level)
${RESUME}

## Git state
- Branch: ${GIT_BRANCH}
- Last commit: ${GIT_LAST_COMMIT}

### Changed files (short)
\`\`\`
$(if [ "${GIT_AVAILABLE}" = true ]; then cat "${DIFF_SUMMARY}" 2>/dev/null || echo "(diff unavailable)"; else echo "git not available / not a repo"; fi)
\`\`\`

## Running services / sessions
### Docker
\`\`\`
${DOCKER_PS:-(no docker containers running or docker not installed)}
\`\`\`

### tmux sessions
\`\`\`
${TMUX_SESSIONS:-(none)}
\`\`\`

### Processes referencing project folder (best-effort)
\`\`\`
${PS_MATCHES:-(none found)}
\`\`\`

## Useful commands to resume
\`\`\`
# example:
# 1. start services (if applicable)
# docker-compose up -d
# 2. run tests
# pytest -q
# 3. run the app
# ./scripts/start-local.sh
\`\`\`

## Additional notes / TODOs
- Add ticket numbers, PR links, credentials (do not store secrets here)
- Remove temporary files created under /tmp if needed

EOF

printf '%s\n' "Created: ${HOLD_FILE}" | tee -a "${LOG_FILE}"
printf '%s\n' "Created: ${README_FILE}" | tee -a "${LOG_FILE}"

# ---------- Optional Slack notify (best-effort) ----------
if [ -n "${SLACK_URL}" ] && command -v curl >/dev/null 2>&1; then
  PAYLOAD=$(cat <<PAY
{"text":"*HOLD:* ${TITLE}\nOwner: ${OWNER}\nTime(UTC): ${TIMESTAMP}\nPath: ${WORKDIR}\nSummary: ${SUMMARY}"}
PAY
  )
  safe_cmd curl -s -X POST -H 'Content-type: application/json' --data "${PAYLOAD}" "${SLACK_URL}"
fi

# ---------- Optional git commit (only if git repo) ----------
if [ "${COMMIT}" = true ]; then
  if [ "${GIT_AVAILABLE}" = true ]; then
    safe_cmd git add "${HOLD_FILE}" "${README_FILE}"
    safe_cmd git commit -m "WIP: hold '${TITLE}' by ${OWNER} at ${TIMESTAMP}"
    printf '%s\n' "Tried to commit hold files (git repo present)." | tee -a "${LOG_FILE}"
  else
    printf '%s\n' "Skipping commit: no git repo found." | tee -a "${LOG_FILE}"
  fi
fi

printf '%s\n' "Done. Share ${HOLD_FILE##*/} with your agent." | tee -a "${LOG_FILE}"

