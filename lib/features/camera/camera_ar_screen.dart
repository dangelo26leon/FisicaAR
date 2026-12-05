import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_theme.dart';
import 'camera_service.dart';
import 'physics_provider.dart';

/// Pantalla Camera AR — réplica exacta del frame "Camara AR" de Figma (node 134:196).
class CameraARScreen extends ConsumerStatefulWidget {
  const CameraARScreen({super.key});

  @override
  ConsumerState<CameraARScreen> createState() => _CameraARScreenState();
}

class _CameraARScreenState extends ConsumerState<CameraARScreen> {
  bool _cameraInitialized = false;
  bool _loadingCamera = true;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final success = await CameraService.instance.initializeCamera();
    if (mounted) {
      setState(() {
        _cameraInitialized = success;
        _loadingCamera = false;
      });
    }
  }

  @override
  void dispose() {
    CameraService.instance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- AR Viewport Canvas Area ---
              _ARViewport(
                cameraInitialized: _cameraInitialized,
                loadingCamera: _loadingCamera,
              ),
              // --- Interactive Laboratory HUD Controls Section ---
              _LabHUDControls(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
// AR Viewport Canvas Area (node 134:199)
// ===========================================================================

class _ARViewport extends ConsumerWidget {
  const _ARViewport({
    required this.cameraInitialized,
    required this.loadingCamera,
  });

  final bool cameraInitialized;
  final bool loadingCamera;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final physics = ref.watch(physicsProvider);

    return AspectRatio(
      aspectRatio: 4 / 5,
      child: Container(
        constraints: const BoxConstraints(maxHeight: 580),
        decoration: const BoxDecoration(
          color: AppColors.surfaceLowest,
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final vw = constraints.maxWidth;
            final vh = constraints.maxHeight;

            return Stack(
              fit: StackFit.expand,
              children: [
                // Camera Feed Background Layer
                if (cameraInitialized)
                  _buildCameraPreview()
                else
                  _buildPlaceholder(),

                // Spatial Holographic HUD Grid overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.surface.withValues(alpha: 0.6),
                        Colors.transparent,
                        AppColors.surface.withValues(alpha: 0.9),
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                  ),
                ),

                // AR Grid Anchor Points (subtle perspective)
                CustomPaint(
                  painter: _ARGridPainter(),
                ),

                // Wooden Ramp Target Box with corner reticles
                Positioned(
                  top: 0.32 * vh,
                  left: 0.16 * vw,
                  right: 0.16 * vw,
                  bottom: 0.18 * vh,
                  child: _RampTargetBox(),
                ),

                // Vector badges - clean column layout
                Positioned(
                  top: vh * 0.42,
                  left: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _VectorBadge(
                        label: '● NORMAL: ${physics.normalForce.toStringAsFixed(1)} N',
                        color: const Color(0xFF2ADEC0),
                      ),
                      const SizedBox(height: 4),
                      _VectorBadge(
                        label: '● PESO: ${physics.weightForce.toStringAsFixed(1)} N',
                        color: const Color(0xFFB4C5FF),
                      ),
                      const SizedBox(height: 4),
                      _VectorBadge(
                        label: '● FRICCIÓN: ${physics.frictionForce.toStringAsFixed(1)} N',
                        color: const Color(0xFFFFB4AB),
                      ),
                      const SizedBox(height: 4),
                      _VectorBadge(
                        label: '● a: ${physics.acceleration.toStringAsFixed(1)} m/s²',
                        color: const Color(0xFFFFA575),
                      ),
                    ],
                  ),
                ),

                // Cube label - simple badge centered
                Positioned(
                  top: vh * 0.55,
                  left: vw * 0.35,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xE6242A38),
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Text(
                      'Cubo m=${physics.mass.toStringAsFixed(1)}kg',
                      style: AppText.labelSm(color: AppColors.onSurface).copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.44,
                      ),
                    ),
                  ),
                ),

                // MediaPipe Hands Pill (Top Left)
                Positioned(
                  top: 12,
                  left: 12,
                  child: _MediaPipePill(),
                ),

                // ADHD Mode & Voice TTS HUD Controls (Top Right)
                Positioned(
                  top: 12,
                  right: 12,
                  child: _HUDControls(),
                ),

                // Floating Live Telemetry Panel (Bottom)
                Positioned(
                  bottom: 12,
                  left: 12,
                  right: 12,
                  child: _TelemetryPanel(physics: physics),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCameraPreview() {
    final cameraService = CameraService.instance;
    if (cameraService.controller == null) return _buildPlaceholder();

    return ClipRect(
      child: Transform.scale(
        scale: 1.0,
        child: Center(
          child: AspectRatio(
            aspectRatio: 1 / cameraService.controller!.value.aspectRatio,
            child: CameraPreview(cameraService.controller!),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    if (loadingCamera) {
      return Container(
        color: AppColors.surfaceLowest,
        child: const Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
          ),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF1A1F2D),
            AppColors.surfaceLowest,
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.camera_alt_outlined,
              size: 64,
              color: AppColors.onSurfaceVariant.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 8),
            Text(
              'Cámara no disponible',
              style: AppText.labelSm(color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

// --- AR Grid Painter ---
class _ARGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.1)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    // Perspective grid lines
    for (double i = 0; i <= 1.0; i += 0.2) {
      canvas.drawLine(
        Offset(0, size.height * i),
        Offset(size.width, size.height * i),
        paint,
      );
      canvas.drawLine(
        Offset(size.width * i, 0),
        Offset(size.width * i, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// --- Wooden Ramp Target Box (node 134:203) ---
class _RampTargetBox extends StatefulWidget {
  @override
  State<_RampTargetBox> createState() => _RampTargetBoxState();
}

class _RampTargetBoxState extends State<_RampTargetBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _glowAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final glowOpacity = _glowAnimation.value;
    final reticleColor = Color.fromRGBO(70, 239, 207, glowOpacity);

    return Stack(
      children: [
        // Corner reticles with glow animation
        // Top-left
        Positioned(
          top: 0,
          left: 0,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: reticleColor, width: 2),
                top: BorderSide(color: reticleColor, width: 2),
              ),
            ),
          ),
        ),
        // Top-right
        Positioned(
          top: 0,
          right: 0,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(color: reticleColor, width: 2),
                top: BorderSide(color: reticleColor, width: 2),
              ),
            ),
          ),
        ),
        // Bottom-left
        Positioned(
          bottom: 0,
          left: 0,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: reticleColor, width: 2),
                bottom: BorderSide(color: reticleColor, width: 2),
              ),
            ),
          ),
        ),
        // Bottom-right
        Positioned(
          bottom: 0,
          right: 0,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(color: reticleColor, width: 2),
                bottom: BorderSide(color: reticleColor, width: 2),
              ),
            ),
          ),
        ),

        // YOLOv8 Classification Badge
        Positioned(
          top: -12,
          left: 8,
          child: _YOLOv8Badge(),
        ),
      ],
    );
  }
}

