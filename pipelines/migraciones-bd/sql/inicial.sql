DROP TABLE IF EXISTS inventario CASCADE;
DROP FUNCTION IF EXISTS sincronizar_existencias();

CREATE TABLE inventario (
    sku text PRIMARY KEY,
    existencias integer NOT NULL CHECK (existencias >= 0)
);

INSERT INTO inventario (sku, existencias) VALUES
    ('BOT-42', 18),
    ('MOCH-20', 7);
