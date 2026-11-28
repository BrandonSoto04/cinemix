# CineMix

Aplicación móvil desarrollada en **Flutter** para explorar películas y series, consultar información de catálogo, gestionar cuentas y reseñas en **Firebase**, y recibir recomendaciones con **CineMix AI** (integración con Gemini mediante `Dio` y respaldo en catálogo).

---

## Estructura y arquitectura del proyecto

El código fuente se organiza por capas dentro de `lib/`:

* `lib/config/`: configuración general de la aplicación y entorno.
* `lib/domain/`: entidades y contratos del dominio (como `SearchResult` y `SearchRepository`).
* `lib/infrastructure/`: implementaciones de servicios y fuentes de datos, incluyendo `GeminiChatService`, integración con catálogo/búsqueda y acceso a Firebase.
* `lib/presentation/`: interfaz de usuario, pantallas, widgets y manejo de estado con **Riverpod** (`GeminiChatNotifier`, `GeminiChatState`, autenticación y búsqueda).
* `lib/firebase_options.dart`: configuración generada de FlutterFire para conectar el proyecto con Firebase.
* `lib/main.dart`: punto de entrada de la aplicación.

---

## Archivos y elementos clave revisados

| Elemento / Archivo | Capa o servicio | Función principal |
| :--- | :--- | :--- |
| `lib/main.dart` y `lib/firebase_options.dart` | Arranque / Firebase | Inicialización de la app y conexión de FlutterFire con Firebase. |
| `lib/infrastructure/services/gemini_chat_service.dart` | Infraestructura (`Dio`) | Consulta la API REST de Gemini (`v1beta`) con `GEMINI_API_KEY` desde `dotenv`, prioriza modelos `flash` compatibles (`3.0-flash` / `3-flash`) y devuelve JSON estructurado (`reply` y `recommendations`). |
| `lib/presentation/providers/gemini_chat_provider.dart` (o equivalente) | Presentación (`Riverpod`) | Gestiona el estado del chat, valida `dailySharedLimit` (configurado en `15`), resuelve recomendaciones en el catálogo, activa `_buildFallbackRecommendations` ante fallos o límite alcanzado y sincroniza el contador diario. |
| `lib/domain/` (`SearchResult`, `SearchRepository`) | Dominio | Define las entidades y el contrato de búsqueda de contenido (`movie` y `tv`). |
| Firestore: `ai_global_usage/{YYYY-MM-DD}` | Cloud Firestore | Almacena el contador diario compartido (`count`, `date` y `updatedAt`) por fecha y reinicia de forma natural cada día en un nuevo documento. |
| Firestore: `users/{userId}` y `reviews/{reviewId}` | Cloud Firestore | Reglas de seguridad para datos de usuario y reseñas. |

---

## Funcionalidades principales

### 1. Catálogo y búsqueda
* Consulta y exploración de títulos (`movie` y `tv`) a través de la capa de búsqueda/catálogo.
* Resolución de recomendaciones en tarjetas listas para abrirse dentro de la app.

### 2. Autenticación y reseñas en Cloud Firestore
* Gestión de sesión de usuarios autenticados.
* Almacenamiento y reglas de acceso por colección en **Cloud Firestore** (`users/{userId}`, `reviews/{reviewId}` y `ai_global_usage/{dateKey}`).

### 3. Asistente CineMix AI (Gemini + Respaldo)
* `GeminiChatService` envía los últimos mensajes del historial reciente a la API REST de Gemini (`v1beta`) usando `GEMINI_API_KEY` cargada desde `dotenv`, resolviendo modelos `flash` compatibles (`3.0-flash` / `3-flash`) y solicitando respuesta estructurada en JSON (`reply` y `recommendations` con `title`, `year`, `mediaType` y `reason`).
* El notifier del chat convierte las sugerencias (`seeds`) en elementos del catálogo mediante la búsqueda multi-resultado.
* **Respaldo automático:** cuando la API de Gemini presenta límite, error o falta de disponibilidad, o cuando se alcanza el tope diario configurado, se generan sugerencias de respaldo desde el catálogo sin bloquear la interacción.

### 4. Contador global diario compartido en Firestore
* El consumo diario se centraliza en la colección `ai_global_usage/{dateKey}` (`YYYY-MM-DD`, por ejemplo `2026-11-28`), guardando `count`, `date` y `updatedAt` (`FieldValue.serverTimestamp()`).
* **Reinicio automático por fecha:** cada día nuevo utiliza su propia clave `YYYY-MM-DD` comenzando desde `0`, conservando los documentos de días anteriores como historial.
* **Sincronización entre cuentas:** al iniciar sesión, cambiar de cuenta o enviar consultas, la aplicación calcula las consultas restantes compartidas a partir de `dailySharedLimit` (actualmente en `15` para pruebas controladas de corte a `0`).

---

## Configuración y ejecución local

1. Instala las dependencias:
   ```bash
   flutter pub get