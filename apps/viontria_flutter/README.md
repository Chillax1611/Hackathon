# VIONTRIA — Flutter, versión visual fiel al prototipo original

Proyecto Flutter dirigido a **Android y web**. Se reconstruyó la interfaz a partir
del prototipo VIONTRIA original desarrollado en React: menú lateral verde
petróleo (`#10363C`), superficies claras, menta (`#18AE91`), botones y pastillas
ilustradas, tarjetas con estadísticas, protagonista Vi, gráficos y diálogos.

## Inicio rápido en Windows

**Requisitos:** Flutter instalado y visible desde PowerShell (`flutter doctor`),
Chrome y Android Studio/SDK si quieres ejecutar en Android.

1. Descomprime el ZIP en una carpeta nueva, por ejemplo `VIONTRIA_FLUTTER`.
2. Abre la carpeta `viontria_flutter_inicio`.
3. Ejecuta **`INICIAR_VIONTRIA.bat`**. El archivo completa los archivos
   de Android/web con la versión instalada de Flutter, instala dependencias,
   comprueba el código y abre la app en Chrome.

Para ejecutar pruebas adicionales, usa **`VERIFICAR_VIONTRIA.bat`**.

Si prefieres PowerShell, dentro de la carpeta que contiene `pubspec.yaml`:

```powershell
flutter create --platforms=android,web --project-name=viontria --no-overwrite .
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

**Importante:** las carpetas `android/` y `web/` incluyen personalizaciones de
marca y permisos. La primera orden de Flutter genera los demás archivos de
plataforma específicos de tu versión del SDK **sin sobrescribir** los archivos
personalizados. No elimines el `AndroidManifest.xml` incluido.

Para Android, después de confirmar el resultado de `flutter doctor`, conecta
un teléfono o emulador y ejecuta `flutter devices`, seguido de
`flutter run -d ID_DISPOSITIVO`.

## Secciones y funcionalidad

| Sección | Interactividad |
| --- | --- |
| Inicio | Tarjetas de seguimiento, hero de Vi, accesos, indicadores que cambian. |
| Mi pastillero | Semana ilustrada, tomas autodeclaradas, deshacer, reportar dificultades, añadir ejemplos temporales. |
| Mi progreso | Gráfico semanal ficticio + sesión actual, anillo animado, barreras. |
| Historial médico | Antecedentes ficticios, línea de tiempo, filtros y detalles expandibles. |
| Asistente Vi | Chat libre simulado mediante reglas, sugerencias y dictado opcional. |
| Red de apoyo | Autorización familiar *simulada* y revocable en la sesión. |
| Medicamentos | Formulario demostrativo de búsqueda, sin datos de inventario reales. |

La vista web grande muestra **siete accesos** en el menú lateral. En teléfonos,
la barra inferior incluye Inicio, Pastillero, Progreso, Historial y Más; en
**Más** están Vi, Red de apoyo y Medicamentos. Esta adaptación evita comprimir
siete iconos en la pantalla de un teléfono.

El botón de configuración en el encabezado permite reducir el movimiento de Vi
y las transiciones internas. Flutter también respeta la preferencia de
movimiento reducido del sistema para la mascota.

## Advertencias y privacidad

- Es un **prototipo educativo sin valor clínico** y con **datos ficticios**.
- **No ingreses datos de pacientes reales**. No hay autenticación, perfiles,
  respaldo, base de datos ni controles de acceso al servidor.
- Los registros de dosis son *autodeclaraciones*, no verificaciones de ingesta.
- Vi no diagnostica, prescribe ni ajusta dosis, y sus respuestas son reglas
  locales. Una urgencia siempre debe atenderse por servicios sanitarios.
- El dictado usa las capacidades de reconocimiento de voz del dispositivo o
  navegador; algunos proveedores pueden procesar audio remotamente. Al pulsar
  micrófono se solicita permiso según la plataforma. No dictes información real.
- La búsqueda de medicamentos no comunica existencias ni ubicaciones reales.
- Todo lo agregado o modificado se pierde al reiniciar la app.

## Estructura

```text
viontria_flutter_inicio/
  lib/
    app/                  Tema exacto y navegación adaptable
    domain/               Estado y registros 100% ficticios
    features/             Las siete pantallas
    widgets/              Tarjetas, botones, Vi e ilustraciones
    main.dart
  test/                    Pruebas de lógica y navegación
  android/app/src/main/AndroidManifest.xml
  web/index.html
  web/manifest.json
  INICIAR_VIONTRIA.bat
  VERIFICAR_VIONTRIA.bat
  pubspec.yaml
```

## Límites de esta entrega

La solución recupera la experiencia visual y gran parte de la funcionalidad del
prototipo web original usando **widgets nativos de Flutter**; no embebe la web
ni utiliza WebView. Por diferencias entre motores de renderizado, fuentes y
tamaños de pantalla, no se garantiza igualdad píxel por píxel.

No se ha podido compilar Flutter dentro del entorno donde se preparó este ZIP,
porque allí no está instalado el SDK. La comprobación definitiva es ejecutar
los comandos `flutter analyze`, `flutter test` y las vistas Android y Chrome en
tu equipo. Compararemos capturas para realizar ajustes finos del diseño.
