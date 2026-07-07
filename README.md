# Rutas

App personal de Android (Flutter) para registrar y predecir llegadas de autobús en la parada de casa — Barreal y Santa Elena.

Registra corridas con un toque, consulta la próxima estimada con confianza, revisa el historial, explora patrones semanales y comparte predicciones por WhatsApp. Todo funciona offline con SQLite local.

---

## Características

| Función | Descripción |
|--------|-------------|
| **Registro rápido** | Botones Barreal / Santa Elena en Home. Guarda la hora con offset de −30 s |
| **Predicción local** | Estimación de próxima corrida, margen, % de confianza y countdown |
| **Historial** | Lista con swipe para eliminar, mantener presionado para selección múltiple y editar |
| **Formulario manual** | Crear/editar corridas con atajos (ahora, hace 5/15 min, ayer) |
| **Mapa de calor** | Grilla 7×15 (días × horas 6:00–20:00) con filtro por ruta |
| **WhatsApp** | Compartir predicción desde la tarjeta principal |
| **Widgets Android** | Widget de próxima corrida y botones de registro en pantalla de inicio |
| **Seed inicial** | ~40 registros históricos cargados solo en el primer arranque |

---

## Stack técnico

| Capa | Tecnología |
|------|------------|
| UI | Flutter 3.11+, Material 3, Google Fonts (DM Sans / DM Mono), Phosphor Icons |
| Estado | Riverpod |
| Navegación | go_router con transiciones fade + slide |
| Base de datos | Drift 2.28.2 + SQLite (`sqlite3_flutter_libs`) |
| Otros | `intl` (es), `url_launcher`, `home_widget`, `flutter_svg`, `uuid`, `shared_preferences` |

> **Nota:** Drift está fijado en `2.28.2` por compatibilidad con Flutter 3.41 / Dart 3.11. Versiones más nuevas de `drift_dev` pueden fallar con `meta 1.17.0`.

---

## Paleta de colores

| Token | Hex | Uso |
|-------|-----|-----|
| Acento | `#09E294` | Confianza, calendario, filtro "Ambas", highlights |
| Barreal | `#7DD958` | Ruta verde |
| Santa Elena | `#39B5FF` | Ruta azul |
| Canvas | `#FBFBFA` | Fondo de la app |
| Texto | `#2F3437` | Texto principal |

Assets de marca: `assets/bus_icon.svg` (icono estático) y `assets/Bus.svg` (ilustración animada).

---

## Estructura del proyecto

```
lib/
├── main.dart                 # Entry point, locale es, ProviderScope
├── app.dart                  # Rutas, splash, MaterialApp.router
├── core/
│   ├── constants.dart        # Colores, rutas, offsets
│   ├── theme.dart            # ThemeData minimalista
│   └── page_transitions.dart
├── data/
│   ├── database/             # Drift: tablas, DAO, app_database.g.dart
│   ├── repositories/         # CorridaRepository (CRUD + botón)
│   ├── seed/                 # Carga de corridas.json en primer run
│   └── services/             # home_widget_service
├── domain/
│   ├── models/               # Corrida, Ruta, Prediccion, FuenteRegistro
│   └── services/             # PredictionService, WhatsappService
└── presentation/
    ├── providers/            # Riverpod
    ├── screens/              # Home, Historial, Gráfica, Form, Splash
    └── widgets/              # Cards, heatmap, botones, microinteracciones

assets/
├── seed/corridas.json        # Datos históricos iniciales
├── bus_icon.svg
└── Bus.svg

android/
└── app/src/main/kotlin/.../widgets/   # Widgets nativos Android
```

---

## Cómo funciona la predicción

`PredictionService` (v2) usa un modelo híbrido on-device con solo datos locales:

1. Filtra corridas de los últimos **90 días** por ruta (Barreal y Santa Elena por separado).
2. Agrupa en **buckets** según el día:
   - **Lunes–viernes**: `(día, bloque horario)` → fallback a día laboral
   - **Fin de semana**: bloque horario → fallback a todo el fin de semana
3. **Predictor A — hora típica**: mediana ponderada del minuto del día (peso por fuente y recencia).
4. **Predictor B — intervalo**: gap desde la última pasada; prioriza intervalos **estables del mismo día**.
5. **Fusión**: combina ambos candidatos según contexto (si hubo corrida hoy, pesa más el intervalo).
6. **Pesos por fuente**: botón `1.0`, manual `0.7`, referido `0.4`. Con ≥2 botones en el bucket, la hora típica usa solo esos registros.
7. **Confianza y margen**: más altos entre semana y con intervalo estable; más amplios en fin de semana.

