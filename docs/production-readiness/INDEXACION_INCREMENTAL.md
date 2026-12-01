# Indexación incremental V1

Decisión vigente: [ADR014](../decisions/014-cache-adaptativa-v1.md), caché Android de sesión adaptativa y acotada; no índice facial persistente. Sustituye el límite fijo1024, cuyo thrashing se confirmó hasta20k. B/C reutilizan100%de entradas en todos los conjuntos medidos; archivos nuevos se infieren y filtros reutilizan residentes. Reiniciar proceso produce cache fría deliberadamente.

Presupuesto min(32MiB,heap/6), baja memoria min(8MiB,heap/16), contabilidad768B/foto+768B/rostro y aliases coherentes con expulsión. No todos los álbumes o dispositivos caben: muchos rostros/heap pequeño pueden producir expulsiones. No persistir embeddings sin cifrar. iOS mantiene caché actual y backlog separado.

Resultados reproducibles en evidence/phase2/pipeline-comparison.{json,csv}; detalles, alternativas y límites en ADR014 e INFORME_RENDIMIENTO. Índice cifrado/híbrido es P2 salvo evidencia física que cambie la aceptación V1.
