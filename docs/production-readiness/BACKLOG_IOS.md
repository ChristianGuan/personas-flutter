# iOS — validación independiente de Android

Compilación completa final1.0.0+21 para simulador aprobada después de los últimos cambios compartidos de fase2 (phase2/ios-final-build.txt). PhotoStore/PhotoKit real probado en simulador creado exclusivamente para QA: cuatro imágenes sintéticas, límites inclusivo/exclusivo, vacío, retorno a álbum completo, PNG sin EXIF, corrupto rechazado y acceso denegado. Evidencia phase2/photokit-full.json y photokit-denied.json. No se usan fotos ni dispositivos existentes.

El primer harness no adoptaba UIScene, obligatorio en iOS27; era un error del ejecutable de prueba, no de Halladín (que ya tiene SceneDelegate). Se corrigió. El fixture Retina también se fijó a escala1; no se modificó la decodificación de producción para hacer pasar la prueba.

Pendientes para App Store: dispositivo real, acceso limitado con selección explícita, suspensión/bloqueo/llamada, restauración, protección de archivos y memoria del motor, precisión con fotos autorizadas, firma/archive/distribución y declaraciones de privacidad. Android puede lanzarse antes si sus propios criterios se cumplen. No anunciar iOS como listo por una compilación o un probe sintético.
