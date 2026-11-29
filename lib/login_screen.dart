// Pantalla de inicio de sesión para app bancaria — SOLO con Google.
// UI sin dependencias. La autenticación real se conecta en AuthService (abajo).

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

void main() => runApp(const BankApp());

/// ─────────────────────────────────────────────────────────────
///  PALETA
/// ─────────────────────────────────────────────────────────────
class AppColors {
  static const navy = Color(0xFF0B1F3A);
  static const navyLight = Color(0xFF16345E);
  static const accent = Color(0xFF1E6FFF);
  static const gold = Color(0xFFC9A54C);
  static const surface = Color(0xFFF5F7FA);
  static const textPrimary = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF64748B);
  static const border = Color(0xFFDADCE0); // borde oficial de botones Google
  static const error = Color(0xFFD92D20);
  static const success = Color(0xFF12B76A);
}

class BankApp extends StatelessWidget {
  const BankApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Banca Digital',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.navy,
          primary: AppColors.navy,
        ),
        scaffoldBackgroundColor: AppColors.surface,
      ),
      home: const LoginScreen(),
    );
  }
}

/// ─────────────────────────────────────────────────────────────
///  SERVICIO DE AUTENTICACIÓN (conecta aquí Google)
/// ─────────────────────────────────────────────────────────────
class AuthService {
  /// Devuelve el email del usuario si el login fue correcto,
  /// o null si el usuario canceló.
  ///
  /// TODO: sustituye la simulación por tu integración real, p. ej.:
  ///   - paquete `google_sign_in` (solo Google), o
  ///   - `google_sign_in` + `firebase_auth` (recomendado si usas Firebase).
  static Future<String?> signInWithGoogle() async {
    await Future.delayed(const Duration(seconds: 2));
    return 'usuario@gmail.com';
  }
}

/// ─────────────────────────────────────────────────────────────
///  PANTALLA DE LOGIN
/// ─────────────────────────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  bool _loading = false;

  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..forward();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _googleSignIn() async {
    HapticFeedback.lightImpact();
    setState(() => _loading = true);
    try {
      final email = await AuthService.signInWithGoogle();
      if (!mounted) return;
      if (email == null) {
        _showSnack('Inicio de sesión cancelado', AppColors.textSecondary,
            Icons.info_outline);
      } else {
        _showSnack('Bienvenido, $email', AppColors.success, Icons.check_circle);
        // TODO: navegar a la pantalla principal.
      }
    } catch (_) {
      if (mounted) {
        _showSnack('No se pudo iniciar sesión. Inténtalo de nuevo.',
            AppColors.error, Icons.error_outline);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSnack(String msg, Color color, IconData icon) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(children: [
          Icon(icon, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(child: Text(msg)),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Stack(
          children: [
            Container(
              height: size.height * 0.48,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.navy, AppColors.navyLight],
                ),
              ),
              child: const _HeaderDecoration(),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: FadeTransition(
                      opacity:
                          CurvedAnimation(parent: _anim, curve: Curves.easeOut),
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.06),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(
                            parent: _anim, curve: Curves.easeOutCubic)),
                        child: Column(
                          children: [
                            const SizedBox(height: 24),
                            const _BrandHeader(),
                            const SizedBox(height: 40),
                            _buildCard(),
                            const SizedBox(height: 24),
                            const _SecureFooter(),
                            const SizedBox(height: 24),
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
    );
  }

  Widget _buildCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
              color: Color(0x1A0B1F3A), blurRadius: 30, offset: Offset(0, 12)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Bienvenido',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Accede a tu banca online de forma rápida y segura con tu cuenta de Google.',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 14, color: AppColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 32),

          _GoogleButton(loading: _loading, onPressed: _googleSignIn),

          const SizedBox(height: 24),
          const _Benefit(
              icon: Icons.bolt_rounded, text: 'Sin contraseñas que recordar'),
          const SizedBox(height: 10),
          const _Benefit(
              icon: Icons.shield_outlined,
              text: 'Protegido con la verificación en dos pasos de Google'),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F6FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.verified_user_outlined,
                    size: 20, color: AppColors.accent),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Nunca te pediremos tus claves por email, SMS o teléfono.',
                    style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                        height: 1.35),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Al continuar aceptas los Términos del servicio y la Política de privacidad.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// ─────────────────────────────────────────────────────────────
///  COMPONENTES
/// ─────────────────────────────────────────────────────────────

/// Botón "Continuar con Google" (estilo claro de las guías de Google).
/// Añade el logo oficial "G" (descárgalo de las guías de marca de
/// Google Sign-In) en assets/google_g.png y decláralo en pubspec.yaml.
class _GoogleButton extends StatelessWidget {
  const _GoogleButton({required this.loading, required this.onPressed});

  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: OutlinedButton(
        onPressed: loading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF1F1F1F),
          side: const BorderSide(color: AppColors.border),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: loading
              ? const SizedBox(
                  key: ValueKey('loading'),
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.4, color: AppColors.navy),
                )
              : Row(
                  key: const ValueKey('content'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/google_g.png',
                      height: 22,
                      width: 22,
                      // Si aún no has añadido el asset, muestra un icono neutro.
                      errorBuilder: (_, _, _) => const Icon(
                          Icons.account_circle_outlined,
                          size: 22,
                          color: AppColors.textSecondary),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Continuar con Google',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.1),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 28,
          width: 28,
          decoration: BoxDecoration(
            color: const Color(0x1A1E6FFF),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: AppColors.accent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text,
              style: const TextStyle(
                  fontSize: 13.5, color: AppColors.textPrimary)),
        ),
      ],
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 72,
          width: 72,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFE3C67A), AppColors.gold],
            ),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x40000000),
                  blurRadius: 16,
                  offset: Offset(0, 6)),
            ],
          ),
          child: const Icon(Icons.account_balance_rounded,
              color: AppColors.navy, size: 38),
        ),
        const SizedBox(height: 16),
        const Text(
          'BancOS',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: 4,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Tu dinero, siempre seguro',
          style: TextStyle(color: Color(0xB3FFFFFF), fontSize: 13),
        ),
      ],
    );
  }
}

class _SecureFooter extends StatelessWidget {
  const _SecureFooter();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.lock_rounded, size: 14, color: AppColors.textSecondary),
        SizedBox(width: 6),
        Text(
          'Conexión cifrada · SSL 256 bits',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _HeaderDecoration extends StatelessWidget {
  const _HeaderDecoration();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned(top: -60, right: -40, child: _circle(200, 0x14FFFFFF)),
        Positioned(top: 90, left: -70, child: _circle(160, 0x0FFFFFFF)),
        Positioned(bottom: -30, right: 40, child: _circle(90, 0x1AC9A54C)),
      ],
    );
  }

  Widget _circle(double size, int color) => Container(
        height: size,
        width: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Color(color)),
      );
}