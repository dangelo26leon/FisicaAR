# VectorLab AR — Plan de Desarrollo

> Laboratorio de Mecánica y Vectores de Física en Realidad Aumentada
> Documento de coordinación tecnológica — generado desde el contexto del proyecto Stitch.

## 0. Decisiones confirmadas

- **Ruta A (confirmada):** Flutter + augen. Pruebas en **emulador Android Studio** (desarrollo
  diario) + **teléfono Android real en casa** (pruebas ARCore). iPhone queda para fase de
  publicación futura (Mac en nube + $99), no para este proyecto universitario.
- **Flujo de diseño:** usar el **MCP de Stitch** (proyecto `8653421429385558719`) como fuente
  de verdad: design system + screenshots + HTML de cada pantalla.
- **Implementación de interfaces paso a paso:** primero **Login**, luego avanzar pantalla por
  pantalla (no todas de golpe).
- **Flutter SDK:** 3.50.1 stable, instalado en `C:\flutter` (ZIP oficial verificado SHA256).

---

## 1. Contexto del producto

**Idea:** Asistente Virtual de Física y Mecánica Vectorial en Realidad Aumentada.

**Problema:** Conceptos abstractos como fuerza, aceleración, momento de torsión o
diagramas de cuerpo libre son difíciles de visualizar en papel. Estudiantes con
dificultades de aprendizaje abstracto o TDAH pierden el hilo con ecuaciones sin
representación espacial.

**Solución:**
- **Realidad Aumentada:** proyecta vectores de fuerza (flechas 3D con magnitudes
  dinámicas), trayectorias parabólicas y tensiones sobre objetos reales del
  entorno (plano inclinado, sistema de poleas en la mesa).
- **Visión Computacional:**
  - Seguimiento de objetos reales: la cámara detecta objetos cotidianos (bloques,
    rampas, pelotas) y dibuja automáticamente vectores de gravedad, fricción y
    fuerza normal.
  - Control de simulación: ajuste de masa o gravedad mediante gestos (deslizar la
    mano verticalmente).
- **Accesibilidad:**
  - Modo Simplificado: solo fuerzas principales en pictogramas interactivos y
    colores primarios.
  - Narración de voz paso a paso que explica el comportamiento físico según
    cambian las variables.

**Objetivo general:** herramienta educativa inclusiva que transforma ecuaciones
abstractas en representaciones espaciales 3D interactivas sobre el entorno real,
accesible mediante gestos sin contacto y retroalimentación auditiva.

---

## 2. Stack tecnológico (definido)

| Capacidad | Tecnología | Notas |
|---|---|---|
| Framework | **Flutter** (Dart) | Un solo código para Android/iOS |
| Estado | **Riverpod** | Estándar moderno, limpio con Firebase |
| AR | **`augen` ^1.5.0** | Detección de planos, modelos GLB/GLTF, física integrada, puro Dart. ARCore (Android) / RealityKit (iOS) |
| Backend | **Firebase** | `firebase_auth` (roles estudiante/docente), `cloud_firestore` (experimentos, progreso, métricas), `firebase_analytics` opcional |
| Visión computacional | **`google_mlkit_object_detection`** | Detección on-device de objetos (bloques, rampas, pelotas) |
| Gestos de mano | **MediaPipe Hands** (task vision) | Tracking de landmarks para control sin contacto |
| Narración de voz | **`flutter_tts`** | TTS offline, pasos explicativos |
| Plataforma primera | **Android** (API 24+) | Pruebas en emulador + teléfono Android real; iOS se añade después sin reescribir |

### Sistema de diseño (extraído del MCP de Stitch)

**"Kinetic Clarity"** — estilo *Luminous Spatial Minimalist* (oscuro, glassmorphic HUD,
accentos lumínicos; pensado para TDAH/neurodivergencia):

- **Modo:** Dark. **Primario:** `#46efcf` / container `#00d2b4`. **Secundario:** `#b4c5ff` /
  container `#0053db`. **Terciario:** `#ffcbb2`. **Fondo:** `#0d1320` (elevaciones
  `#080e1b`→`#2f3543`). **Texto:** `#dde2f5`. **Outline:** `#85948f`. **Error:** `#ffb4ab`.
