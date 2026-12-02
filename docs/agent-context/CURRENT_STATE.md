# Estado actual — 2026-12-02

Base: commits y evidencias de `repos/personas-flutter` (`2be6794` del 30-11 + commits locales del 02-12) y verificación de Claude del 02-12.

## Versión y build

- `pubspec.yaml`: **1.0.0+21**. `applicationId co.local.personas`, min 28 / target 36, ABIs arm64-v8a, armeabi-v7a, x86_64.
- Candidato interno firmado: `repos/personas-flutter/.tooling/release-21/halladin-1.0.0-21-internal.aab`, SHA-256 `483fd3af…3fe27102` (re-verificado 02-12), compilado desde `7b2101b`. **No subido a Play.**
- Play: máximo versionCode usado = 20 (confirmado por el propietario 30-11).

## Terminado (con evidencia en `docs/production-readiness/`)

- Caché de sesión adaptativa Android (ADR 014); 72 escenarios 100–20 000 fotos, 36 pares con decisiones idénticas, 0 errores.
- Checkpoints coalescidos (1/s): repetición 5k en app completa 18,7 s → 6,9 s; escrituras 185 MB → 7 MB.
- Filtros de fecha (commit `6464482`) con consulta nativa; progreso escalable.
- Cancelación, archivos corruptos/eliminados/denegados, muerte de proceso con recuperación de parciales, fallo AtomicFile visible.
- Protección de snapshots iOS hasta primer desbloqueo.
- TLS/privacidad de analítica en host; política pública `halladin.cloud/privacidad` responde 200.
- Upgrade firmado 20→21 sin pérdida de datos (AVD aislado).
- Menú de resultados accesible con texto 200 %.
- Formulario QA HTML (14 casos) para el propietario.

## Parcial / en curso

- Ninguna tarea de código en curso. **HAL-011** (diálogo de periodo automático) completada en `4efc590` (commit local, sin push); **no incluida en el AAB 21**.

## Pendiente

- QA física del propietario (14 pruebas) e Internal Testing en Play — bloquea producción Android.
- Revisión de Play Console: Seguridad de datos, permiso de fotos, informe previo al lanzamiento, edge-to-edge.
- iOS completo para App Store (dispositivo, acceso limitado, background, firma Distribution, archive, App Privacy).
- Infraestructura productiva: backups/restore ensayados, monitoreo, scheduler de retención externo, autenticación del dashboard (ver `lanzamiento-startup/07-checklist-lanzamiento.md`).

## Por plataforma

| Área | Estado |
|---|---|
| Android | CONDITIONAL GO para pruebas internas; NO GO producción |
| iOS | NO GO App Store; build simulador 1.0.0+21 y PhotoKit en simulador aprobados |
| Backend | Desplegado en `halladin.cloud` (según docs); 5 tests backend + 6 dashboard aprobados el 30-11 con PostgreSQL desechable; sin cambios desde entonces. Cambios locales del usuario sin confirmar en dashboard |
| Publicación | Nada subido ni publicado |

## Limitaciones y riesgos

- Rendimiento y fluidez medidos solo en emulador; primera búsqueda sigue costosa (≈254 s para 5 000 fotos en emulador).
- Precisión validada solo con dataset público AT&T (no ciego, sin edades/grupos reales).
- Checkpoints pueden perder el avance desde el último guardado.
- Caché no sobrevive a reinicio del proceso (decisión deliberada).
- iOS: fotos sin `creationDate` no entran en rangos de fecha.
- Dos repos activos dentro de un monorepo histórico con cambios sin confirmar: riesgo de confundir dónde trabajar.
- Perfil de firma iOS personal caducó el 30-10-2026 (según flutter_app/README del monorepo); requiere renovación para instalar en iPhone.
