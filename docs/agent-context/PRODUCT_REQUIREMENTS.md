# Requerimientos de producto

Fuente primaria: `repos/personas-flutter/docs/product.md`, specs `001`–`005` y `docs/production-readiness/CRITERIOS_ACEPTACION_ANDROID.md`. Aquí solo el resumen operativo.

## Funcionales

- RF1 Referencia: foto desde galería/Photo Picker/nube/Compartir; elegir uno de todos los rostros detectados; añadir referencias complementarias confirmadas de la misma persona (solo en sesión).
- RF2 Conjunto: álbum local (permiso opcional, acceso limitado respetado); al elegirlo se abre un diálogo de periodo (álbum completo, 7/30 días, 3/6 meses, año actual, año, mes, rango); o fotos sueltas acumulables sin duplicados; Archivos/Drive; Google Fotos vía selector del sistema.
- RF3 Análisis local con progreso real, cancelación ("Cancelando…"), continuación en segundo plano con notificación (Android foreground service; iOS 26+ continuación del sistema), recuperación de resultados parciales tras interrupción.
- RF4 Resultados: coincidencias automáticas; "Por revisar" no se seleccionan ni comparten hasta "Sí, es esta persona"; "No es esta persona" excluye durante la sesión. Sin porcentajes de certeza.
- RF5 Compartir solo las seleccionadas, originales sin modificar. Borrar datos de la sesión.
- RF6 Analítica opcional: desactivada por defecto, consentimiento independiente del permiso de fotos, control "Analítica" accesible en todos los pasos, revocación con borrado remoto autenticado (reintento offline).

## No funcionales

- Privacidad: fotos, rostros, embeddings, URIs, nombres de álbum, EXIF y ubicación nunca salen del dispositivo ni se registran. Sin SDK de terceros de analítica.
- Funciona sin internet; backend caído no bloquea la búsqueda.
- Rendimiento: sin promesas de tiempo fijo; repetición con caché acotada (≥99 % hits y ≥90 % reducción B/A en conjuntos que caben, medido en emulador).
- Estabilidad: errores por foto (corrupta, eliminada, sin permiso) no anulan el lote; no se convierten en "no coincide".
- Accesibilidad: texto 200 %, tema oscuro, movimiento reducido, edge-to-edge Android 15/16, teclado.
- Android minSdk 28, targetSdk 36, ELF 64-bit/ZIP alineados a 16 KB. iOS 16+.

## Reglas de negocio / restricciones

- No cambiar modelos, pesos, umbrales, resolución ni pipeline sin ADR y evidencia (ver DECISIONS).
- No pedir `MANAGE_EXTERNAL_STORAGE`. Permisos: `READ_MEDIA_IMAGES`, `READ_MEDIA_VISUAL_USER_SELECTED`, `READ_EXTERNAL_STORAGE` (≤API 32).
- No afirmar "100 % de precisión", "identificación garantizada" ni tiempos fijos en textos de tienda/UI.
- Publicación solo con aprobación explícita del propietario.

## Decisiones de producto abiertas

- HAL-015: ¿incluir el diálogo de periodo (HAL-011) en una build 22 antes de producción, o tras la QA del AAB 21?
- Justificación ante Play del permiso amplio de fotos; si se rechaza, flujo reducido.
- Titular (persona/empresa), dominio/soporte definitivos — ver `lanzamiento-startup/01-estado-y-decisiones.md`.
