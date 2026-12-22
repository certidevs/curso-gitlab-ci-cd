BEGIN;
SET LOCAL lock_timeout = '3s';

ALTER TABLE inventario ADD COLUMN disponibles integer;
UPDATE inventario SET disponibles = existencias WHERE disponibles IS NULL;
ALTER TABLE inventario ALTER COLUMN disponibles SET NOT NULL;

CREATE OR REPLACE FUNCTION sincronizar_existencias()
RETURNS trigger
LANGUAGE plpgsql
AS $func$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW.disponibles IS NULL THEN
            NEW.disponibles := NEW.existencias;
        ELSE
            NEW.existencias := NEW.disponibles;
        END IF;
    ELSIF NEW.existencias IS DISTINCT FROM OLD.existencias THEN
        NEW.disponibles := NEW.existencias;
    ELSIF NEW.disponibles IS DISTINCT FROM OLD.disponibles THEN
        NEW.existencias := NEW.disponibles;
    END IF;
    RETURN NEW;
END;
$func$;

CREATE TRIGGER inventario_sincroniza_existencias
BEFORE INSERT OR UPDATE OF existencias, disponibles ON inventario
FOR EACH ROW
EXECUTE FUNCTION sincronizar_existencias();

COMMIT;