// --- YOLOv8 Badge (node 134:208) ---
class _YOLOv8Badge extends StatefulWidget {
  @override
  State<_YOLOv8Badge> createState() => _YOLOv8BadgeState();
}

class _YOLOv8BadgeState extends State<_YOLOv8Badge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xE61A1F2D),
        borderRadius: BorderRadius.circular(9999),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, 1),
            blurRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Blinking indicator
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(
                    alpha: 0.5 + 0.5 * _controller.value,
                  ),
                  shape: BoxShape.circle,
                ),
              );
            },
          ),
          const SizedBox(width: 4),
          Text(
            'YOLOv8: Rampa de Madera (98%)',
            style: AppText.labelSm(color: AppColors.primary).copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.44,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Vector Badge (nodes 134:224, 134:229, 134:234, 134:239) ---
class _VectorBadge extends StatefulWidget {
  const _VectorBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  State<_VectorBadge> createState() => _VectorBadgeState();
}

class _VectorBadgeState extends State<_VectorBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xE6242A38),
        borderRadius: BorderRadius.circular(9999),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A000000),
            offset: const Offset(0, 4),
            blurRadius: 6,
            spreadRadius: -1,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Animated pulsing dot
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Container(
                width: 8 * _pulseAnimation.value,
                height: 8 * _pulseAnimation.value,
                decoration: BoxDecoration(
                  color: widget.color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: widget.color.withValues(alpha: 0.6),
                      blurRadius: 4 * _pulseAnimation.value,
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 4),
          Text(
            widget.label,
            style: AppText.labelSm(color: widget.color).copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.44,
              height: 14 / 11,
            ),
          ),
        ],
      ),
    );
  }
}

