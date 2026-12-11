# Porra DAM

Aplicación Flutter para jugar a una **porra de fútbol entre compañeros de clase**. El usuario entra con un alias, pronostica el marcador de los partidos de cada jornada, consulta los resultados oficiales con los puntos que ha ganado y ve su posición en una clasificación general.

> «Pronostica los partidos de cada jornada y compite con tu clase. ¿Quién acertará más?»

Los datos (equipos y partidos) se leen de archivos JSON locales incluidos en `assets/`. No hay backend ni persistencia: el alias, el código de grupo y los pronósticos viven en memoria mientras la app está abierta.

---

## Funcionalidades implementadas

### Bienvenida (`/bienvenida`)
- Formulario con dos campos: **alias** y **código del grupo**.
- El alias es obligatorio y debe tener al menos 2 caracteres (validado con `Form` + `TextFormField` y la función `validarAlias`).
- El código del grupo es opcional.
- Al pulsar **«Entrar en la porra»** se guarda el alias en `aliasProvider`, el código en `grupoProvider` y se navega a `/jornadas`.

### Navegación principal (shell común)
`PantallaPrincipal` envuelve todas las pantallas internas con:
- Imagen de fondo (`fondo_pantalla_hd.webp`) con un degradado oscuro encima.
- `AppBar` con el logotipo «Porra DAM» y una etiqueta con los **puntos totales** del usuario (`X pts`), que se actualiza sola.
- `BottomNavigationBar` con 5 pestañas: Jornada, Resultados, Clasificación, Equipos y Perfil.
- El botón de menú (☰) del `AppBar` es visual: su `onPressed` está vacío.

### Jornadas (`/jornadas`)
- Saludo personalizado: «Bienvenido, *alias* · Tu porra para esta temporada».
- Título «Jornada 1». Muestra **solo los partidos de esa jornada** (`_jornadaActual = 1`) de `assets/datos/partidos.json`. Cada tarjeta lleva la etiqueta «Partido 1», «Partido 2»… y debajo los escudos y nombres de los equipos.
- Selector de goles con botones **+ / −** para cada equipo (no baja de 0). Cada cambio guarda el pronóstico al momento en `pronosticosProvider`.
- Icono de papelera para **borrar** el pronóstico de un partido. Siempre ocupa su sitio, pero solo está activo (en rojo) si el partido tiene pronóstico.
- Botón **«Guardar pronósticos»**: rellena con `0 - 0` los partidos que aún no tienen pronóstico, muestra un `SnackBar` y cambia a verde con el texto «Pronósticos guardados». Si se modifica algún pronóstico después, el botón vuelve a su estado inicial.

### Resultados (`/resultados`)
- Muestra **solo los partidos ya jugados** (los que tienen `golesLocal` y `golesVisitante` en el JSON).
- Para cada partido: marcador oficial, el pronóstico del usuario («Tu porra: X - Y» o «Sin pronóstico») y los puntos obtenidos.
- Colores de los puntos: verde para el resultado exacto (8), azul para aciertos parciales y rojo si no ha sumado nada.
- Resumen final «Total partidos jugados» con el total de puntos (`+N pts`).

### Clasificación (`/clasificacion`)
- Tabla general con 9 rivales **de ejemplo fijos en el código** y el propio usuario («Tú · *alias*») con sus puntos reales.
- La lista se ordena por puntos de mayor a menor.
- Los tres primeros puestos tienen colores propios (oro, plata y bronce), el líder lleva un icono de trofeo y la fila del usuario aparece resaltada en verde.

### Equipos (`/equipos`)
- Lista de los clubes de `assets/datos/equipos.json` (10 equipos), cada uno con un `CircleAvatar` del **color del club** y sus **iniciales**, y su nombre.
- Muestra el número de equipos registrados.
- Incluye estados de carga (`CircularProgressIndicator`) y de error.

### Perfil (`/perfil`)
- Avatar con la inicial del alias, el alias y los puntos acumulados.
- Formulario con dos campos, **alias** y **código del grupo**, ya rellenos con los valores actuales.
- Botón **«Guardar cambios»**: valida el alias (mismas reglas que en Bienvenida), actualiza `aliasProvider` y `grupoProvider` y muestra el `SnackBar` «Perfil actualizado». El usuario se queda en Perfil y sus pronósticos se mantienen.

