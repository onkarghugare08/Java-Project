#!/usr/bin/env bash
# Deploy the current commit to AWS:
#   1. build the backend image for arm64 and push it to ECR, tagged with the git commit
#   2. terraform apply (infra/live) with that image tag (shows the plan, asks first;
#      set AUTO_APPROVE=1 to skip the question, e.g. in CI)
#   3. upload the static site to S3 and refresh CloudFront
#   4. run the smoke test against the live URL
# Needs: scripts/aws-bootstrap.sh run once, Docker, Terraform, AWS CLI.
set -euo pipefail
cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1
B=infra/bootstrap
L=infra/live

if [ -n "$(git status --porcelain)" ]; then
    echo "Commit your changes first: the image tag is the git commit." >&2; exit 1
fi
TAG=$(git rev-parse --short HEAD)

terraform -chdir=$B init -input=false -backend-config=backend.hcl >/dev/null
ECR=$(terraform -chdir=$B output -raw ecr_repository_url)
REGION=$(terraform -chdir=$B output -raw region)

echo "== 1/4 backend image $ECR:$TAG (arm64)"
aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "${ECR%%/*}" >/dev/null
if aws ecr describe-images --region "$REGION" --repository-name "${ECR#*/}" --image-ids imageTag="$TAG" >/dev/null 2>&1; then
    echo "   already in ECR"
else
    # Lambda needs a single-platform image manifest: no provenance/SBOM attestations.
    docker buildx build --platform linux/arm64 --provenance=false --sbom=false \
        -t "$ECR:$TAG" --push backend
fi

echo "== 2/4 terraform apply"
terraform -chdir=$L init -input=false -backend-config=backend.hcl >/dev/null
terraform -chdir=$L apply -var "image_tag=$TAG" ${AUTO_APPROVE:+-auto-approve}
SITE_URL=$(terraform -chdir=$L output -raw site_url)
BUCKET=$(terraform -chdir=$L output -raw site_bucket)
DIST=$(terraform -chdir=$L output -raw distribution_id)

echo "== 3/4 static site -> s3://$BUCKET"
aws s3 sync frontend/public "s3://$BUCKET" --delete --only-show-errors \
    --exclude "assets/*" --cache-control "public, max-age=300"
aws s3 sync frontend/public/assets "s3://$BUCKET/assets" --delete --only-show-errors \
    --cache-control "public, max-age=604800"
aws cloudfront create-invalidation --distribution-id "$DIST" --paths "/*" \
    --query 'Invalidation.Id' --output text >/dev/null

echo "== 4/4 smoke test against $SITE_URL"
FUNCTION_URL=$(terraform -chdir=$L output -raw backend_function_url) BASE_URL="$SITE_URL" bash tests/smoke-test.sh
echo "Deployed $TAG: $SITE_URL"