// --- MediaPipe Hands Pill (node 134:244) ---
class _MediaPipePill extends StatefulWidget {
  @override
  State<_MediaPipePill> createState() => _MediaPipePillState();
}

class _MediaPipePillState extends State<_MediaPipePill>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 210),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xE61A1F2D),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            offset: Offset(0, 4),
            blurRadius: 6,
            spreadRadius: -1,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon container
          Container(
            width: 35,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Center(
                  child: Icon(
                    Icons.pan_tool_alt,
                    size: 18,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                // Animated active indicator
                Positioned(
                  bottom: -2,
                  right: -2,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      final scale = 1.0 + 0.2 * _controller.value;
                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: Color(0xFF00D2B4).withValues(
                              alpha: 0.7 + 0.3 * _controller.value,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00D2B4).withValues(
                                  alpha: 0.4 * _controller.value,
                                ),
                                blurRadius: 4 * _controller.value,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MEDIAPIPE HANDS',
                  style: AppText.labelSm(color: AppColors.primary).copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.275,
                    height: 14 / 11,
                  ),
                ),
                Text(
                  'Gesto vertical: Δ Gravedad',
                  style: AppText.labelSm(color: AppColors.onSurfaceVariant).copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.44,
                    height: 14 / 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- HUD Controls Top Right (node 134:256) ---
class _HUDControls extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ADHD Mode button
        Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: const Color(0xE61A1F2D),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Icon(
              Icons.visibility_outlined,
              size: 15,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 4),
        // TTS button
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFF0053DB),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(
            child: Icon(
              Icons.volume_up,
              size: 14,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

// --- Floating Live Telemetry Panel (node 134:265) ---
class _TelemetryPanel extends StatelessWidget {
  const _TelemetryPanel({required this.physics});

  final dynamic physics;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xD91A1F2D),
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A000000),
                offset: Offset(0, 10),
                blurRadius: 15,
                spreadRadius: -3,
              ),
            ],
          ),
          child: Row(
            children: [
              // Angle Readout
              Expanded(
                child: _TelemetryItem(
                  icon: Icons.straighten,
                  label: 'Inclinación θ',
                  value: '${physics.angle.toStringAsFixed(1)}°',
                ),
              ),
              _TelemetryDivider(),
              // Mass Readout
              Expanded(
                child: _TelemetryItem(
                  icon: Icons.scale,
                  label: 'Masa (m)',
                  value: '${physics.mass.toStringAsFixed(1)} kg',
                ),
              ),
              _TelemetryDivider(),
              // Friction Coeff
              Expanded(
                child: _TelemetryItem(
                  icon: Icons.speed,
                  label: 'Fricción (μ)',
                  value: physics.friction.toStringAsFixed(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TelemetryItem extends StatelessWidget {
  const _TelemetryItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Icon(icon, size: 14, color: AppColors.onSurfaceVariant),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppText.labelSm(color: AppColors.onSurfaceVariant).copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.44,
                  height: 14 / 11,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                value,
                style: AppText.headlineSm(color: AppColors.onSurface).copyWith(
                  fontSize: 18,
                  height: 24 / 18,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TelemetryDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 32,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: AppColors.surfaceContainerHighest,
    );
  }
}

// ===========================================================================
// Interactive Laboratory HUD Controls Section (node 134:298)
// ===========================================================================

class _LabHUDControls extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final physics = ref.watch(physicsProvider);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- TTS Speech Transcript Card ---
          _TTSCard(physics: physics),
          const SizedBox(height: 16),
          // --- Quick Physics Simulation Execution Bar ---
          _SimulationBar(),
          const SizedBox(height: 16),
          // --- Vector Breakdown & Visibility Control Chips ---
          _VectorBreakdown(physics: physics),
          const SizedBox(height: 16),
          // --- Real-time Manual Variable Sliders ---
          _VariableSliders(),
          const SizedBox(height: 16),
          // --- Interactive Peer AR Collaboration Banner ---
          _MultiplayerBanner(),
        ],
      ),
    );
  }
}

