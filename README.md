# Save Poor: food and clothes donation platform

[![pipeline](https://github.com/onkarghugare08/Java-Project/actions/workflows/pipeline.yml/badge.svg)](https://github.com/onkarghugare08/Java-Project/actions/workflows/pipeline.yml)

![Java](https://img.shields.io/badge/Java-8%2B-orange) ![Servlets/JSP](https://img.shields.io/badge/Servlets%20%2F%20JSP-3.1-blue) ![PostgreSQL](https://img.shields.io/badge/PostgreSQL-12%2B-336791) ![Tomcat](https://img.shields.io/badge/Tomcat-9-yellow)

A web app for a small NGO in Gadhinglaj. Donors list spare food and clothes and book a pickup, and NGO staff manage pickups from a dashboard.

Built with Java Servlets, JSP and PostgreSQL, with no frontend framework.

> **Portfolio project.** This is not a live service. Payments run in demo mode, and no real money is taken.

![Home page](docs/screenshots/home.png)

## At a glance

- **Full-stack Java web app:** 17 servlets and helper classes, 24 JSP pages and 8 PostgreSQL tables
- **Two roles with separate dashboards:** donors manage their own listings, and staff manage every donation, pickup and payment
- **Built with security in mind:** a deny-by-default auth filter, PBKDF2 password hashing, CSRF tokens, prepared statements, escaped output and security headers (see [Security](#security))
- **Migrated from MySQL to PostgreSQL** and given a redesigned interface
- **Separate frontend, backend and database services:** each has its own folder and Dockerfile, they run on isolated networks, and one command starts them all (see [Architecture](#architecture))
- **No frameworks:** routing, sessions, auth and database access are written directly against the Servlet API and JDBC, so they show how a Java web app works without Spring

## What this project shows

| Skill | Where to look |
|---|---|
| Servlet request handling and sign-in | `backend/src/main/java/ngo/Login.java`, `UserLogin.java`, `Registration.java` |
| Sessions, CSRF tokens and flash messages | `backend/src/main/java/ngo/Auth.java` |
| Access control through a servlet filter | `backend/src/main/java/ngo/AuthFilter.java` |
| Secure password storage | `backend/src/main/java/ngo/Passwords.java` (PBKDF2-HMAC-SHA256, salted) |
| JDBC and SQL schema design | `backend/src/main/java/ngo/Db.java`, `database/init/01-schema.sql` |
| Server-rendered UI with shared layout fragments | `backend/src/main/webapp/*.jsp`, `WEB-INF/jspf/` |
| Configuration kept out of the code | `WEB-INF/web.xml`, overridden by environment variables in Docker |
| Unit and end-to-end testing | `backend/src/test/java/ngo/`, `tests/smoke-test.sh` |
| Container security scanning | `tests/scan.sh` (Trivy) |
| CI/CD with no stored cloud keys | `.github/workflows/pipeline.yml`, `infra/bootstrap/github.tf` (GitHub OIDC, scoped deploy role) |
| Infrastructure as code | `infra/` (Terraform: Lambda, RDS, S3, CloudFront) |
| Containerised services and networking | `frontend/`, `backend/`, `database/` (one Dockerfile each), `compose.yaml` |

## Features

**For donors**
- Create an account and sign in
- List food (type, servings, good-until date) or clothes (type, condition, quantity)
- Book a pickup date and time for volunteers to collect
- See and edit your own listings, and only your own
- Pledge money by UPI. In demo mode the payment step is simulated.
- Send a thank-you note or feedback

**For NGO staff**
- A sidebar dashboard with live counts
- Food and clothes donations and pickups shown as editable tables, with a click-to-call phone link for each donor
- Confirm UPI gifts: change each from pledged to received or cancelled
- Read feedback and contact-form messages

**Home page**
- A "Stories" section that plays YouTube videos listed in `web.xml`. The player only loads when a visitor presses play.

| Donor: list food | Staff: food pickups |
|---|---|
| ![Donate food form](docs/screenshots/donor-donate-food.png) | ![Staff pickups dashboard](docs/screenshots/staff-pickups.png) |

## Security

- **Access control:** a servlet filter checks every request. Staff pages need a staff sign-in and donor pages a donor sign-in, and anything not listed is denied by default. Donors can only change their own rows.
- **SQL injection:** every query uses a `PreparedStatement`.
- **Passwords:** stored as PBKDF2-HMAC-SHA256 hashes with a random salt and 120,000 iterations. Older plain-text passwords are upgraded to a hash the next time the user signs in.
- **Staff login:** the staff account is stored in `web.xml` as a hash, not in the code.
- **Forms:** every form carries a CSRF token. Signing in starts a new session, which prevents session fixation.
- **Output and headers:** HTML output is escaped, and the app sends security headers (`X-Frame-Options`, `X-Content-Type-Options`, `Referrer-Policy`). Signed-in pages are marked `no-store` so browsers don't cache them.
- **Errors:** missing pages and server errors show a friendly error page instead of a stack trace.

## Tech stack

| Layer | Technology |
|---|---|
| Backend | Java 8+, Servlets 3.1 / JSP (`javax.servlet`) |
| Server | Apache Tomcat 9. Tomcat 10+ uses `jakarta.*` and won't run this app. |
| Database | PostgreSQL 17 (12+ works) via JDBC (`org.postgresql:postgresql` 42.7.15) |
| Build | Maven (`backend/pom.xml`) builds the WAR |
| Frontend | JSP, plain CSS and a little JavaScript; fonts: Bricolage Grotesque and Hind |
| Containers | Docker Compose: frontend (Nginx), backend (Tomcat 9), database (PostgreSQL 17) |
| IDE | Any Maven-aware IDE (NetBeans, IntelliJ, VS Code); none is needed to build it |

## Architecture

```
 Browser
    |  http://localhost:8080
    v
+---------------------------+  frontend/   image ngo-frontend (Nginx)
|  static site: CSS, JS,    |  serves its own files; anything it doesn't
|  fonts, images, about     |  have (JSP pages, form posts) goes to the backend
+---------------------------+
    |  "web" network
    v
+---------------------------+  backend/    image ngo-backend (Tomcat 9, no public port)
|  servlets, JSP views,     |
|  auth filter, sessions    |
+---------------------------+
    |  "data" network (internal: no internet access)
    v
+---------------------------+  postgres:17-alpine (official image, no public port)
|  8 tables, kept in a      |
|  Docker volume            |
+---------------------------+
```

- Only the frontend publishes a port. The browser can't reach the backend or the database directly, and the frontend can't reach the database.
- Every service has a health check, and each one starts only after the service behind it is healthy.
- Nginx and Tomcat run as non-root users. Passwords come from environment variables (`.env`), not from the images.
- Tomcat trusts `X-Forwarded-For` / `X-Forwarded-Proto` from Nginx, so it sees the real client IP and is ready for HTTPS.
- The JSP pages stay in the backend because Tomcat renders them on the server; the frontend owns everything static.

### Ready for AWS Lambda

The backend image runs unchanged on AWS Lambda (through the [Lambda Web Adapter](https://github.com/aws/aws-lambda-web-adapter)), and locally under the same rules, so problems show up on the laptop first:

| Lambda rule | How the backend handles it |
|---|---|
| Read-only filesystem, only `/tmp` writable | Tomcat's logs, temp and work folders point into `/tmp`; logs go to the console (CloudWatch on Lambda). Compose runs the backend `read_only` too. |
| Many short-lived copies, no sticky sessions | Logins are stored in PostgreSQL (`tomcat_sessions`) and loaded on every request (Tomcat `PersistentValve`). Tested with 3 backend copies behind Nginx and with a backend restart. |
| Cold starts | All 24 JSPs are precompiled during the image build; Tomcat starts in under a second. |
| Health checks | `/health.txt` answers without creating a session, so checks don't write to the database. |

## Project structure

```
frontend/                 static site, served by Nginx
  Dockerfile
  nginx.conf              static files + proxy to the backend
  public/                 assets/ (CSS, JS, fonts, images), about.html
backend/                  Java web app, served by Tomcat 9
  Dockerfile              Maven build + tests, JSP precompile, then Tomcat (+ Lambda Web Adapter)
  docker/                 Tomcat settings for the container: sessions in PostgreSQL, console logging
  pom.xml
  src/main/java/ngo/      servlets, auth filter, password hashing, DB helper
  src/main/webapp/        JSP pages
    WEB-INF/web.xml       settings: database, staff login, UPI, stories
    WEB-INF/jspf/         shared page parts (head, sidebars, messages)
database/                 PostgreSQL (official postgres:17-alpine image)
  init/01-schema.sql      schema, loaded on first start
  init/02-sessions.sql    login sessions table
  mysql-legacy/           old MySQL scripts, kept only for migrating old data
backend/src/test/java/    JUnit 5 + Mockito unit tests
tests/smoke-test.sh       end-to-end test against the running stack
tests/scan.sh             Trivy vulnerability scan
scripts/release.sh        build, test, scan and push the images to Docker Hub
compose.yaml              runs the three services together
.env.example              settings for Docker (copy to .env)
docs/screenshots/
```

## Run it locally

### With Docker, from Docker Hub (fastest)

You only need **Docker Desktop**. The images are already built: [`onkar1817/ngo-frontend`](https://hub.docker.com/r/onkar1817/ngo-frontend) and [`onkar1817/ngo-backend`](https://hub.docker.com/r/onkar1817/ngo-backend).
```bash
git clone https://github.com/onkarghugare08/Java-Project.git
cd Java-Project
docker compose pull
docker compose up -d --no-build
```
Open <http://localhost:8080>. The database is created on the first start.

### With Docker, building it yourself

```bash
cp .env.example .env          # optional: set your own passwords
docker compose up -d --build  # also runs the unit tests
```

| Command | What it does |
|---|---|
| `docker compose logs -f backend` | Show the app's logs |
| `docker compose down` | Stop everything, keep the data |
| `docker compose down -v` | Stop everything and **delete the database** |

### Without Docker

You need **JDK 8 or newer**, **Maven**, **Tomcat 9** and **PostgreSQL 12 or newer**.

```bash
psql -U postgres -f database/init/01-schema.sql   # 1. create the database
mvn -f backend/pom.xml package                    # 2. build backend/target/ROOT.war
cp -r backend/target/ROOT "$CATALINA_HOME/webapps/ROOT"
cp -r frontend/public/* "$CATALINA_HOME/webapps/ROOT/"   # 3. add the static files
```
Check the database settings in `backend/src/main/webapp/WEB-INF/web.xml` (default: `localhost:5432`, user and password `postgres`), start Tomcat and open <http://localhost:8080>.

### Sign in
- **Donor:** click **Start donating** to create an account.
- **Staff:** use the **Staff sign in** link in the footer. The demo account is `admin@gmail.com` with password `1234`. Change it before putting the site anywhere public:
  ```bash
  # Prints a hash for the password you type. Put it in ADMIN_PASSWORD_HASH in .env
  # (or admin.passwordHash in web.xml), then run: docker compose up -d
  docker compose run --rm backend java -cp webapps/ROOT/WEB-INF/classes ngo.Passwords
  ```

## Tests and security scan

| What | How | Covers |
|---|---|---|
| Unit tests (35) | Run on every backend image build; a failure stops the build. Without Docker: `mvn -f backend/pom.xml test` | Password hashing, CSRF tokens, sessions and roles, the access rules in `AuthFilter`, settings from environment variables, YouTube link parsing |
| Smoke test (18 checks) | `bash tests/smoke-test.sh` with the stack running | Static files from the frontend, pages through the proxy, sign-in redirects, CSRF refusal, register and sign in as a donor, network isolation |
| Vulnerability scan | `docker compose build && bash tests/scan.sh` | OS packages, Java libraries, secrets and Dockerfile mistakes, using [Trivy](https://trivy.dev) |

Last scan: **no HIGH or CRITICAL findings** in `ngo-frontend`, `ngo-backend`, the Java dependencies or the Dockerfiles. Both images apply OS security updates when they're built. The official `postgres:17-alpine` image is reported separately: its findings are in `gosu` (used only at container start to drop root) and BusyBox `wget` (not used), and they clear when the image is updated upstream.

## CI/CD pipeline

Every push to `main` is tested and, if everything passes, deployed to AWS by GitHub Actions. Pull requests run the same tests but never deploy.

```mermaid
flowchart LR
    P[git push] --> A[Build images<br/>unit tests, smoke test, Trivy]
    P --> B[Terraform checks<br/>fmt, validate, static paths]
    A --> D[Deploy<br/>scripts/deploy-aws.sh]
    B --> D
    D --> E[Smoke test<br/>on the live site]
```

- **No AWS keys in GitHub.** The deploy job exchanges a short-lived GitHub token for temporary AWS credentials (OIDC). Only workflows on `main` of this repository can do that.
- **Limited deploy role.** It can ship the backend, the static files and CloudFront changes. IAM, the network and the database are read-only to it, so changes to those are applied by hand with `bash scripts/deploy-aws.sh`.
- **Rolling back:** `git revert <commit>` and push.

### Monitoring

- **Budget and alarms** (`infra/monitoring`, Terraform): emails for a $20 monthly budget, backend errors, throttling, and database outage, CPU and storage. It is applied by hand, so the pipeline can't switch off its own alarms.
- **Uptime check** (`.github/workflows/uptime.yml`): opens the live site from outside AWS every 15 minutes.

## Workflow

The same steps by hand:

```mermaid
flowchart LR
    A[Write code<br/>backend/ frontend/] --> B[Unit tests<br/>JUnit + Mockito]
    B --> C[Build images<br/>docker compose build]
    C --> D[Run the stack<br/>docker compose up]
    D --> E[Smoke test<br/>tests/smoke-test.sh]
    E --> F[Security scan<br/>tests/scan.sh - Trivy]
    F --> G[Push to Docker Hub<br/>:commit + :latest]
    G --> H[Push code to GitHub]
    G --> I[Anyone runs it<br/>docker compose pull + up]
```

| Step | Command | What happens |
|---|---|---|
| 1. Code | edit `backend/` or `frontend/` | Java and JSP go in the backend; CSS, JS, images and static pages in the frontend |
| 2. Unit tests | `docker compose build backend` | Maven runs 35 tests inside the build; a failure stops it |
| 3. Build | `docker compose build` | Makes `onkar1817/ngo-frontend` and `onkar1817/ngo-backend` |
| 4. Run | `docker compose up -d` | Starts frontend, backend and `postgres:17-alpine`, each after the one behind it is healthy |
| 5. Smoke test | `bash tests/smoke-test.sh` | 18 end-to-end checks through the real stack |
| 6. Scan | `bash tests/scan.sh` | Trivy fails on any HIGH or CRITICAL finding in our images or code |
| 7. Release | `bash scripts/release.sh` | Runs steps 3 to 6, then pushes both images to Docker Hub as `:<git commit>` and `:latest` |
| 8. Publish code | `git push` | Code and README on GitHub |
| 9. Deploy | `docker compose pull && docker compose up -d --no-build` | Any machine with Docker runs the released images |

**Rolling back:** every release is also tagged with its git commit, so an older version runs with `TAG=<commit> docker compose up -d --no-build`.

**Releasing** needs `docker login` once. The images are built for `linux/amd64` (Intel and AMD machines). ARM servers such as AWS Graviton need a multi-platform build (`docker buildx`).

## Settings (`web.xml`)

With Docker, set these in `.env` instead: each setting has an environment variable that overrides it (`db.password` -> `DB_PASSWORD`, `admin.passwordHash` -> `ADMIN_PASSWORD_HASH`, `ngo.upiId` -> `NGO_UPI_ID`).

| Setting | What it does |
|---|---|
| `db.url`, `db.user`, `db.password` | PostgreSQL connection |
| `admin.email`, `admin.passwordHash` | Staff sign-in. The password is stored only as a hash. |
| `ngo.upiId` | The NGO's UPI ID. Empty means no real payment link is shown. |
| `ngo.paymentDemo` | `true` simulates the UPI payment step while `ngo.upiId` is empty |
| `ngo.stories` | YouTube videos for the home page, one per line: `https://youtu.be/ID \| Title` |

## What I'd build next

- Integration tests for each servlet against a throwaway PostgreSQL (Testcontainers)
- A JSON API in the backend, so the frontend could become a standalone single-page app
- A live deployment with a real payment gateway in place of demo mode

## Author

Built by **Onkar Ghugare** as a Java web development project. GitHub: [@onkarghugare08](https://github.com/onkarghugare08)
