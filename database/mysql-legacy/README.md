# MySQL scripts (no longer used)

The app now runs on PostgreSQL: use `../NGO.sql`.

These are kept only for moving data out of an old MySQL `NGO_system` database:

- `NGO_mysql.sql` - the last MySQL schema
- `migration_v2_mysql.sql` - upgrades an old MySQL database to that schema

To copy old MySQL data into PostgreSQL, run `migration_v2_mysql.sql` on the MySQL
database first, create the PostgreSQL database with `../NGO.sql`, then use
[pgloader](https://pgloader.io) or export each table to CSV and load it with `\copy`.
