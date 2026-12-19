#!/usr/bin/env bash
# Vulnerability scan with Trivy (runs in Docker, nothing to install).
#   docker compose build && bash tests/scan.sh
# Fails (exit 1) if our own images or code have a HIGH or CRITICAL finding.
# IMAGES="ngo-backend" limits which of our images are scanned (default: both).
# postgres:17-alpine is the official image, used unchanged: it is reported, not enforced.
export MSYS_NO_PATHCONV=1
cd "$(dirname "$0")/.."
SRC=$(pwd -W 2>/dev/null || pwd)
TRIVY="docker run --rm -v /var/run/docker.sock:/var/run/docker.sock -v trivy-cache:/root/.cache aquasec/trivy:latest"
OPTS="--quiet --timeout 20m --severity HIGH,CRITICAL --java-db-repository ghcr.io/aquasecurity/trivy-java-db:1"
status=0

USER_NS=${DOCKERHUB_USER:-onkar1817}; TAG=${TAG:-latest}
for name in ${IMAGES:-ngo-frontend ngo-backend}; do
    image="$USER_NS/$name:$TAG"
    echo "== $image"
    $TRIVY image $OPTS --scanners vuln,secret --exit-code 1 "$image" || status=1
done

echo "== source, Java dependencies and Dockerfiles"
docker run --rm -v "$SRC:/src:ro" -v trivy-cache:/root/.cache aquasec/trivy:latest \
    fs $OPTS --scanners vuln,secret,misconfig --exit-code 1 /src || status=1

echo "== postgres:17-alpine (official image, report only)"
$TRIVY image $OPTS --scanners vuln postgres:17-alpine

[ $status -eq 0 ] && echo "No HIGH/CRITICAL findings in our images or code." || echo "Findings above need attention."
exit $status
