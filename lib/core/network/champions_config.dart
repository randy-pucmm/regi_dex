// Configuración del servicio Pokémon Champions Battle Data (ADR-008).

/// Raíz del servicio. Se cambia con `--dart-define=CHAMPIONS_ENDPOINT=...`.
const defaultChampionsEndpoint = 'https://championsbattledata.com';

/// Espera máxima por el índice (RNF-RES-01); pesa unos 18 MB sin comprimir.
const championsIndexTimeout = Duration(seconds: 20);

/// Espera máxima por las estadísticas de uso de un Pokémon.
const championsBattleTimeout = Duration(seconds: 10);

/// Vigencia de la caché del índice y de las estadísticas de uso (RNF-API-02).
const championsCacheMaxAge = Duration(hours: 24);

/// Vigencia por debajo de la cual la descarga en segundo plano no vuelve a
/// pedir el uso de un Pokémon y formato. El refresco al editar un miembro sigue
/// usando [championsCacheMaxAge].
const championsUsageBackgroundMaxAge = Duration(days: 7);

/// Peticiones por hora de la descarga en segundo plano. El servicio no publica
/// un límite y un ritmo alto puede hacer que bloquee la IP, así que es bajo.
const championsBackgroundPerHour = 30;

/// Pausa entre dos peticiones de la descarga en segundo plano.
const championsBackgroundPace = Duration(seconds: 5);

/// Espera tras un fallo de la descarga en segundo plano antes de volver a
/// intentarlo por su cuenta (con un 429 se usa `Retry-After` si es mayor).
const championsFailureCooldown = Duration(minutes: 30);

/// Cómo se identifica la app ante el servicio.
const championsUserAgent = 'RegiDex/1.0 (proyecto academico, Flutter)';
