-- Save Poor: upgrade an EXISTING NGO_system database for the 2026 redesign.
-- Safe to run more than once. Back up first:
--   mysqldump -u root -p NGO_system > NGO_system_backup.sql
-- Then:  mysql -u root -p NGO_system < migration_v2.sql

use NGO_system;

-- 1. Passwords are now stored as hashes, which need a text column.
--    Old numeric passwords keep working and are hashed at the next sign-in.
alter table register modify pass varchar(255);

-- 2. Feedback table (missing from the old script) and longer messages.
create table if not exists feedback
(
  s_id int primary key auto_increment,
  fullname varchar(50),
  email varchar(50),
  feedback varchar(500)
);
alter table feedback modify feedback varchar(500);

-- 3. Columns the code uses but the old script never created.
--    Each block adds the column only if it is missing.
set @sql = if((select count(*) from information_schema.columns where table_schema = database()
               and table_name = 'food' and column_name = 'contact') = 0,
              'alter table food add column contact varchar(15)', 'do 0');
prepare stmt from @sql; execute stmt; deallocate prepare stmt;

set @sql = if((select count(*) from information_schema.columns where table_schema = database()
               and table_name = 'clothes' and column_name = 'contact') = 0,
              'alter table clothes add column contact varchar(15)', 'do 0');
prepare stmt from @sql; execute stmt; deallocate prepare stmt;

set @sql = if((select count(*) from information_schema.columns where table_schema = database()
               and table_name = 'clothes' and column_name = 'name') = 0,
              'alter table clothes add column name varchar(50) after s_id', 'do 0');
prepare stmt from @sql; execute stmt; deallocate prepare stmt;

-- 4. Pickups now remember which donor booked them, so staff can call ahead.
set @sql = if((select count(*) from information_schema.columns where table_schema = database()
               and table_name = 'pickup_food' and column_name = 'contact') = 0,
              'alter table pickup_food add column contact varchar(15)', 'do 0');
prepare stmt from @sql; execute stmt; deallocate prepare stmt;

set @sql = if((select count(*) from information_schema.columns where table_schema = database()
               and table_name = 'pickup_clothes' and column_name = 'contact') = 0,
              'alter table pickup_clothes add column contact varchar(15)', 'do 0');
prepare stmt from @sql; execute stmt; deallocate prepare stmt;

-- 5. UPI gifts.
create table if not exists payment
(
  s_id int primary key auto_increment,
  contact varchar(15) not null,
  name varchar(50),
  upi_id varchar(100),
  amount int not null,
  status varchar(10) not null default 'pledged',
  created_at datetime not null,
  key ix_payment_status (status)
);

-- 6. Data fixes.
-- The old pickup servlets saved the date in "tim" and the time in "dat". Swap them back
-- (only rows where tim holds a date, so this is safe to repeat).
update pickup_food    set tim = (@d := tim), tim = dat, dat = @d where tim like '____-__-__';
update pickup_clothes set tim = (@d := tim), tim = dat, dat = @d where tim like '____-__-__';

-- Old forms saved food types with a leading space (" Non-veg").
update food set typefood = trim(typefood) where typefood like ' %';
