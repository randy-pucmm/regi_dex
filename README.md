# RegiDex · Enciclopedia Pokémon de todas las Épocas

Pokédex móvil para **Android e iOS** hecha con **Flutter**. Consume la API **GraphQL de PokéAPI** con una arquitectura **Offline-First + Online-Preferred**: la interfaz siempre se construye desde una base de datos local y la app la actualiza en segundo plano cuando hay servicio. Tiene temática de los Regis, trivia y un creador de equipos para **Pokémon Champions**.

> Proyecto final de **Desarrollo de Aplicaciones Móviles** · Pontificia Universidad Católica Madre y Maestra (PUCMM), Escuela de Ingeniería en Computación y Telecomunicaciones · Docente: Freddy Peña.

| Inicio | Catálogo | Detalle | Equipos | Trivia |
|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/assets/A01_inicio.png" width="170" alt="Pantalla de inicio"> | <img src="docs/assets/A02_catalogo.png" width="170" alt="Catálogo de Pokémon"> | <img src="docs/assets/A03_detalle.png" width="170" alt="Detalle de un Pokémon"> | <img src="docs/assets/A08_equipos.png" width="170" alt="Lista de equipos"> | <img src="docs/assets/A06_trivia_pregunta.png" width="170" alt="Pregunta de la trivia"> |

## 1. Descripción

RegiDex permite, con o sin conexión:

- Consultar los **1025 Pokémon** de la Pokédex Nacional: búsqueda por nombre o número (`pika`, `25`, `#025`) y filtros por tipo, generación, grupo huevo y habilidad, con orden por número, nombre o total base.
- Ver el **detalle** de cada uno: estadísticas, habilidades, resistencias y debilidades, evoluciones, movimientos (por juego y método), formas regionales, Mega y Gigamax, versión shiny y una **Pokémon Card** para compartir.
- Guardar **favoritos** y jugar una **trivia** de siluetas con ranking local y 6 logros.
- Armar **equipos de Pokémon Champions** (Singles y Dobles) con validación de Stat Points, sugerencias según el uso real y exportación en formato Showdown.

Lo propio de nuestra versión: un **LED** global que dice si hay red, si PokéAPI responde y de cuándo son los datos, y **seis temas** (Regirock, Regice, Registeel, Regigigas, Regieleki y Regidrago) en claro y oscuro. Está en español e inglés.

## 2. Requisitos de ejecución

| Herramienta | Versión |
|---|---|
| Flutter | Canal estable compatible con Dart `^3.13` (ver `pubspec.yaml`) |
| Android | SDK con API 24 (Android 7.0) o superior; emulador o dispositivo |
| iOS *(opcional)* | macOS con Xcode; iOS 13 o superior |
| Red | Solo para la primera sincronización; después es opcional |

## 3. Instalación

```bash
git clone git@github.com:randy-pucmm/regi_dex.git
cd regi_dex
flutter pub get
dart run build_runner build   # genera el código de Drift (los *.g.dart no se versionan)
flutter run
flutter test                  # más de 1600 pruebas, incluidas las reglas de capas
```

## 4. Tecnologías y justificación

| Paquete | Para qué | Por qué |
|---|---|---|
| `flutter_riverpod` | Estado e inyección | Providers sustituibles en pruebas; encaja con los streams de Drift (ADR-002). |
| `drift` + `drift_flutter` | Base local | SQL tipado, consultas reactivas, transacciones y migraciones (ADR-001). |
| `graphql` + `http` | Cliente GraphQL | Cliente Dart puro, sin caché normalizada: la fuente de verdad es Drift (ADR-003). |
| `connectivity_plus` | Eventos de red | Solo dispara el health-check contra PokéAPI (ADR-007). |
| `crypto` | Integridad | SHA-1 del `content_hash` de cada Pokémon (ADR-006). |
| `cached_network_image` + `flutter_cache_manager` | Imágenes | Caché de disco acotada; las imágenes no van a la BD (ADR-004). |
| `go_router` | Navegación | Rutas declarativas con una carcasa común. |
| `share_plus` | Compartir | Pokémon Card como imagen y equipos como texto. |
| `flutter_localizations` + `intl` | Idiomas | ARB es/en (ADR-011). |

Los modelos y estados están escritos a mano (sin `freezed`) y las estadísticas se dibujan con barras propias (sin `fl_chart`).

## 5. Arquitectura

Clean Architecture **por funcionalidades**: `presentation` → `domain` ← `data`. El dominio es Dart puro, la interfaz **solo observa la base local** y la red alimenta esa base a través del coordinador de sincronización. `test/architecture/layer_rules_test.dart` impone las reglas: `domain` no importa Flutter, Riverpod, Drift ni GraphQL, y `presentation` no importa GraphQL, Drift ni DTOs.

