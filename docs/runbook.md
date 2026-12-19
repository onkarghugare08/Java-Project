# Runbook: what to do when something breaks

> **The AWS deployment was deleted on 19 December 2026 to save cost.** The steps below apply once it is rebuilt.
>
> To rebuild it: delete any old `infra/bootstrap/backend.hcl`, run `bash scripts/aws-bootstrap.sh` and `bash scripts/deploy-aws.sh`, set the GitHub variable `SITE_URL` to the new address, run `bash scripts/build-assistant.sh` and apply `infra/monitoring`, then turn the workflows back on with `gh workflow enable pipeline.yml` and `gh workflow enable uptime.yml`. The site gets a new address and an empty database.

Everything runs in `ap-south-1` (Mumbai). In the commands, replace `SITE_URL` with the site's address.

Run the commands in Git Bash from the repository root, signed in to AWS. Once per terminal:

```bash
export AWS_REGION=ap-south-1 AWS_PAGER="" MSYS_NO_PATHCONV=1
```

## First five minutes

```bash
curl -sS -o /dev/null -w '%{http_code} %{time_total}s\n' SITE_URL/   # does it answer?
aws logs tail /aws/lambda/ngo-prod-backend --since 1h                                            # what does the app say?
aws rds describe-db-instances --db-instance-identifier ngo-prod-db \
    --query 'DBInstances[0].DBInstanceStatus' --output text                                      # "available"?
git log --oneline -5                                                                             # what changed last?
```

