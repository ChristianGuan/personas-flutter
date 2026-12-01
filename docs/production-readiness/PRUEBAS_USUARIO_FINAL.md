> Candidato autorizado:1.0.0+21, co.local.personas. NO APROBADO PARA PRODUCCIÓN. Instálalo mediante Google Play Internal Testing como actualización de0.9.3+20. No desinstales la versión anterior. Registra resultados en FORMULARIO_QA.html y exportaJSON.

# Pruebas del propietario — candidato interno

No aprobado para producción hasta registrar resultados. Usa solo fotografías propias o consentidas; no adjuntes rostros al formulario. Conserva capturas/vídeos en tu dispositivo y registra referencias a ellos. Ejecuta primero P0; una prueba no ejecutada sigue pendiente. No desinstales la versión anterior para probar una actualización.

Abre `FORMULARIO_QA.html` en tu navegador. Funciona sin conexión, guarda resultados localmente cuando el navegador lo permite y exporta JSON. Devuelve el JSON y solo evidencias autorizadas. El formulario no realiza cargas de archivos ni llamadas de red.

## UPGRADE — Actualizar sin perder datos (P0)

**Objetivo:** Actualizar sin perder datos

**Dispositivo:** Android que ya tenga 0.9.3 instalada desde Google Play

**Preparación:** Anota versión, estado de analítica y configuración; no desinstales la app.

**Pasos:** Instala el candidato desde Pruebas internas con la misma cuenta. Abre Halladín y verifica versión, consentimiento y ajustes. Haz una búsqueda.

**Resultado esperado:** La actualización se instala sin desinstalar; conserva ajustes y consentimiento. No repite ni activa consentimientos por sí sola.

**Evidencia:** Capturas antes/después de versión y consentimiento; mensaje exacto si falla.

**Aprobación:** Todo se conserva y la búsqueda funciona.

**Si falla:** P0: incompatibilidad de firma, pérdida de datos o cambio de consentimiento.

## BASE — Buscar una persona conocida (P0)

**Objetivo:** Buscar una persona conocida

**Dispositivo:** Android de gama media; fotos propias o con permiso

**Preparación:** Prepara una referencia clara y un álbum de 100–500 fotos con positivos y negativos conocidos.

**Pasos:** Elige la referencia y el rostro correcto. Selecciona el álbum completo. Busca y revisa todas las coincidencias y omisiones conocidas.

**Resultado esperado:** Progreso basado en fotos procesadas; sin cierre; resultados revisables. Nunca se borran originales.

**Evidencia:** Tiempo total, primera coincidencia, conteos de falsos positivos y omitidas; referencias a fotos guardadas localmente.

**Aprobación:** Sin cierre ni bloqueo; resultados suficientemente útiles según revisión real. No aprobar solo por encontrar una coincidencia.

**Si falla:** P0: cierres, originales alterados; P1: errores aislados de precisión, escalar a P0 si frecuentes.

## LARGE — Álbum grande y búsqueda repetida (P0)

**Objetivo:** Álbum grande y búsqueda repetida

**Dispositivo:** Android de gama media; idealmente segundo Android con menos RAM

**Preparación:** Álbum autorizado de 1000+ fotos. Registra cantidad real, batería inicial y temperatura percibida.

**Pasos:** Busca una persona. Anota tiempos. Sin cerrar la app repite la misma búsqueda; luego cambia solo la referencia a otra persona. Añade algunas fotos y repite.

**Resultado esperado:** Sin cierre ni crecimiento descontrolado de memoria; progreso y conteos coherentes; reutilización documentada de caché en la sesión.

**Evidencia:** Modelo/RAM, cantidad, tiempos de las cuatro búsquedas, batería y avisos del sistema.

**Aprobación:** Sin bloqueo; repetición mejora cuando el conjunto cabe en la caché; límites visibles/documentados si no cabe.

**Si falla:** P0: cierre, congelamiento o calentamiento peligroso; P1: lentitud sin fallos, evaluar con tiempos.

## DATES — Filtros de fechas y álbum completo (P0)

**Objetivo:** Filtros de fechas y álbum completo

**Dispositivo:** Android15 o16

**Preparación:** Álbum autorizado con fotos de dos meses/años conocidos, alguna descarga sin fecha de captura y un periodo vacío.

**Pasos:** Prueba 7/30 días, 3/6 meses, año, mes y rango personalizado. Comprueba conteos antes de buscar. Elige un periodo vacío y vuelve a álbum completo.

**Resultado esperado:** Se analizan solo fotos del periodo; fechas límite incluyen el día elegido; periodo vacío permite cambiar; completo recupera las fotos accesibles.

**Evidencia:** Capturas de filtros/conteos y referencias de fechas esperadas; anota diferencias con la galería.

**Aprobación:** Sin fotos fuera del intervalo ni selección imposible; fallback de fecha explicado si la captura no existe.

