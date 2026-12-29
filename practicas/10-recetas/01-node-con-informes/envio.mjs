export function calcularEnvio(pesoKg) {
  if (pesoKg <= 0) {
    throw new Error("El peso debe ser positivo");
  }
  if (pesoKg <= 2) {
    return 4.95;
  }
  return 4.95 + (pesoKg - 2) * 1.5;
}
