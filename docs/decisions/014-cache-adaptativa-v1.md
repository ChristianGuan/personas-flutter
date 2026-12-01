# ADR014: caché de sesión adaptativa para Android V1

Estado: aceptada para candidato interno, sujeta a QA física. Fecha:2026-11-30.

## Evidencia

La LRU original limitada a1024 entradas conservaba0 hits al repetir5000–20000 archivos en orden: cada inserción expulsaba el siguiente archivo necesario. En5000, B tardó78.707s frente a83.098s de A;20k B326.307s. No era un cuello de botella de comparación: detección y embeddings se repetían. Evidence phase2/pipeline-comparison y72 escenarios medidos con corpus de carga único transformado; no20k fotos reales independientes. Los digests agregados de decisiones coinciden en los36 pares. F usa proceso nuevo: la caché deliberadamente no sobrevive.

## Alternativas

| Opción | Rendimiento/memoria/almacenamiento | Privacidad y riesgo | Android/iOS y esfuerzo |
|---|---|---|---|
| A: sesión adaptativa | Hits en conjuntos que caben; presupuesto RAM fijo, cero almacenamiento facial nuevo; reinicio frío | No nueva persistencia biométrica; invalidación/aliases verificables; riesgo acotado | Cambio Android; iOS conserva implementación y regresión compartida; menor esfuerzo |
| B: índice persistente | Reutiliza entre procesos, disco proporcional a rostros; aún requiere caché y lecturas | Exige cifrado/llaves, invalidación por modelo/contenido/permisos, cuota, borrado y exclusión backups | Implementación y migración en ambas plataformas; mayor riesgo antes de V1 |
| C: híbrida | Hits RAM más continuidad de disco; RAM acotada y más almacenamiento | Todas las obligaciones de B más coherencia entre niveles | Mayor complejidad y pruebas de consistencia |

Seleccionamos A. En20k B7.626s frente a A319.066s, con20000hits y0expulsiones;5k B1.373s frente a A78.907s. Todos los tamaños probados cumplen>=99%hits B/C y reducción>=90%B/A. PSS muestreada de escenarios adaptativos144634–248879KiB; no es máximo físico exacto ni memoria exclusiva de caché. Una primera pasada y F siguen costosas: no se promete aceleración inicial por caché.

## Presupuesto y coherencia

Presupuesto min(32MiB,heap/6); dispositivos lowRAM o lowMemory al crear motor: min(8MiB,heap/16). Reserva conservadora768B por foto más768B por rostro incluyendo embeddings futuros, claves/contenedores/aliases. Es contabilidad para limitar crecimiento, no profiler exacto. También limita entradas a presupuesto/768, incluyendo fotos sin rostros. LRU expulsa hasta ambas cuotas; aliases e hints se retiran en O(1) al expulsar. Reserva máxima observada20k29,952,000B y22k32,947,200B bajo32MiB. Álbumes con muchos rostros o heap pequeño caben menos: el límite no garantiza hits universales ni elimina todo thrashing posible. No se guardan bitmaps ni embeddings en disco.

Claves de contenido/pipeline y hashes codificados validan identidad: URI modificada no reutiliza decisiones antiguas. Nuevas personas calculan comparación y completan embeddings que faltan por early exit, sin cambiar modelo, umbrales, vistas ni resolución. Cambiar álbum reutiliza contenido residente; borrar sesión elimina caché/aliases. Un archivo ya borrado no entrega resultado por hint sin lectura. Fallos individuales se reportan, no inventan ausencia de coincidencia.

## App completa y recuperación

Con cache caliente el coste adicional pasó a UI/persistencia:5000 fotos producían185MB escritos por búsqueda al serializar cada25 eventos. Coalescer a máximo1checkpoint/segundo y1en vuelo, manteniendo inicio y final, redujo la repetición real profile de18.657a6.900s y escrituras185028608a7270400B. La pasada fría sigue generando checkpoints durante minutos; no se afirma90%menos escrituras en frío. Se evita recorrer pendientes cuando la selección está vacía. Muerte real del proceso recuperó400/5000resultados, inactivo y referencia caducada. Snapshots intermedios pueden perder progreso desde el último checkpoint; nunca se presentan como búsqueda completa.

## Consecuencias y seguimiento

P2: índice cifrado persistente solo si QA física demuestra que reinicio frío o capacidad RAM impiden una experiencia aceptable. Requerir ADR de llaves/backup/invalidation/model version/quota/deletion antes de construirlo. No enviar imágenes ni vectores al backend. La precisión real en grupos/edades/oclusiones y el rendimiento térmico quedan en pruebas del propietario; no se ajustan umbrales con la carga sintética.
