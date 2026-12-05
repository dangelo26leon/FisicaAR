import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:permission_handler/permission_handler.dart';

/// Servicio para manejar la cámara del dispositivo.
class CameraService {
  CameraService._();
  static final CameraService instance = CameraService._();

  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _isInitialized = false;

  CameraController? get controller => _controller;
  bool get isInitialized => _isInitialized;

  /// Inicializa la cámara trasera.
  Future<bool> initializeCamera() async {
    try {
      // Solicitar permiso de cámara
      final permission = await Permission.camera.request();
      if (!permission.isGranted) {
        debugPrint('Permiso de cámara denegado');
        return false;
      }

      // Obtener cámaras disponibles
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        debugPrint('No hay cámaras disponibles');
        return false;
      }

      // Seleccionar cámara trasera
      final backCamera = _cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras.first,
      );

      // Crear controller
      _controller = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      // Inicializar
      await _controller!.initialize();
      _isInitialized = true;
      debugPrint('Cámara inicializada correctamente');
      return true;
    } catch (e) {
      debugPrint('Error al inicializar cámara: $e');
      _isInitialized = false;
      return false;
    }
  }

  /// Detiene la cámara.
  Future<void> dispose() async {
    await _controller?.dispose();
    _controller = null;
    _isInitialized = false;
  }

  /// Obtiene el widget de preview de la cámara.
  Widget? getCameraPreview() {
    if (!_isInitialized || _controller == null) return null;
    return CameraPreview(_controller!);
  }
}
