#!/usr/bin/env bash
# Every file in frontend/public must match a CloudFront static path (infra/modules/edge),
# otherwise it works locally (Nginx finds it) but is a 404 on AWS (sent to the backend).
set -euo pipefail
cd "$(dirname "$0")/.."
PATHS=$(grep -E '^ *static_paths *=' infra/modules/edge/main.tf | grep -o '"[^"]*"' | tr -d '"')
[ -n "$PATHS" ] || { echo "static_paths not found in infra/modules/edge/main.tf" >&2; exit 1; }
set -f   # keep /assets/* as a pattern
status=0
while IFS= read -r file; do
    found=no
    for pattern in $PATHS; do
        # shellcheck disable=SC2053  # the right side is meant to be a pattern
        if [[ "/$file" == $pattern ]]; then found=yes; break; fi
    done
    [ $found = yes ] || { echo "FAIL  /$file is not in static_paths (infra/modules/edge/main.tf)"; status=1; }
done < <(cd frontend/public && find . -type f | sed 's#^\./##')
[ $status -eq 0 ] && echo "All static files are routed to S3."
exit $status
