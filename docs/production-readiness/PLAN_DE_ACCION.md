# Plan de acción

| Prioridad | Trabajo | Criterio de salida |
|---|---|---|
| P0 | Preservar Git y medir línea base | Ramas independientes; resultados registrados |
| P0 | Corregir coste de progreso y añadir segmentación | Regresión Flutter y compilación nativa |
| P0 | Validar caché existente y decidir índice durable | Medir reutilización con >1024 fotos; diseño cifrado validado antes de persistir biometría |
| P0 | Estabilidad, privacidad, cancelación y métricas offline | Pruebas de controlador, permisos y transporte; integración PostgreSQL aislada |
| P0 | Benchmark end-to-end y regresión 0.9.3 | Muestras autorizadas, Android/iOS, memoria y precisión comparadas |
| P1 | Edge-to-edge y accesibilidad | Android 15/16, gestos/3 botones/teclado/texto grande |
| P1 | Backend y mantenimiento | Compilar, tests HTTP/SQL, retención y borrado sin producción |
| P0 | Candidato 1.0.0 | Sin P0 abiertos, código libre en Play, firma original, validación 16KB |
| P2 | Extensiones de monetización | Documentar solamente, sin SDK nuevos |

La segmentación precede al índice persistente para reducir trabajo sin introducir almacenamiento biométrico de riesgo. No cambiar umbrales, modelo ni configuración de firma. No generar candidato definitivo mientras falten P0.