---

## Tecnologías y dependencias

| Elemento | Versión |
|---|---|
| Dart SDK (restricción en `pubspec.yaml`) | `^3.13.3` |
| Flutter (mínimo según `pubspec.lock`) | `>=3.47.0`, canal `stable` |

**Dependencias** (`pubspec.yaml` → versión resuelta en `pubspec.lock`):

| Paquete | Restricción | Resuelta | Uso |
|---|---|---|---|
| `flutter_riverpod` | `^3.0.0` | 3.5.0 | Gestión de estado (`Notifier`, `NotifierProvider`, `Provider`, `FutureProvider`) |
| `go_router` | `^18.0.0` | 18.1.4 | Navegación declarativa con `ShellRoute` y redirecciones |
| `cupertino_icons` | `^1.0.8` | 1.0.9 | Iconos estilo iOS |

**Dependencias de desarrollo:**

| Paquete | Restricción | Uso |
|---|---|---|
| `flutter_test` | SDK | Tests de widgets |
| `flutter_lints` | `^6.0.0` | Reglas de análisis estático (`analysis_options.yaml`) |

**Recursos declarados en `pubspec.yaml`:**
- Fuentes: **Boldonse** (títulos) y **HostGrotesk** (textos, normal e itálica).
- Imágenes: `assets/images/` y `assets/images/escudos/`.
- Datos: `assets/datos/`.

**Plataformas con carpeta generada:** `android/`, `ios/` y `web/`.

---

## Arquitectura y estructura del proyecto

El código está organizado **por funcionalidades** (*feature-first*): cada pantalla vive en su carpeta dentro de `lib/features/`, junto a sus modelos, su acceso a datos y sus providers.

```
lib/
├── main.dart                         # Punto de entrada: ProviderScope + PorraApp
├── app/
│   ├── app.dart                      # PorraApp: MaterialApp.router y tema (seed verde)
│   └── router.dart                   # routerProvider: GoRouter, rutas y redirect
└── features/
    ├── bienvenida/
    │   ├── pantalla_bienvenida.dart  # Formulario de alias y código de grupo
    │   └── providers/
    │       ├── alias_provider.dart   # AliasNotifier / aliasProvider + validarAlias()
    │       └── grupo_provider.dart   # GrupoNotifier / grupoProvider
    ├── principal/
    │   └── pantalla_principal.dart   # Shell: fondo, AppBar con puntos, BottomNavigationBar
    ├── jornada/
    │   ├── pantalla_jornadas.dart    # Pronósticos con selectores + / −
    │   ├── data/
    │   │   └── partidos_local.dart   # cargarPartidos() desde JSON
    │   ├── models/
    │   │   ├── partido.dart          # Modelo Partido (+ getter jugado)
    │   │   └── pronostico.dart       # Modelo Pronostico
    │   └── providers/
    │       └── pronosticos_provider.dart  # pronosticosProvider, partidosAsyncProvider, partidosJugadosProvider
    ├── resultados/
    │   └── pantalla_resultados.dart  # Resultados oficiales vs. pronósticos
    ├── clasificacion/
    │   ├── pantalla_clasificacion.dart
    │   ├── puntuacion.dart           # Función puntosDe(): reglas de puntuación
    │   └── providers/
    │       └── puntos_provider.dart  # puntosTotalesProvider
    ├── equipos/
    │   ├── pantalla_equipos.dart
    │   ├── data/
    │   │   └── equipos_local.dart    # cargarEquipos() desde JSON
    │   └── models/
    │       └── equipo.dart           # Modelo Equipo
    └── perfil/
        └── pantalla_perfil.dart      # Puntos y edición de alias y código de grupo

assets/
├── datos/
│   ├── equipos.json                  # 10 equipos (id, nombre, iniciales, color ARGB)
│   └── partidos.json                 # 7 partidos: 5 de la jornada 1 (jugados) y 2 de la jornada 2 (pendientes, no se muestran en Jornadas)
├── fonts/
│   ├── Boldonse-Regular.ttf
│   ├── HostGrotesk-VariableFont_wght.ttf
│   └── HostGrotesk-Italic-VariableFont_wght.ttf
└── images/
    ├── fondo_pantalla_hd.webp        # Fondo de la app
    └── escudos/                      # 20 escudos PNG (escudo_<equipo>.png)

test/
├── widget_test.dart                  # Arranque, redirección, Bienvenida, Jornadas y Perfil
└── puntuacion_test.dart              # Tests unitarios de puntosDe (0, 2, 4 y 8 puntos)
```

