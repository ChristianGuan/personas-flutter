# Halladín 1.0.0+21 — informe ejecutivo de fase 2

Fecha: 30 de noviembre de 2026. Rama móvil y backend: `work/production-readiness-v1`. No hubo push, despliegue, carga a Play ni publicación. Cambios previos del backend preservados.

## Dictámenes

**Android: CONDITIONAL GO para pruebas internas; NO APROBADO PARA PRODUCCIÓN.** El candidato está firmado y verificado. La aprobación de producción depende de QA física, revisión de Console e informe previo al lanzamiento. No presentar el rendimiento del emulador como aceptación en teléfonos.

**iOS: NO GO para App Store.** Compilación completa final de simulador y pruebas PhotoKit reales aprobadas. Faltan dispositivo físico, permisos limitados, interrupciones, protección de archivos, archive/firma/distribución y declaraciones de tienda. Esos pendientes exclusivos de iOS no bloquean el candidato Android.

## Cambios y resultados

Se sustituyó el límite fijo de 1.024 entradas por una caché RAM con presupuesto ligado al heap y a condición de baja memoria, reservas conservadoras y aliases coherentes con expulsión. Los embeddings siguen exclusivamente en memoria. [ADR014](../decisions/014-cache-adaptativa-v1.md) compara sesión adaptativa, índice persistente e híbrido y justifica la alternativa de menor riesgo para V1.

Se midieron 72 escenarios completos: 100, 500, 1.000, 5.000, 10.000 y 20.000 fotos, antes/después, primera búsqueda, repetición, otra persona, fotos nuevas, subset y proceso nuevo. Los 36 pares tienen decisiones idénticas y cero errores. Con 20.000 fotos, la repetición pasó de 326,307 a 7,626 segundos; con 5.000, de 78,707 a 1,373 segundos. B/C tuvieron 100% hits y cero expulsiones en el corpus medido. El conjunto de carga contiene transformaciones únicas de 400 originales autorizados; no demuestra rendimiento con 20.000 fotos reales independientes de alta resolución.

En la app Flutter completa profile, repetir 5.000 fotos pasó de 18,657 a 6,900 segundos; las escrituras bajaron de 185.028.608 a 7.270.400 bytes al coalescer checkpoints y evitar recorrer pendientes vacíos. La primera pasada siguió costosa: 257,538 frente a 254,144 segundos. Los frames del emulador siguen lentos bajo carga; no se acredita fluidez física. [Informe de rendimiento](INFORME_RENDIMIENTO.md) conserva tiempos, CPU, memoria, inferencias, lectura y límites sin extrapolar.

Modelo, pesos, umbrales, resolución y pipeline de dos vistas conservados. Regresión con originales AT&T: evaluación de una referencia 179 TP/1 FN/0 FP; dos referencias 160 TP/0 FN/0 FP; cuatro referencias 120 TP/0 FN/0 FP. Los FN susceptibles de revisión se reportan aparte. No es validación ciega ni prueba de grupos, edades y álbumes familiares. La referencia 1 no obtiene coincidencias en la carga transformada; firstMatch=null no se sustituye por tiempos inventados. La referencia 2 sí produce coincidencias y permite validar resultados.

QA: 102 pruebas Flutter aprobadas y una omitida, analizador limpio; 39 JVM aprobadas; cinco pruebas finales de runtime Android, incluido fallo real de AtomicFile con aviso visible y liberación de búsqueda. Pipeline crítico prueba corruptos, eliminación durante procesamiento, denegación inyectada y cancelación sin eventos tardíos. Muerte real de proceso recuperó 400/5.000 resultados parciales, marcó cancelación y referencia caducada. Dos pruebas nativas de fechas Android y PhotoKit full/denied en simuladores exclusivos aprobadas. [Informe QA](INFORME_QA.md) separa las pruebas reales, inyecciones y pendientes físicos.

TLS del servicio/controller/SQLite respetó consentimiento y contrato sin fotos, rutas ni representaciones faciales; no es captura de tráfico del APK. Política pública respondió 200 y coincide con el contrato revisado. El candidato usa HTTPS, deshabilita backup/debug y excluye herramientas/fixtures QA. La búsqueda de secretos es heurística y no una certificación exhaustiva. Ver PRIVACIDAD_Y_SEGURIDAD y GUIA_PLAY_CONSOLE.

