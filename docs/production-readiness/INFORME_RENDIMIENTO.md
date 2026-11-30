# Rendimiento

No hay tiempos nuevos end-to-end de reconocimiento ni medición de batería, temperatura, FPS o RAM máxima. No se utilizaron fotografías personales. El microbenchmark de pertenencia usa identificadores sintéticos; sus resultados no son aceleración global de Halladín.

Reproducir: `dart tools/benchmark_progress.dart`. Conservar JSONL en evidence/. Medir primera búsqueda, repetición, otra persona, fotos agregadas y rango de fechas con 100/500/1000/5000/10000/20000 fotos públicas o autorizadas. Mismo dispositivo y pipeline, alternar orden, al menos tres repeticiones, controlar estado térmico y caché del proveedor. Registrar tiempo total, primera coincidencia, fotos/s, cache hits/misses, máximo RAM, CPU y exactitud revisada. Definir objetivos después de obtener esa línea base.

Herramientas existentes: tools/benchmark_recognition.py (host, no Android), tools/android_scan_benchmark/README.md (harness nativo aislado). Nunca ejecutar modo álbum personal sin autorización explícita. No elevar resultados históricos del 29-10 a validación actual.

## Microbenchmark del controlador en este host

Mediana de cuatro muestras tras una de calentamiento. No incluye construcción de conjuntos, UI, decodificación ni reconocimiento. Para 100 fotos, el overhead de conjuntos supera al recorrido; la mejora se concentra en volúmenes grandes.

| Identificadores | Listas (ms) | Conjuntos (ms) |
|---:|---:|---:|
| 100 | 0.0405 | 0.0475 |
| 500 | 0.7035 | 0.0925 |
| 1000 | 2.6205 | 0.0620 |
| 5000 | 61.4090 | 0.1685 |
| 10000 | 247.3595 | 0.3510 |
| 20000 | 958.6790 | 0.8285 |

No convertir estas diferencias en un porcentaje de aceleración del reconocimiento. El coste de construir conjuntos se paga al preparar cada búsqueda; validar y deduplicar cada evento pasa de crecimiento cuadrático a lineal esperado en el total de fotos.