### Estado (Riverpod)

Toda la app se envuelve en un `ProviderScope` en `main.dart`. Los providers son:

| Provider | Tipo | Estado | Responsabilidad |
|---|---|---|---|
| `aliasProvider` | `NotifierProvider<AliasNotifier, String>` | `''` al inicio | Alias del usuario. `cambiar()` guarda el texto sin espacios al principio ni al final. |
| `grupoProvider` | `NotifierProvider<GrupoNotifier, String>` | `''` al inicio | Código del grupo. Funciona igual que `aliasProvider`. |
| `pronosticosProvider` | `NotifierProvider<PronosticosNotifier, Map<int, Pronostico>>` | `{}` al inicio | Pronósticos indexados por id de partido. `guardar()` añade o reemplaza y `borrar()` elimina. Siempre crea un mapa nuevo (inmutabilidad). |
| `partidosAsyncProvider` | `FutureProvider<List<Partido>>` | — | Carga los partidos del JSON. |
| `partidosJugadosProvider` | `Provider<List<Partido>>` | — | Filtra los partidos con `jugado == true`. Devuelve una lista vacía mientras carga o si hay error. |
| `puntosTotalesProvider` | `Provider<int>` | — | Suma `puntosDe()` de todos los partidos jugados que tienen pronóstico. |
| `routerProvider` | `Provider<GoRouter>` | — | Instancia del router, que necesita leer `aliasProvider`. |

Los puntos son **estado derivado**: al cambiar un pronóstico se recalculan solos en el `AppBar`, en Resultados, en Clasificación y en Perfil.

### Navegación (go_router)

- Ruta inicial: `/jornadas`.
- `/bienvenida` es una ruta independiente, fuera del shell.
- `ShellRoute` con `PantallaPrincipal` como contenedor de `/jornadas`, `/resultados`, `/clasificacion`, `/equipos` y `/perfil`.
- **Redirección por alias:**
  - Si no hay alias y no estás en `/bienvenida`, te lleva a `/bienvenida`.
  - Si ya hay alias y estás en `/bienvenida`, te lleva a `/jornadas`.
- La pestaña activa de la barra inferior se calcula comparando la ruta actual (`GoRouterState.of(context).uri.path`) con la lista de rutas.

### Datos (JSON locales)

- `cargarPartidos()` y `cargarEquipos()` leen los JSON con `rootBundle.loadString` y los convierten con `jsonDecode` + `fromJson`.
- `PantallaJornadas` y `PantallaEquipos` llaman a estas funciones en `initState` y pintan el resultado con `FutureBuilder`.
- Resultados y Clasificación obtienen los partidos a través de `partidosAsyncProvider`.
- Las rutas de los escudos están dentro del propio `partidos.json` (`escudoLocal` y `escudoVisitante`).

---

## Lógica de negocio destacada

### Modelos

**`Partido`** (`lib/features/jornada/models/partido.dart`)

| Campo | Tipo |
|---|---|
| `id`, `jornada` | `int` |
| `local`, `visitante` | `String` |
| `escudoLocal`, `escudoVisitante` | `String` (ruta del asset) |
| `golesLocal`, `golesVisitante` | `int?` (`null` = partido pendiente) |

Getter `jugado`: devuelve `true` cuando los dos marcadores son distintos de `null`.

**`Pronostico`** (`lib/features/jornada/models/pronostico.dart`): `partidoId`, `local` y `visitante` (todos `int`).

**`Equipo`** (`lib/features/equipos/models/equipo.dart`): `id`, `nombre`, `iniciales` y `color` (entero ARGB que se usa con `Color(e.color)`).

### Reglas de puntuación

Están en `puntosDe(Pronostico p, Partido r)`, dentro de `lib/features/clasificacion/puntuacion.dart`:

