# UI y recuperación Android, entorno aislado

El entry point profile usa SearchController, PersonasApp y puente nativo reales con analítica deshabilitada. El paquete es `co.local.personas.qa.ui`; nunca instalar pruebas encima de Halladín ni usar un teléfono existente. Los controles de archivos solo existen en este entry point, nunca en lib/main.dart.

Compilar desde la raíz con Flutter SDK y dependencias previamente preparadas:

```sh
./flutter_app/android/gradlew -p flutter_app/android -I "$PWD/tools/android_ui_qa/isolated.init.gradle" :app:assembleProfile -Ptarget="$PWD/tools/android_ui_qa/probe.dart" -Ptarget-platform=android-arm64 --console=plain
```

Instalar APK profile únicamente en un emulador propio. Crear `cache/qa-ui` dentro de los datos de ese paquete: `0.jpg` hasta `count-1.jpg`, `reference.png`, opcional `reference2.png`, archivo `count` y marcador `ready`. Usar copias del corpus generado por PipelineReadinessTest, nunca fotos privadas. Restaurar propietario/permisos del paquete al copiar como root.

Escribir en `command`: search1/search2, person2, coldsearch, home/reference/albums/results. Cambiar el texto para ejecutar una nueva orden. albums inyecta metadatos para probar layout, no demuestra la consulta MediaStore; esa consulta tiene pruebas independientes.

scan-N.json mide tiempo de la app completa, /proc/self/io, memoria RSS y FrameTimings. Los percentiles son totalSpan de Flutter, no FPS de pantalla ni medidas físicas. Reiniciar proceso entre medidas frías; no comparar un APK diferente o corpus distinto como si fuese el mismo control.

Para muerte de proceso: iniciar coldsearch, esperar snapshot nativo active=true con eventos intermedios, force-stop de este paquete, escribir mode=recover y reabrir. recover.json debe mostrar busy=false, nativeActive=false, cancelled=true, processed parcial y referenceAvailable=false. No usar un cierre limpio para afirmar muerte del proceso. Conservar capturas con rostros solo en .tooling, fuera de Git.

Para el candidato oficial usar tools/flutter.sh build appbundle con el entry point predeterminado, sin init.gradle ni QA target; verificar package co.local.personas y ausencia de fixtures/probe mediante verify_internal_candidate.py.

En UI automation elegir el botón `Cerrar acciones`, no la barrera `Cerrar acciones de fotos`: la barrera abarca toda la pantalla y su centro puede coincidir con una acción del menú. ui.py desambigua nodos semánticos duplicados seleccionando el único clicable.

El dump elimina su XML anterior antes de obtener otro: un error de accesibilidad del AVD no puede reutilizar una jerarquía antigua como evidencia. Cuando ocurra, inspeccionar una captura nueva y registrar la limitación del entorno.
