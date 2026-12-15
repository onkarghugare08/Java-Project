# Save Poor: food and clothes donation platform

A web app for a small NGO in Gadhinglaj. Donors list spare food and clothes and book a pickup, and NGO staff manage pickups from a dashboard.

Built with Java Servlets, JSP and PostgreSQL, with no frontend framework.

> **Portfolio project.** This is not a live service. Payments run in demo mode, and no real money is taken.

![Home page](docs/screenshots/home.png)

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

## Author

Built by Onkar Ghugare as a Java web development project.
