CREATE TABLE existencias (
    sku VARCHAR(32) PRIMARY KEY,
    nombre VARCHAR(160) NOT NULL,
    unidades INTEGER NOT NULL CHECK (unidades >= 0),
    ubicacion VARCHAR(80) NOT NULL
);

INSERT INTO existencias (sku, nombre, unidades, ubicacion)
VALUES ('CHAQUETA-01', 'Chaqueta ligera', 12, 'A-03');