// --- TTS Speech Transcript Card (node 134:299) ---
class _TTSCard extends StatelessWidget {
  const _TTSCard({required this.physics});

  final dynamic physics;

  @override
  Widget build(BuildContext context) {
    final isMoving = physics.isMoving;
    final ttsText = isMoving
        ? '"El ángulo de ${physics.angle.toStringAsFixed(0)}° genera una aceleración de ${physics.acceleration.toStringAsFixed(1)} m/s². El cubo desciende por la rampa con una fuerza neta de ${physics.netForce.toStringAsFixed(1)} N."'
        : '"Con ángulo de ${physics.angle.toStringAsFixed(0)}° y μ=${physics.friction.toStringAsFixed(2)}, la fricción estática (${physics.frictionForce.toStringAsFixed(1)} N) supera la fuerza paralela (${physics.weightParallel.toStringAsFixed(1)} N). El cubo permanece en reposo."';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            offset: Offset(0, 4),
            blurRadius: 6,
            spreadRadius: -1,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                Icons.record_voice_over,
                size: 19,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ASISTENTE VOCAL INCLUSIVO',
                      style: AppText.labelSm(color: AppColors.primary).copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.55,
                        height: 14 / 11,
                      ),
                    ),
                    Text(
                      isMoving ? '● En movimiento' : '● En reposo',
                      style: AppText.labelSm(
                        color: isMoving ? const Color(0xFFFFA575) : AppColors.onSurfaceVariant,
                      ).copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.44,
                        height: 14 / 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  ttsText,
                  style: AppText.bodySm(color: AppColors.onSurface).copyWith(
                    fontSize: 13,
                    height: 18 / 13,
                    letterSpacing: 0.13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Quick Physics Simulation Execution Bar (node 134:314) ---
class _SimulationBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Pausar PhysX button
        Expanded(
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1A000000),
                  offset: Offset(0, 4),
                  blurRadius: 6,
                  spreadRadius: -1,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.pause, size: 12, color: AppColors.onPrimary),
                const SizedBox(width: 4),
                Text(
                  'Pausar PhysX',
                  style: AppText.labelMd(color: AppColors.onPrimary).copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.28,
                    height: 20 / 14,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Reiniciar Cubo button
        Expanded(
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.refresh, size: 15, color: AppColors.onSurface),
                const SizedBox(width: 4),
                Text(
                  'Reiniciar Cubo',
                  style: AppText.labelMd(color: AppColors.onSurface).copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.28,
                    height: 20 / 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// --- Vector Breakdown & Visibility Control Chips (node 134:326) ---
class _VectorBreakdown extends StatelessWidget {
  const _VectorBreakdown({required this.physics});

  final dynamic physics;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Vectores Descompuestos',
              style: AppText.headlineSm(color: AppColors.onSurface).copyWith(
                fontSize: 18,
                height: 24 / 18,
              ),
            ),
            Text(
              'Toca para aislar',
              style: AppText.labelSm(color: AppColors.onSurfaceVariant).copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 0.44,
                height: 14 / 11,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Grid 2x2
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 2.5,
          children: [
            _VectorChip(
              label: 'Fuerza Normal (N)',
              value: '${physics.normalForce.toStringAsFixed(1)} N',
              color: const Color(0xFF2ADEC0),
            ),
            _VectorChip(
              label: 'Fuerza Peso (W)',
              value: '${physics.weightForce.toStringAsFixed(1)} N',
              color: const Color(0xFFB4C5FF),
            ),
            _VectorChip(
              label: 'Fuerza Roce (fᵣ)',
              value: '${physics.frictionForce.toStringAsFixed(1)} N',
              color: const Color(0xFFFFB4AB),
            ),
            _VectorChip(
              label: 'Aceleración (a)',
              value: '${physics.acceleration.toStringAsFixed(1)} m/s²',
              color: const Color(0xFFFFA575),
            ),
          ],
        ),
      ],
    );
  }
}

