import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../auth/login_screen.dart';

/// Pantalla Home — réplica exacta del frame "Home" de Figma (node 10:318).
/// El componente Navbar se mantiene tal cual del diseño original sin modificaciones.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  // Opciones del navbar (configuración exacta del diseño Figma 86:33).
  // Definidas como campo instanciado para ser usadas en build().
  final List<NavOption> _options = const [
    NavOption(
      label: 'Laboratorio',
      icon: 'assets/images/home/icon_nav_lab.svg',
      labelActiveColor: const Color(0xFF64FFD4),
      labelInactiveColor: AppColors.onSurfaceVariant,
    ),
    NavOption(
      label: 'Cámara AR',
      icon: 'assets/images/home/icon_nav_camera.svg',
      labelActiveColor: const Color(0xFF64FFD4),
      labelInactiveColor: AppColors.onSurfaceVariant,
    ),
    NavOption(
      label: 'Variables',
      icon: 'assets/images/home/icon_nav_variables.svg',
      labelActiveColor: const Color(0xFF64FFD4),
      labelInactiveColor: AppColors.onSurfaceVariant,
    ),
    NavOption(
      label: 'Resultados',
      icon: 'assets/images/home/icon_nav_results.svg',
      labelActiveColor: const Color(0xFF64FFD4),
      labelInactiveColor: AppColors.onSurfaceVariant,
    ),
    NavOption(
      label: 'Perfil',
      icon: 'assets/images/home/icon_nav_profile.svg',
      labelActiveColor: const Color(0xFF64FFD4),
      labelInactiveColor: AppColors.onSurfaceVariant,
    ),
  ];

  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Stack(
          children: [
            // --- Contenido principal dentro de un box con padding ---
            SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Container(
                // 16px de padding horizontal como en el diseño Figma (px-[16px])
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- Saludo & estado gamificado ----------------------
                    // Sin header superior, el saludo empieza en la parte superior
                    // con pt-[8px] del diseño Figma
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _GreetingHeader(),
                    ),
                    const SizedBox(height: 24), // gap-[24px]
                    // --- Hero card AR -----------------------------------
                    _HeroCard(),
                    const SizedBox(height: 24), // gap-[24px]
                    // --- Barra de inclusión cognitiva -------------------
                    _FocusModeBar(),
                    const SizedBox(height: 24), // gap-[24px]
                    // --- Cuadrícula de acciones rápidas (2x2) -------------
                    _ToolsGrid(),
                    const SizedBox(height: 24), // gap-[24px]
                    // --- Módulo en curso ----------------------------------
                    _ActiveModuleCard(),
                    const SizedBox(height: 24), // gap-[24px]
                    // --- Micro-banner gamificado ------------------------
                    _RewardBanner(),
                    const SizedBox(height: 112), // pb-[112px]
                  ],
                ),
              ),
            ),
            // --- Navbar fijo en la parte inferior, sin cambios -----
            _NavBar(),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------------------------------- Greeting header (saludo y estado)

// Ya no hay _TopHeader, el greeting aparece en la posición superior

