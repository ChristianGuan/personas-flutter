> Registro de fase1. El estado vigente, las mediciones y el candidato firmado están en [INFORME_FINAL_PRODUCCION](INFORME_FINAL_PRODUCCION.md), [INFORME_RENDIMIENTO](INFORME_RENDIMIENTO.md) y [ADR014](../decisions/014-cache-adaptativa-v1.md). Los pendientes históricos se sustituyen por esos documentos.

# Optimización

Se conserva YuNet/SFace y el pipeline de dos vistas, umbrales y dimensión de análisis existentes. No hay evidencia nueva para alterar precisión. BatchPhotoSearch ya limita lecturas/bitmaps y usa un consumidor nativo. No se añaden isolates al invocar recursos que pertenecen al worker nativo.

Cambio: validación de pertenencia de una foto y deduplicación mediante HashSet en SearchController. Sustituye dos recorridos lineales por evento. Conserva orden de reviews, feedback, resultados parciales y rechazo de eventos ajenos. El microbenchmark tools/benchmark_progress.dart mide únicamente esta operación en host, sin UI ni reconocimiento.

Segmentación: consultas de metadatos previas a la lectura de imágenes. Android usa DATE_TAKEN con fallback DATE_ADDED; iOS usa creationDate. Rangos semiabiertos [inicio, fin), fechas locales convertidas a epoch. En iOS fotos sin creationDate no entran en rangos; álbum completo las conserva. No se cargan bitmaps para segmentar. Se materializan identificadores; paginación de identificadores aún pendiente.

Precisión: revisar fotos oscuras, grupales, antiguas, ocluidas y cambios físicos; resultados son sugerencias revisables. No se ejecutó un nuevo estudio comparativo del modelo ni se promete una tasa de aciertos.
