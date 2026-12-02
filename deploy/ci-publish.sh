#!/usr/bin/env bash
# Install as a root-owned command. The restricted enarm-ci SSH key supplies stdin.
set -euo pipefail

root=/var/www/enarm-contraste
archive=
release=
switched=false

point_current() {
  ln -sfn -- "$1" "$2.ci-next"
  mv -Tf -- "$2.ci-next" "$2"
}

cleanup() {
  local status=$?
  trap '' HUP INT TERM
  if "$switched"; then
    if point_current "$previous_site" "$root/site-current" &&
       point_current "$previous_api" "$root/api-current" &&
       systemctl reset-failed enarm-progress.service &&
       systemctl restart enarm-progress.service; then
      echo 'Checks failed. The previous site and API were restored.' >&2
    else
      echo 'Rollback failed. Inspect the current release links and API service.' >&2
      release=
      status=1
    fi
  fi
  if [[ -n "$archive" ]]; then rm -f -- "$archive"; fi
  if [[ -n "$release" ]]; then rm -rf -- "$release"; fi
  return "$status"
}

if ! IFS= read -r -t 15 -n 41 commit || [[ ! "$commit" =~ ^[a-f0-9]{40}$ ]]; then
  echo 'Expected a full commit SHA before the release archive.' >&2
  exit 1
fi

trap cleanup EXIT
trap 'exit 1' HUP INT TERM

touch "$root/.deploy.lock"
exec 9< "$root/.deploy.lock"
flock -w 120 9

archive=$(mktemp)
max_bytes=$((128 * 1024 * 1024))
timeout 120s head -c "$((max_bytes + 1))" > "$archive"
if (( $(stat -c '%s' "$archive") > max_bytes )); then
  echo 'Release archive exceeds 128 MiB.' >&2
  exit 1
fi

main_ref=$(GIT_TERMINAL_PROMPT=0 timeout 20s git ls-remote --exit-code \
  https://github.com/musel25/enarm-contraste.git refs/heads/main)
if [[ "$commit" != "${main_ref%%$'\t'*}" ]]; then
  echo "Release $commit was superseded by a newer main commit."
  exit 0
fi

previous_site=$(readlink "$root/site-current")
previous_api=$(readlink "$root/api-current")
test -d "$root/site-current" && test -d "$root/api-current" || exit 1

release=$(mktemp -d "$root/releases/ci-${commit:0:12}.XXXXXXXX")
chown enarm-ci "$release"
runuser -u enarm-ci -- tar --no-same-owner --no-same-permissions -xf - -C "$release" < "$archive"

if [[ -n "$(find "$release" ! -type d ! -type f -print -quit)" ]] ||
   [[ -n "$(find "$release" -type f -links +1 -print -quit)" ]] ||
   [[ ! -f "$release/dist/index.html" || ! -f "$release/dist/study/manifest.json" ||
      ! -f "$release/dist-server/server.mjs" ]] ||
   ! cmp -s "$release/dist/version.txt" <(printf '%s\n' "$commit"); then
  echo 'Invalid release files or commit SHA.' >&2
  exit 1
fi

chown -R root:root "$release"
find "$release" -type d -exec chmod 755 {} +
find "$release" -type f -exec chmod 644 {} +

systemctl start enarm-progress-backup.service
switched=true
point_current "$release/dist-server" "$root/api-current"
systemctl restart enarm-progress.service
curl --fail --silent --show-error --retry 10 --retry-all-errors --retry-delay 1 \
  --max-time 5 http://127.0.0.1:4187/api/health | grep -Fx '{"ok":true}' > /dev/null

point_current "$release/dist" "$root/site-current"
curl --fail --silent --show-error --max-time 10 https://enarm.musel.dev/api/health |
  grep -Fx '{"ok":true}' > /dev/null
curl --fail --silent --show-error --max-time 10 https://enarm.musel.dev/version.txt |
  grep -Fx "$commit" > /dev/null

switched=false
release=
echo "Published $commit to https://enarm.musel.dev/"
