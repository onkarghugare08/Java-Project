# Save Poor: food and clothes donation platform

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
- **No frameworks:** routing, sessions, auth and database access are written directly against the Servlet API and JDBC, so they show how a Java web app works without Spring

## What this project shows

| Skill | Where to look |
|---|---|
| Servlet request handling and sign-in | `src/java/ngo/Login.java`, `UserLogin.java`, `Registration.java` |
| Sessions, CSRF tokens and flash messages | `src/java/ngo/Auth.java` |
| Access control through a servlet filter | `src/java/ngo/AuthFilter.java` |
| Secure password storage | `src/java/ngo/Passwords.java` (PBKDF2-HMAC-SHA256, salted) |
| JDBC and SQL schema design | `src/java/ngo/Db.java`, `datebase/NGO.sql` |
| Server-rendered UI with shared layout fragments | `web/*.jsp`, `web/WEB-INF/jspf/` |
| Configuration kept out of the code | `web/WEB-INF/web.xml` |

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
| Database | PostgreSQL 12+ via JDBC (`postgresql-42.7.15.jar`, included in `NGO_System/lib`) |
| Frontend | JSP, plain CSS and a little JavaScript; fonts: Bricolage Grotesque and Hind |
| IDE | NetBeans project files are included, but you don't need NetBeans to build it |

## Project structure

```
datebase/
  NGO.sql                 PostgreSQL schema (creates the ngo_system database)
  mysql-legacy/           old MySQL scripts, kept only for migrating old data
NGO_System/
  lib/                    PostgreSQL JDBC driver
  src/java/ngo/           servlets, auth filter, password hashing, DB helper
  web/                    JSP pages, CSS, JS, images
    WEB-INF/web.xml       settings: database, staff login, UPI, stories
    WEB-INF/jspf/         shared page parts (head, sidebars, messages)
docs/screenshots/
```

## Run it locally

You need **JDK 8 or newer**, **Tomcat 9** and **PostgreSQL 12 or newer**.

**1. Create the database**
```bash
psql -U postgres -f datebase/NGO.sql
```

**2. Check the settings** in `NGO_System/web/WEB-INF/web.xml`. The defaults connect to `jdbc:postgresql://localhost:5432/ngo_system` as user `postgres` with password `postgres`.

**3. Build and deploy**
```bash
cd NGO_System
mkdir -p dist
cp -r web dist/NGO_System
mkdir -p dist/NGO_System/WEB-INF/classes dist/NGO_System/WEB-INF/lib
javac -encoding UTF-8 -cp "$CATALINA_HOME/lib/servlet-api.jar" \
      -d dist/NGO_System/WEB-INF/classes src/java/ngo/*.java
cp lib/postgresql-42.7.15.jar dist/NGO_System/WEB-INF/lib/
cp -r dist/NGO_System "$CATALINA_HOME/webapps/"
```
You can also open `NGO_System` in NetBeans and run it there.

**4. Start Tomcat** and open <http://localhost:8080/NGO_System/>

### Sign in
- **Donor:** click **Start donating** to create an account.
- **Staff:** use the **Staff sign in** link in the footer. The demo account is `admin@gmail.com` with password `1234`. Change it before putting the site anywhere public:
  ```bash
  # Prints a hash for the password you type. Paste it into admin.passwordHash in web.xml.
  java -cp dist/NGO_System/WEB-INF/classes ngo.Passwords
  ```

## Settings (`web.xml`)

| Setting | What it does |
|---|---|
| `db.url`, `db.user`, `db.password` | PostgreSQL connection |
| `admin.email`, `admin.passwordHash` | Staff sign-in. The password is stored only as a hash. |
| `ngo.upiId` | The NGO's UPI ID. Empty means no real payment link is shown. |
| `ngo.paymentDemo` | `true` simulates the UPI payment step while `ngo.upiId` is empty |
| `ngo.stories` | YouTube videos for the home page, one per line: `https://youtu.be/ID \| Title` |

## What I'd build next

- Automated tests: JUnit for `Passwords` and `Auth`, and integration tests for the servlets
- A Maven or Gradle build to replace the manual `javac` steps
- Docker Compose, so Tomcat and PostgreSQL start with one command
- A live deployment with a real payment gateway in place of demo mode

## Author

Built by **Onkar Ghugare** as a Java web development project. GitHub: [@onkarghugare08](https://github.com/onkarghugare08)
