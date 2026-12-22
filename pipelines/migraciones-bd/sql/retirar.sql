BEGIN;
SET LOCAL lock_timeout = '3s';

DROP TRIGGER inventario_sincroniza_existencias ON inventario;
DROP FUNCTION sincronizar_existencias();
ALTER TABLE inventario DROP COLUMN existencias;

COMMIT;
