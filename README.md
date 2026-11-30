# RegiDex · Enciclopedia Pokémon de todas las Épocas

Pokédex móvil para **Android e iOS** construida con **Flutter**, que consume la API **GraphQL de PokéAPI** con una arquitectura **Offline-First + Online-Preferred**. Tiene temática de los Regis, interfaz de Pokédex moderna, trivia y un creador de equipos para **Pokémon Champions**.

> Proyecto final de **Desarrollo de Aplicaciones Móviles**: Pontificia Universidad Católica Madre y Maestra (PUCMM), Escuela de Ingeniería en Computación y Telecomunicaciones. Docente: Freddy Peña.

## Integrantes

| Integrante | Rol principal |
|---|---|
| **Randy A. Germosén** | Datos y sincronización: GraphQL, conectividad, sync, búsqueda y filtros, integridad, datos del Team Builder. |
| **Rafael J. Ramírez** | Persistencia e interfaz: Drift, kit UI Regi, catálogo, detalle, favoritos, trivia, UI del Team Builder. |

Ambos trabajamos en todas las capas y revisamos el código del otro mediante pull requests.

## Estado del proyecto

| Hito | Fecha | Estado |
|---|---|---|
| Sprint 0: documentación, diagramas y planificación | 23–26 oct 2026 | ✅ Completado |
| Sprint 1: fundaciones (estructura, DI, Drift, cliente GraphQL, monitor de conectividad, kit UI) | 27 oct – 2 nov 2026 | ✅ Completado |
| Sprint 2: catálogo offline (sync paginada, repositorio, lista observada, indicador de conexión) | 3–10 nov 2026 | ✅ Completado |
| Entrega de **Avance** (≈40 %) | 11 nov 2026 | ✅ Completado |
| Sprint 3: detalle y resiliencia (detalle, integridad, reintentos y simulador de caída) | 12–18 nov 2026 | ✅ Completado |
| Sprint 4: gamificación y temas (trivia, seis temas, idioma, Pokémon Card y Team Builder) | 19–25 nov 2026 | ✅ Completado |
| Sprint 5: calidad y entrega (accesibilidad, pruebas, rendimiento y documentación) | 26–30 nov 2026 | ✅ Completado |
| **Entrega final** y defensa | 30 nov 2026 | ⏳ Pendiente |

Las funciones que describe este README están implementadas.

## Avance del 11 de noviembre

Dónde está cada entregable del avance y cómo se comprueba.

| # | Entregable | Dónde está | Cómo se comprueba |
|---|---|---|---|
| 1 | Estructura por funcionalidades con capas | `lib/features/<feature>/{presentation, domain, data}`, más `lib/core/` y `lib/ui/` (§6) | `test/architecture/layer_rules_test.dart` impone las reglas de dependencia entre capas |
| 2 | Modelo de datos local | Drift v7 con 30 tablas: referencia, catálogo y detalle, favoritos, preferencias, partidas y logros de la trivia, `sync_metadata`, `api_call_log`, la caché de Champions y los equipos (`lib/core/database/`; esquemas en `drift_schemas/`) | `test/core/database/`, incluidas las migraciones hasta v7 |
| 3 | GraphQL con paginación y sin duplicados | `CatalogSync`: lotes de 200 con upsert por clave primaria (`lib/features/pokemon/data/catalog_sync.dart`) | `catalog_sync_test.dart`: tres sincronizaciones seguidas dejan los mismos conteos (PA-13) e interrumpir y reanudar no pierde ni repite filas (PA-09). Corrida real contra PokéAPI el 7 de noviembre: 1025 Pokémon, y la segunda pasada con los mismos conteos |
| 4 | Fuente de lectura local | `PokemonRepository` (contrato en `domain`) sobre Drift; la pantalla solo observa `catalogStateProvider` | `layer_rules_test.dart`: `presentation` no importa GraphQL, Drift ni DTOs; `pokemon_repository_test.dart` |
| 5 | Interfaz sin bloqueos | `main()` solo hace `runApp`; la sync arranca sin esperarla (`catalogAutoSyncProvider`) y el mapeo de cada lote corre en un isolate | `catalog_auto_sync_test.dart` y `pokemon_mapper_test.dart` (paso por isolate) |
| 6 | Catálogo funcional | `catalog_page.dart` y `pokemon_tile.dart`: nombre, número, imagen y tipos; estados `CatalogLoading`, `CatalogLoaded`, `CatalogEmpty` y `CatalogError`, con «Reintentar» | `catalog_page_test.dart`, `catalog_state_test.dart` y `pokemon_tile_test.dart` |
| 7 | Offline, también tras reiniciar | Lectura siempre desde Drift; `sync_metadata` guarda la última sync; las imágenes van a una caché de disco | `test/app/restart_offline_test.dart` (PA-03, PA-04) y `pokemon_repository_test.dart` |
| 8 | Indicador Online/Offline con texto e icono | `StatusLed` en la carcasa (`AppShell`), alimentado por `shellStatusProvider` (§11) | `shell_status_test.dart`, `app_smoke_test.dart` y `restart_offline_test.dart` |
| 9 | Documentación inicial | Este README, con la arquitectura, la sincronización y los ADR-001 y ADR-005 completos, y el historial de commits de ambos | `git shortlog -sn` |

## Documentación

| Documento | Contenido |
|---|---|
| [Especificación de Requisitos (SRS)](docs/SRS_RegiDex.pdf) | Alcance, requisitos funcionales y no funcionales, casos de uso, criterios de aceptación y trazabilidad. |
| [Documento de Arquitectura](docs/Arquitectura_RegiDex.pdf) | Offline-First, persistencia y sincronización, GraphQL, conectividad, sistema de diseño Regi, los **doce ADR**, las limitaciones conocidas y los 18 diagramas del proyecto, al día con lo implementado (secuencias, modelo de datos, navegación…). |
| [Enunciado del Proyecto Final](docs/project/) | Requisitos oficiales de la asignatura. |

---

## 1. Descripción del proyecto

RegiDex permite:

- Consultar los **1025 Pokémon** de la Pokédex Nacional y su detalle: estadísticas, habilidades, evoluciones, movimientos, efectividad de tipos, formas y versión shiny.
- Gestionar **favoritos**.
- Jugar una **trivia** de siluetas.
- Armar **equipos para Pokémon Champions** (Singles y Dobles) con validación de Stat Points.

Todo funciona **con o sin conexión**: la interfaz siempre se construye desde la base local, y la app la actualiza en segundo plano cuando PokéAPI está disponible.

**Lo propio de nuestra versión:**

