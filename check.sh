#!/usr/bin/env bash
# For each site: DNS through two public resolvers, then an HTTPS request.
# A failing site with alert=yes gets an open issue titled "DOWN: <host>";
# when it works again the issue is closed with a note.
set -uo pipefail

while read -r url alert <&3; do
  [ -z "${url:-}" ] && continue
  host=$(echo "$url" | sed -E 's#https?://([^/]+).*#\1#')
  problem=""

  for r in 1.1.1.1 8.8.8.8; do
    status=$(dig +time=3 +tries=2 "@$r" "$host" A | grep -oE 'status: [A-Z]+' | cut -d' ' -f2)
    ips=$(dig +short +time=3 +tries=2 "@$r" "$host" A | tr '\n' ' ')
    if [ "$status" != "NOERROR" ] || [ -z "$ips" ]; then
      problem="${problem}DNS via $r: ${status:-no answer} (${ips:-no A record}). "
    fi
  done 3< <(grep -v '^\s*#' sites.txt)

  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 -L "$url" || true)
  [ "$code" != "200" ] && problem="${problem}HTTPS: ${code:-000}. "

  title="DOWN: $host"
  open=$(gh issue list --state open --search "in:title \"$title\"" --json number -q '.[0].number' 2>/dev/null || true)

  if [ -n "$problem" ]; then
    echo "FAIL $host — $problem"
    if [ "$alert" = "yes" ] && [ -z "$open" ]; then
      gh issue create --title "$title" --body "$(printf '%s\n\nChecked %s UTC.\n\nIf %s is the main domain, share https://mdhrshohel.vercel.app instead until this closes.' "$problem" "$(date -u '+%Y-%m-%d %H:%M')" "$host")"
    fi
  else
    echo "OK   $host"
    if [ -n "$open" ]; then
      gh issue close "$open" --comment "Back up at $(date -u '+%Y-%m-%d %H:%M') UTC: DNS resolves and HTTPS returns 200."
    fi
  fi
done 3< <(grep -v '^\s*#' sites.txt)