La prueba final confirmó el APK firmado 0.9.3+20 como versión instalada y actualizó directamente al APK final 1.0.0+21 con install-r, sin desinstalar ni borrar datos. Conservó consentimiento, identidad, schema3, preferencias protegidas y todos los eventos anteriores; la cola pasó de2a3 por un evento nuevo. Para repetir este ensayo exacto, el AVD propio userdebug permitió volver controladamente al APK20 después de los candidatos intermedios; el historial se detalla en la evidencia. No se hizo una instalación limpia ni se modificó un teléfono existente. La actualización de una instalación distribuida por Play debe probarse en Internal Testing, porque Play App Signing puede usar otro certificado de distribución.

## Artefacto interno

- Ruta: `.tooling/release-21/halladin-1.0.0-21-internal.aab`.
- Versión: **1.0.0+21**; paquete **co.local.personas**.
- Tamaño: **146,645,766 bytes**.
- SHA-256: `483fd3af800c0ddd7c0ec707c0c4db840a05f85305f730d1620256ae3fe27102`.
- Certificado SHA-256: `c0e32c9d006af4c933853fb9fa70185a5057d4242389f9572db744b8f0e55780`; coincide con la clave original.
- SDK mínimo 28, target 36; arm64-v8a, armeabi-v7a y x86_64, sin reducir ABI de la versión anterior.
- bundletool/firma aprobados; 14 bibliotecas ELF64 y alineación ZIP de 16 KB aprobadas estáticamente.
- APK universal firmado auxiliar: `.tooling/release-21/halladin-1.0.0-21-internal.apk`; la entrega a Play es el AAB.

Evidencia: [candidate-verification.json](evidence/phase2/candidate-verification.json). Código del candidato: commit `7b2101b`; cambios documentales posteriores no modifican el binario. Matriz de interfaz/runtime en edge-to-edge-qa.json.

## Qué debe hacer el propietario

1. Abrir Play Console → Pruebas → Pruebas internas → Crear versión y cargar el AAB anterior. Conservar la configuración gratuita y países definidos; revisar avisos de firma, versión, permisos, target y 16 KB. No promover a producción todavía.
2. Revisar [GUIA_PLAY_CONSOLE](GUIA_PLAY_CONSOLE.md): Seguridad de los datos, permisos de fotos/vídeos, política publicada, mantenimiento de retención/borrado e informe previo al lanzamiento. Un permiso funcional no garantiza aprobación de política.
3. Instalar mediante el enlace de pruebas internas como actualización de la versión de Play, sin desinstalar. Ejecutar las 14 [pruebas físicas](PRUEBAS_USUARIO_FINAL.md) y registrar resultados en [FORMULARIO_QA.html](FORMULARIO_QA.html); exportar JSON y aportar evidencias autorizadas.
4. Priorizar gama media, álbumes grandes reales, precisión, compartir solo elegidas, permisos limitados/revocados, sin internet, interrupciones y batería/temperatura. Si falla un criterio crítico, mantener NO GO de producción y corregirlo antes de aprobar.
5. Publicar únicamente después de tu aprobación expresa. No se ha autorizado ni ejecutado publicación automática.

## Seguimiento

P0 externos: QA física y aprobación de Console/producción. P1: rendimiento inicial, fluidez y accesibilidad en hardware según resultados; no ocultar problemas de usabilidad como simples métricas. P2: índice cifrado/híbrido, pausa durable y tiempos predictivos solo si evidencia los justifica. No incorporar pagos, anuncios ni dependencias nuevas para V1. Backlog de iOS separado.


Validación final del APK firmado en Android16/16KB: Photo Picker real, permiso amplio denegado y permiso limitado real a1de3imágenes. MediaStore mostró1foto y la búsqueda mediante el servicio completó1/1con1coincidencia y0errores, incluso con notificaciones denegadas ysin internet. Revocación OS del paquete QA produjo3errores visibles y0coincidencias al intentar las3URI anteriores. Diálogo de fechas/teclado y acciones revisados en el release720×1280; menú accesible corregido revisado a200% en1080×2400 y720×1280. Ver release-runtime-16kb.json, android-os-revocation.json y edge-to-edge-qa.json. Son pruebas de emulador; no sustituyen QA física. Se documentan los ANR del sistema del AVD y sus límites de medición, sin atribuirlos a Halladín.