class _VectorChip extends StatelessWidget {
  const _VectorChip({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.6),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: AppText.labelSm(color: AppColors.onSurfaceVariant).copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.44,
                    height: 14 / 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  value,
                  style: AppText.labelMd(color: AppColors.onSurface).copyWith(
                    fontWeight: FontWeight.bold,
                    height: 22 / 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Real-time Manual Variable Sliders (node 134:362) ---
class _VariableSliders extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final physics = ref.watch(physicsProvider);
    final notifier = ref.read(physicsProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            offset: Offset(0, 4),
            blurRadius: 6,
            spreadRadius: -1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ajuste de Variables Físicas',
                style: AppText.headlineSm(color: AppColors.onSurface).copyWith(
                  fontSize: 18,
                  height: 24 / 18,
                ),
              ),
              Row(
                children: [
                  Icon(Icons.touch_app, size: 14, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    'Táctil / Gesto',
                    style: AppText.labelSm(color: AppColors.primary).copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.44,
                      height: 14 / 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Angle slider
          _SliderRow(
            label: 'Ángulo de la Rampa (θ)',
            value: '${physics.angle.toStringAsFixed(0)}°',
            valueColor: AppColors.primary,
            sliderValue: physics.angle,
            sliderMin: 0,
            sliderMax: 45,
            onChanged: (v) => notifier.setAngle(v),
          ),
          const SizedBox(height: 16),
          // Mass slider
          _SliderRow(
            label: 'Masa del Cubo (m)',
            value: '${physics.mass.toStringAsFixed(1)} kg',
            valueColor: const Color(0xFFB4C5FF),
            sliderValue: physics.mass,
            sliderMin: 0.1,
            sliderMax: 5.0,
            onChanged: (v) => notifier.setMass(v),
          ),
          const SizedBox(height: 16),
          // Friction slider
          _SliderRow(
            label: 'Coeficiente de Rozamiento (μ)',
            value: physics.friction.toStringAsFixed(2),
            valueColor: const Color(0xFFFFA575),
            sliderValue: physics.friction,
            sliderMin: 0,
            sliderMax: 0.5,
            onChanged: (v) => notifier.setFriction(v),
          ),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.sliderValue,
    required this.sliderMin,
    required this.sliderMax,
    required this.onChanged,
  });

  final String label;
  final String value;
  final Color valueColor;
  final double sliderValue;
  final double sliderMin;
  final double sliderMax;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final progress = (sliderValue - sliderMin) / (sliderMax - sliderMin);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppText.labelMd(color: AppColors.onSurfaceVariant).copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: 0.36,
                height: 16 / 12,
              ),
            ),
            Text(
              value,
              style: AppText.labelMd(color: valueColor).copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 0.36,
                height: 16 / 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        // Interactive slider
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 8,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            activeTrackColor: valueColor,
            inactiveTrackColor: AppColors.surfaceContainerHighest,
            thumbColor: valueColor,
            overlayColor: valueColor.withValues(alpha: 0.2),
          ),
          child: Slider(
            value: sliderValue,
            min: sliderMin,
            max: sliderMax,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

// --- Interactive Peer AR Collaboration Banner (node 134:389) ---
class _MultiplayerBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0x4D0053DB),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.devices,
                    size: 20,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sesión Multijugador AR',
                    style: AppText.labelMd(color: AppColors.onSurface).copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.36,
                      height: 16 / 12,
                    ),
                  ),
                  Text(
                    'Sincronizado con Mesa de Camila & Lucas',
                    style: AppText.labelSm(color: AppColors.onSurfaceVariant).copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.44,
                      height: 14 / 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
          Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                'Compartir AR',
                style: AppText.labelSm(color: AppColors.onSurface).copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.44,
                  height: 14 / 11,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
