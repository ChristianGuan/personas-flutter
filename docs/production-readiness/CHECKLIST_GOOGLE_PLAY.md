# Checklist Google Play

- [ ] Confirmar código disponible en todos los tracks de Play (20 es último conocido, no verificado).
- [ ] Cerrar P0 de rendimiento/regresión y validar upgrade 0.9.3.
- [ ] Establecer 1.0.0+N únicamente después de verificar N disponible.
- [ ] Mantener co.local.personas y certificado original.
- [ ] Revisar declaración de fotos/vídeos y Seguridad de los datos; política coherente.
- [ ] Confirmar Colombia, Argentina, Chile, Ecuador, México y Perú; gratuita.
- [ ] Validar edge-to-edge Android15/16, gestos, tres botones y teclado.
- [ ] Construir `./tools/flutter.sh build appbundle --release --dart-define=ANALYTICS_API_URL=https://halladin.cloud` con firma existente.
- [ ] bundletool validate, manifiesto, firma, ELF/ZIP 16KB, tamaño y SHA256; comprobar URL en binario sin imprimir secretos.
- [ ] Cargar manualmente a prueba interna y revisar informe previo al lanzamiento.
- [ ] Aprobar manualmente el lanzamiento; no hay publicación automática.

Fuentes oficiales consultadas 2026-11-30: [target SDK](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en), [16KB](https://developer.android.com/guide/practices/page-sizes), [Android16 edge-to-edge](https://developer.android.com/about/versions/16/behavior-changes-16), [Flutter edge-to-edge](https://docs.flutter.dev/release/breaking-changes/default-systemuimode-edge-to-edge). Configuración actual apunta API36; no usar opt-out para ocultar márgenes.

No hay AAB definitivo V1 generado por este bloque. Los artefactos históricos 0.9.x no son entregables V1.