<p align="center"><img src="docs/diagrams/D03_arquitectura_capas.png" width="340" alt="Arquitectura por capas"></p>

## 6. Estructura del proyecto

```text
lib/
├── main.dart            # runApp(ProviderScope(RegiDexApp)); no espera a la red
├── app/                 # arranque, providers raíz, router, carcasa con el LED y disparadores de sync
├── core/
│   ├── network/         # cliente GraphQL, operaciones .graphql y traducción de errores a Failure
│   ├── database/        # Drift: tablas, DAOs y migraciones
│   ├── sync/            # SyncCoordinator (single-flight), ApiBudget (90/h) y BackoffPolicy
│   ├── connectivity/    # monitor con health-check e histéresis
│   ├── images/          # caché de imágenes en disco
│   └── error/           # jerarquía sellada de Failure
├── features/            # cada una con presentation / domain / data
│   ├── pokemon/         # catálogo, búsqueda, filtros y detalle
│   └── favorites · trivia · team_builder · settings · about
├── ui/                  # sistema de diseño Regi: tokens, temas, carcasa, LED, hojas y botones
└── l10n/                # app_es.arb · app_en.arb
test/                    # espejo de lib/, más test/architecture
drift_schemas/           # volcados del esquema de Drift (v1 a v7)
tools/                   # medición de rendimiento y utilidades (pull_db.ps1 baja la BD del teléfono)
```

## 7. Estrategia Offline-First

- **Lecturas:** la interfaz siempre lee de Drift; nunca de una respuesta de red.
- **Actualización:** si PokéAPI responde, la app baja datos, los valida y los guarda **en transacción**; la pantalla se entera porque observa la base.
- **Errores:** un fallo remoto nunca borra datos válidos.
- **Primera ejecución:** la app abre de inmediato y el catálogo llega por lotes en segundo plano (`main()` solo hace `runApp`).
- **Sin red:** todo lo descargado sigue disponible, también tras reiniciar. Sin datos, el catálogo muestra un estado vacío con «Reintentar» y la descarga arranca sola al volver la red.

## 8. GraphQL y paginación

- **Endpoint:** `https://graphql.pokeapi.co/v1beta2`; se cambia con `--dart-define=POKEAPI_ENDPOINT=<url>`.
- **Cliente:** sin caché, con timeout de conexión de 5 s y de respuesta de 10 s. Cada operación se registra en consola y los errores se traducen a `Failure`.
- **Operaciones** (`lib/core/network/operations/`): `GetReferenceData`, `GetPokemonPage`, `GetPokemonDetail`, `GetPokemonsByIds`, `SearchPokemonRemote` y `HealthCheck`.
- **Paginación:** `limit/offset` ordenada por `id`, en **lotes de 200**. El catálogo completo cuesta 6 llamadas y los datos de referencia, 1.
- **Límite de PokéAPI:** 100 llamadas por hora por IP. La app usa un presupuesto de **90** (ADR-005).

## 9. Estrategia de sincronización

| Aspecto | Decisión |
|---|---|
| Disparadores | Inicio, reconexión, abrir un detalle, cada 30 min y «Sincronizar ahora». |
| Concurrencia | *Single-flight* por recurso (`SyncCoordinator`). |
| Presupuesto | 90 llamadas por ventana móvil de 60 min, registradas en `api_call_log`. |
| Reintentos | Backoff exponencial con jitter: 2 s × 2ⁿ ±20 %, tope de 60 s y 5 intentos; ante un 429 espera el `Retry-After`. |
| Interrupciones | Cada lote es una transacción que mueve el cursor en `sync_metadata`; se reanuda desde el último lote confirmado. |
| Duplicados | Upsert por clave primaria: repetir la sincronización no duplica filas. |
| Datos alterados | `content_hash` SHA-1 por Pokémon y verificación por lotes contra PokéAPI (`IntegrityChecker`): **el remoto gana** y los datos del usuario no se tocan. |

Cada dato sigue este camino de PokéAPI a la pantalla: pedido con presupuesto → validado y mapeado en un isolate → guardado en una transacción → emitido por Drift → mostrado por la interfaz.

<p align="center"><img src="docs/diagrams/D06_secuencia_consulta.png" width="760" alt="Secuencia de consulta y recuperación"></p>

El detalle de un Pokémon se baja al abrirlo (una llamada, incluida la cadena evolutiva) si falta o tiene más de 3 días. Las imágenes viajan aparte, desde GitHub, y no gastan presupuesto.

