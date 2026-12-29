import assert from "node:assert/strict";
import test from "node:test";
import { calcularEnvio } from "./envio.mjs";

test("envio ligero", () => {
  assert.equal(calcularEnvio(1.5), 4.95);
});

test("envio pesado", () => {
  assert.equal(calcularEnvio(4), 7.95);
});
