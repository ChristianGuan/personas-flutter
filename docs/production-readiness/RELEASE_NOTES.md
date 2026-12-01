# Halladín1.0.0+21 — candidato interno

NO APROBADO PARA PRODUCCIÓN. Paquete co.local.personas, clave existente, target36, distribución prevista gratuita. No se ha subido ni publicado.

- Filtros por días, meses, año y rango con conteos nativos y alternativa de selección individual.
- Progreso real, cancelación y recuperación de resultados parciales tras interrupción.
- Caché Android de sesión adaptativa, acotada por memoria y con aliases coherentes; reduce el reprocesamiento en búsquedas repetidas sin persistir embeddings.
- Checkpoints intermedios coalescidos para evitar colas de escrituras y coste excesivo con miles de fotos.
- Configuración edge-to-edge explícita, sin depender de colores de barras ignorados por Android15/16.
- Modelo, umbrales y pipeline facial conservados; fotos y representaciones faciales permanecen locales.

Ver INFORME_FINAL_PRODUCCION, GUIA_PLAY_CONSOLE y PRUEBAS_USUARIO_FINAL. Rendimiento/precisión/temperatura en fotos y teléfonos reales condicionan la publicación. Las medidas del emulador no son una promesa de velocidad física.
