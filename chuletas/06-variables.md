# Chuleta 06. Variables, entradas y secretos

## Orden de precedencia (de mayor a menor)

| Prioridad | Origen |
|---|---|
| 1 | Variables de disparo (manual, API o `-o ci.variable`) |
| 2 | Variables del proyecto (*Settings > CI/CD > Variables*) |
| 3 | Variables de grupo (el subgrupo gana al grupo padre) |
| 4 | Variables de instancia |
| 5 | Variables que llegan de otro trabajo en un informe `dotenv` |
| 6 | Variables definidas dentro del trabajo (`rules:variables` gana a `variables`) |
| 7 | Variables globales del YAML (`variables`) |
| 8 | Variables predefinidas de GitLab |

## Opciones de variables y entradas (`spec: inputs`)

| Opción | Dónde | Efecto |
|---|---|---|
| `protected` | Variable de CI/CD | Solo disponible en ramas y tags protegidos |
| `masked` | Variable de CI/CD | Se sustituye por `[MASKED]` en el registro |
| `expand_variable_reference` (`raw`) | Variable de CI/CD | Evita que `$` se expanda como otra variable |
| `variable_type: file` | Variable de CI/CD | Guarda el valor en un fichero y expone su ruta |
| `type` | `spec:inputs` | `string`, `boolean`, `number` o `array` |
| `options` | `spec:inputs` | Lista cerrada de valores permitidos |
| `default` | `spec:inputs` | Si falta, la entrada es obligatoria |
| `regex` | `spec:inputs` | Valida el formato del texto recibido |

## Notas sobre planes de pago

En plan Free no hay gestor de secretos integrado ni integración nativa con Vault, Azure o Google (`secrets:`). Usa variables `masked` y `protected`, o pide el secreto a tu gestor desde el `script` con un token de `id_tokens`, que sí está en Free.

## Errores típicos

| Síntoma | Causa y salida |
|---|---|
| Variable vacía en rama de trabajo | Está marcada como `protected` y la rama no lo es. |
| Secreto visible o `[MASKED]` en logs | Nunca ejecutes `env`, `printenv` ni `echo "$SECRETO"`. |
| Entrada `inputs` rechazada | Falta un valor obligatorio o no coincide con `options` o `regex`. |
| `$` desaparece en contraseñas | Marca la variable como *Raw* (sin expandir). |

## Ejemplo listo para copiar

```yaml
spec:
  inputs:
    entorno:
      type: string
      default: pruebas
      options: [pruebas, produccion]
---
stages: [check]

validar:
  stage: check
  image: alpine:3.23
  script:
    - test -n "${TOKEN_API:-}"
    - 'echo "Preparando $[[ inputs.entorno ]]"'
```