- Interfaz de **Pokédex moderna**. El lente superior es el **LED** del indicador global de conexión: se reconoce por su color, y al tocarlo baja un desplegable con el detalle.
- **Seis temas** inspirados en los Regis: Regirock, Regice, Registeel, Regigigas, Regieleki y Regidrago, en claro y oscuro.
- **Búsqueda por nombre o número nacional** («25», «#025» o «pika»).
- **Filtros** por tipo, generación, **grupo huevo** y habilidad, con orden por nombre, número o total base.
- **Team Builder de Pokémon Champions**:
  - Pool de la regulación vigente.
  - Habilidad, objeto, naturaleza y 4 movimientos por miembro.
  - **Stat Points**: hasta 32 por estadística y 66 en total.
  - Sugerencias según el uso real en la escalera.
  - Exportación en formato Showdown.

![Mockup del indicador en sus cuatro estados](docs/assets/MR01_pokedex_indicador.png)

**La app en un dispositivo Android:**

| Inicio | Catálogo | Detalle | Pokémon Card |
|:---:|:---:|:---:|:---:|
| <img src="docs/assets/A01_inicio.png" width="200" alt="Pantalla de inicio"> | <img src="docs/assets/A02_catalogo.png" width="200" alt="Catálogo"> | <img src="docs/assets/A03_detalle.png" width="200" alt="Detalle de Charizard"> | <img src="docs/assets/A04_card.png" width="200" alt="Vista previa de la Pokémon Card"> |

| Favoritos | Trivia | Resultado y logros | Equipos |
|:---:|:---:|:---:|:---:|
| <img src="docs/assets/A05_favoritos.png" width="200" alt="Favoritos"> | <img src="docs/assets/A06_trivia_pregunta.png" width="200" alt="Pregunta de la trivia"> | <img src="docs/assets/A07_trivia_resultado.png" width="200" alt="Resultado, ranking y logros"> | <img src="docs/assets/A08_equipos.png" width="200" alt="Lista de equipos"> |

| Buscar | Combate | Movimientos | Información de un movimiento |
|:---:|:---:|:---:|:---:|
| <img src="docs/assets/A15_catalogo_buscar.png" width="200" alt="Catálogo con la hoja de búsqueda"> | <img src="docs/assets/A16_detalle_combate.png" width="200" alt="Detalle: vista de combate"> | <img src="docs/assets/A17_detalle_movimientos.png" width="200" alt="Detalle: vista de movimientos"> | <img src="docs/assets/A18_movimiento_info.png" width="200" alt="Información de un movimiento con la prioridad"> |

| Filtros | Trivia: inicio | Trivia: pregunta | Trivia: respuesta |
|:---:|:---:|:---:|:---:|
| <img src="docs/assets/A21_filtros.png" width="200" alt="Hoja de filtros con Limpiar filtros y Listo fijos abajo"> | <img src="docs/assets/A22_trivia_inicio.png" width="200" alt="Trivia: pantalla previa con el botón Iniciar"> | <img src="docs/assets/A06_trivia_pregunta.png" width="200" alt="Trivia: la silueta, el tiempo y las cuatro opciones sin desplazarse"> | <img src="docs/assets/A23_trivia_respuesta.png" width="200" alt="Trivia: el resultado junto al Pokémon"> |

| Equipos: resumen de un miembro | Equipos: género | Detalle: Combate |
|:---:|:---:|:---:|
| <img src="docs/assets/A24_miembro_resumen_genero.png" width="200" alt="Resumen de un miembro con su género junto al nombre"> | <img src="docs/assets/A25_miembro_genero.png" width="200" alt="Vista Pokémon del miembro: solo Macho y Hembra, con sus iconos"> | <img src="docs/assets/A16_detalle_combate.png" width="200" alt="Combate: las estadísticas en dos columnas separadas"> |

| Ajustes | Ajustes: caché de imágenes | Venusaur con su artwork |
|:---:|:---:|:---:|
| <img src="docs/assets/A09_ajustes.png" width="200" alt="Ajustes: tema, modo e idioma"> | <img src="docs/assets/A20_ajustes_datos.png" width="200" alt="Ajustes: los MB de la caché de imágenes bajo el botón que la borra"> | <img src="docs/assets/A19_detalle_venusaur.png" width="200" alt="Detalle de Venusaur con su artwork oficial"> |

## 2. Requisitos de ejecución

| Herramienta | Versión |
|---|---|
| Flutter | Canal estable compatible con Dart `^3.13` (ver `pubspec.yaml`) |
| Android | SDK con API 24 (Android 7.0) o superior; emulador o dispositivo físico |
| iOS *(opcional)* | macOS con Xcode; iOS 13 o superior |
| Red | Opcional después de la primera sincronización |

## 3. Instalación

```bash
git clone git@github.com:randy-pucmm/regi_dex.git
cd regi_dex
flutter pub get
dart run build_runner build   # genera el código de Drift (los *.g.dart no se versionan)
flutter run
```

## 4. Tecnologías y justificación

| Paquete | Uso | Estado | Justificación |
|---|---|---|---|
| `flutter_riverpod` | Estado e inyección de dependencias | Implementado | Providers testeables y sustituibles; encaja con los streams de Drift (ADR-002). |
| `drift` + `drift_flutter` | Persistencia local | Implementado | SQL tipado, consultas reactivas, transacciones y migraciones (ADR-001). |
| `graphql` | Cliente GraphQL | Implementado | Cliente Dart puro; lo usamos sin caché porque la fuente de verdad es Drift (ADR-003). |
| `http` | Transporte HTTP | Implementado | Cliente del enlace GraphQL: fija el timeout de conexión y permite simular el servidor en las pruebas. |
| `connectivity_plus` | Eventos de red | Implementado | Disparador del health-check contra PokéAPI (ADR-007). |
| `clock` · `fake_async` (dev) | Reloj | Implementado | Reloj inyectable y reloj falso para probar la histéresis y los reintentos sin esperas reales. |
| `crypto` | Integridad | Implementado | SHA-1 del `content_hash` de cada Pokémon (ADR-006). `IntegrityChecker` lo contrasta con PokéAPI (§9). |
| `cached_network_image` + `flutter_cache_manager` | Imágenes | Implementado | Caché de disco LRU acotada; las imágenes no van a la BD (ADR-004). |
| `go_router` | Navegación | Implementado | Rutas declarativas: pantalla de Inicio con los destinos del rediseño y una carcasa común. |
| `freezed` + `json_serializable` | Modelos | Descartado | Las entidades, los DTOs y los estados sellados están escritos a mano. |
| `share_plus` | Compartir | Implementado | Pokémon Card como imagen y texto Showdown. |
| `flutter_localizations` + `intl` | i18n | Implementado | Textos es/en en ARB (`lib/l10n`); el idioma se elige en Ajustes. Cubre toda la app, incluido el Team Builder (ADR-011). |
| `fl_chart` | UI | Descartado | Las estadísticas se dibujan con barras propias del kit Regi. |

## 5. Arquitectura

Clean Architecture **por funcionalidades**: `presentation` → `domain` ← `data`.

- El dominio es Dart puro.
- La UI **solo observa la base local**.
- La red alimenta la base a través del coordinador de sincronización.

![Contexto del sistema](docs/diagrams/D01_contexto.png)

![Arquitectura por capas](docs/diagrams/D03_arquitectura_capas.png)

## 6. Estructura del proyecto

```text
lib/
├── main.dart                  # runApp(ProviderScope(RegiDexApp)); no espera a la red
├── app/                       # arranque, inyección de dependencias y router
│   ├── app.dart               # MaterialApp.router con el tema Regi; mantiene vivos el monitor y la sync automática
│   ├── app_shell.dart         # carcasa común con el LED y la barra inferior, presente en todas las pantallas
│   ├── shell_bar.dart         # ShellBarScope: las acciones que cada pantalla publica en la barra inferior
│   ├── providers.dart         # providers raíz: BD, cliente GraphQL, presupuesto, monitor, coordinador, repositorio
│   ├── catalog_auto_sync.dart # sincroniza el catálogo al abrir y al reconectar, si hace falta
│   ├── sync_now.dart          # «Sincronizar ahora»: comprueba PokéAPI y sincroniza
│   ├── shell_status.dart      # compone conectividad, sync y última sync en el estado del LED
│   └── image_providers.dart · router.dart · routes.dart · home_page.dart
├── core/                      # infraestructura compartida
│   ├── network/               # cliente GraphQL, operaciones .graphql y traducción de errores a Failure
│   ├── connectivity/          # monitor con health-check e histéresis, y ServiceStatus
│   ├── database/              # Drift: tablas, DAOs y app_database
│   ├── sync/                  # SyncCoordinator (single-flight), ApiBudget (90/h), BackoffPolicy y SyncStatus
│   ├── images/                # caché de imágenes en disco, LRU de 150 MB y 1500 archivos
│   └── error/                 # jerarquía sellada de Failure
├── features/
│   ├── pokemon/               # el catálogo, completo en las tres capas
│   │   ├── domain/            # Pokemon, PokemonQuery, PokemonRepository y los casos de uso WatchPokemon y RefreshCatalog
│   │   ├── data/              # CatalogSync, fuente remota, DTOs, mapeo a filas, content_hash y repositorio
│   │   └── presentation/      # catálogo (barra, hojas de búsqueda y filtros, estados sellados), detalle con sus tres vistas, movimientos y Pokémon Card
│   ├── settings/              # Ajustes: tema, modo, idioma, caché de imágenes y depuración
│   └── favorites · trivia · team_builder · about   # favoritos, trivia, equipos y «Acerca de»
├── ui/                        # sistema de diseño Regi: tokens, temas, carcasa Pokédex, LED, barra inferior, hojas, chips de tipo con icono y barras
└── l10n/                      # app_es.arb · app_en.arb y el código generado
test/                          # espejo de lib/, más test/architecture con las reglas de capas
drift_schemas/                 # volcados del esquema de Drift (v1 a v7)
assets/fonts/                  # Chakra Petch y Figtree (licencia OFL)
```

## 7. Estrategia Offline-First

- **Lecturas:** la UI siempre lee de la base local (Drift/SQLite).
- **Actualización:** si PokéAPI responde, se descargan datos actualizados, se validan y se guardan **en transacción**; la UI recibe el cambio por observación.
- **Errores:** un fallo remoto nunca borra datos válidos.
- **Primera ejecución:** la app abre de inmediato y el catálogo llega por lotes en segundo plano.
- **Pantalla del catálogo:** lista virtualizada (`ListView.builder`) con una a tres columnas según el ancho. Sus estados son clases selladas: `CatalogLoading`, `CatalogLoaded`, `CatalogEmpty` (sin catálogo y sin red) y `CatalogError`; los dos últimos ofrecen «Reintentar». Con datos, la lista se muestra aunque la sincronización siga o falle.

El flujo completo y la secuencia de consulta están en el [documento de arquitectura](docs/Arquitectura_RegiDex.pdf) (§3).

## 8. GraphQL y estrategia de paginación

- **Endpoint:** `https://graphql.pokeapi.co/v1beta2` (solo POST). Es configurable por provider (`pokeApiEndpointProvider`) o con `--dart-define=POKEAPI_ENDPOINT=<url>`.
- **Cliente:** sin caché (`FetchPolicy.noCache`), con timeout de conexión de 5 s y de respuesta de 10 s. Cada operación se registra en consola (nombre, duración e intento) y los errores se traducen a `Failure`.
- **Operaciones:** viven como archivos `.graphql` en `lib/core/network/operations/`.
- **Límite: 100 llamadas por hora por IP.** Por eso trabajamos con un presupuesto de ≤ 90 llamadas/h (ADR-005).
- **Paginación:** `limit/offset` ordenada por `id` sobre los 1025 Pokémon por defecto, en **lotes de 200**. El catálogo completo cuesta 6 llamadas y los datos de referencia 1.
- **Validación:** todas las consultas se validaron contra el servicio real el 23-oct-2026 y están documentadas en el [documento de arquitectura](docs/Arquitectura_RegiDex.pdf) (§6).

| Operación | Propósito |
|---|---|
| `GetReferenceData` | Tipos, generaciones, grupos huevo, eficacias, habilidades y movimientos (1 llamada). |
| `GetPokemonPage(limit, offset)` | Catálogo ligero paginado. |
| `GetPokemonDetail(id)` | Detalle completo con cadena evolutiva en **una** llamada. |
| `GetPokemonsByIds(ids)` | Verificación y restauración de datos alterados (OF-19). |
| `SearchPokemonRemote(pattern, id)` | Respaldo online de la búsqueda, por nombre o por número nacional. |
| `HealthCheck` | Disponibilidad real del servicio. |

## 9. Estrategia de sincronización

| Aspecto | Decisión |
|---|---|
| Disparadores | Inicio, reconexión, abrir un detalle, cada 30 min y manual («Sincronizar ahora»). |
| Concurrencia | *Single-flight* por recurso. |
| Presupuesto | Máximo 90 llamadas por ventana móvil de 60 min, registradas en `api_call_log` (también cuentan los health-check). Si se agota, la llamada no sale y el estado del servicio no cambia. |
| Reintentos | Backoff exponencial con jitter: 2 s × 2ⁿ ±20 %, tope de 60 s, máximo 5 intentos; ante un 429 se espera lo que pida `Retry-After` (mínimo 60 s). Cada fallo y su reintento quedan en la consola. |
| Interrupciones | Cada lote es una transacción con su avance en `sync_metadata`; se reanuda desde el último lote confirmado. |
| Datos alterados | `content_hash` por fila y verificación por lotes contra PokéAPI (`IntegrityChecker`); **el remoto gana**. Los datos del usuario nunca se tocan. Ver «Verificación de integridad». |

**Sincronización del catálogo.** `CatalogSync` corre bajo el coordinador con la clave `catalog`:

1. Pide los datos de referencia solo si faltan o tienen más de 30 días; el catálogo los necesita antes por las claves foráneas.
2. Lee `cursor_offset` de `sync_metadata` y pide `GetPokemonPage` en lotes de 200 desde ahí, cada llamada dentro del presupuesto.
3. Valida el lote, lo convierte a filas y calcula el `content_hash` (SHA-1) en un isolate, sin bloquear la interfaz.
4. Guarda el lote y mueve el cursor **en la misma transacción**. La pasada termina con la primera página incompleta y deja el cursor en 0.

Si algo falla se deshace solo el lote en curso y el siguiente intento reanuda desde el cursor. Una pasada nueva reescribe por clave primaria, así que repetir la sincronización no duplica filas. La interfaz recibe los lotes a medida que se confirman, porque observa la base de datos.

**Sincronización del detalle.** `DetailSync` trae el detalle de un Pokémon al abrirlo (`SyncPokemonDetail`) con la clave `detail:{id}`:

1. Si `detail_synced_at` tiene menos de 3 días no hace nada. Si falta o venció, pide `GetPokemonDetail` **una sola vez**: identidad, estadísticas, habilidades, movimientos, formas, sprites shiny y la cadena evolutiva. La consola muestra la consulta con su id, por ejemplo `[GraphQL] GetPokemonDetail {id: 25, langs: [es, en]} ok`.
2. Valida y convierte la respuesta en un isolate, y recalcula el `content_hash` local para compararlo con el remoto; si difieren, **el remoto gana**.
3. Guarda todo en **una sola transacción** (todo o nada): `pokemon`, `pokemon_type`, `pokemon_stat`, `pokemon_ability`, `pokemon_move`, `pokemon_form`, `evolution`, y los textos en español de la especie y las habilidades. Si algo falla no queda nada del detalle y se conserva el anterior.
4. Dos aperturas simultáneas del mismo Pokémon comparten la misma llamada (*single-flight*).

El esquema v2 agrega `pokemon_move`, `evolution` y `pokemon_form`, además de las columnas shiny de `pokemon`. La pantalla de detalle solo debe leer de la base.

**Datos de Champions (RD-35).** El Team Builder lee de su propia caché (`champions_meta`, `champions_pokemon`, `champions_learnable_move` y `champions_usage`, esquema v4), así que funciona sin conexión.

1. Al abrir el Team Builder, `ChampionsSync` mira si el índice se confirmó hace menos de **24 h**; si es así no hace ninguna llamada.
2. Si falta o venció, pide `GET /api` (≈18 MB sin comprimir; no necesita clave) con un tiempo máximo de 20 s. Este servicio no publica un límite de llamadas, por eso **no pasa por el presupuesto de PokéAPI** y tampoco alimenta el indicador de conexión.
3. Valida y reduce la respuesta en un isolate (≈0,7 s): descarta lo que no se usa y conserva Pokémon, tipos, habilidades, estadísticas de nivel 50 con 0 SP, imagen y movimientos aprendibles.
4. Solo **reemplaza** los datos, en una transacción, si cambió el `dataVersion`; si es el mismo, renueva la fecha de confirmación. Un fallo (sin red, 429, 5xx o respuesta inválida) deja la caché anterior intacta.
5. El servicio no trae el número de la Pokédex (`dex` llega nulo), así que la relación con PokéAPI se hace por **nombre normalizado** (`raichualola` ↔ `raichu-alola`) con una tabla corta de alias; también se relacionan los movimientos. Lo que no se pueda relacionar usa la imagen de Champions. Se contrasta además con el version group `champions` (id 32) de PokéAPI y las diferencias solo se anotan en el registro.

**Sugerencias y Showdown (RD-37).** Al editar un miembro, `ChampionsUsageSync` pide `GET /api/battle/{Singles|Doubles}/{showdownId}` **una vez por Pokémon y formato cada 24 h** (clave `champions-usage:{formato}:{id}` en `sync_metadata`) y reemplaza sus filas de `champions_usage` en una transacción. Trae los movimientos, objetos, habilidades, naturalezas, repartos de SP y compañeros más usados; se leen de la base, así que siguen disponibles sin conexión si se consultaron antes.

El texto de **Pokémon Showdown** se genera y se lee en `ShowdownCodec` (Dart puro): cabecera `=== [Doubles] Nombre ===` y, por miembro, `Apodo (Especie) (M) @ Objeto` (el apodo y el género son opcionales), `Ability:`, `Level: 50`, `Shiny: Yes`, `EVs:`, `Naturaleza Nature` y `- Movimiento`. Exportar y volver a importar devuelve el mismo equipo. Showdown no documenta cómo escribe los SP de Champions, así que se exportan en la línea `EVs:` con el valor de SP (0 a 32) y al importar se aceptan `EVs:` y `SPs:`; es una suposición pendiente de confirmar.

**Equipos (RD-38).** Los equipos son datos del usuario (`team`, `team_member` y `team_member_move`, esquema v7, sin FK): la sincronización de Champions nunca los toca y funcionan sin conexión con lo ya descargado.

- **Lista** (`/team-builder`): los filtros «Todos / Singles / Dobles» quedan fijos arriba y solo se desplazan los equipos; no lleva título. **Crear** (`+`) e **Importar** son acciones de la barra inferior, a los lados de Inicio. «Crear» abre una ventana con **Singles** y **Dobles**, cada uno con icono y título. «Importar» abre una ventana para pegar el equipo en formato Showdown, con **resaltado de sintaxis** (`highlightShowdown`: cabecera, especie y objeto, etiquetas, cada estadística del reparto con su color, naturaleza y movimientos). Cada equipo se puede abrir, duplicar, exportar o borrar (con confirmación) desde su menú. Al abrirla se actualiza Champions en segundo plano; sin red se usan los datos guardados y se avisa, y sin datos ni red «Crear» e «Importar» quedan deshabilitados. La atribución de Champions, su enlace y la fecha de los datos ya no van en esta pantalla: están en **Acerca de** (icono ⓘ arriba a la izquierda de Inicio).
- **Editor** (`/team-builder/:id`, `new` para uno nuevo): solo muestra a los miembros. El encabezado fijo «Miembros (x de 6)» (con la flecha de volver, el nombre, el formato y si está guardado) no se desplaza; solo la lista de tarjetas compactas (imagen, apodo o especie, objeto y problemas). Las acciones están en la barra inferior: **Agregar** y **Guardar** a la izquierda de Inicio; **Editar** (ventana con el nombre y Singles/Dobles) y **Exportar** a la derecha. Guardar y Exportar piden un nombre (abren «Editar») y, si `TeamValidator` encuentra problemas, los listan en una ventana en vez de actuar; los problemas de todo el equipo se muestran bajo el encabezado. «Inicio» y la flecha preguntan antes de descartar cambios sin guardar. Cada miembro guarda también **apodo** (hasta 12 caracteres), **género** y **shiny** (esquema v7).
- **Miembro** (`/team-builder/:id/member/:slot`): el **resumen no se desplaza nunca** (si no cabe, se reduce) y tiene tres secciones separadas: especie, apodo, tipos, objeto (con su sprite) y habilidad; las 4 casillas de movimiento; y la naturaleza con su efecto, los SP que quedan y las seis estadísticas finales con sus SP como barras de rojo (0) a verde (255) (`StatValueBar`, `statValueColor`). En cada barra, el tramo ganado con SP y naturaleza va en azul (`statGainColor`) y una flecha marca la estadística que la naturaleza sube o baja. Su barra inferior lleva **Pokémon** (apodo de hasta 12 caracteres, género y shiny; el género ofrece solo ♂ y ♀, con su icono, o solo el que la especie puede tener, y parte del más probable (macho si es mitad y mitad); «Sin definir» solo sale si la especie no tiene género, y las tasas salen de `assets/champions/gender_rates.json`, que genera `tools/gender_rates.mjs` desde PokéAPI; el ✨ marca a los shiny porque Champions publica una sola imagen por especie) y **Entrenar**. Todas las vistas llevan fijo arriba el encabezado con los tipos, el apodo sobre la especie y el género (`MemberHeader`).
- **Entrenar** (`.../train`): cinco vistas, cada una con las sugerencias de uso de Champions: **Habilidad** (con % de uso), **Objeto** (buscador, «Sin objeto», los más usados con su sprite y texto libre), **Naturaleza** (las 25, las más usadas primero), **Movimientos** y **Puntos de estadística**.
- **Movimientos:** siempre hay las 4 casillas de la regulación (sin botón «Agregar»). Cada una es una tarjeta compacta (`MoveCard`) con el icono de su tipo a toda la altura, el nombre y los PP. Tocar una casilla abre una hoja con los movimientos que aprende, los más usados primero con su porcentaje y un buscador; mantener pulsado un movimiento (en la casilla o en la hoja) muestra su tipo, categoría, potencia, precisión, PP y prioridad sin elegirlo. Champions solo publica los nombres: el tipo y los demás datos salen de la referencia de PokéAPI ya guardada, y sin ella la tarjeta sigue mostrándose sin tipo.
- **Reparto de SP:** las seis estadísticas finales a nivel 50 como barras con sus SP (con el tramo ganado en azul); tocar una abre una hoja con deslizador, botones de ±1 y los SP que quedan. El tope de 32 por estadística y de 66 en total se aplica en el borrador (`StatPoints.withClamped`): el botón «+» se deshabilita y el deslizador se detiene en el máximo posible. Debajo, los repartos populares reemplazan el reparto actual.

Salvo el resumen de un miembro, las pantallas son desplazables (en el editor de equipo solo la lista de miembros). Todas usan zonas táctiles de 48 dp y se probaron a 320 dp de ancho con el texto al 200 %. Capturas generadas en las pruebas (sin imágenes de Pokémon, que requieren red; se generan dentro de la carcasa real):

![Lista de equipos](docs/assets/TB01_equipos_lista.png)
![Editor de equipo](docs/assets/TB02_equipo_editor.png)
![Resumen de un miembro](docs/assets/TB05_miembro_resumen.png)
![Entrenar](docs/assets/TB06_miembro_entrenar.png)
![Movimientos](docs/assets/TB04_movimientos.png)
![Reparto de SP](docs/assets/TB03_reparto_sp.png)

**Interfaz global.** La app solo funciona en **vertical** (`lockPortrait`, `screenOrientation` en Android y orientaciones de `Info.plist`). Ninguna vista abre el teclado sola: `UnfocusOnNavigate` cierra el foco al entrar, salir o cerrar una ventana. La **barra inferior** de la carcasa lleva «Inicio» en el centro y, a cada lado, las acciones que cada pantalla publica con `ShellBarScope` (`ShellBarButton`); todos esos botones, y «Inicio», vibran levemente al tocarlos. En Inicio, el botón de los Pokémon se llama «Pokémon» y no lleva bordes. Cada acción puede llevar una **insignia** con un número (`ShellBarAction.badge`) y un texto propio para el lector de pantalla. En el catálogo, «Buscar» va a la izquierda de «Inicio» y «Filtros» a la derecha, y abren **hojas inferiores** (`showRegiSheet`) con el estilo de las ventanas de Regi.

**Detalle del Pokémon.** Tiene tres vistas que se cambian desde la barra inferior. **Información** (la principal) no se desplaza: muestra la imagen (que se ajusta al alto disponible), favorito, shiny, género, compartir, nombre y tipos, y debajo hasta tres botones con icono que abren una hoja inferior: **Formas** (solo si la especie tiene más de una: la base y las regionales y, de la región elegida, las demás formas, las Megaevoluciones, las Gigamax y los disfraces), **Datos** (altura, peso y grupos huevo) y **Evoluciones** (si no evoluciona, el botón queda deshabilitado y dice «No evoluciona»). **Combate** (estadísticas de combate en dos columnas, resistencias y debilidades, y habilidades) sí se puede desplazar. **Movimientos** tampoco se desplaza: pagina de 5 en 5 con tarjetas bajas (icono de su tipo, nombre, resumen y PP; mantener pulsado un movimiento muestra su tipo, categoría, potencia, precisión, PP y prioridad), y el juego y el método (Todos, Nivel, MT, Tutor y Huevo) se eligen en una hoja que abre el botón de filtros, con una insignia cuando hay alguno distinto del predeterminado. Combate y Movimientos llevan fijo arriba un encabezado reducido con la imagen, el número, el nombre y los tipos. En Información, «Combate» va a la izquierda de «Inicio» y «Movimientos» a la derecha; al pasar a una vista, su botón se reemplaza por «Información», que vuelve al resumen. Los movimientos conservan el juego, el método y la página al cambiar de vista. Con el texto del sistema muy grande, o en una pantalla muy baja, Información y Movimientos se desplazan en lugar de recortarse (RNF-ACC-04).

**Etiquetas de tipo.** `TypeChip` es una cápsula del color del tipo con su icono a la izquierda (versión de aro oscuro de `assets/icons/types`) y el nombre en mayúsculas; los tipos sin icono van solo con el nombre. En los filtros, la elegida lleva «✓» y un aro blanco y mide lo mismo que las demás; no se ofrece Astral (`stellar`), un teratipo que ningún Pokémon tiene.

**Búsqueda.** Se hace siempre sobre la base local, así que funciona sin conexión.

1. El botón **«Buscar»** de la barra inferior abre una hoja con el campo, que no toma el foco: el teclado solo sale al tocarlo. Mientras se escribe, la lista de detrás se actualiza, y la búsqueda vigente queda sobre la lista como un chip con su ✕. El campo espera **350 ms** desde la última tecla antes de consultar (`CatalogSearch`).
2. `SearchTerm.parse` interpreta el texto: «25», «#025» o «#0378» son el **número nacional exacto**; cualquier otro texto («pika») busca los nombres que lo **contienen**, sin distinguir mayúsculas. Buscar «377» y «#0378» devuelve Regirock y Regice.
3. Si no hay coincidencias locales, hay servicio y el catálogo no se está descargando, se consulta `SearchPokemonRemote` una sola vez por texto (una llamada del presupuesto), se **guardan** los resultados en la base sin mover el cursor del catálogo y la pantalla los muestra porque observa la base. Un fallo no rompe nada: queda «Sin resultados».
4. Con una búsqueda activa y sin resultados se muestra «Sin resultados» (o «Buscando…» mientras se consulta), independientemente del estado de la sincronización.

Limitación: la búsqueda por nombre usa el nombre en inglés de PokéAPI y no usa el índice de nombre; con 1025 filas no se nota.

**Filtros y orden.** El botón **«Filtros»** de la barra inferior abre una hoja (`showRegiSheet`, sobre el navegador raíz, así que la barra queda cubierta); los cambios se aplican al instante y se ven en la lista de detrás. El botón lleva una insignia con las categorías con filtro más el orden si no es el predeterminado, y el lector de pantalla oye «Filtros y orden, N activos».

- **Filtros:** tipo, generación, grupo huevo y habilidad. Las categorías se **combinan con «Y»** y, dentro de una categoría, basta **uno** de los valores elegidos. Por ejemplo, grupo huevo «Mineral» y tipo «Roca» devuelve Geodude y Golem (PA-18); tipo «Roca» o «Tierra» devuelve los que tengan cualquiera de los dos.
- **Orden:** por número, nombre (sin distinguir mayúsculas) o total base, ascendente o descendente; los empates se resuelven por número.
- Los valores salen de la referencia local, así que la hoja funciona sin conexión; hasta la primera descarga solo está disponible el orden. Con más de 300 habilidades, se busca escribiendo y se muestran las que coinciden.
- Sobre la lista aparece un chip por cada filtro activo, con su ✕, y «Limpiar filtros». Si nada cumple los filtros, la pantalla lo dice y ofrece limpiarlos.
- **Persistencia (RF-FIL-04):** la búsqueda, los filtros y el orden se guardan en `user_preference` (clave `catalog_query`, un JSON) y se recuperan al abrir la app. Un valor dañado se ignora y se parte de cero. Mientras se lee, la lista espera para no mostrar un instante sin filtros.
- **Catálogo parcial (RF-FIL-05):** si el dispositivo tiene menos Pokémon que el total, la pantalla avisa «312 de 1025 disponibles sin conexión». El total sale de la última sincronización de referencia (`catalog_total` en `user_preference`); una referencia anterior que no lo tenía se vuelve a pedir una vez.

**Repositorio y arranque.** La interfaz no ve GraphQL ni Drift: consume `PokemonRepository` (contrato en `domain`) mediante los casos de uso `WatchPokemon`, `RefreshCatalog`, `SearchPokemonRemote` y `SyncPokemonDetail`.

- `watchPokemon(query)` emite entidades `Pokemon` con sus tipos desde la base local, una vez por lote confirmado y solo cuando la lista cambia. La consulta vacía devuelve todo por número nacional; con búsqueda, filtros y orden, solo lo que cumple, en ese orden.
- `refresh()` pide la sincronización al `SyncCoordinator`, que une las solicitudes simultáneas en una sola.
- `syncDetail(id)` descarga el detalle solo si falta o venció (3 días).
- `searchRemote(texto)` busca en PokéAPI y guarda lo encontrado en la base.
- `watchFilterOptions()` y `watchAvailability()` alimentan el panel de filtros y el aviso de catálogo parcial; `loadQuery()` y `saveQuery()` guardan la consulta entre sesiones.
- Al abrir la app y cada vez que el servicio pasa a online, `catalogAutoSyncProvider` sincroniza el catálogo si hace falta: nunca se completó, quedó a medias o fallida, o tiene más de 7 días. Se lanza sin esperar, así que no bloquea el arranque. Con el catálogo vigente no hace ninguna llamada.

**Reintentos automáticos (RD-28).** `SyncCoordinator` deja en `sync_metadata` el fallo, el número de intento y la hora del próximo reintento (`max(backoff, Retry-After)`) y escribe una línea en la consola, por ejemplo `[Sync] catalog falló (intento 2 de 5): NetworkFailure…; reintento en 4.0 s`. `syncRetryProvider` observa esas filas, espera hasta la hora indicada y relanza el catálogo, las imágenes o el detalle fallido. Si en ese momento no hay servicio no gasta el intento: lo retoma al volver el servicio (PA-07). Agotados los 5 intentos, la sincronización espera a una reconexión, a «Sincronizar ahora» o al siguiente disparador. Una respuesta **parcial** (datos con errores) se acepta y se valida como cualquier otra, y queda anotada en la consola.

**Imágenes en segundo plano.** Los sprites de la lista no gastan presupuesto de PokéAPI (salen de GitHub), así que en la primera corrida se bajan todos (~1025) apenas el catálogo está completo y hay servicio (`ImageSync`, clave `images`, 6 descargas a la vez). Mientras tanto el LED dice «Sincronizando» y el detalle del LED muestra «Imágenes: N de T». La primera sync **no se presenta como completa** (sin «actualizado hh:mm») hasta que terminan. Se saltan las ya cacheadas, una imagen que el servidor no tiene (4xx) no cuenta como fallo y, si la red falla varias veces seguidas, se detiene y se reintenta con backoff. El artwork grande sigue siendo bajo demanda, al abrir el detalle.

**Verificación de integridad (OF-19..21, D14).** `IntegrityChecker` detecta y corrige datos del catálogo editados en el dispositivo (por ejemplo, con el Database Inspector):

1. Recalcula el SHA-1 de cada Pokémon desde sus filas (nombre, medidas, tipos, habilidades y stats) y lo compara con `content_hash`; los que no coinciden quedan **marcados**. Es local, sin red y barato (cuatro consultas).
2. Arma un lote de hasta **200 ids**: primero los marcados y luego los siguientes de un recorrido rotativo del catálogo (el último id verificado se guarda en `sync_metadata`, clave `integrity`, y al llegar al final da la vuelta). Pide el lote con `GetPokemonsByIds` (una llamada).
3. Si el hash remoto difiere del recalculado o del guardado, restaura esas filas en **una transacción**: el remoto gana. Una respuesta inválida o un fallo de red no cambian nada y se reintentan en el siguiente disparador. Solo se escriben tablas del catálogo: favoritos, trivia y equipos no se tocan (OF-21).
4. Se ejecuta cuando el servicio pasa a online (inicio y reconexión), cada 30 min mientras siga online y al abrir un detalle que estaba vigente (se compara ese Pokémon con el remoto, una vez por sesión; si el hash local no coincide, siempre). Se omite mientras se descarga el catálogo.
5. Prioridad del presupuesto (ADR-005): el recorrido rotativo se omite si quedan menos de 10 llamadas libres en la ventana, para dejarlas a la interacción del usuario; los marcados siempre se intentan.
6. No enciende el LED «Sincronizando» (no pasa por el coordinador). La consola muestra `[Integridad] verificados 200 · restaurados 1 (ids 25)` o `sin diferencias`.

![Estados de sincronización](docs/diagrams/D08_estados_sync.png)

## 10. Persistencia local

SQLite con Drift: claves estables de PokéAPI, tablas puente e índices para búsqueda y filtros. Los datos del usuario (favoritos, trivia, logros, equipos y preferencias) viven en tablas separadas.

Las **imágenes no se guardan en la base de datos**:

- El artwork pesa entre 120 y 210 KB por Pokémon, unos 165 MB en total.
- Se usa una caché de archivos LRU de 150 MB y 1500 archivos (`RegiImageCacheManager`). La librería expulsa por antigüedad al pasar de 1500 archivos; la clase recorta los bytes sobrantes cada vez que se descarga algo nuevo.
- `PokemonImage` decodifica al tamaño del contenedor y, sin la imagen en la caché y sin red, muestra el respaldo «Imagen no disponible offline».
- Quedan **fijados** (copias fuera de la caché LRU, que nunca se expulsan) los sprites y el artwork de los favoritos, los sprites de los **seis Regis** y los sprites de los **objetos** que llevan los equipos guardados. `favoritePinsProvider` es el único que escribe esa carpeta (`pinnedUrls` calcula el conjunto completo; lo que no esté en él se borra).
- **Imágenes fijas (Regis, ADR-004):** `StaticImageSync` (clave `images:static`) los baja en segundo plano en cuanto hay servicio, sin esperar al catálogo, y guarda en `cursor_offset` cuántas eran para volver a bajar si una versión nueva agrega más. Va por el mismo `ImagePrefetcher` (que ahora ejecuta las pasadas **una tras otra**) y se reintenta con backoff como las demás. En Ajustes → Tema Regi los seis temas van en dos columnas y cada uno muestra el sprite de su Regi (`CachedSprite`) con el borde del color de su tema (aclarado lo justo para contrastar 3:1 con la ventana; el elegido lleva el borde más grueso y «✓»); sin red y sin copia vuelve a la muestra de color.
- **Sprites de objetos:** salen del mismo repositorio de sprites de PokéAPI (`items/<nombre>.png`, con `itemSlug`: `Life Orb` → `life-orb`). Se bajan al guardar el uso de un Pokémon, así que lo consultado una vez sigue disponible sin conexión; un objeto sin sprite (404) no cuenta como fallo y muestra un respaldo.
- Los sprites de la lista se descargan todos en segundo plano en la primera corrida (ver §9); el artwork se cachea al abrir cada detalle.

**Índices de las consultas del catálogo (RNF-REN-02).** Los filtros se escriben con `EXISTS` sobre las tablas puente, así el join de tipos solo sirve para mostrar y no recorta el segundo tipo de cada Pokémon. Los planes de `EXPLAIN QUERY PLAN` se comprueban en `test/core/database/catalog_query_plans_test.dart`:

| Consulta | Índice que usa |
|---|---|
| Filtro por tipo | `idx_pokemon_type_type_id` (`pokemon_type.type_id`) |
| Filtro por generación | `idx_species_generation_id` (`species.generation_id`), cubriente |
| Filtro por grupo huevo | clave primaria de `species_egg_group` (`species_id`, `egg_group_id`), cubriente |
| Filtro por habilidad | `idx_pokemon_ability_ability_id` (`pokemon_ability.ability_id`) |
| Orden por número | clave primaria de `pokemon`, sin ordenar aparte |
| Orden por nombre | `idx_pokemon_name_nocase` (`name COLLATE NOCASE`) |
| Orden por total base | `idx_pokemon_base_stat_total` |
| Tipos de cada Pokémon | clave primaria de `pokemon_type` (`pokemon_id`, `slot`) |
| Búsqueda por número | clave primaria de `pokemon` |
| Búsqueda por nombre («contiene») | ninguno: recorre `pokemon` (1025 filas) |

El modelo de datos completo (diagramas ER) y la política de imágenes están en el [documento de arquitectura](docs/Arquitectura_RegiDex.pdf) (§5).

## 11. Gestión de conectividad

El estado del servicio se decide con un **health-check real contra PokéAPI**, no solo con la presencia de Wi-Fi o datos. La sincronización es una dimensión independiente.

**Cuatro estados del LED.** Cada uno combina color, ojos animados, el glifo de los indicadores RED/API/DATOS, texto y una etiqueta `Semantics`:

| Estado | Ojos | Glifo |
|---|---|---|
| En línea | verdes; los del medio guiñan | ● |
| Sin conexión | apagados, con un latido tenue | ○ |
| Servicio no disponible | rojos, en tres tiempos | ◎ (en API) |
| Sincronizando | amarillos; fuera y medios se turnan | ↻ (anillo que gira) |

| En línea | Sin conexión | Servicio no disponible | Sincronizando | Detalle |
|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/assets/A01_inicio.png" width="160" alt="Indicador en línea"> | <img src="docs/assets/A11_estado_offline.png" width="160" alt="Indicador sin conexión"> | <img src="docs/assets/A12_estado_caido.png" width="160" alt="Indicador con el servicio no disponible"> | <img src="docs/assets/A10_estado_sync.png" width="160" alt="Indicador sincronizando"> | <img src="docs/assets/A13_estado_caido_detalle.png" width="160" alt="Detalle del servicio no disponible"> |

**Comportamiento.**

- Una histéresis de 1.5 s evita parpadeos. Mientras se verifica se conserva el último estado estable.
- El ping se envía al cambiar la red, al reintentar tras una caída (2 s × 2 con jitter, hasta 5 intentos) y tras 10 min sin tráfico. Una consulta exitosa cuenta como health-check.
- Al tocar el LED baja un desplegable con el estado, el detalle (red, API, origen y hora de los datos, y próximo reintento) y «Sincronizar ahora». Con «reducir movimiento» los ojos y los anillos no se animan.

**Indicador global.** El LED está en la carcasa común (`AppShell`), así que se ve en Inicio, Catálogo, Favoritos, Equipos y Trivia, y también con Ajustes abierto. `shellStatusProvider` combina tres fuentes: el estado del servicio (`ConnectivityMonitor`), el de la sincronización (`SyncCoordinator`) y la última sync correcta del **recurso visible** en `sync_metadata` (hoy el catálogo, con `visibleResourceProvider`).

- **Estado en texto.** Bajo el título de la carcasa va siempre el estado del LED, en su color: «EN LÍNEA», «SIN CONEXIÓN», «SERVICIO NO DISPONIBLE», «VERIFICANDO» o «SINCRONIZANDO».
- **Origen y hora.** En línea dice «Datos remotos · actualizado HH:mm»; sin conexión o con la API caída, «Datos locales · última sync HH:mm». La cabecera muestra la misma hora como «ACT. HH:mm». Una sync más reciente de otro recurso, como la referencia, no cambia esa hora.
- **Sincronizar ahora.** Está en el detalle del LED, activo en línea o con el servicio caído. Vuelve a comprobar PokéAPI y luego sincroniza el catálogo; si ya hay una pasada en curso la reutiliza. Puede gastar hasta 7 llamadas del presupuesto.
- **Reinicio sin red.** La hora sale de `sync_metadata`, que persiste, así que el indicador muestra «Sin conexión · Datos locales · última sync HH:mm» sin llamar a PokéAPI y los datos descargados siguen disponibles (PA-03, PA-04).

**Herramientas para la demo.** Para demostrar PA-08 (servicio no disponible con la red activa) se usa la consola: `flutter run --dart-define=POKEAPI_ENDPOINT=https://graphql.pokeapi.co/__regidex_down__` deja la red activa y la API sin respuesta. Lo mismo hace el interruptor **Ajustes → Depuración → Simular API caída**, que solo aparece en debug y profile.

![Estados de conectividad](docs/diagrams/D07_estados_conectividad.png)

## 12. Funcionalidades adicionales

| Funcionalidad | Detalle |
|---|---|
| Temas Regi | 6 temas con variante clara y oscura; contraste WCAG AA verificado por script. |
| Team Builder Champions | Datos de [Pokémon Champions Battle Data](https://championsbattledata.com/api_guide) con caché de 24 h; validación de SP (≤ 32 por stat, ≤ 66 en total); exportación a Showdown. |
| Búsqueda por número | Además del nombre, acepta el número de la Pokédex Nacional. |
| Filtro por grupo huevo | Combinable con tipo, generación y habilidad. |
| Pokémon Card | El botón de compartir del detalle genera una tarjeta con el tema activo y la envía como PNG; funciona sin conexión. |

### Logros de la trivia

Se guardan en la tabla `achievement` y se ven al terminar una partida, junto al top 10 local.

| Logro | Cuándo se desbloquea |
|---|---|
| Primera partida | Al terminar una partida. |
| Racha de 5 | Con 5 aciertos seguidos en una partida. |
| Partida perfecta | Al acertar todas las preguntas de una partida. |
| Experto Regi | Al haber acertado alguna vez a los 6 Regis (Regirock, Regice, Registeel, Regigigas, Regieleki y Regidrago), en una o varias partidas. |
| Velocista | Con un tiempo medio por respuesta menor que 3 s en una partida. |
| Maratón | Al terminar 10 partidas. |

![Temas Regi](docs/assets/MR02_temas_regi.png)

### Accesibilidad (RNF-ACC)

| Requisito | Cómo se cumple | Evidencia |
|---|---|---|
| 01 · Semántica | Etiquetas en botones, imágenes, tipos, estadísticas y el LED; el resultado de la trivia se anuncia solo. | `accessibility_test.dart` (todo lo tocable tiene etiqueta) |
| 02 · Contraste AA | Tokens por tema y modo. | `theme_contrast_test.dart` (12 combinaciones) |
| 03 · Objetivos de 48 dp | Mínimo fijado en los componentes. | `accessibility_test.dart` |
| 04 · Texto al 200 % | Las pantallas se desplazan en lugar de desbordar. | `accessibility_test.dart`, en español e inglés |
| 05 · No solo color | LED con ojos y glifos propios por estado; las opciones elegidas llevan «✓». | Pruebas de `test/ui/components` |

El Team Builder tiene sus propias pruebas al 200 %.

**Revisión manual con TalkBack** (29 de noviembre de 2026, en un dispositivo Android): se recorrieron Inicio, Catálogo, Detalle, Trivia y Equipos, y todo se anunció correctamente.

<img src="docs/assets/A14_talkback.png" width="200" alt="Inicio con TalkBack: el foco está sobre el botón Pokémon">

### Rendimiento (RNF-REN-05, PA-14)

La evidencia se tomó el 30 de noviembre de 2026 en un teléfono Android real (CPH2645, Android 15, pantalla a **90 Hz**) con `flutter run --profile`, el único modo que representa lo que se ve en producción (en debug los frames son mucho más lentos). El motor de render es Impeller.

**Criterio de «sin jank».** Ningún frame de UI o de raster por encima del presupuesto del dispositivo (**11,1 ms a 90 Hz**; 16,7 ms a 60 Hz), tanto al desplazar el catálogo como al navegar, **con la sincronización activa**.

**Condiciones.** Antes de cada escenario se vació la caché de imágenes y se pulsó «Sincronizar ahora»: el LED pasa a ↻ y la app descarga el catálogo (7 llamadas) y los 1025 sprites, 6 a la vez. Cada imagen emite un avance que vuelve a pintar la cabecera y la lista se vuelve a emitir tras cada lote, así que es el momento más exigente de la app. Los ojos del LED se animan sin parar, por lo que la app produce 90 frames por segundo aun sin tocar nada (se detienen con «reducir movimiento»).

**Resultados.**

| Escenario | Frames | UI (prom / p99 / máx) | Raster (prom / p99 / máx) | Sobre 11,1 ms | Sobre 16,7 ms |
|---|---:|---:|---:|---:|---:|
| **A.** Desplazar el catálogo, 52 s (40 pasadas hacia abajo y 12 hacia arriba) | 4692 | 1,3 / 6,3 / 8,3 ms | 2,5 / 5,2 / 8,0 ms | **0** | **0** |
| **B.** Inicio → Catálogo → detalle (Combate, Movimientos, Información) → Favoritos → Trivia → Equipos, 36 s | 3245 | 1,4 / 4,1 / 9,6 ms | 2,7 / 5,7 / 7,6 ms | **0** | **0** |
| B antes de corregir Equipos (primera medición) | 3246 | 2,3 / 6,2 / 33,9 ms | 2,8 / 5,6 / 6,9 ms | 2 | 1 |

Gráfico de frames de **DevTools → Performance** durante cada escenario (todas las barras quedan por debajo de la línea de 11 ms y no hay frames marcados como jank):

![DevTools: desplazamiento del catálogo con la sincronización activa](docs/assets/P01_devtools_scroll_catalogo.png)
![DevTools: navegación entre pantallas con la sincronización activa](docs/assets/P02_devtools_navegacion.png)

El gráfico de DevTools solo muestra unas decenas de frames a la vez. Para ver el escenario completo, los mismos frames (los eventos `Flutter.Frame` del servicio de la VM, que es de donde los toma DevTools) se registraron con [`tools/perf`](tools/perf):

![Frames del escenario A](docs/assets/P03_frames_scroll_catalogo.png)
![Frames del escenario B](docs/assets/P04_frames_navegacion.png)

**Hallazgo y corrección.** La primera medición del escenario B tuvo dos frames sobre el presupuesto: uno de 12,7 ms al cambiar de vista en el detalle y uno de **33,9 ms** al abrir Equipos ([gráfico](docs/assets/P05_frames_navegacion_antes.png)). Al abrir la lista de equipos, `ChampionsLocalSource.resolvePokeApiIds()` leía todas las filas de Pokémon y de movimientos aprendibles de Champions (decenas de miles) solo para saber cuáles faltaba relacionar con PokéAPI, que normalmente es ninguna. Ahora pide solo las pendientes (`pokemonWithoutPokeapiId` y `moveNamesWithoutPokeapiId`). En la medición posterior ningún frame supera el presupuesto y el promedio de UI bajó de 2,3 a 1,4 ms. La atribución es por la coincidencia con el paso del guion y porque el frame desapareció: no se perfiló el hilo de UI frame a frame.

**Límites de la medición.**
- Un solo teléfono y una sola red (Wi-Fi). En un equipo más modesto habrá menos holgura.
- Las cifras de la tabla se tomaron **sin DevTools conectado**. En una pasada de prueba con DevTools abierto aparecieron cuatro frames de 30 a 44 ms exactamente cada 10 s, que no se repitieron en ninguna pasada sin él, así que se atribuyen al sondeo de DevTools y no a la app. Por eso los gráficos de DevTools son una confirmación visual y las cifras salen del registro de frames.
- En el escenario A la sincronización de imágenes seguía en curso al terminar; en el B terminó hacia el final del recorrido.
- Se midió con la animación del LED encendida, como la ve el usuario.

**Cómo repetirlo.**

```powershell
flutter devices
flutter run --profile -d <id del teléfono>
```

`flutter run` imprime la dirección del servicio de la VM (`http://127.0.0.1:PUERTO/TOKEN=/`). Con la app abierta en el teléfono:

1. Inicio → Ajustes → **Borrar caché de imágenes** (debajo del botón se ve cuántos MB hay en caché) → **Borrar** en la ventana de confirmación. Vuelve a la pantalla de Inicio.
2. Toca el LED y elige **Sincronizar ahora**: el LED pasa a ↻ (unas 7 llamadas del presupuesto de PokéAPI; no repetirlo más de unas 8 veces por hora). Si «Simular API caída» está activo, desactívalo.
3. Arranca el registro, espera el aviso «listo» (descarta el historial que la VM reenvía al suscribirse) y haz el recorrido:

```powershell
node tools/perf/frame_stats.mjs ws://127.0.0.1:PUERTO/TOKEN=/ws escenario_a.json 52 90
node tools/perf/frame_chart.mjs escenario_a.json escenario_a.png "Escenario A"
```

   - **A, desplazamiento.** Catálogo sin filtros ni búsqueda (la búsqueda se conserva al volver al catálogo): desplazar la lista de arriba abajo con el dedo, varias pasadas rápidas.
   - **B, navegación.** Inicio → Catálogo → abrir un Pokémon (animación Hero) → Combate, Movimientos e Información → volver → Favoritos → Trivia → Equipos.
4. Para el gráfico de DevTools, abre la dirección que imprime `flutter run` y entra en **Performance**.

## 13. Limitaciones conocidas

- **Límite de PokéAPI** de 100 llamadas por hora por IP. El refresco periódico puede posponerse para no superarlo.
- **Reinicio diario de PokéAPI** a las 01:00 UTC (21:00 en RD), unos 2 minutos. La app lo muestra como «Servicio no disponible».
- **Efectos de habilidades:** PokéAPI suele tenerlos solo en inglés; se muestran en inglés cuando no hay traducción.
- **Pokémon Champions Battle Data** es un servicio comunitario sin SLA y no publica la regulación; las reglas se empaquetan en la app y se revisan manualmente.
- **iOS** requiere macOS con Xcode para compilar; la demostración principal es en Android.
- **Búsqueda por nombre:** usa el nombre en inglés de PokéAPI y recorre la tabla completa; con 1025 filas no se nota.
- **Champions:** el índice pesa unos 18 MB; no trae el número de dex, así que el mapeo a PokéAPI es por nombre y alias, y la línea de SP del export Showdown (`EVs:`) es una suposición.
- **Tema y orientación:** solo Claro y Oscuro (no hay «según el sistema») y la app solo funciona en vertical. Los acentos de cinco temas claros quedan entre 2.6:1 y 3.0:1 sobre la pantalla; se usan como énfasis y borde de foco, nunca para texto.
- **No implementados:** filtro «Disponible en Champions» (RF-FIL-07), mapa de regiones (RF-COM-07), onboarding (RF-COM-08), análisis de cobertura de tipos del equipo (RF-TB-11) y *pull-to-refresh*.
- **Datos:** `favorite.artwork_local_path` está declarada pero sin uso (las imágenes se fijan en una carpeta). La trivia necesita al menos 20 sprites en caché.
- **Imágenes por género:** el artwork oficial no distingue género. En las especies con diferencias (Venusaur, por ejemplo) el macho y su variocolor usan el artwork de siempre y solo la hembra usa el render 3D de Pokémon HOME, que se recorta y se centra como el artwork para que no salte al cambiar de género.

---

## Decisiones de arquitectura (ADR)

Aquí van completos dos de los ADR, el 001 y el 005. El texto de los doce (contexto, decisión, alternativas y consecuencias) está en el [documento de arquitectura](docs/Arquitectura_RegiDex.pdf) (§11).

| ADR | Decisión | Responsable | Implementación |
|---|---|---|---|
| [ADR-001](#adr-001--drift-sqlite-como-fuente-de-verdad-observable) | Drift (SQLite) como fuente de verdad observable | Randy | Implementado |
| ADR-002 | Riverpod para estado e inyección de dependencias | Rafael | Implementado |
| ADR-003 | Cliente `graphql` sin caché normalizada y DTOs propios | Randy | Implementado |
| ADR-004 | Imágenes fuera de la base de datos (caché LRU y favoritos fijados) | Rafael | Implementado |
| [ADR-005](#adr-005--presupuesto-de-llamadas-a-pokéapi) | Presupuesto de llamadas a PokéAPI (≤ 90/h) | Randy | Implementado |
| ADR-006 | Detección de alteraciones locales con hash de contenido | Randy | Implementado |
| ADR-007 | Monitor de conectividad con health-check e histéresis | Randy | Implementado |
| ADR-008 | Champions Battle Data como fuente secundaria | Randy | Implementado |
| ADR-009 | Sistema de diseño Regi sobre Material 3 | Rafael | Implementado |
| ADR-010 | Simulador de caída de API e inspector de BD | Rafael | Implementado |
| ADR-011 | Internacionalización con ARB (es/en) | Rafael | Implementado |
| ADR-012 | Barra inferior contextual con `ShellBarScope` | Randy | Implementado |

Cambios posteriores a la redacción de los ADR (el texto completo sigue en el documento de arquitectura):

- **ADR-004 (imágenes):** además de los sprites y el artwork de los favoritos, ahora se fijan los sprites de los seis Regis y los de los objetos de los equipos guardados. Los pines tienen un solo escritor (`pinnedUrls`), porque `PinnedImages.keep` borra lo que no esté en el conjunto. Los objetos se piden bajo demanda a los sprites de PokéAPI y siguen disponibles sin conexión si se vieron antes.
- **ADR-006 (integridad):** una prueba con vectores de SHA-1 fija el formato canónico del `content_hash`, porque cambiarlo marcaría todo el catálogo como alterado.
- **ADR-009 (temas):** los colores del modo oscuro son los de las formas *shiny*, y los valores de las tablas de paletas del documento de arquitectura son los de `lib/ui/tokens`.
- **ADR-011 (idioma):** implementado con `l10n.yaml`, `app_es.arb` como plantilla, `context.l10n` y el ayudante `pick()` para los nombres de PokéAPI.
- **ADR-012 (barra inferior):** nuevo. «Inicio» queda al centro y cada pantalla publica sus acciones a los lados; el catálogo usa «Buscar» y «Filtros» y el detalle, «Información», «Combate» y «Movimientos».
- **ADR-008 (Champions):** la atribución «Battle data provided by Pokémon Champions Battle Data», su enlace y la fecha de los datos ya no van al pie de las vistas de equipos: están en **Acerca de** (icono ⓘ de Inicio), a un toque desde cualquier punto de partida, y en «Créditos y avisos» de este README.

### ADR-001 · Drift (SQLite) como fuente de verdad observable

- **Estado:** Aceptado (23-oct-2026) · **Responsable:** Randy
- **Contexto:** OF-16 exige una persistencia estructurada y consultable, con búsquedas y filtros offline, transacciones y migraciones.
- **Decisión:** Drift sobre SQLite. Los DAOs exponen `Stream`s que la UI observa por medio de los repositorios.
- **Alternativas:** Isar o Hive (NoSQL, filtros relacionales más torpes, futuro de mantenimiento incierto); `sqflite` puro (sin tipos ni streams); caché del cliente GraphQL (no cumple OF-16).
- **Consecuencias:** Requiere generación de código (`build_runner`) y diseño de esquema. A cambio da SQL verificable, índices, transacciones (RNF-RES-04) y compatibilidad con el Database Inspector.

### ADR-005 · Presupuesto de llamadas a PokéAPI

- **Estado:** Aceptado · **Responsable:** Randy
- **Contexto:** PokéAPI GraphQL permite 100 llamadas por hora por IP y banea a quien abusa. La app hace health-checks, carga inicial, detalle y verificación de integridad.
- **Decisión:**
  - Un `ApiBudget` con ventana móvil de 60 min y tope de **90** llamadas.
  - Lotes de 200 y un solo request por detalle (incluida la cadena evolutiva).
  - Las consultas exitosas cuentan como health-check.
  - Ante un 429 se pausa según `Retry-After`.
  - Prioridad: interacción del usuario > integridad > refresco periódico.
- **Alternativas:** Sin control (riesgo de ban en plena demo); REST de PokéAPI (no cumple el requisito de GraphQL).
- **Consecuencias:** El refresco periódico puede posponerse. La carga inicial completa cuesta 7 llamadas.

## Cronograma

![Cronograma](docs/diagrams/D18_cronograma.png)

## Créditos y avisos

Todo lo siguiente también se muestra dentro de la app, en **Acerca de** (Inicio, arriba a la izquierda), junto con la fecha de los datos de Champions.

- Datos de Pokémon: [PokéAPI](https://pokeapi.co).
- Battle data provided by [Pokémon Champions Battle Data](https://championsbattledata.com).
- Iconos de los tipos Pokémon: [Pokémon Type SVG Icons](https://github.com/duiker101/pokemon-type-svg-icons), de **duiker101**, ofrecidos «for any use». Los PNG de `assets/icons/types/` se generan desde los SVG de `assets/icons/source/` con `python tools/render_type_icons.py`.
- Pokémon y sus nombres son marcas de Nintendo, Game Freak y Creatures Inc. RegiDex es un proyecto académico sin fines de lucro, no afiliado ni respaldado por ellos.
