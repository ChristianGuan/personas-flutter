# QA

Base: 90 pruebas Flutter aprobadas, 1 omitida; analizador sin incidencias. Backend compila; inicialmente 2/5 pruebas ejecutadas y 3 omitidas por falta de TEST_DATABASE_URL. JVM Android: 33 pruebas, sin fallos. Swift frontend parse aprobado para PhotoStore/PhotosBridge; no equivale a typecheck, build ni ejecución iOS.

Nuevas pruebas: límites de fecha en puente y refresh, retorno a álbum completo, fechas inválidas/error de consulta, 20000 identificadores con duplicados y eventos ajenos, selector de periodo visible con cero resultados. La consulta MediaStore se probó posteriormente en emulador API36/16KB; PhotoKit sigue pendiente de dispositivo.

Pendientes: fallback de metadatos ausentes nativo y PhotoKit; muerte del proceso; revocación; almacenamiento lleno; background; upgrade desde build20; navegación gestual/3 botones; lector de pantalla; Android15 y iOS; precisión con muestras autorizadas y benchmark real. La suite incluye pruebas opt-in: una omitida no es aprobada.

Estado de regresión final: **101 pruebas Flutter aprobadas, 1 omitida**, flutter analyze sin incidencias; **33 JVM aprobadas**; **5 backend aprobadas, 0 omitidas** con PostgreSQL17 desechable; **6 dashboard aprobadas**. Sintaxis de tres archivos Swift aprobada. Se probó también recuperación de selección manual tras fallo de acceso y reloj independiente de métricas.

Ver evidence/ para resultados de este bloque. No se ejecuta instrumentación sobre el teléfono del usuario.

Instrumentación Android API36/16KB: **1 test aprobado**, paquete independiente co.local.personas.qa.period, sin reemplazar Halladín ni usar fotos personales. Cuatro JPEG sintéticos con EXIF validado contra MediaStore; comprueba álbum completo, inicio inclusivo, fin exclusivo, rango vacío y retorno a álbum completo. Los fixtures preliminares fallaron por extracción automática de metadatos; se sustituyeron por EXIF real y espera de escaneo. Resultado final en evidence/android-native-date-filter.txt. Reproducir: `python3 tools/android_album_period/run.py --device emulator-5554`; sin --device solo compila.

Herramientas Python: 3 pruebas aprobadas (`python3 -m unittest discover -s tools/tests -v`). Avisos persistentes: dependencias Flutter con nuevas versiones incompatibles; Gradle/AGP/Kotlin próximos a perder soporte; APIs de plugins deprecadas/casts sin verificar y SDK XML. No se cambian frameworks durante esta corrección.

Snapshot iOS: typecheck de AnalysisSession aprobado contra SDK iphonesimulator arm64/iOS15 con dobles de BackgroundAnalysis y AnalysisNotifications; valida API de protección de archivos. No equivale a compilar toda la app ni ejecutar PhotoKit. Emulador y PostgreSQL de esta sesión detenidos al terminar; no se borraron bases existentes.
