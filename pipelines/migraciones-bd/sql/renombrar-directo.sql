BEGIN;
SET LOCAL lock_timeout = '3s';
ALTER TABLE inventario RENAME COLUMN existencias TO disponibles;
COMMIT;
