import 'dart:async';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../auth/login_screen.dart';

/// Pantalla de inicio animada (Welcome · Figma node 10:201).
/// Reproduce una sola vez el timeline de 3400 ms y navega al Login.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const double _duration = 3400; // ms, 1 ciclo
  static const Duration _holdEnd =
      Duration(milliseconds: 1600); // pausa del estado final
  static const int _warmupFrames = 6; // frames de calentamiento antes de animar

  late final AnimationController _c;
  Timer? _autoNav;
  int _warmCount = 0;
  bool _warmedUp = false;
  bool _navigated = false;

  // ---- helpers de timeline -------------------------------------------------
  /// Intervalo [from → to] en % del ciclo, con curva.
  static const Curve _defaultCurve = Curves.ease;

  static const Curve _orbitCurve = Cubic(0.2, 0.7, 0.2, 1);

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this,
        duration: Duration(milliseconds: _duration.toInt()))
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) {
          _autoNav?.cancel();
          _autoNav = Timer(_holdEnd, _goLogin);
        }
      });
    // Calienta los shaders de los SVG pintándolos casi invisibles durante
    // unos frames; sin esto, el arranque frío se "come" la animación.
    WidgetsBinding.instance.addPostFrameCallback(_warmup);
  }

  void _warmup(Duration _) {
    if (!mounted || _warmedUp) return;
    _warmCount++;
    if (_warmCount >= _warmupFrames) {
      _warmedUp = true;
      setState(() {});
      _c.forward();
      _autoNav = Timer(
        Duration(milliseconds: _duration.toInt()) + _holdEnd +
            const Duration(milliseconds: 600),
        _goLogin,
      );
      return;
    }
    // No hay nada que repintar todavía: pide el siguiente frame a mano.
    WidgetsBinding.instance.scheduleFrame();
    WidgetsBinding.instance.addPostFrameCallback(_warmup);
  }

  /// Opacidad efectiva: durante el calentamiento todo se pinta casi al 0
  /// para compilar shaders sin mostrar nada.
  double _warm(double opacity) =>
      _warmedUp ? opacity : 0.004; // ~invisible, pero se pinta

  void _goLogin() {
    if (!mounted || _navigated) return;
    _navigated = true;
    _autoNav?.cancel();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  void dispose() {
    _autoNav?.cancel();
    _c.dispose();
    super.dispose();
  }

  double _p(double from, double to, {Curve curve = _defaultCurve}) {
    final start = from / 100;
    final end = to / 100;
    final t = ((_c.value - start) / (end - start)).clamp(0.0, 1.0);
    return curve.transform(t);
  }

  // ---- opacidades ----------------------------------------------------------
  double get _platformOpacity => _p(36.765, 57.353);
  double get _phoneVisible => _c.value < 0.29412 ? 0.0 : 1.0; // step-end
  double get _speakerOpacity => _p(19.118, 35.294);
  double get _cornersOpacity => _p(19.118, 35.294);
  double get _orbitsOpacity => _p(23.529, 63.235, curve: _orbitCurve);
  double get _nucleusOpacity => _p(39.706, 55.0);
  double get _beamOpacity {
    final v = _c.value * 100;
    if (v < 23.529) return 0.0;
    if (v < 29.412) return 0.7 * _p(23.529, 29.412);
    if (v < 47.059) return 0.7;
    if (v < 52.941) return 0.7 * (1 - _p(47.059, 52.941));
    return 0.0;
  }

  double get _beamY => -48.88 + _p(23.529, 52.941) * (48.88 * 2);
  double get _wordmarkOpacity => _p(48.529, 69.118);
  double get _wordmarkY => 11.28 * (1 - _p(48.529, 69.118));
  double get _orbitRotation => (-2.094395) * (1 - _p(23.529, 63.235, curve: _orbitCurve));
  double get _orbitScale => 0.55 + 0.45 * _p(23.529, 63.235, curve: _orbitCurve);

  double get _nucleusScale {
    final v = _c.value * 100;
    if (v < 55.0) return 0.2 + 1.15 * _p(39.706, 55.0);
    return 1.35 - 0.35 * _p(55.0, 63.235);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    // Figma: frame 393×852, ilustración+wordmark dentro de un box de 376×376.
    final scale = size.width / 393;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: GestureDetector(
        onTap: _goLogin, // toque para saltar la animación
        child: SizedBox.expand(
          child: Column(
            children: [
              const Spacer(flex: 3),
              Expanded(
                flex: 5,
                child: Center(
                  child: SizedBox(
                    width: 376 * scale,
                    height: 376 * scale,
                    child: FittedBox(
                      child: SizedBox(
                        width: 376,
                        height: 376,
                        child: AnimatedBuilder(
                          animation: _c,
                          builder: (context, _) => Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // 1. Plataforma
                              Positioned(
                                left: 89.488,
                                top: 206.048,
                                child: Opacity(
                                  opacity: _warm(_platformOpacity),
                                  child: SvgPicture.asset(
                                    'assets/svg/plataforma.svg',
                                    width: 197.024,
                                    height: 41.36,
                                  ),
                                ),
                              ),
                              // 2. Contorno del teléfono (dibujado, step-end)
                              Positioned(
                                left: 128.592,
                                top: 64.672,
                                child: Opacity(
                                  opacity: _warm(_phoneVisible),
                                  child: SvgPicture.asset(
                                    'assets/svg/telefono.svg',
                                    width: 118.816,
                                    height: 166.944,
                                  ),
                                ),
                              ),
                              // 3. Altavoz (línea superior)
                              Positioned(
                                left: 173.712,
                                top: 77.456,
                                child: Opacity(
                                  opacity: _warm(_speakerOpacity),
                                  child: SvgPicture.asset(
                                    'assets/svg/altavoz.svg',
                                    width: 28.576,
                                    height: 6.016,
                                  ),
                                ),
                              ),
                              // 4. Esquinas del escáner
                              Positioned(
                                left: 142.504,
                                top: 91.368,
                                child: Opacity(
                                  opacity: _warm(_cornersOpacity),
                                  child: SvgPicture.asset(
                                    'assets/svg/scanner.svg',
                                    width: 90.992,
                                    height: 128.592,
                                  ),
                                ),
                              ),
                              // 5. Órbitas (rotación + escala)
                              Positioned(
                                left: 139.91,
                                top: 110.544,
                                child: Opacity(
                                  opacity: _warm(_orbitsOpacity),
                                  child: Transform.rotate(
                                    angle: _orbitRotation,
                                    child: Transform.scale(
                                      scale: _orbitScale,
                                      child: SvgPicture.asset(
                                        'assets/svg/orbitas.svg',
                                        width: 96.198,
                                        height: 95.504,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              // 6. Núcleo
                              Positioned(
                                left: 179.728,
                                top: 147.392,
                                child: Opacity(
                                  opacity: _warm(_nucleusOpacity),
                                  child: Transform.scale(
                                    scale: _nucleusScale,
                                    child: SvgPicture.asset(
                                      'assets/svg/nucleo.svg',
                                      width: 16.544,
                                      height: 16.544,
                                    ),
                                  ),
                                ),
                              ),
                              // 7. Haz (línea que atraviesa el átomo)
                              Positioned(
                                left: 146.64,
                                top: 155.664,
                                child: Opacity(
                                  opacity: _warm(_beamOpacity),
                                  child: Transform.translate(
                                    offset: Offset(0, _beamY),
                                    child: CustomPaint(
                                      size: const Size(82.72, 1.504),
                                      painter: _BeamPainter(),
                                    ),
                                  ),
                                ),
                              ),
                              // 8. Marca / wordmark
                              Positioned(
                                left: 74.448,
                                top: 265.456,
                                child: Opacity(
                                  opacity: _warm(_wordmarkOpacity),
                                  child: Transform.translate(
                                    offset: Offset(0, _wordmarkY),
                                    child: SizedBox(
                                      width: 227.104,
                                      height: 60.912,
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: RichText(
                                          text: const TextSpan(
                                            children: [
                                              TextSpan(
                                                text: 'Física ',
                                                style: TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 50.384,
                                                  color: Colors.white,
                                                  letterSpacing: -1.5,
                                                ),
                                              ),
                                              TextSpan(
                                                text: 'AR',
                                                style: TextStyle(
                                                  fontFamily: 'Inter',
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 50.384,
                                                  color: Color(0xFF00D2B4),
                                                  letterSpacing: -1.5,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(flex: 3),
            ],
          ),
        ),
      ),
    );
  }
}

/// Línea horizontal del haz: stroke #00D2B4, 1.504 px, extremos redondos.
class _BeamPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00D2B4)
      ..strokeWidth = 1.504
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
