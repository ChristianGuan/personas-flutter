# Criterios medibles de aceptación Android V1

Definidos después de la línea base:1000 fotos A16.8s/B0.34s;5000 A83.1s/B78.7s con0 hits y5000 expulsiones en B. El problema es una discontinuidad de capacidad, no una ventaja de persistir datos necesariamente. Valores de emulador/corpus controlado, no garantías físicas.

## P0 automatizables

- Sin cierres/excepciones no controladas en los escenarios A–F completados; total procesado igual al solicitado, errores individuales identificados; no ocultar omisiones.
- Caché con presupuesto explícito ligado a heap y condición de baja memoria; reservas no exceden presupuesto. Revisar PSS muestreada y memoria nativa/Java por escenario; no presentar PSS muestreada como máximo exacto ni como memoria atribuible solo a caché.
- Para conjuntos que caben en el presupuesto:>=99% hits en B/C y reducción>=90% de tiempo B frente a A. Comparar inferencias y CPU además de wall time, porque el host también compila/prueba otras herramientas. No extrapolar tiempos a fotos de móviles de alta resolución.
- D procesa solo archivos agregados cuando el conjunto cabe. E no procesa fuera del subset; consulta de fechas nativa verificada aparte. F es un proceso nuevo y se acepta caché fría: no es un índice persistente ni un fallo de privacidad.
- Hash agregado de decisiones idéntico antes/después por escenario; regresión AT&T real400 imágenes y umbral/modelo fijos, con conteos previos separados de revisión manual. No afirmar validación de edades/álbumes familiares a partir de esa base.
- Cancelación no publica eventos tardíos, libera controles y permite buscar después; corruptos/eliminados/denegados no anulan todo el lote. Fallo de persistencia no retiene el estado activo.
- Regresión Flutter/JVM aprobada; permisos limitados y backend caído no bloquean selección alternativa/reconocimiento local. Prueba TLS del servicio confirma ausencia de IDs privados y respeto de consentimiento; distinguir del tráfico de un APK.
- Actualización APK firmada20→21 en entorno aislado, sin desinstalación, conserva consentimiento/preferencias/datos necesarios.
- Artefacto firmado con certificado original, id estable, versión1.0.0+21 autorizada, target36, bibliotecas64bits/ZIP16KB, endpoint HTTPS, revisión de secretos y bundletool.

## Validación física que condiciona producción

Sin acciones críticas cubiertas por barras/teclado; cancelación usable; resultados útiles con fotos reales autorizadas; compartir solo seleccionadas; batería/temperatura aceptables. No prometer FPS o precisión física con medidas de emulador. Registrar usando PRUEBAS_USUARIO_FINAL y FORMULARIO_QA. Android puede quedar CONDITIONAL GO para pruebas internas si solo faltan esas pruebas externas. iOS tiene dictamen independiente.

## P1/P2, no bloqueos automáticos

P1: suavidad visual y velocidad inicial en hardware, ajustes menores de mensajes, cobertura adicional de versiones. P2: índice cifrado persistente, pausa durable y tiempos predictivos calibrados. No exigir persistencia para publicar si la sesión acotada cumple las pruebas. Un defecto de iOS exclusivo no convierte Android en NO GO.
