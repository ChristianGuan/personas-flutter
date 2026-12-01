# Rendimiento medido — Fase2

Pipeline real ContentPhotos→decode→YuNet→SFace→comparación, caché y BatchPhotoSearch. Dispositivo: emulador Android16 ARM64/16KB, heap192MiB, presupuesto adaptativo32MiB. Corpus único transformado de400originales AT&T, mezcla128×160/320×240/720×960 y fondos/banners únicos; generación fuera del cronómetro. No representa20k fotos independientes de alta resolución. Corpus y modelos identificados en dataset-provenance/native-accuracy; no fotos de usuarios ni rostros en Git.

| Fotos | A fría legacy/adaptativa(s) | B repetida legacy/adaptativa(s) | C otra persona adaptativa(s) | D +10% adaptativa(s) | E subset adaptativa(s) | F nuevo proceso adaptativa(s) |
|---|---|---|---|---|---|---|
|100|1.596/1.642|0.039/0.037|0.034|0.196|0.005|1.581|
|500|7.921/7.848|0.202/0.206|0.191|0.968|0.016|7.845|
|1000|16.798/16.067|0.341/0.365|0.337|1.941|0.028|15.689|
|5000|83.098/78.907|78.707/1.373|1.317|9.030|0.110|173.479|
|10000|157.120/202.242|248.204/3.942|3.006|24.684|0.248|162.597|
|20000|389.083/319.066|326.307/7.626|7.302|40.730|0.683|454.182|

72escenarios medidos,36pares con digest de decisiones idéntico y0errores. B/C100%hits y0expulsiones adaptativas en todos los tamaños. D infiere solo las fotos agregadas; E es subset determinista (consulta de fechas real validada aparte). F es proceso nuevo y caché fría, con archivos ya existentes: no vacía caché de disco/OS ni incluye preparación del modelo/referencia. CPU/PSS/lectura/decode/detección/embeddings/comparación/inferencias/primer match y mainLooper por escenario en JSON y CSV, no extrapolados.

Cuello de botella frío: embeddings, después detección. Thrashing original reejecutaba esas operaciones en B/C grandes. Referencia1 no produce matches en carga transformada: firstMatchMs=null es un resultado correcto; C/ref2 sí produce matches y mide primera coincidencia. No presentar ese cero como evaluación de precisión. Regresión facial usa originales autorizados separados.

Memoria PSS muestreada adaptativa144634–248879KiB; intervalo250ms, no máximo exacto ni solo caché. Reservas20k29,952,000B y22k32,947,200B dentro32MiB. La RAM no es ilimitada: álbumes con más rostros o heaps menores expulsan. El host compilaba/ejecutaba otras pruebas; los tiempos fríos y F varían y no demuestran mejora inicial consistente. Native mainLooper delay no mide Flutter FPS.

## App Flutter completa,5000 fotos

| Medida | Antes | Después |
|---|---|---|
| Primera búsqueda |257538ms|254144ms|
| Repetición |18657ms|6900ms|
| Bytes escritos repetición |185028608|7270400|
| RSS máxima del proceso |420519936B|433405952B|
| FrameTimings totalSpan p95 repetición |120.653ms|85.097ms|

Medidas profile de paquete independiente con interfaz/controller/motor reales y analítica desactivada, mismo corpus. La inferencia caliente nativa era rápida; serializar cada25eventos y recorrer pendientes vacíos añadía coste. El gate conserva inicio/final, limita checkpoints intermedios a1/segundo y1en vuelo. No mejora mucho las escrituras frías porque la búsqueda fría dura minutos. Los frames siguen lentos en emulador bajo carga; esto NO acredita60FPS ni aceptación física. QA de gama media/batería/temperatura es condición de producción. El tiempo de pantalla completo no equivale al benchmark aislado nativo.

Reproducir: tools/android_scan_benchmark/run.py para construir; readiness.py con --device emulator-* --profile legacy/adaptive; summarize.py valida pares. APK legacy congelado y hashes en baseline-harness.json; para repetir baseline usar commit anterior o APK preservado, no cambiar solo la etiqueta. tools/android_ui_qa contiene probe/control de app completa. [ADR014](../decisions/014-cache-adaptativa-v1.md).