| Condición | Puntos |
|---|---|
| **Resultado exacto** (aciertas los goles de los dos equipos) | **8** (no se suma nada más) |
| Si no es exacto: aciertas el signo **1X2** (victoria local, empate o victoria visitante) | +2 |
| Si no es exacto: aciertas los goles del equipo local | +2 |
| Si no es exacto: aciertas los goles del equipo visitante | +2 |

El signo se compara con `(local - visitante).sign`. En la práctica, cada partido puede dar **0, 2, 4 u 8 puntos**. Por ejemplo, con un resultado real de 2-1:

| Pronóstico | Desglose | Puntos |
|---|---|---|
| 2-1 | Exacto | 8 |
| 3-1 | 1X2 + goles visitante | 4 |
| 1-0 | Solo 1X2 | 2 |
| 2-2 | Solo goles local | 2 |
| 0-3 | Nada | 0 |

La función solo se aplica a partidos jugados (usa `golesLocal!` y `golesVisitante!`). Los partidos sin pronóstico suman 0.

### Otros cálculos

- **Puntos totales**: suma de `puntosDe()` de todos los partidos jugados con pronóstico (`puntosTotalesProvider`).
- **Clasificación**: une los rivales fijos con el usuario y ordena con `sort((a, b) => b.puntos.compareTo(a.puntos))`. La posición es el índice + 1.
- **Guardar pronósticos**: los partidos sin pronóstico se guardan como `0 - 0`; los que ya tienen uno no se tocan.

---

## Instalación y ejecución

### Requisitos
- Flutter SDK en el canal `stable`, compatible con Dart `^3.13.3`.
- Un emulador o dispositivo Android o iOS, o un navegador (para web).

### Pasos

```bash
# 1. Clonar el repositorio y entrar en la carpeta
git clone <url-del-repositorio>
cd ui_estructura_espacios_flutter_nueva

# 2. Instalar las dependencias
flutter pub get

# 3. Ver los dispositivos disponibles
flutter devices

# 4. Ejecutar la aplicación
flutter run

# Ejecutarla en un dispositivo concreto, por ejemplo Chrome
flutter run -d chrome
```

### Análisis estático

```bash
flutter analyze
```

### Tests

```bash
flutter test
```

Hay 20 tests repartidos en dos archivos:

**`test/widget_test.dart`** (5 tests de widget). Montan la app real dentro de un `ProviderScope`:
- La app arranca y, como no hay alias, el router redirige a `PantallaBienvenida`.
- Si pulsas «Entrar en la porra» sin alias, aparece el error de validación y sigues en Bienvenida.
- Con un alias válido («Ana») navega a `PantallaJornadas`, muestra el saludo «Bienvenido, Ana · …» y guarda el código de grupo en `grupoProvider`.
- Jornadas solo muestra partidos de la jornada 1: el texto «Jornada 1» aparece una sola vez (el título) y no aparece ninguna etiqueta «Pronosticado».
- En Perfil se pueden cambiar el alias y el código de grupo, y sale el aviso «Perfil actualizado».

`rootBundle` guarda en caché los JSON que lee, y esa caché se compartiría entre tests y dejaría la carga colgada. Por eso los tests la vacían antes de cada uno con `setUp(() => rootBundle.clear())`.

**`test/puntuacion_test.dart`** (15 tests unitarios de `puntosDe`). Cubren todos los valores posibles (0, 2, 4 y 8) con tres resultados reales distintos:

| Resultado real | Casos cubiertos |
|---|---|
| 2-1 (gana el local) | 8 exacto · 4 (1X2 + goles del visitante) · 4 (1X2 + goles del local) · 2 solo 1X2 · 2 solo goles del local · 2 solo goles del visitante · 0 ningún acierto |
| 1-1 (empate) | 8 exacto · 2 acierta el empate con otro marcador · 2 falla el signo pero acierta los goles del local · 0 |
| 0-2 (gana el visitante) | 8 exacto · 4 (1X2 + goles del local) · 2 solo 1X2 · 0 pronostica victoria local |

Para ejecutar solo uno de los dos archivos:

```bash
flutter test test/puntuacion_test.dart
flutter test test/widget_test.dart
```
