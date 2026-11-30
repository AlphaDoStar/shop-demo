\set ON_ERROR_STOP on
\set QUIET on
SET client_min_messages = warning;
DROP SCHEMA IF EXISTS public CASCADE;
CREATE SCHEMA public;

\ir schema/01_accounts.sql
\ir schema/02_catalog.sql
\ir schema/03_orders.sql

\o /dev/null
\ir seed/01_accounts.sql
\ir seed/02_catalog.sql
\ir seed/03_orders.sql
\o

\echo '스키마와 예시 데이터 초기화됨.'
