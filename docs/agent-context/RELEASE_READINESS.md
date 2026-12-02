# Preparación para producción

Fuente detallada: `repos/personas-flutter/docs/production-readiness/INFORME_FINAL_PRODUCCION.md`, `CHECKLIST_GOOGLE_PLAY.md`, `GUIA_PLAY_CONSOLE.md`; infraestructura en `lanzamiento-startup/07-checklist-lanzamiento.md`.

## Veredicto (2026-12-02)

| Destino | Veredicto |
|---|---|
| Android — Pruebas internas Play | **CONDITIONAL GO** (AAB 21 listo para que el propietario lo suba manualmente) |
| Android — Producción | **NO GO** |
| iOS — App Store / TestFlight | **NO GO** |

## Google Play

| Requisito | Estado |
|---|---|
| targetSdk 36 / minSdk 28 | ✔ |
| 64-bit + alineación 16 KB (estática y en emulador 16 KB) | ✔ |
| Firma con upload key original; sin fallback debug | ✔ (cert SHA-256 `c0e32c9d…0e55780`) |
| Versionado | 1.0.0+21; máx. usado en Play 20 (propietario). Siguiente build nueva: 22 — confirmar antes |
| Clave respaldada en bóveda y Play App Signing | ⏳ propietario |
| Seguridad de los datos / permisos de fotos / política | ⏳ propietario (guía lista) |
| Informe previo al lanzamiento / edge-to-edge en Console | ⏳ tras subir AAB |
| QA física 14 casos | ⏳ propietario |
| Upgrade desde versión de Play vía Internal Testing | ⏳ |

## Privacidad y seguridad

Reconocimiento local; analítica opcional con consentimiento; HTTPS obligatorio en release; backups deshabilitados; política pública publicada. Escaneo de secretos heurístico (no certificación). Pendiente captura de tráfico en hardware y SBOM/licencias.

## Errores bloqueantes

Ningún bloqueo técnico automatizable abierto en el alcance del AAB 21. Bloqueantes externos: HAL-001, HAL-002, HAL-004, HAL-005.

## Criterios GO a producción Android

1. AAB procesado en Play sin errores bloqueantes y avisos revisados.
2. 14 pruebas físicas sin fallos críticos (JSON del formulario entregado).
3. Declaraciones de Play coherentes con el binario.
4. Aprobación explícita del propietario de versión y países.

## Nota sobre HAL-011

El cambio del diálogo de periodo (commit `4efc590`) no está en el AAB 21. Incluirlo requiere nueva build (22), repetir `tools/verify_internal_candidate.py` y la parte afectada de la QA. Decidir con el propietario si se sube 21 tal cual primero.