**Si falla:** P0: selección errónea sistemática o bloqueo; P1: metadatos de origen inconsistentes, documentar.

## LIMITED — Acceso limitado y revocación (P0)

**Objetivo:** Acceso limitado y revocación

**Dispositivo:** Android14+

**Preparación:** Prepara un conjunto pequeño autorizado; conoce cómo abrir Ajustes → Apps → Halladín → Permisos.

**Pasos:** Concede solo fotos seleccionadas. Busca. Cambia el subconjunto. Revoca el acceso durante otra búsqueda y regresa a la app. Luego elige fotos mediante selector individual.

**Resultado esperado:** Solo accede al subconjunto autorizado; explica errores de acceso y permite recuperarse. No aparecen fotos nuevas sin permiso.

**Evidencia:** Capturas del permiso y mensajes; conteos antes/después.

**Aprobación:** Sin cierre ni acceso indebido; alternativa manual funcional.

**Si falla:** P0: acceso sin permiso, cierre o imposibilidad de recuperación.

## CANCEL — Cancelar y evitar cambio de álbum en curso (P0)

**Objetivo:** Cancelar y evitar cambio de álbum en curso

**Dispositivo:** Android con álbum de 1000+ fotos

**Preparación:** Ten fotos suficientes para que el proceso dure varios segundos.

**Pasos:** Inicia búsqueda, intenta volver/cambiar álbum y comprueba que no mezcla búsquedas. Cancela; espera confirmación; revisa parciales y comienza otra búsqueda.

**Resultado esperado:** Cancelación reconocida; termina la foto en curso, conserva parciales y libera controles. No mezcla álbumes.

**Evidencia:** Vídeo breve con progreso y tiempo entre cancelar y confirmación.

**Aprobación:** Sin bloqueo; parciales coherentes y nueva búsqueda funcional.

**Si falla:** P0: bloqueo, resultados mezclados o cancelación imposible.

## ERRORS — Continuar ante fotos inaccesibles (P0)

**Objetivo:** Continuar ante fotos inaccesibles

**Dispositivo:** Android; copia de un álbum de prueba autorizado

**Preparación:** Trabaja con copias; incluye una imagen dañada o que la galería no pueda abrir, si permite seleccionarla. No dañes originales.

**Pasos:** Inicia búsqueda y elimina una copia aún no procesada desde la galería. Vuelve a Halladín y espera el final.

**Resultado esperado:** El error individual se contabiliza o informa; continúa con las fotos restantes cuando es seguro.

**Evidencia:** Mensaje y conteos procesadas/no legibles; anota archivos de prueba, sin adjuntar biometría.

**Aprobación:** Sin cierre; errores visibles y resto procesado.

**Si falla:** P0: cierre o pérdida de resultados; P1: mensaje poco claro.

## BACKGROUND — Minimizar, bloquear y recuperar interrupción (P0)

**Objetivo:** Minimizar, bloquear y recuperar interrupción

**Dispositivo:** Android de gama media

**Preparación:** Álbum grande; guarda trabajo en otras apps. No se promete ejecución ilimitada.

**Pasos:** Inicia búsqueda, minimiza y bloquea 1 minuto. Desbloquea y vuelve. Después, en una búsqueda aparte, fuerza detención desde Ajustes y vuelve a abrir.

**Resultado esperado:** Durante suspensión puede continuar o ser interrumpida según Android. Tras muerte del proceso muestra parciales/interrupción y permite buscar de nuevo; no inventa tiempo/progreso.

**Evidencia:** Vídeo/capturas del regreso y mensaje de interrupción.

**Aprobación:** Sin resultados ficticios ni bloqueo persistente; recuperación usable.

**Si falla:** P0: pérdida silenciosa de estado, cierre repetido o proceso irrecuperable.

## OFFLINE — Buscar sin internet y con backend inaccesible (P0)

**Objetivo:** Buscar sin internet y con backend inaccesible

**Dispositivo:** Android

**Preparación:** Fotos descargadas localmente; las fotos solo en nube necesitan descarga y no prueban modo offline.

**Pasos:** Activa modo avión. Busca, revisa resultados y cancela otra búsqueda. Con analítica desactivada repite. Vuelve a conexión cuando termines.

**Resultado esperado:** El reconocimiento local funciona; el backend no bloquea. La analítica desactivada sigue desactivada.

**Evidencia:** Capturas de modo avión, consentimiento y búsqueda terminada.

**Aprobación:** Flujo principal funciona con archivos locales y sin activar métricas.

**Si falla:** P0: búsqueda bloqueada por red o consentimiento ignorado.

## SHARE — Compartir solo coincidencias seleccionadas (P0)

**Objetivo:** Compartir solo coincidencias seleccionadas

**Dispositivo:** Android con otra app receptora

**Preparación:** Obtén coincidencias; incluye una descartada manualmente.