- **Tipografía:** Plus Jakarta Sans (headlines 600-800) + Inter (body/labels).
- **Redondeo:** 8px. **Spacing:** xs .25 / sm .5 / md 1 / lg 1.5 / xl 2 rem.
- Tokens completos (40+ colores, escala tipográfica display/headline/body/label) disponibles
  vía `get_project` → `designTheme` para mapearlos a `ThemeData` de Flutter.

### Stack AR alternativo (fallback)
`ar_flutter_plugin_plus` — si `augen` presenta problemas de compatibilidad.

---

## 3. Alcance del MVP

✅ **Incluido desde el inicio:**
1. AR con detección de planos + vectores de fuerza 3D colocados por toque
2. Narración de voz (TTS) al cambiar variables
3. Detección de objetos con ML Kit (dibujo automático de fuerzas)
4. Gestos de mano (MediaPipe) — **capa adicional sobre la interacción táctil**

✅ **Interacción base:** táctil (toque para colocar vectores, sliders para
masa/gravedad). Los gestos se añaden como canal secundario, no reemplazan el táctil.

**Fases de implementación sugeridas (respetando el alcance completo):**
- **Fase 1 — Cimiento:** proyecto Flutter + Riverpod + Firebase Auth/Firestore + pantallas base (Login, Experimentos, Perfil)
- **Fase 2 — Núcleo AR:** `augen` + detección de planos + colocación de vectores 3D + ajuste táctil de variables
- **Fase 3 — Motor físico de vectores:** cálculo de fuerzas (gravedad, normal, fricción, tensión), trayectorias parabólicas, modo simplificado
- **Fase 4 — Accesibilidad:** TTS narrado + Modo Simplificado (pictogramas/colores)
- **Fase 5 — Visión computacional:** ML Kit object detection → vectores automáticos
- **Fase 6 — Gestos:** MediaPipe Hands → control sin contacto

---

## 4. Estructura de pantallas (diseño Stitch)

Proyecto Stitch: **"Diseño de Interfaz Móvil"** (`projects/8653421429385558719`)

| Pantalla Stitch | Pantalla app | Feature |
|---|---|---|
| Login y Registro - VectorLab AR | `auth/` | Fase 1 |
| Experimentos - VectorLab AR | `experiments/` | Fase 1 |
| Ajuste de Variables Físicas | `experiments/variables` | Fase 2 |
| Cámara AR - Visor de Laboratorio | `ar_viewer/` | Fase 2 |
| Panel Docente - Métricas de Comprensión | `teacher_panel/` | Fase 1 |
| Perfil y Progreso - Mateo Rivas | `profile/` | Fase 1 |

---

## 5. Estructura de código propuesta

```
lib/
├── main.dart
├── core/
│   ├── theme/          # Tema claro/oscuro + Modo Simplificado
│   ├── router/         # GoRouter o rutas nombradas
│   └── constants/
├── features/
│   ├── auth/           # Login, registro, roles
│   ├── ar_viewer/      # augen: planos, modelos, vectores 3D
│   ├── physics/        # Motor de vectores y fuerzas (dominio puro, testeable)
│   ├── experiments/    # Catálogo + ajuste de variables
│   ├── teacher_panel/  # Métricas (Firestore streams)
│   ├── profile/        # Progreso del estudiante
│   ├── accessibility/  # TTS + Modo Simplificado
│   ├── cv/             # ML Kit object detection
│   └── gestures/       # MediaPipe hands
└── shared/             # Widgets reutilizables
```

### Modelo de datos inicial (Firestore)
```
users/{uid}            → role: student|teacher, name, classId
classes/{id}           → name, teacherUid
experiments/{id}       → title, setup, variables, vectors
progress/{uid_exp}     → studentUid, experimentId, state, metrics, updatedAt
```

---

## 6. Criterios de éxito del MVP

- [ ] Login/registro con roles (estudiante / docente)
- [ ] Cámara AR detecta plano horizontal y permite colocar un objeto 3D
- [ ] Se dibujan vectores de fuerza (gravedad, normal, fricción) sobre el objeto
- [ ] Slider de masa/gravedad actualiza vectores y trayectoria en tiempo real
- [ ] TTS narra el cambio de estado físico
- [ ] Detección de al menos 1 objeto cotidiano dibuja sus fuerzas automáticamente
- [ ] Gestión de mano (deslizar) ajusta una variable
- [ ] Modo Simplificado limita la UI a pictogramas y colores primarios
- [ ] Panel docente muestra métricas de comprensión en tiempo real
