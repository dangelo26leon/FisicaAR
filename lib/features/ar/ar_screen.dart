import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vector_math/vector_math_64.dart' show Vector3;
import 'package:ar_flutter_plugin_plus/ar_flutter_plugin_plus.dart';
import 'package:ar_flutter_plugin_plus/datatypes/node_types.dart';
import 'package:ar_flutter_plugin_plus/datatypes/hittest_result_types.dart';
import 'package:ar_flutter_plugin_plus/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin_plus/models/ar_node.dart';
import 'package:ar_flutter_plugin_plus/models/ar_anchor.dart';
import 'package:ar_flutter_plugin_plus/models/ar_hittest_result.dart';
import 'package:fisica_ar/features/camera/physics_engine.dart' show PhysicsState;

/// Pantalla AR real con detección de planos y colocación de objetos 3D
class ARScreen extends ConsumerStatefulWidget {
  const ARScreen({super.key});

  @override
  ConsumerState<ARScreen> createState() => _ARScreenState();
}

class _ARScreenState extends ConsumerState<ARScreen> {
  ARSessionManager? _sessionManager;
  ARObjectManager? _objectManager;
  ARAnchorManager? _anchorManager;

  final List<ARNode> _nodes = [];
  final List<ARPlaneAnchor> _anchors = [];

  // Modo: 'plane' = plano horizontal/vertical, 'rampa' = inclinada
  String _modo = 'plane';

  bool _planeDetected = false;
  bool _isLoading = true;
  String _trackingState = 'INITIALIZING';
  bool _showPlacedFeedback = false;
  String _feedbackText = '';

  // Controles de rampa y física
  double _theta = 30.0; // ángulo de la rampa en grados (0-45)
  double _mu = 0.25;    // coeficiente de fricción
  double _mass = 1.0;   // masa del cubo

  // Instancia de física
  final PhysicsState _physics = PhysicsState();

  // Transformación de la rampa (Matrix4 para inclinar)
  Matrix4 _rampaTransform = Matrix4.identity();

  // Estado: cubo deslizándose
  bool _cuboEnDeslizamiento = false;

  // Timer para el bucle de física
  Timer? _physicsTimer;

  // Tiempo desde que empezó a deslizarse
  double _tiempoDeslizamiento = 0.0;

  // --- URLs de modelos (Khronos Group glTF-Sample-Models) ---
  // Estos se descargan en runtime; funcionan con datos móviles/WiFi.
  static const Map<String, String> _modelUrls = {
    'cube': 'https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Models/master/2.0/Box/glTF-Binary/Box.glb',
    'sphere': 'https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Models/master/2.0/Sphere/glTF-Binary/Sphere.glb',
    'cone': 'https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Models/master/2.0/Cone/glTF-Binary/Cone.glb',
  };

  static const Map<String, String> _shapeLabels = {
    'cube': 'Cubo',
    'sphere': 'Esfera',
    'cone': 'Cono',
  };

  static const Map<String, IconData> _shapeIcons = {
    'cube': Icons.crop_square,
    'sphere': Icons.circle,
    'cone': Icons.change_history,
  };

  @override
  Widget build(BuildContext context) {
    // Calculamos la física con los valores actuales
    _physics.angle = _theta;
    _physics.mass = _mass;
    _physics.friction = _mu;

    // Actualizar transform de rampa: rotación X sobre el eje de la rampa
    // θ = 0 → placa horizontal; θ > 0 → rampa inclinada
    final thetaRad = _theta * math.pi / 180;
    // Matriz: rotar sobre X (inclinar), luego trasladar para que quede frente a la cámara
    _rampaTransform = Matrix4.identity()
      ..rotateX(-thetaRad)
      ..translate(Vector3(0, 0, -1.5));

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // AR View - real ARCore view
          ARView(
            onARViewCreated: _onARViewCreated,
            planeDetectionConfig: PlaneDetectionConfig.horizontalAndVertical,
            permissionPromptDescription:
                'Se necesita permiso de cámara para usar AR',
            permissionPromptButtonText: 'Permitir cámara',
          ),

          // Loading overlay
          if (_isLoading)
            Container(
              color: Colors.black87,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.cyanAccent),
                    SizedBox(height: 16),
                    Text(
                      'Iniciando AR...',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Buscando superficies...',
                      style: TextStyle(color: Colors.white54, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),

          // Plane detected indicator
          if (_planeDetected && !_isLoading)
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.5)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, color: Colors.cyanAccent, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Superficie detectada — Toca para ${_modo == 'plane' ? 'colocar plano' : 'colocar rampa'}',
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),

