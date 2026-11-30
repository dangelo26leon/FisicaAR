import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../home/home_screen.dart';

/// Pantalla de Login y Registro — réplica de los frames "Login" (10:218)
/// y "Register" (45:2) de Figma.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  int _tab = 0; // 0 = Iniciar Sesión, 1 = Crear Cuenta
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _remember = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _toast(String message, {IconData icon = Icons.check_circle}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: AppText.bodyMd(color: AppColors.onSurface),
                ),
              ),
            ],
          ),
        ),
      );
  }

  void _submit() {
    if (_tab == 1) {
      final name = _name.text.trim();
      final email = _email.text.trim();
      final password = _password.text;
      final confirm = _confirm.text;
      if (name.isEmpty || email.isEmpty || password.isEmpty || confirm.isEmpty) {
        _toast('Completa todos los campos', icon: Icons.error_outline);
        return;
      }
      if (password != confirm) {
        _toast('Las contraseñas no coinciden', icon: Icons.error_outline);
        return;
      }
      if (password.length < 8) {
        _toast('La contraseña debe tener al menos 8 caracteres',
            icon: Icons.error_outline);
        return;
      }
      _toast('Cuenta creada. Bienvenido a VectorLab AR');
      _goHome();
      return;
    }
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || password.isEmpty) {
      _toast('Completa tu correo y contraseña', icon: Icons.error_outline);
      return;
    }
    _toast('Bienvenido a VectorLab AR');
    _goHome();
  }

  void _goHome() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRegister = _tab == 1;
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // --- Logo + banner ---------------------------------------
                    if (isRegister) ...[
                      const SizedBox(height: 56), // 24 + 24 + 8
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        child: Image.asset(
                          'assets/images/login/logo_fisica_ar.png',
                          width: 210,
                          height: 210,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 64), // 40 + 24
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                        child: Image.asset(
                          'assets/images/login/logo_fisica_ar.png',
                          width: 257,
                          height: 257,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                    // --- Tabs ------------------------------------------------
                    _SegmentedTabs(tab: _tab, onChanged: (i) => setState(() => _tab = i)),
                    const SizedBox(height: 16),
                    // --- Formulario ------------------------------------------
                    if (isRegister) _RegisterForm(
                      name: _name,
                      email: _email,
                      password: _password,
                      confirm: _confirm,
                      obscurePassword: _obscurePassword,
                      obscureConfirm: _obscureConfirm,
                      onTogglePassword: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      onToggleConfirm: () =>
                          setState(() => _obscureConfirm = !_obscureConfirm),
                      onForgot: () => _toast(
                        'Recuperación de clave próximamente',
                        icon: Icons.lock_reset,
                      ),
                    ) else _LoginForm(
                      email: _email,
                      password: _password,
                      obscurePassword: _obscurePassword,
                      remember: _remember,
                      onTogglePassword: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      onToggleRemember: () =>
                          setState(() => _remember = !_remember),
                      onForgot: () => _toast(
                        'Recuperación de clave próximamente',
                        icon: Icons.lock_reset,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // --- Botón principal -------------------------------------
                    SizedBox(
                      width: 313,
                      child: _PrimaryButton(
                        label: isRegister ? 'Crear cuenta' : 'Ingresar al Laboratorio',
                        onPressed: _submit,
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// --------------------------------------------------------------------------- Tabs

class _SegmentedTabs extends StatelessWidget {
  const _SegmentedTabs({required this.tab, required this.onChanged});

  final int tab;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 326,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceLowest,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Row(
        children: [
          _Tab(
            active: tab == 0,
            icon: 'assets/images/login/icon_login.svg',
            iconSize: const Size(15, 15),
            label: 'Iniciar Sesión',
            onTap: () => onChanged(0),
          ),
          _Tab(
            active: tab == 1,
            icon: 'assets/images/login/icon_person_add.svg',
            iconSize: const Size(18.33, 13.33),
            label: 'Crear Cuenta',
            onTap: () => onChanged(1),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.active,
    required this.icon,
    required this.iconSize,
    required this.label,
    required this.onTap,
  });

  final bool active;
  final String icon;
  final Size iconSize;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.onSurfaceVariant;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 44,
          decoration: BoxDecoration(
            color: active ? AppColors.surfaceContainerHigh : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: active
                ? const [
                    BoxShadow(
                      color: Color(0x0D000000),
                      offset: Offset(0, 1),
                      blurRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                icon,
                width: iconSize.width,
                height: iconSize.height,
                colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: AppText.labelLg(color: color),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------------------- Login form

class _LoginForm extends StatelessWidget {
  const _LoginForm({
    required this.email,
    required this.password,
    required this.obscurePassword,
    required this.remember,
    required this.onTogglePassword,
    required this.onToggleRemember,
    required this.onForgot,
  });

  final TextEditingController email;
  final TextEditingController password;
  final bool obscurePassword;
  final bool remember;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleRemember;
  final VoidCallback onForgot;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        spacing: 12,
        children: [
          Column(
            spacing: 6,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _FieldLabel(
                label: 'Correo escolar o usuario',
                trailing: Text(
                  'Obligatorio',
                  style: AppText.bodySm(color: AppColors.onSurfaceVariant),
                ),
              ),
              _InputBox(
                controller: email,
                hint: 'estudiante@instituto.edu',
                icon: 'assets/images/login/icon_user.svg',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
            ],
          ),
          Column(
            spacing: 6,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _FieldLabel(
                label: 'Contraseña',
                trailing: GestureDetector(
                  onTap: onForgot,
                  child: Text(
                    '¿Olvidaste tu clave?',
                    style: AppText.labelSm(color: AppColors.primary),
                  ),
                ),
              ),
              _InputBox(
                controller: password,
                hint: '••••••••••••',
                icon: 'assets/images/login/icon_lock.svg',
                iconLeft: 17.33,
                iconWidth: 13.33,
                obscure: obscurePassword,
                textInputAction: TextInputAction.done,
                trailing: _IconSquareButton(
                  asset: 'assets/images/login/icon_eye.svg',
                  size: const Size(18.33, 12.5),
                  onTap: onTogglePassword,
                ),
              ),
            ],
          ),
          // Quick check options
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 4, 0, 0),
            child: Row(
              children: [
                _CheckSquare(checked: remember, onTap: onToggleRemember),
                const SizedBox(width: 8),
                Text(
                  'Recordar en este dispositivo',
                  style: AppText.labelSm(color: AppColors.onSurfaceVariant),
                ),
                const Spacer(),
                SvgPicture.asset(
                  'assets/images/login/icon_shield.svg',
                  width: 10.67,
                  height: 13.33,
                ),
                const SizedBox(width: 4),
                Text(
                  'Seguro',
                  style: AppText.labelSm(color: AppColors.primary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------------------- Register form

class _RegisterForm extends StatelessWidget {
  const _RegisterForm({
    required this.name,
    required this.email,
    required this.password,
    required this.confirm,
    required this.obscurePassword,
    required this.obscureConfirm,
    required this.onTogglePassword,
    required this.onToggleConfirm,
    required this.onForgot,
  });

  final TextEditingController name;
  final TextEditingController email;
  final TextEditingController password;
  final TextEditingController confirm;
  final bool obscurePassword;
  final bool obscureConfirm;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirm;
  final VoidCallback onForgot;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        spacing: 12,
        children: [
          // Nombre completo
          Column(
            spacing: 6,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _FieldLabel(
                label: 'Nombre Completo',
                trailing: Text(
                  'Obligatorio',
                  style: AppText.bodySm(color: AppColors.onSurfaceVariant),
                ),
              ),
              _InputBox(
                controller: name,
                hint: 'Tu nombre completo',
                icon: 'assets/images/login/icon_name.svg',
                iconLeft: 15.67,
                iconWidth: 18.33,
                textInputAction: TextInputAction.next,
              ),
            ],
          ),
          // Correo
          Column(
            spacing: 6,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _FieldLabel(
                label: 'Correo escolar o institucional',
                trailing: Text(
                  'Obligatorio',
                  style: AppText.bodySm(color: AppColors.onSurfaceVariant),
                ),
              ),
              _InputBox(
                controller: email,
                hint: 'estudiante@instituto.edu',
                icon: 'assets/images/login/icon_user.svg',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
            ],
          ),
          // Contraseña segura
          Column(
            spacing: 6,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _FieldLabel(
                label: 'Contraseña segura',
              ),
              _InputBox(
                controller: password,
                hint: 'Mínimo 8 caracteres',
                icon: 'assets/images/login/icon_lock.svg',
                iconLeft: 17.33,
                iconWidth: 13.33,
                obscure: obscurePassword,
                textInputAction: TextInputAction.next,
                trailing: _IconSquareButton(
                  asset: 'assets/images/login/icon_eye.svg',
                  size: const Size(18.33, 12.5),
                  onTap: onTogglePassword,
                ),
              ),
            ],
          ),
          // Confirmar contraseña
          Column(
            spacing: 6,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _FieldLabel(
                label: 'Confirmar contraseña segura',
              ),
              _InputBox(
                controller: confirm,
                hint: 'Repite tu contraseña',
                icon: 'assets/images/login/icon_lock.svg',
                iconLeft: 17.33,
                iconWidth: 13.33,
                obscure: obscureConfirm,
                textInputAction: TextInputAction.done,
                trailing: _IconSquareButton(
                  asset: 'assets/images/login/icon_eye.svg',
                  size: const Size(18.33, 12.5),
                  onTap: onToggleConfirm,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------------------- Shared widgets

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, this.trailing});

  final String label;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppText.labelMd(color: AppColors.onSurface)),
        ?trailing,
      ],
    );
  }
}

class _InputBox extends StatelessWidget {
  const _InputBox({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.trailing,
    this.iconLeft = 15.67,
    this.iconWidth = 16.67,
  });

  final TextEditingController controller;
  final String hint;
  final String icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Widget? trailing;
  final double iconLeft;
  final double iconWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(width: iconLeft),
          SvgPicture.asset(icon, width: iconWidth, height: iconWidth),
          SizedBox(width: 44 - iconLeft - iconWidth),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscure,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              cursorColor: AppColors.primary,
              style: AppText.bodyMd(color: AppColors.onSurface),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                hintText: hint,
                hintStyle: AppText.bodyMd(
                  color: AppColors.onSurfaceVariant.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
          if (trailing != null) ...[
            trailing!,
            const SizedBox(width: 8),
          ] else
            const SizedBox(width: 16),
        ],
      ),
    );
  }
}

class _IconSquareButton extends StatelessWidget {
  const _IconSquareButton({
    required this.asset,
    required this.size,
    required this.onTap,
  });

  final String asset;
  final Size size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 36,
        height: 36,
        child: Center(
          child: SvgPicture.asset(
            asset,
            width: size.width,
            height: size.height,
          ),
        ),
      ),
    );
  }
}

class _CheckSquare extends StatelessWidget {
  const _CheckSquare({required this.checked, required this.onTap});

  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: checked ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(2.5),
          border: checked
              ? null
              : Border.all(color: AppColors.outlineVariant, width: 1.5),
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Color(0x3300D2B4),
              offset: Offset(0, 10),
              blurRadius: 15,
              spreadRadius: -3,
            ),
            BoxShadow(
              color: Color(0x3300D2B4),
              offset: Offset(0, 4),
              blurRadius: 6,
              spreadRadius: -4,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.labelLg(
                  color: AppColors.onPrimaryContainer,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 8),
            SvgPicture.asset(
              'assets/images/login/icon_arrow.svg',
              width: 13.33,
              height: 13.33,
            ),
          ],
        ),
      ),
    );
  }
}
