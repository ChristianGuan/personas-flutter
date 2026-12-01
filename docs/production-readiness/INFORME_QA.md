# QA — Fase2

## Automatización verificada

- Flutter102aprobadas/1omitida, analyze limpio con Dart final. JVM39aprobadas, cero fallos.
- Android pipeline72escenarios completos,36pares con decisiones iguales,0errores y presupuestos respetados; no son72tests unitarios. Precisión con400originales AT&T sin cambios de modelo/umbrales: evaluación1ref179TP/1FN/0FP,2refs160TP/0FN/0FP,4refs120TP/0FN/0FP; identidad de evaluación separada de calibración, pero dataset/protocolo ya conocido, no validación ciega ni de edades/grupos reales.
- Android nativo: corrupto, eliminado durante procesamiento, SecurityException inyectada (no confundir con revocación OS), cancelación a3sin eventos tardíos, búsqueda posterior y aliases expulsados.5pruebas finales de runtime: publicación enMain tras cancelación, cancelación repetida durante escritura, fallo de persistencia y liberación, nueva ejecución, fallo real de AtomicFile visible al usuario. El test de destino inválido verifica el camino de error sin llenar disco.
- Muerte real de proceso de app Flutter profile:400/5000eventos recuperados, cancelado/inactivo, referencia caducada y mensaje. No cierre limpio simulado. Progreso perdido desde último checkpoint es posible; parciales no se marcan completos.
- Fechas Android2tests reales de MediaStore: límites, rango vacío, vuelta a completo, EXIF y fallback DATE_ADDED cuando DATE_TAKEN es0.
- TLS host con servicio/controller/SQLite/transporte real: respeta consentimiento, JSON sin sentinels privados, revocación/borrado; pinning solo dentro del test. No captura de paquetes del APK. Reconocimiento profile sin internet.
- iOS: build completo final simulador1.0.0+21 correcto; PhotoKit real en simuladores exclusivos full/denied,4imágenes sintéticas, PNGsinEXIF/corrupto/fechas. No firma/archive/dispositivo real.
- Upgrade firmado real20→21 sin desinstalar, schema3/consentimiento/id/preferencias protegidas/cola preservados; últimos detalles del artefacto final en android-upgrade-20-to-21.json.
- Formulario HTML14casos: exportar/importarJSON, persistencia, móvil375px,0dependencias/solicitudes externas/errores de página. Navegador QA local, no dependencia del producto.

## Evidencia y límites

Evidence phase2 incluye JSON/txt/log y herramientas reproducibles. Datos privados de SQLite/certificados de prueba/capturas con rostros permanecen en .tooling; no se versionan ni se envían. No se usa el teléfono del propietario. Backend sin cambios fase2: se mantienen5tests backend y6dashboard de fase1, sin repetir despliegue ni base productiva.

La matriz de interfaz15/16 está documentada en evidence/phase2/edge-to-edge-qa.json. La advertencia de Play puede incluir llamadas del embedding/plugins; cambios de Dart no garantizan que Console la retire hasta procesar el AAB. Texto200%, teclado y navegación virtual no sustituyen lector de pantalla ni gestos físicos.

## Condiciones para producción

PRUEBAS_USUARIO_FINAL y FORMULARIO_QA: teléfono de gama media, álbum grande real autorizado, precisión grupos/edad/oclusiones/iluminación, limited selection del sistema, revocación durante análisis, compartir solo elegidas, actualización de versión instalada por Play, red/APK, batería/temperatura, background/llamada/bloqueo. No declarar cumplidas por las pruebas sintéticas. iOS tiene backlog independiente y no bloquea automáticamente Android.


Validación final del APK firmado en Android16/16KB: Photo Picker real, permiso amplio denegado y permiso limitado real a1de3imágenes. MediaStore mostró1foto y la búsqueda mediante el servicio completó1/1con1coincidencia y0errores, incluso con notificaciones denegadas ysin internet. Revocación OS del paquete QA produjo3errores visibles y0coincidencias al intentar las3URI anteriores. Diálogo de fechas/teclado y acciones revisados en el release720×1280; menú accesible corregido revisado a200% en1080×2400 y720×1280. Ver release-runtime-16kb.json, android-os-revocation.json y edge-to-edge-qa.json. Son pruebas de emulador; no sustituyen QA física. Se documentan los ANR del sistema del AVD y sus límites de medición, sin atribuirlos a Halladín.