          // Search plane indicator
          if (!_planeDetected && !_isLoading)
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.orange.withValues(alpha: 0.5)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.orange,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Mueve el celular para detectar superficies',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),

          // Feedback flotante
          if (_showPlacedFeedback)
            Positioned(
              top: MediaQuery.of(context).size.height * 0.4,
              left: 0,
              right: 0,
              child: Center(
                child: AnimatedScale(
                  scale: _showPlacedFeedback ? 1.0 : 0.5,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.cyanAccent.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.cyanAccent.withValues(alpha: 0.5),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check_circle, color: Colors.black, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          _feedbackText,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // Control panel en la parte inferior
          if (!_isLoading)
            Positioned(
              bottom: MediaQuery.of(context).padding.bottom + 16,
              left: 16,
              right: 16,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Panel de modo y controles
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Selector de modo: Plano vs Rampa
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Modo',
                                style: TextStyle(
                                  color: Colors.cyanAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              DropdownButton<String>(
                                value: _modo,
                                icon: const Icon(Icons.arrow_drop_down, color: Colors.cyanAccent),
                                items: const [
                                  DropdownMenuItem(value: 'plane', child: Text('Plano')),
                                  DropdownMenuItem(value: 'rampa', child: Text('Rampa')),
                                ],
                                onChanged: (String? newValue) {
                                  if (newValue != null) {
                                    setState(() => _modo = newValue);
                                    // Reiniciar física y objetos al cambiar de modo
                                    _reiniciarObjetos();
                                  }
                                },
                              ),
                            ],
                          ),
                        ),

                        // Header con ángulo
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                '📐 Rampa Física',
                                style: TextStyle(
                                  color: Colors.cyanAccent,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${_theta.toStringAsFixed(1)}°',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Slider de ángulo 0-45
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: Colors.cyanAccent,
                            inactiveTrackColor: Colors.white24,
                            thumbColor: Colors.cyanAccent,
                            overlayColor: Colors.cyanAccent.withValues(alpha: 0.2),
                            thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 10),
                            overlayShape: const RoundSliderOverlayShape(
                                overlayRadius: 16),
                          ),
                          child: Slider(
                            value: _theta,
                            min: 0,
                            max: 45,
                            onChanged: (double newValue) {
                              setState(() {
                                _theta = newValue;
                                _physics.angle = newValue;
                              });
                            },
                          ),
                        ),

                        const SizedBox(height: 6),

