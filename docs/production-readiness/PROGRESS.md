# Progreso — 2026-11-30

## Fase actual

Preparación P0 parcial. Auditoría inicial, primeras mejoras y regresión de este bloque completadas. Preparación integral V1 **incompleta: NO GO**. Sin AAB V1 generado ni cambio de versión: permanece 0.9.3+20.

## Trabajo completado

- Rama work/production-readiness-v1 en personas-flutter y personas-api-dashboard; contenedor histórico intacto y cambios previos backend preservados.
- Línea base Flutter: 90 aprobadas/1 omitida, analizador limpio. Línea base backend build correcto, inicialmente 2/5 ejecutadas; posteriormente 5/5 con PostgreSQL desechable.
- Filtros opcionales por días/meses/año/rango y álbum completo; consultas nativas previas al análisis, conteos y advertencias, recuperación de filtro y sesión, alternativa manual tras fallo del álbum.
- Conjuntos de pertenencia/deduplicación de eventos, prueba con 20000 IDs sintéticos; porcentaje real y reloj independiente de métricas.
- Protección de snapshot iOS hasta primer desbloqueo tras reinicio; sin persistencia nueva de embeddings ni cambio del modelo/umbrales.
- Doce documentos y evidencia en esta carpeta; auditoría backend en su repositorio.

## Archivos y commits

Móvil: Albums.kt, PhotosBridge.kt, PhotoStore.swift, PhotosBridge.swift, AnalysisSession.swift; search_controller.dart, main.dart, ui_components.dart, album_period.dart, processing_time.dart; album_period_test.dart, AlbumPeriodTest.kt; tools/benchmark_progress.dart y tools/android_album_period/run.py.

- 6464482: filtros y progreso móvil.
- cc2c38c: protección de snapshot iOS.
- Documentación/evidencia: commit posterior, consultar git log.
- Backend b917f5b: auditoría independiente. No incorpora los cambios previos del usuario.

## Resultados vigentes

- Flutter: **101 aprobadas, 1 omitida**; flutter analyze sin incidencias.
- JVM Android: **33 aprobadas**; app debug y AndroidTest compilan.
- Backend: build correcto, **5 aprobadas, 0 omitidas** con PostgreSQL17 desechable.
- Dashboard: **6 aprobadas**. Herramientas Python: **3 aprobadas**.
- Android API36/16KB: **1 test nativo de fechas aprobado** en paquete independiente co.local.personas.qa.period. Verifica álbum completo, inicio inclusivo, fin exclusivo, rango vacío y vuelta a completo con cuatro JPEG sintéticos de EXIF comprobado.
- Swift: parse de los tres archivos modificados y typecheck de AnalysisSession contra SDK simulador con stubs externos aprobados. No build ni ejecución iOS completos.
- Microbenchmark de pertenencia en host: evidence/progress-membership-host.jsonl. No mide reconocimiento, UI, RAM ni batería.

## Errores resueltos y entorno

Conflicto de importación SearchController corregido. Se preservan filtros/fotos al fallar una consulta y se permite volver a selección manual. Comparaciones numéricas explícitas en consulta SQLite. La prueba nativa inicial con PNG falló porque MediaStore recalculaba metadatos: fixture corregido con JPEG/EXIF y espera de escaneo, validando la fecha leída por el sistema.

La instalación debug fue rechazada por firma diferente en el AVD existente: no se desinstaló Halladín. Nuevo userdata aislado no arrancó; se detuvo. Se resolvió usando harness de paquete independiente sobre AVD read-only. No se usaron fotos personales ni el teléfono físico. Emulador y PostgreSQL creados para pruebas están detenidos. No hubo push, merge, publicación ni despliegue productivo.

SDK local: /Users/christianguantiva/Desktop/IA_FOTOS/.tooling/flutter. Usar PERSONAS_FLUTTER_SDK con tools/flutter.sh. Datos generados y logs locales permanecen en .tooling, fuera de Git. Espacio inicial: 380 GiB libres.

## Pendientes y bloqueos

P0 técnicos: benchmark end-to-end de álbumes grandes, medir thrashing por límite de 1024 entradas y decidir aceptación de caché de sesión o índice durable cifrado; precisión con corpus autorizado; PhotoKit y metadatos ausentes; upgrade desde 0.9.3; revocaciones, muerte de proceso y almacenamiento lleno; revisión de red/artefacto release. P1: edge-to-edge completo Android15/16, gestos/tres botones/teclado, dispositivos físicos y rendimiento térmico/batería.

Externos: confirmar código libre en todos los tracks de Play; validar experiencia y precisión con dispositivos/fotos autorizadas; revisar política publicada y declaraciones de consola. KanbanFlow no disponible: no se sustituyó por Trello.

## Próxima acción concreta

Preparar corpus público o consentido y ejecutar herramientas de reconocimiento con 100/500/1000/5000/10000/20000 fotos; comparar primera búsqueda, repetida, otra persona y fotos nuevas, midiendo RAM/tiempo/hits y precisión sin cambiar umbrales. Validar PhotoKit y actualización en entornos de prueba. Cerrar P0 antes de establecer 1.0.0+N y generar AAB firmado. Al reanudar, leer este archivo, Git y evidencia; no repetir verificaciones que sigan vigentes.