If it broke right after a deploy, [roll back](#roll-back) first and investigate afterwards.

## Alarms

| Alarm | Meaning | What to do |
|---|---|---|
| `ngo-prod-backend-errors` | The Lambda crashed or ran past its 30-second timeout | Read the logs. Failing at startup usually means a bad migration or no database. |
| `ngo-prod-backend-5xx` | 3 or more error pages in 5 minutes | Read the logs for the stack trace. Check that the database is `available`. |
| `ngo-prod-backend-throttled` | More requests at once than the account's Lambda limit (10) | A short spike clears by itself. If it keeps happening, ask for a higher limit: Service Quotas > Lambda > Concurrent executions. |
| `ngo-prod-database-down` | No metrics from the database for 15 minutes | Check its status (above). If `stopped`: `aws rds start-db-instance --db-instance-identifier ngo-prod-db`. If it was deleted or is damaged: [restore](#restore-the-database). |
| `ngo-prod-database-cpu` | CPU above 80% for 15 minutes | Look for a traffic spike or a slow query in a recent change. If it lasts, raise `instance_class` in `infra/modules/database/variables.tf` and [apply by hand](#apply-infrastructure-changes-by-hand). |
| `ngo-prod-database-storage` | Less than 2 GB free | Raise `allocated_storage` in `infra/modules/database/main.tf` and [apply by hand](#apply-infrastructure-changes-by-hand). Storage can grow but never shrink. |
| **uptime** workflow failed | The site didn't answer from outside AWS | Do the first five minutes. If the site works, it was a short network problem. |
| **Budget** email | Spending passed $10, $18 or $20, or is forecast to pass $20 | See [Costs](#costs). |

Alarms send a second email when they recover.

### The incident report

When an alarm fires, a second email follows with the error logs, metrics, database status, recent deploys and the advice from the table above. This is free.

The report can also be written by Claude, with the likely cause and next steps. That costs money per report and is off by default. To turn it on, save an Anthropic API key in Parameter Store as `/ngo-prod/assistant/anthropic-api-key` (SecureString), add `assistant_provider = "anthropic"` to `infra/monitoring/terraform.tfvars` and apply. Treat an AI report as a hint and check it before acting on it.

- **"AI unavailable"** in the subject means Claude is on but couldn't be reached. See why with `aws logs tail /aws/lambda/ngo-prod-assistant --since 1h`.
- **No second email:** the daily limit (10 reports) may be used up. The alarm emails themselves have no limit.
- **After changing this runbook or `assistant/`**, update the assistant: `bash scripts/build-assistant.sh && terraform -chdir=infra/monitoring apply`.

## Roll back

**Normal way** (about 5 minutes, goes through all tests):

```bash
git revert <bad commit>
git push
```

**Fast way**, if the site is down. Point the backend at an earlier image, then do the normal way too, because the next deploy replaces it:

```bash
aws ecr describe-images --repository-name ngo-backend \
    --query 'sort_by(imageDetails,&imagePushedAt)[].[imagePushedAt,imageTags[0]]' --output text
REPO=$(aws ecr describe-repositories --repository-names ngo-backend --query 'repositories[0].repositoryUri' --output text)
aws lambda update-function-code --function-name ngo-prod-backend --image-uri "$REPO:<good tag>" --query LastUpdateStatus
```

Neither way undoes database migrations. Fix a bad migration with a new one; never edit one that has already run.

## Pipeline failures

| Failing step | Likely cause and fix |
|---|---|
| Vulnerability scan | A new CVE was published, even if the code didn't change. Update the package or base image, then push. The live site isn't affected. |
| Deploy: `AccessDenied` | The change touches IAM, the network or the database, which the pipeline may only read. [Apply by hand](#apply-infrastructure-changes-by-hand). |
| Deploy: `Error acquiring the state lock` | Another deploy is running: wait. If none is, run `terraform -chdir=infra/live force-unlock <lock ID from the error>`. |
| Deploy: smoke test | The new version is already live and failing. [Roll back](#roll-back). |

## Apply infrastructure changes by hand

```bash
bash scripts/deploy-aws.sh                     # app, network, database: shows the plan and asks first
bash scripts/build-assistant.sh                # needed before the next line
terraform -chdir=infra/monitoring apply        # budget, alarms and AI assistant
```

Stop if the plan says the database will be **destroyed** or **replaced**: deletion protection is off, and the data would be lost.

## Restore the database

AWS keeps 1 day of automatic backups, normally restorable to within about 5 minutes of now.

> Not rehearsed yet. The restore creates a second database, which costs money until one of them is deleted.

```bash
GROUP=$(aws ec2 describe-security-groups --filters Name=group-name,Values=ngo-prod-database \
    --query 'SecurityGroups[0].GroupId' --output text)
aws rds restore-db-instance-to-point-in-time \
    --source-db-instance-identifier ngo-prod-db --target-db-instance-identifier ngo-prod-db-restored \
    --use-latest-restorable-time --db-subnet-group-name ngo-prod-db \
    --vpc-security-group-ids "$GROUP" --no-publicly-accessible
```

When it is `available`, rename the old database (`aws rds modify-db-instance --new-db-instance-identifier ... --apply-immediately`), then give the restored one the name `ngo-prod-db`, so the app finds it at the same address. Terraform still tracks the old one: run `terraform state rm module.database.aws_db_instance.main` and `terraform import` in `infra/live`, and check the plan before applying anything. Delete the old database only once the site works.

If the database itself was deleted, its automatic backups are deleted with it by default.

## Change the staff password

The hash lives in two places, and both must match or the next deploy puts the old one back.

```bash
docker compose run --rm backend java -cp webapps/ROOT/WEB-INF/classes ngo.Passwords   # type the new password, get the hash
```

1. Put the hash in `infra/live/terraform.tfvars` (`admin_password_hash`).
2. Run `gh secret set ADMIN_PASSWORD_HASH` and paste the same hash.
3. Run `gh workflow run pipeline.yml` to deploy it.

## Costs

The database is nearly all of the bill: about $18 a month without credits. The budget only sends emails; it never stops anything.

```bash
aws rds stop-db-instance --db-instance-identifier ngo-prod-db
```

This pauses most of the cost, but sign-in and the dashboards stop working and the `database-down` alarm fires. AWS starts the database again by itself after 7 days.