class _GreetingHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '¡Hola, Dangelo! 👋',
          style: AppText.headlineLgMobile(color: AppColors.onSurface),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(9999),
          ),
          child: Row(
            children: [
              SvgPicture.asset(
                'assets/images/home/icon_badge.svg',
                width: 12,
                height: 13.5,
              ),
              const SizedBox(width: 4),
              Text(
                '3 días',
                style: AppText.labelMd(color: AppColors.onSurface),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// --------------------------------------------------------------------------- Hero card AR

class _HeroCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 394,
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            offset: Offset(0, 20),
            blurRadius: 25,
            spreadRadius: -5,
          ),
          BoxShadow(
            color: Color(0x1A000000),
            offset: Offset(0, 8),
            blurRadius: 10,
            spreadRadius: -6,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Glow radial
          Positioned(
            top: -64,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 256,
                height: 256,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1A46EFCF),
                      blurRadius: 64,
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Telemetry pill
          Positioned(
            top: 16,
            left: 64.41,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHighest.withValues(alpha: 0.9),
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
                children: [
                  SvgPicture.asset(
                    'assets/images/home/icon_telemetry.svg',
                    width: 11.667,
                    height: 8.254,
                  ),
                  const SizedBox(width: 3.99),
                  Text(
                    'MediaPipe: Listo • ARCore 60 FPS',
                    style: AppText.labelSm(color: AppColors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          // Animación SVG (átomo interactivo)
          Positioned(
            top: 46,
            left: 83,
            child: SizedBox(
              width: 192,
              height: 200,
              child: Center(
                child: SvgPicture.asset(
                  'assets/images/home/icon_scan.svg',
                  width: 192,
                  height: 192,
                  colorFilter: ColorFilter.mode(
                    AppColors.primary.withValues(alpha: 0.3),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
          // Título y descripción
          Positioned(
            top: 246,
            left: 39,
            right: 39,
            child: Column(
              children: [
                Text(
                  'Laboratorio Espacial Listo',
                  style: AppText.headlineMd(color: AppColors.onSurface),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Proyecta planos gravitacionales dinámicamente\\nen tu entorno físico real.',
                  style: AppText.bodySm(color: AppColors.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          // Botón escanear
          Positioned(
            top: 330,
            left: 16,
            right: 16,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A000000),
                    offset: Offset(0, 4),
                    blurRadius: 6,
                    spreadRadius: -1,
                  ),
                  BoxShadow(
                    color: Color(0x1A000000),
                    offset: Offset(0, 2),
                    blurRadius: 4,
                    spreadRadius: -2,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/images/home/icon_scan.svg',
                    width: 16.667,
                    height: 16.667,
                    colorFilter: ColorFilter.mode(
                      AppColors.onPrimaryContainer,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Escanear Superficie AR',
                    style: AppText.labelLg(color: AppColors.onPrimaryContainer),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------------------- Focus mode bar

class _FocusModeBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, 1),
            blurRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: SvgPicture.asset(
                    'assets/images/home/icon_focus.svg',
                    width: 14.259,
                    height: 15,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Modo Foco Activo',
                    style: AppText.labelMd(color: AppColors.onSurface),
                  ),
                  Text(
                    'Sin distractores • TTS 0.9x',
                    style: AppText.labelSm(color: AppColors.onSurfaceVariant),
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(9999),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'ON',
                style: AppText.labelSm(color: AppColors.primary)
                    .copyWith(letterSpacing: 0.55),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------------------- Tools grid (4 tarjetas 2x2)

class _ToolsGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Panel de Herramientas',
              style: AppText.headlineSm(color: AppColors.onSurface),
            ),
            Text(
              '4 Módulos',
              style: AppText.labelSm(color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1,
          children: [
            _ToolCard(
              icon: 'assets/images/home/icon_camera_ar.svg',
              iconBg: const Color(0x4D0053DB),
              iconColor: const Color(0xFFB4C5FF),
              title: 'Cámara AR',
              subtitle: 'Vectores de fuerza 3D\\nen tiempo real.',
            ),
            _ToolCard(
              icon: 'assets/images/home/icon_variables.svg',
              iconBg: AppColors.surfaceContainerHighest,
              iconColor: AppColors.onSurfaceVariant,
              title: 'Variables',
              subtitle: 'Masa, gravedad (g) y\\ncoeficiente μ.',
            ),
            _ToolCard(
              icon: 'assets/images/home/icon_diagnosis.svg',
              iconBg: AppColors.surfaceContainerHighest,
              iconColor: AppColors.onSurfaceVariant,
              title: 'Diagnóstico',
              subtitle: 'Reporte para profesor\\ny analíticas.',
            ),
            _ToolCard(
              icon: 'assets/images/home/icon_challenge.svg',
              iconBg: const Color(0x4DFFA575),
              iconColor: const Color(0xFFFFA575),
              title: 'Reto Diario',
              subtitle: 'Fricción estática en\\nrampa θ=35°.',
            ),
          ],
        ),
      ],
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final String icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            offset: Offset(0, 4),
            blurRadius: 6,
            spreadRadius: -1,
          ),
          BoxShadow(
            color: Color(0x1A000000),
            offset: Offset(0, 2),
            blurRadius: 4,
            spreadRadius: -2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: SvgPicture.asset(
                icon,
                width: 20,
                height: 20,
                colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: AppText.headlineSm(color: AppColors.onSurface),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: AppText.bodySm(color: AppColors.onSurfaceVariant),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------------------- Active module card

class _ActiveModuleCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            offset: Offset(0, 10),
            blurRadius: 15,
            spreadRadius: -3,
          ),
          BoxShadow(
            color: Color(0x1A000000),
            offset: Offset(0, 4),
            blurRadius: 6,
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Módulo en Curso',
                style: AppText.headlineSm(color: AppColors.onSurface),
              ),
              Text(
                'Unidad 2: Dinámica',
                style: AppText.labelSm(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Lesson header
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Text(
                      'Nivel Intermedio',
                      style: AppText.labelSm(color: const Color(0xFFCDD7FF)),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Text(
                      'Cinemática',
                      style: AppText.labelSm(color: AppColors.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Plano Inclinado & Dinámica\\nNewtoniana',
                style: AppText.headlineSm(color: AppColors.onSurface),
              ),
              const SizedBox(height: 4),
              Text(
                'Comprobación del balance de fuerzas vectoriales\\ntangenciales y normales.',
                style: AppText.bodySm(color: AppColors.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Progress bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Progreso del experimento',
                    style: AppText.labelSm(color: AppColors.onSurfaceVariant),
                  ),
                  Text(
                    '78%',
                    style: AppText.labelSm(color: AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: 0.78,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Force pills
          Row(
            children: [
              Expanded(
                child: _ForcePill(
                  label: 'Fuerza Normal',
                  value: '24.5 N',
                  valueColor: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ForcePill(
                  label: 'Fricción μ',
                  value: '0.18',
                  valueColor: const Color(0xFFFFA575),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ForcePill(
                  label: 'Inclinación',
                  value: '32.0°',
                  valueColor: const Color(0xFFB4C5FF),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Resume button
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0D000000),
                  offset: Offset(0, 1),
                  blurRadius: 1,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/images/home/icon_resume.svg',
                  width: 16.667,
                  height: 16.667,
                ),
                const SizedBox(width: 4),
                Text(
                  'Reanudar Simulación',
                  style: AppText.labelLg(color: AppColors.onSurface),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ForcePill extends StatelessWidget {
  const _ForcePill({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, 1),
            blurRadius: 1,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            label,
            style: AppText.labelSm(color: AppColors.onSurfaceVariant),
          ),
          Text(
            value,
            style: AppText.headlineSm(color: valueColor),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------------------- Reward banner

class _RewardBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, 1),
            blurRadius: 1,
          ),
        ],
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
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Center(
                  child: SvgPicture.asset(
                    'assets/images/home/icon_reward.svg',
                    width: 16.667,
                    height: 16.667,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Insignia "Vector Maestro"',
                    style: AppText.headlineSm(color: AppColors.onSurface),
                  ),
                  Text(
                    'A 1 experimento de desbloquearse',
                    style: AppText.bodySm(color: AppColors.onSurfaceVariant),
                  ),
                ],
              ),
            ],
          ),
          SvgPicture.asset(
            'assets/images/home/icon_arrow_right.svg',
            width: 6.167,
            height: 10,
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------------------- Navbar (componente sin cambios del diseño Figma)

/// Navbar exacto del diseño Figma (node 86:33).
/// Este componente se mantiene tal cual del diseño original sin modificaciones.
class _NavBar extends StatefulWidget {
  const _NavBar({super.key});

  @override
  State<_NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<_NavBar> {
  // Opciones del navbar (configuración exacta del diseño Figma 86:33).
  // Instanciadas aquí para ser usadas en build().
  final List<NavOption> _options = const [
    NavOption(
      label: 'Laboratorio',
      icon: 'assets/images/home/icon_nav_lab.svg',
      labelActiveColor: const Color(0xFF64FFD4),
      labelInactiveColor: AppColors.onSurfaceVariant,
    ),
    NavOption(
      label: 'Cámara AR',
      icon: 'assets/images/home/icon_nav_camera.svg',
      labelActiveColor: const Color(0xFF64FFD4),
      labelInactiveColor: AppColors.onSurfaceVariant,
    ),
    NavOption(
      label: 'Variables',
      icon: 'assets/images/home/icon_nav_variables.svg',
      labelActiveColor: const Color(0xFF64FFD4),
      labelInactiveColor: AppColors.onSurfaceVariant,
    ),
    NavOption(
      label: 'Resultados',
      icon: 'assets/images/home/icon_nav_results.svg',
      labelActiveColor: const Color(0xFF64FFD4),
      labelInactiveColor: AppColors.onSurfaceVariant,
    ),
    NavOption(
      label: 'Perfil',
      icon: 'assets/images/home/icon_nav_profile.svg',
      labelActiveColor: const Color(0xFF64FFD4),
      labelInactiveColor: AppColors.onSurfaceVariant,
    ),
  ];

  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    // Navbar fijo en la parte inferior del diseño Figma (node 86:33).
    // bottom-[16px] left-[15px] right-[15px] rounded-[16px]
    return Positioned(
      left: 15,
      right: 15,
      bottom: 16,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x99000000),
                  offset: Offset(0, -2),
                  blurRadius: 16,
                ),
              ],
            ),
            child: Row(
              children: _options.map((option) {
                final isActive = _options.indexOf(option) == _selectedIndex;
                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _selectedIndex = _options.indexOf(option)),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          option.icon,
                          width: 18,
                          height: 18,
                          colorFilter: ColorFilter.mode(
                            isActive
                              ? option.labelActiveColor
                              : option.labelInactiveColor,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          option.label,
                          style: AppText.labelSm(
                            color: isActive
                              ? option.labelActiveColor
                              : option.labelInactiveColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

/// Datos de configuración de cada opción delnavbar.
// Se definen fuera del widget para mantener la configuración consistente
/// con el diseño Figma original sin modificar la lógica visual.
class NavOption {
  const NavOption({
    required this.label,
    required this.icon,
    required this.labelActiveColor,
    required this.labelInactiveColor,
  });

  final String label;
  final String icon;
  final Color labelActiveColor;
  final Color labelInactiveColor;
}