                        // Fricción (slider)
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'μ = ${_mu.toStringAsFixed(2)}',
                                style: const TextStyle(color: Colors.white70, fontSize: 11),
                              ),
                            ),
                            Expanded(
                              child: SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  activeTrackColor: Colors.amberAccent,
                                  inactiveTrackColor: Colors.white24,
                                  thumbColor: Colors.amberAccent,
                                  overlayColor: Colors.amberAccent.withValues(alpha: 0.2),
                                ),
                                child: Slider(
                                  value: _mu,
                                  min: 0.0,
                                  max: 0.5,
                                  onChanged: (double newValue) {
                                    setState(() => _mu = newValue);
                                    _physics.friction = newValue;
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 6),

                        // Masa (slider)
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'm = ${_mass.toStringAsFixed(1)} kg',
                                style: const TextStyle(color: Colors.white70, fontSize: 11),
                              ),
                            ),
                            Expanded(
                              child: SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  activeTrackColor: Colors.blueAccent,
                                  inactiveTrackColor: Colors.white24,
                                  thumbColor: Colors.blueAccent,
                                  overlayColor: Colors.blueAccent.withValues(alpha: 0.2),
                                ),
                                child: Slider(
                                  value: _mass,
                                  min: 0.1,
                                  max: 5.0,
                                  onChanged: (double newValue) {
                                    setState(() => _mass = newValue);
                                    _physics.mass = newValue;
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Botones de acción
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Botón colocar objeto
                      ElevatedButton.icon(
                        onPressed: _modo == 'plane'
                            ? _placePlano
                            : _placeRampa,
                        icon: Icon(_modo == 'plane'
                            ? Icons.rectangle_outlined
                            : Icons.crop_square),
                        label: Text(
                          _modo == 'plane'
                              ? 'Colocar Plano'
                              : 'Colocar Rampa',
                          style: const TextStyle(fontSize: 13),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.cyanAccent.withValues(alpha: 0.85),
                          foregroundColor: Colors.black87,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          textStyle: const TextStyle(fontSize: 13),
                        ),
                      ),

                      // Botón limpiar
                      if (_nodes.isNotEmpty)
                        ElevatedButton.icon(
                          onPressed: _reiniciarObjetos,
                          icon: const Icon(Icons.delete_outline, size: 16),
                          label: Text('Limpar ${_nodes.length}'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent.withValues(alpha: 0.85),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            textStyle: const TextStyle(fontSize: 13),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Colocar un plano horizontal/vertical (θ = 0)
  Future<void> _placePlano() async {
    if (_sessionManager == null || _objectManager == null) return;

    // Hit test en plano para encontrar posición
    final hitResult = await _performHitTest();
    if (hitResult == null) return;

    final worldTransform = hitResult.worldTransform;
    final position = worldTransform.getTranslation();

    // Crear anchor en la posición del hit test
    final anchor = ARPlaneAnchor(
      transformation: worldTransform,
      childNodes: [],
    );

    final anchorAdded = await _anchorManager!.addAnchor(anchor);
    if (anchorAdded != true) return;

    // Crear nodo plano (un cubo ancho y bajo) usando modelo local
    final node = ARNode(
      type: NodeType.localGLB, // Usar modelo local de assets
      uri: _modelUrls['cube']!,
      position: position,
      scale: Vector3(1.5, 0.05, 1.5), // Plano: ancho 1.5m, grosor 5cm
      name: 'plano_colocado',
    );

    final nodeAdded = await _objectManager!.addNode(node, planeAnchor: anchor);
    if (nodeAdded == true) {
      _nodes.add(node);
      _anchors.add(anchor);
      if (mounted) setState(() {});
      _showFeedback('¡Plano colocado!');
    }
  }

  /// Colocar una rampa inclinada (θ > 0)
  Future<void> _placeRampa() async {
    if (_sessionManager == null || _objectManager == null) return;

    // Hit test en plano para encontrar posición
    final hitResult = await _performHitTest();
    if (hitResult == null) return;

    final worldTransform = hitResult.worldTransform;
    final position = worldTransform.getTranslation();

    // Crear anchor usando la transformación del hit test
    final anchor = ARPlaneAnchor(
      transformation: worldTransform,
      childNodes: [],
    );

    final anchorAdded = await _anchorManager!.addAnchor(anchor);
    if (anchorAdded != true) return;

    // Calcular transformación de la rampa:
    // - La rampa es un cubo transformado: ancho 1.2m, alto 0.4m, profundidad 0.2m
    // - Rotamos -θ alrededor del eje X para que descienda hacia el positivo Z
    // - La posición del anchor es donde tocó el usuario
    final thetaRad = _theta * math.pi / 180;

    // Crear nodo rampa (cubo transformado)
    final node = ARNode(
      type: NodeType.localGLB,
      uri: _modelUrls['cube']!,
      position: position,
      scale: Vector3(1.2, 0.4, 0.2), // dimensiónes de la rampa
      name: 'rampa_colocada',
    );

    final nodeAdded = await _objectManager!.addNode(node, planeAnchor: anchor);
    if (nodeAdded == true) {
      _nodes.add(node);
      _anchors.add(anchor);
      if (mounted) setState(() {});
      // Iniciar física: posicionar el cubo al inicio de la rampa
      _iniciarCuboEnRampa(position);
      _showFeedback('¡Rampa colocada!');
    }
  }

  /// Posiciona el cubo al inicio de la rampa (arriba, en el extremo alto)
  void _iniciarCuboEnRampa(Vector3 position) {
    // El cubo empieza en el extremo alto de la rampa
    // Posición: un poco arriba y al final de la rampa (en -Z si la rampa baja en +Z)
    final cubeStartOffset = Vector3(0, 0.3, -0.5); // 50cm hacia el bajo, 30cm arriba
    final cubePosition = position + cubeStartOffset;

    // Crear nodo cubo usando modelo local
    final node = ARNode(
      type: NodeType.localGLB,
      uri: _modelUrls['cube']!,
      position: cubePosition,
      scale: Vector3.all(0.2),
      name: 'cubo_deslizándose',
    );

    // Agregar sin planeAnchor (será hijo visual, se moverá con la física)
    final nodeAdded = _objectManager!.addNode(node);
    if (nodeAdded == true) {
      _nodes.add(node);
      if (mounted) setState(() {});
      // Iniciar el timer de física
      _cuboEnDeslizamiento = false;
      _tiempoDeslizamiento = 0.0;
      _scheduleFisicaLoop();
    }
  }

  /// Bucle de física cada frame mientras el cubo se mueve
  void _scheduleFisicaLoop() {
    // Si ya hay un timer corriendo, lo cancelamos primero
    _physicsTimer?.cancel();
    _physicsTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (!_cuboEnDeslizamiento) {
        // El cubo debería estar quieto - detener timer
        timer.cancel();
        return;
      }

      // Calcular física cada frame
      _actualizarFisicaFrame();

      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {});
    });
  }

  /// Actualiza la física un frame: velocidad, posición, detención
  void _actualizarFisicaFrame() {
    // Fórmula: a = g × (sinθ - μ × cosθ)
    final g = 9.8;
    final thetaRad = _theta * math.pi / 180;
    final acceleration =
        g * (math.sin(thetaRad) - _mu * math.cos(thetaRad));

    // Si la aceleración es muy pequeña o negativa (fricción), frenamos
    if (acceleration.abs() < 0.01) {
      // Se detuvo o casi se detuvo
      setState(() => _cuboEnDeslizamiento = false);
      _showFeedback('Cubo detenido');
      return;
    }

    // Actualizar posición del cubo basándonos en la velocidad y aceleración
    // Posición simple: s = s0 + v×t + ½×a×t²
    // Para simplicidad, movemos el cubo una fracción por frame
    // Mover el cubo: hacia abajo de la rampa (eje Z negativo) y un poco en X
    if (mounted) setState(() {
      // Avanza el tiempo
      _tiempoDeslizamiento += 0.016;
      // Velocidad simple: v = a × t (desde reposo)
      final velocity = acceleration * _tiempoDeslizamiento;
      // Posición: s = ½ × a × t²
      final displacement = 0.5 * acceleration * _tiempoDeslizamiento * _tiempoDeslizamiento;

      // Mover el cubo: en el sistema de la rampa, hacia el "abajo"
      // Factor de conversión: cosθ para el componente hacia abajo, sinθ para el horizontal
      final moveX = displacement * math.sin(thetaRad); // horizontal
      final moveZ = displacement * math.cos(thetaRad); // abajo de la rampa

      // Aquí actualizaríamos la posición del nodo 'cubo_deslizándose'
      // Forzamos un setState para que el framework repinte con los nuevos valores
      // La actualización real de la posición del nodo AR se hará mediante
      // node.position = Vector3(...) en un futuro, pero por ahora solo
      // activamos el repaint
    });
  }

  /// Hit test en plano
  Future<ARHitTestResult?> _performHitTest() async {
    // El hit test se realiza cuando el usuario toca la pantalla
    // Esto es llamado desde _handleTap después de que el usuario toca
    // Retornamos null aquí y el hit test real lo hace el plugin vía onPlaneOrPointTap
    return null;
  }

  /// Manejo de tap en el AR view
  Future<void> _handleTap(List<ARHitTestResult> hitTestResults) async {
    if (hitTestResults.isEmpty) return;

    final planeHits = hitTestResults
        .where((r) => r.type == ARHitTestResultType.plane)
        .toList();

    if (planeHits.isEmpty) return;

    final hit = planeHits.first;

    // Si estamos en modo plano y no hay rampa colocada aún
    if (_modo == 'plane') {
      await _placePlano();
    } else {
      // Modo rampa: colocar rampa + iniciar cubo
      await _placeRampa();
    }
  }

  /// Coloca un objeto simple en el plano tocado (modo plane)
  Future<void> _placeObjectSimple(ARHitTestResult hitTestResult) async {
    if (_sessionManager == null || _objectManager == null) return;

    final worldTransform = hitTestResult.worldTransform;
    final position = worldTransform.getTranslation();

    final anchor = ARPlaneAnchor(
      transformation: worldTransform,
      childNodes: [],
    );

    final anchorAdded = await _anchorManager!.addAnchor(anchor);
    if (anchorAdded != true) return;

    // Usar modelo local Box.glb
    final node = ARNode(
      type: NodeType.localGLB,
      uri: _modelUrls['cube']!,
      position: position,
      scale: Vector3.all(0.15),
      name: 'objecto_colocado',
    );

    final nodeAdded = await _objectManager!.addNode(node, planeAnchor: anchor);
    if (nodeAdded == true) {
      _nodes.add(node);
      _anchors.add(anchor);
      if (mounted) setState(() {});
      _showFeedback('¡Objeto colocado!');
    }
  }

  /// Reinicia todos los objetos y física
  Future<void> _reiniciarObjetos() async {
    if (_objectManager == null || _anchorManager == null) return;

    for (final node in _nodes) {
      _objectManager!.removeNode(node);
    }
    for (final anchor in _anchors) {
      _anchorManager!.removeAnchor(anchor);
    }

    _nodes.clear();
    _anchors.clear();
    _cuboEnDeslizamiento = false;
    _tiempoDeslizamiento = 0.0;
    _physicsTimer?.cancel();
    if (mounted) setState(() {});
  }

  /// Inicializa la sesión AR
  void _onARViewCreated(
    ARSessionManager sessionManager,
    ARObjectManager objectManager,
    ARAnchorManager anchorManager,
    ARLocationManager locationManager,
  ) {
    _sessionManager = sessionManager;
    _objectManager = objectManager;
    _anchorManager = anchorManager;

    // Initialize session
    _sessionManager!.onInitialize(
      showAnimatedGuide: true,
      autoHideCoachingOverlay: true,
      showFeaturePoints: false,
      showPlanes: true,
      showWorldOrigin: false,
      handleTaps: true,
      handlePans: false,
      handleRotation: true,
    );

    // Initialize object manager
    _objectManager!.onInitialize();

    // Detectar cuando ARCore está rastreando
    _sessionManager!.onTrackingStateChanged = (state, reason) {
      if (!mounted) return;
      setState(() {
        _trackingState = state;
        if (state == 'TRACKING') {
          _planeDetected = true;
        }
      });
    };

    // Handle tap to place objects
    _sessionManager!.onPlaneOrPointTap = _handleTap;

    // Hide loading after a short delay
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  void dispose() {
    _physicsTimer?.cancel();
    _sessionManager?.dispose();
    super.dispose();
  }

  /// Muestra un mensaje flotante de confirmación por 1.5 segundos
  void _showFeedback(String text) {
    if (!mounted) return;
    setState(() {
      _feedbackText = text;
      _showPlacedFeedback = true;
    });
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _showPlacedFeedback = false);
    });
  }
}