Bloques horarios: mañana 6–11, mediodía 11–14, tarde 14–18, noche 18–22.

La predicción global (`proximaCorridaProvider`) devuelve la más cercana entre Barreal y Santa Elena.

Módulos en `lib/domain/services/prediction/`.

---

## Modelo de datos

Tabla `corridas` (Drift):

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `id` | TEXT | UUID |
| `ruta` | TEXT | `barreal` \| `santa_elena` |
| `fecha` | TEXT | `yyyy-MM-dd` |
| `hora_registrada` | TEXT | Hora real estimada del paso |
| `hora_boton` | TEXT? | Hora del tap (solo registro por botón) |
| `dia_semana` | INT | 1 = lunes … 7 = domingo |
| `fuente` | TEXT | `boton` \| `manual` \| `referido` |
| `creado_en` / `editado_en` | TEXT | ISO 8601 |

El botón de registro guarda `hora_registrada = now − 30 s` (`offsetRegistroBoton` en `constants.dart`).

---

## Requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.11+ (Dart 3.11+)
- Android SDK (minSdk 21)
- Dispositivo o emulador Android para pruebas completas (widgets, WhatsApp)

---

## Instalación y ejecución

```bash
# Clonar e instalar dependencias
git clone <url-del-repo>
cd Rutas
flutter pub get

# Generar código Drift (si modificas tablas o queries)
dart run build_runner build --delete-conflicting-outputs

# Ejecutar en dispositivo
flutter run

# Análisis y tests
flutter analyze
flutter test

# APK debug
flutter build apk --debug
```

### Primera ejecución y seed

Si la base de datos está vacía y no se ha aplicado el seed antes, la app carga `assets/seed/corridas.json` automáticamente.

Para volver a cargar el seed:

1. Borrar datos de la app en Android (**Ajustes → Apps → Rutas → Borrar datos**), o
2. Desinstalar y reinstalar.

---

## Pantallas y navegación

| Ruta | Pantalla |
|------|----------|
| `/` | Home — predicción, botones, enlaces |
| `/historial` | Lista / heatmap, FAB `+`, swipe eliminar |
| `/historial/nueva` | Formulario nueva corrida |
| `/historial/:id/editar` | Editar corrida existente |
| `/grafica` | Patrón semanal con filtro de ruta |

Las barras superiores no muestran título; solo flecha atrás donde aplica. Hay splash animado al abrir.

---

## Widgets Android

En `android/.../widgets/`:

- **RutasWidgetProvider** — muestra próxima predicción
- **RutasButtonsWidgetProvider** — botones Barreal / Santa Elena
- **WidgetButtonReceiver** — recibe taps (abre la app con intent)

> Los botones del widget abren la app; el registro en background directo a SQLite no está implementado aún.

---

## Desarrollo

### Regenerar Drift

Tras cambiar `tables.dart` o queries en `app_database.dart`:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### Añadir corridas al seed

Editar `assets/seed/corridas.json`. Formato por registro:

```json
{
  "ruta": "barreal",
  "fecha": "2026-03-15",
  "hora_registrada": "07:42:00",
  "fuente": "manual"
}
```

### Locale español

`main.dart` llama a `initializeDateFormatting('es')` antes de `runApp`. Sin esto, `DateFormat(..., 'es')` lanza `LocaleDataException`.

---

## Qué no se versiona (.gitignore)

El `.gitignore` excluye artefactos generados y archivos locales:

- `build/`, `.dart_tool/`, `.flutter-plugins*`
- Carpetas IDE (`.idea/`, `*.iml`)
- Herramientas locales (`.cursor/`, `.agents/`, `skills-lock.json`)
- Android: `.gradle/`, `local.properties`, APK/AAB, keystores
- iOS/macOS/Linux/Windows ephemeral (por si se añaden plataformas)
- Secretos: `.env`, `key.properties`, `*.jks`

**Sí se versiona:** código fuente, `pubspec.yaml`, `pubspec.lock`, `app_database.g.dart`, assets, configuración Android/iOS base.

---

## Limitaciones conocidas

- Predicción v1: heurística simple, no ML ni datos en tiempo real del transporte.
- Widgets: registro por botón requiere abrir la app.
- Solo Android está configurado y probado; iOS existe como carpeta Flutter por defecto pero no es el foco.

---

## Licencia

Proyecto personal. Uso privado.