**Pasos:** Selecciona dos fotos, descarta otra y comparte. Revisa los archivos recibidos; prueba selección múltiple y volver del selector sin compartir.

**Resultado esperado:** Comparte solo lo seleccionado; descartadas no se incluyen; cancelar vuelve a Halladín sin borrar originales.

**Evidencia:** Conteo y nombres/referencias de archivos compartidos; no adjuntar fotos personales al informe.

**Aprobación:** Destinatario recibe exactamente lo seleccionado; originales intactos.

**Si falla:** P0: comparte fotos no seleccionadas o elimina originales; P1: inconveniente de interfaz recuperable.

## INSETS — Bordes del sistema, teclado y texto grande (P0)

**Objetivo:** Bordes del sistema, teclado y texto grande

**Dispositivo:** Android15 y16; probar gestos y tres botones

**Preparación:** En Ajustes activa texto al200%; conoce cómo cambiar modo de navegación.

**Pasos:** Recorre inicio, referencia, álbum, periodos, procesamiento, resultados, diálogos y compartir. Abre teclado en el selector de fecha o búsqueda. Repite con gestos/tres botones y pantalla pequeña.

**Resultado esperado:** Barras/teclado no cubren acciones; textos se pueden leer y desplazar; no hay márgenes duplicados que inutilicen el flujo.

**Evidencia:** Capturas de cada pantalla problemática indicando Android, modo de navegación y escala.

**Aprobación:** Todos los botones esenciales accesibles en ambas navegaciones.

**Si falla:** P0: acción inaccesible; P1: defecto visual sin impedir uso.

## THERMAL — Batería y temperatura en uso prolongado (P1)

**Objetivo:** Batería y temperatura en uso prolongado

**Dispositivo:** Android de gama media; batería cargada

**Preparación:** No cargar mientras pruebas; ambiente habitual. Detén la prueba ante aviso térmico o incomodidad al sostenerlo.

**Pasos:** Registra batería inicial. Busca en álbum grande durante10–15min como máximo, observando respuesta, batería y temperatura. Anota cuánto trabajo completó.

**Resultado esperado:** Sin avisos térmicos ni cierre; no se promete consumo fijo. Cancelar sigue funcionando.

**Evidencia:** Porcentaje inicial/final, duración, cantidad procesada, avisos y sensación térmica.

**Aprobación:** Sin aviso térmico y dispositivo usable. Evaluar consumo según modelo y volumen.

**Si falla:** P0: aviso térmico/cierre; P1: consumo alto sin fallos, revisar evidencia.

## RESTART — Cerrar y abrir no promete caché persistente (P1)

**Objetivo:** Cerrar y abrir no promete caché persistente

**Dispositivo:** Android

**Preparación:** Completa una búsqueda y anota resultados; conserva fotos originales.

**Pasos:** Cierra y vuelve a abrir Halladín; verifica parciales/resultados disponibles. Elige referencia si se solicita y repite. Usa borrar datos de sesión desde la app y comprueba qué se elimina.

**Resultado esperado:** La caché de sesión puede perderse al terminar el proceso; no promete repetición rápida después de reiniciar. Borrado elimina derivados de la sesión y conserva originales.

**Evidencia:** Tiempos antes/después, mensajes y comprobación de originales.

**Aprobación:** Comportamiento consistente con límites documentados; sin datos faciales transmitidos ni originales alterados.

**Si falla:** P0: borrado de originales o estado irrecuperable; P1: mensaje confuso.

## ACCURACY — Revisar precisión con fotos reales autorizadas (P0)

**Objetivo:** Revisar precisión con fotos reales autorizadas

**Dispositivo:** Android de gama media; misma referencia y fotos en0.9.3 y candidato cuando sea posible

**Preparación:** Prepara positivos y negativos conocidos: luz baja, grupo, perfil, resolución baja, rostro parcialmente visible y fotos antiguas o edades distintas solo si cuentas con permiso. Anota antes qué persona aparece.

**Pasos:** Busca con referencia frontal y revisa coincidencias, Por revisar y fotos omitidas conocidas. Repite con otra referencia sin cambiar umbrales. Registra cada condición por separado y compara con la versión anterior.

**Resultado esperado:** Resultados revisables sin alterar originales. No se garantiza reconocer todos los rostros. Se distinguen coincidencias automáticas, revisión y confirmación voluntaria.

**Evidencia:** Conteos por condición y referencias locales de falsos positivos/negativos; no adjuntes rostros al JSON. Si compartes evidencia después, autorízala explícitamente.

**Aprobación:** Sin regresión sistemática frente a0.9.3; precisión útil con negativos de otras personas revisados. Una foto correcta no demuestra una tasa global de aciertos.

**Si falla:** P0: confusión sistemática entre personas; P1: omisiones aisladas o condiciones difíciles, evaluar alcance.
