-- Login sessions, shared by every copy of the backend (Tomcat PersistentValve + DataSourceStore).
-- Needed on AWS Lambda, where many short-lived copies of the backend run side by side.
\connect ngo_system

create table if not exists tomcat_sessions
(
  session_id    varchar(100) primary key,
  app_name      varchar(255) not null,
  valid_session char(1)      not null,
  max_inactive  integer      not null,
  last_access   bigint       not null,
  session_data  bytea
);
create index if not exists ix_tomcat_sessions_app_access on tomcat_sessions (app_name, last_access);
