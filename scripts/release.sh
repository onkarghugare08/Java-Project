#!/usr/bin/env bash
# Build, test, scan and push the frontend and backend images to Docker Hub.
#   docker login                 (once)
#   bash scripts/release.sh
# Each image is pushed twice: :<git commit> (fixed, for rollbacks) and :latest.
set -euo pipefail
cd "$(dirname "$0")/.."

USER_NS=${DOCKERHUB_USER:-onkar1817}
if [ -n "$(git status --porcelain)" ]; then
    echo "Commit your changes first: the image tag is the git commit." >&2; exit 1
fi
VERSION=$(git rev-parse --short HEAD)
export DOCKERHUB_USER=$USER_NS

echo "== 1/5 build (unit tests run inside the backend build) -> :$VERSION"
TAG=$VERSION docker compose build

echo "== 2/5 start the stack and run the smoke test"
TAG=$VERSION docker compose up -d --no-build --wait
bash tests/smoke-test.sh

echo "== 3/5 vulnerability scan"
TAG=$VERSION bash tests/scan.sh

echo "== 4/5 push :$VERSION"
TAG=$VERSION docker compose push frontend backend

echo "== 5/5 push :latest"
for svc in ngo-frontend ngo-backend; do
    docker tag "$USER_NS/$svc:$VERSION" "$USER_NS/$svc:latest"
    docker push -q "$USER_NS/$svc:latest"
done
echo "Released $USER_NS/ngo-frontend and $USER_NS/ngo-backend, tags $VERSION and latest."