## 10. Persistencia local

- **SQLite con Drift (v7, 30 tablas):** referencia, catálogo y detalle, favoritos, preferencias, trivia, equipos, caché de Champions y metadatos de sincronización (`sync_metadata`, `api_call_log`). Los esquemas están en `drift_schemas/` y las migraciones se prueban hasta la v7.
- **Datos del usuario separados:** favoritos, trivia, logros, equipos y preferencias no tienen clave foránea hacia el catálogo, así que ni la sincronización ni la restauración los tocan.
- **Índices** para búsqueda y filtros (por tipo, generación, grupo huevo, habilidad, nombre y total base), comprobados con `EXPLAIN QUERY PLAN` en las pruebas.
- **Imágenes fuera de la BD:** caché de archivos LRU de 150 MB y 1500 archivos. Los sprites de favoritos, de los seis Regis y de los objetos de los equipos guardados se **fijan** en una carpeta aparte y nunca se expulsan.

## 11. Gestión de conectividad

El estado se decide con un **health-check real contra PokéAPI**, no solo con la presencia de Wi-Fi o datos. La conectividad y la sincronización son dimensiones independientes, y el LED las combina con el origen y la fecha de los datos. Una histéresis de 1,5 s evita parpadeos.

<p align="center"><img src="docs/assets/MR01_pokedex_indicador.png" width="760" alt="El indicador en sus cuatro estados: en línea, sin conexión, servicio no disponible y sincronizando"></p>

Al tocar el LED baja un desplegable con el detalle y «Sincronizar ahora». Cada estado combina color, ojos animados, texto, icono y una etiqueta `Semantics`. Para probar la caída de la API con la red activa: **Ajustes → Depuración → Simular API caída** (solo en debug y profile) o `--dart-define=POKEAPI_ENDPOINT=https://graphql.pokeapi.co/__regidex_down__`.

## 12. Funcionalidades adicionales

