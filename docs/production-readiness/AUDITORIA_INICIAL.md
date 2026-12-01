> Registro de fase1. El estado vigente, las mediciones y el candidato firmado están en [INFORME_FINAL_PRODUCCION](INFORME_FINAL_PRODUCCION.md), [INFORME_RENDIMIENTO](INFORME_RENDIMIENTO.md) y [ADR014](../decisions/014-cache-adaptativa-v1.md). Los pendientes históricos se sustituyen por esos documentos.

# Auditoría inicial — 2026-11-30

Repositorios autorizados: personas-flutter y personas-api-dashboard (privados). El árbol contenedor es histórico y tiene numerosos cambios ajenos; no se incorpora. Rama en ambos: work/production-readiness-v1. Móvil inicialmente limpio; backend con cambios previos en scripts/dashboard-data.mjs, README, dist, tests y directorios locales: preservados.

App: Flutter 0.9.3+20, Android co.local.personas, minSdk 28, compile/target 36. Flutter actúa como UI/controlador; MethodChannel/EventChannel conectan OpenCV YuNet/SFace Android y motor iOS. Comparación y decisiones en dominio Kotlin. Android usa un consumidor nativo y productor IO acotado con presupuesto adaptado a RAM. Android no comparte detectores entre hilos. Caché de detecciones/embeddings RAM Android: 20 MiB/1024 entradas, claves de contenido y pipeline, LRU; no equivale a índice persistente. El borrado de sesión limpia la caché. Checkpoints de resultados cada 25 fotos, no recuperación automática del cálculo completo tras muerte del proceso.

Backend: NestJS 11/Node >=22/PostgreSQL, esquemas Zod cerrados, migraciones, retención, autenticación de instalación y admin; dashboard separado. Métricas Flutter con consentimiento, SQLite y transporte HTTPS con timeout y respuesta acotada. Inspección y pruebas no son una certificación de seguridad.

Línea base comprobada: flutter analyze sin incidencias; flutter test 90 aprobadas/1 omitida; backend build aprobado, 2 tests aprobados/3 omitidos sin TEST_DATABASE_URL. Disco 380 GiB libres. Hay SDK Flutter local en el árbol contenedor y AVD API36/16KB. Inicialmente adb sin dispositivos.

Riesgos: validaciones de pertenencia O(n²) en controlador; falta segmentación; índice limitado a sesión y posible thrashing por encima de 1024 fotos; falta benchmark de álbumes grandes real; falta validar advertencia edge-to-edge en binario actual; no se verificó versionCode disponible en Play Console. No se inspeccionan ni imprimen secretos de firma.

No hay integración KanbanFlow expuesta en esta sesión; Trello no se considera sustituto autorizado. No se sincronizó un tablero diferente.
