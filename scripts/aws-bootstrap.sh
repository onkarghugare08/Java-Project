#!/usr/bin/env bash
# One-time AWS setup (safe to re-run):
#   1. infra/bootstrap: S3 bucket for Terraform state + ECR repository (shows the plan, asks first)
#   2. moves the bootstrap state into that bucket
#   3. writes infra/live/backend.hcl and, if missing, infra/live/terraform.tfvars with a
#      new random staff password (saved to infra/live/.staff-password.txt, never printed)
set -euo pipefail
cd "$(dirname "$0")/.."
B=infra/bootstrap
L=infra/live

if [ ! -f "$B/backend.hcl" ]; then
    echo "== bootstrap stack (first run: local state)"
    printf 'terraform {\n  backend "local" {}\n}\n' > "$B/backend_override.tf"
    terraform -chdir=$B init -input=false -reconfigure >/dev/null
    terraform -chdir=$B apply   # shows the plan and asks for "yes"
    BUCKET=$(terraform -chdir=$B output -raw state_bucket)
    REGION=$(terraform -chdir=$B output -raw region)
    rm "$B/backend_override.tf"
    printf 'bucket       = "%s"\nregion       = "%s"\nkey          = "bootstrap/terraform.tfstate"\nencrypt      = true\nuse_lockfile = true\n' \
        "$BUCKET" "$REGION" > "$B/backend.hcl"
    echo "== moving bootstrap state into s3://$BUCKET"
    terraform -chdir=$B init -input=false -migrate-state -force-copy -backend-config=backend.hcl >/dev/null
    # Delete the local copy only once the state is really in S3.
    if ! aws s3api head-object --region "$REGION" --bucket "$BUCKET" --key bootstrap/terraform.tfstate >/dev/null \
        || [ "$(terraform -chdir=$B output -raw state_bucket)" != "$BUCKET" ]; then
        rm -f "$B/backend.hcl"
        echo "State did not reach s3://$BUCKET; local state kept in $B/terraform.tfstate" >&2; exit 1
    fi
    rm -f "$B/terraform.tfstate" "$B/terraform.tfstate.backup"
else
    terraform -chdir=$B init -input=false -backend-config=backend.hcl >/dev/null
    terraform -chdir=$B apply
fi

BUCKET=$(terraform -chdir=$B output -raw state_bucket)
REGION=$(terraform -chdir=$B output -raw region)
printf 'bucket = "%s"\nregion = "%s"\n' "$BUCKET" "$REGION" > "$L/backend.hcl"
echo "== wrote $L/backend.hcl"

if [ ! -f "$L/terraform.tfvars" ]; then
    PASSWORD=$(openssl rand -base64 18 | tr -d '/+=' | cut -c1-20)
    HASH=$(printf '%s\n' "$PASSWORD" | docker run --rm -i --entrypoint java "${DOCKERHUB_USER:-onkar1817}/ngo-backend:latest" \
           -cp webapps/ROOT/WEB-INF/classes ngo.Passwords)
    printf '%s\n' "$PASSWORD" > "$L/.staff-password.txt"
    printf 'admin_email         = "staff@example.org"\nadmin_password_hash = "%s"\n' "$HASH" > "$L/terraform.tfvars"
    echo "== wrote $L/terraform.tfvars; staff password saved in $L/.staff-password.txt (move it to a password manager)"
fi