- **Team Builder de Pokémon Champions:** datos de [Champions Battle Data](https://championsbattledata.com) en una caché propia de 24 h, así que funciona sin conexión. Cada miembro lleva habilidad, objeto, naturaleza y 4 movimientos; los Stat Points se limitan a 32 por estadística y 66 en total. Los equipos se importan y exportan en formato Pokémon Showdown. Un Pokémon de Champions se relaciona con PokéAPI por nombre normalizado; si no se puede relacionar, el equipo funciona igual con los datos de Champions.
- **Trivia:** 10 preguntas con 4 opciones y 15 s cada una; más puntos cuanto más rápido. Ranking top 10 y logros: Primera partida, Racha de 5, Partida perfecta, Experto Regi, Velocista y Maratón. Necesita al menos 20 Pokémon con imagen guardada.
- **Pokémon Card:** el botón de compartir genera una tarjeta con el tema activo y la envía como imagen; funciona sin conexión.
- **Accesibilidad:** etiquetas `Semantics`, contraste AA en los 12 temas, zonas táctiles de 48 dp y pantallas utilizables con el texto al 200 % (`accessibility_test.dart`). Revisado a mano con TalkBack.
- **Rendimiento:** medido el 30-nov-2026 en un OnePlus CPH2645 (Android 15, 90 Hz) con `flutter run --profile` y la sincronización activa (descargando el catálogo y los 1025 sprites). Con 90 Hz el presupuesto es de 11,1 ms por frame.

  | Escenario | Frames | UI (prom / p99 / máx) | Raster (prom / p99 / máx) | Sobre 11,1 ms |
  |---|---:|---|---|---:|
  | Desplazar el catálogo (52 s) | 4692 | 1,3 / 6,3 / 8,3 ms | 2,5 / 5,2 / 8,0 ms | **0** |
  | Inicio → Catálogo → detalle → Favoritos → Trivia → Equipos (36 s) | 3245 | 1,4 / 4,1 / 9,6 ms | 2,7 / 5,7 / 7,6 ms | **0** |

  Hallazgo corregido: la primera medición de la navegación tuvo un frame de 33,9 ms al abrir Equipos, porque `resolvePokeApiIds` leía decenas de miles de filas de Champions; ahora pide solo las pendientes. Los frames salen de los eventos `Flutter.Frame` de la VM, los mismos de DevTools (`tools/perf`; capturas en `docs/assets/P01` a `P05`). Con DevTools conectado aparecen frames de 30 a 44 ms cada 10 s que no están en la app, por eso las cifras se tomaron sin él.

## 13. Limitaciones conocidas

- **PokéAPI** permite 100 llamadas por hora por IP y se reinicia a diario a las 01:00 UTC (unos 2 minutos); la app lo muestra como «Servicio no disponible».
- **Champions Battle Data** es un servicio comunitario sin SLA y no publica la regulación: las reglas van empaquetadas y se revisan a mano. Su índice pesa unos 18 MB.
- La **búsqueda por nombre** usa el nombre en inglés y recorre la tabla completa (con 1025 filas no se nota).
- Los **efectos de habilidades** suelen estar solo en inglés en PokéAPI.
- Solo **orientación vertical** y temas Claro y Oscuro (no «según el sistema»). iOS requiere macOS con Xcode; la demostración principal es en Android.
- **No implementados:** filtro «Disponible en Champions», mapa de regiones, onboarding, análisis de cobertura de tipos del equipo y *pull-to-refresh*.

## Decisiones de arquitectura (ADR)

El texto completo de cada ADR (contexto, decisión, alternativas y consecuencias) está en el [documento de arquitectura](docs/Arquitectura_RegiDex.pdf).

| ADR | Decisión | Responsable |
|---|---|---|
| 001 | Drift (SQLite) como fuente de verdad observable | Randy |
| 002 | Riverpod para estado e inyección de dependencias | Rafael |
| 003 | Cliente `graphql` sin caché normalizada y DTOs propios | Randy |
| 004 | Imágenes fuera de la base de datos (caché LRU y favoritos fijados) | Rafael |
| 005 | Presupuesto de llamadas a PokéAPI (≤ 90/h) | Randy |
| 006 | Detección de alteraciones locales con hash de contenido | Randy |
| 007 | Monitor de conectividad con health-check e histéresis | Randy |
| 008 | Champions Battle Data como fuente secundaria | Randy |
| 009 | Sistema de diseño Regi sobre Material 3 | Rafael |
| 010 | Simulador de caída de API e inspector de BD | Rafael |
| 011 | Internacionalización con ARB (es/en) | Rafael |
| 012 | Barra inferior contextual con `ShellBarScope` | Randy |

## Documentación

| Documento | Contenido |
|---|---|
| [Especificación de Requisitos (SRS)](docs/SRS_RegiDex.pdf) | Alcance, requisitos, casos de uso, criterios de aceptación y trazabilidad. |
| [Documento de Arquitectura](docs/Arquitectura_RegiDex.pdf) | Offline-First, persistencia y sincronización, GraphQL, conectividad, diseño Regi, los 12 ADR y los 18 diagramas. |
| [Enunciado del proyecto](docs/project/) | Requisitos oficiales de la asignatura. |

## Equipo

| Integrante | Rol principal |
|---|---|
| **Randy A. Germosén** | Datos y sincronización: GraphQL, conectividad, sync, búsqueda y filtros, integridad y datos del Team Builder. |
| **Rafael J. Ramírez** | Persistencia e interfaz: Drift, kit UI Regi, catálogo, detalle, favoritos, trivia y UI del Team Builder. |

Ambos trabajamos en todas las capas y revisamos el código del otro mediante pull requests.

## Créditos y avisos

Las atribuciones de datos, sprites, iconos, tipografías y marcas también se muestran dentro de la app, en **Acerca de** (Inicio, arriba a la izquierda), junto con la fecha de los datos de Champions.

- **Datos de Pokémon:** [PokéAPI](https://pokeapi.co), su API GraphQL y su repositorio [PokeAPI/sprites](https://github.com/PokeAPI/sprites), de donde salen los sprites, el artwork oficial y los renders de Pokémon HOME.
- **Datos de batalla:** Battle data provided by [Pokémon Champions Battle Data](https://championsbattledata.com).
- **Iconos de los tipos:** «Pokémon Type SVG Icons», de [**duiker101**](https://github.com/duiker101) (GitHub). Los SVG originales están en `assets/icons/source/` y `tools/render_type_icons.py` genera las versiones clara y oscura de `assets/icons/types/`.
- **Tipografías:** [Chakra Petch](https://github.com/m4rc1e/Chakra-Petch) (© 2018 The Chakra Petch Project Authors) y [Figtree](https://github.com/erikdkennedy/figtree) (© 2022 The Figtree Project Authors), ambas con licencia SIL Open Font License 1.1 (`assets/fonts/`).
- **Código abierto:** Flutter, Riverpod, Drift, `graphql`, `go_router` y los demás paquetes de `pubspec.yaml`, con sus respectivas licencias.
- **Docente:** Freddy Peña, PUCMM.
- Pokémon, sus nombres e imágenes, y los Regis son marcas de Nintendo, Game Freak y Creatures Inc. RegiDex es un proyecto académico sin fines de lucro, no afiliado ni respaldado por ellos.
