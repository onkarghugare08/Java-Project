-- Save Poor: full schema for a NEW database.
-- Already have NGO_system with data? Run migration_v2.sql instead.

create database if not exists NGO_system character set utf8mb4 collate utf8mb4_unicode_ci;
use NGO_system;

-- Donor accounts. pass holds a salted PBKDF2 hash (see ngo.Passwords).
create table register
(
  s_id int primary key auto_increment,
  registration_number int,
  owner_name varchar(50),
  organization varchar(50),
  address varchar(100),
  district varchar(50),
  taluka varchar(50),
  email varchar(50) not null,
  phone_number bigint not null,
  pass varchar(255) not null,
  unique key uq_register_email (email),
  unique key uq_register_phone (phone_number)
);

-- contact = the donor's phone number (register.phone_number); links rows to their owner.
create table food
(
  s_id int primary key auto_increment,
  fullname varchar(50),
  item varchar(50),
  typefood varchar(50),
  qun int,
  expi_date varchar(20),
  contact varchar(15),
  key ix_food_contact (contact)
);

create table clothes
(
  s_id int primary key auto_increment,
  name varchar(50),
  regnumber int,
  orgname varchar(50),
  typeclothes varchar(50),
  item varchar(50),
  condcloth varchar(50),
  qun int,
  detail varchar(100),
  contact varchar(15),
  key ix_clothes_contact (contact)
);

create table pickup_food
(
  s_id int primary key auto_increment,
  fullname varchar(50),
  dat varchar(15),
  tim varchar(10),
  address varchar(100),
  contact varchar(15)
);

create table pickup_clothes
(
  s_id int primary key auto_increment,
  fullname varchar(50),
  dat varchar(15),
  tim varchar(10),
  address varchar(100),
  contact varchar(15)
);

create table notification
(
  s_id int primary key auto_increment,
  regnumber int,
  orgname varchar(50),
  message varchar(100)
);

create table feedback
(
  s_id int primary key auto_increment,
  fullname varchar(50),
  email varchar(50),
  feedback varchar(500)
);

-- UPI gifts: recorded when a donor pledges; staff mark them received.
create table payment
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
