import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/driver_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../common/driver_screen_shell.dart';
import '../../driver/models/driver_models.dart';
import '../../driver/state/driver_app_controller.dart';
import '../../driver/state/driver_scope.dart';

class DriverSplashScreen extends StatefulWidget {
  const DriverSplashScreen({super.key});

  @override
  State<DriverSplashScreen> createState() => _DriverSplashScreenState();
}

class _DriverSplashScreenState extends State<DriverSplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 250), () {
        if (mounted) {
          context.go(
            DriverScope.of(context).isAuthenticated
                ? DriverRoutes.home
                : DriverRoutes.login,
          );
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.two_wheeler,
              size: 44,
              color: AppColors.navyPrimary,
            ),
            const SizedBox(height: AppSpacing.md),
            Text('OJEK ONLINE Driver', style: AppTypography.headlineMd),
            const SizedBox(height: AppSpacing.md),
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.sm),
            const Text('Memeriksa sesi DEMO lokal'),
          ],
        ),
      ),
    ),
  );
}

class DriverLoginScreen extends StatefulWidget {
  const DriverLoginScreen({super.key});

  @override
  State<DriverLoginScreen> createState() => _DriverLoginScreenState();
}

class _DriverLoginScreenState extends State<DriverLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identity = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _loginError;
  DriverService _vehicleType = DriverService.ojek;

  @override
  void dispose() {
    _identity.dispose();
    _password.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _loginError = null;
    });
    final authenticated = DriverScope.of(context).authenticateDemo(
      loginId: _identity.text,
      password: _password.text,
      vehicleType: _vehicleType,
    );
    if (!authenticated) {
      setState(() {
        _loading = false;
        _loginError = 'ID atau sandi DEMO tidak cocok.';
      });
      return;
    }
    _password.clear();
    context.go(DriverRoutes.home);
  }

  void _showResetInfo() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Pemulihan sandi DEMO'),
        content: const Text(
          'Pemulihan sandi tidak tersedia. Tidak ada email atau OTP yang dikirim. Gunakan kredensial DEMO atau mulai registrasi DEMO.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => DriverScreenShell(
    title: 'Masuk Driver',
    showBackButton: false,
    subtitle: 'Akun dan sesi hanya disimpan selama DEMO lokal.',
    child: Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppCard(
            backgroundColor: AppColors.navySoft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Akses DEMO lokal'),
                SizedBox(height: AppSpacing.xs),
                Text('ID: DRIVER-DEMO-01  ·  Sandi: demo1234'),
                SizedBox(height: AppSpacing.xs),
                Text(
                  'Data ini fiktif. Login tidak memverifikasi identitas atau menghubungi server.',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            key: const Key('driver_login_identity'),
            controller: _identity,
            decoration: const InputDecoration(
              labelText: 'ID akun DEMO',
              hintText: 'DRIVER-DEMO-01',
            ),
            textCapitalization: TextCapitalization.characters,
            validator: (value) => (value == null || value.trim().isEmpty)
                ? 'Masukkan ID akun DEMO.'
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<DriverService>(
            key: const Key('driver_demo_vehicle_type'),
            initialValue: _vehicleType,
            decoration: const InputDecoration(
              labelText: 'Jenis kendaraan pada sesi DEMO ini',
            ),
            items: [DriverService.ojek, DriverService.mobil]
                .map(
                  (service) => DropdownMenuItem(
                    value: service,
                    child: Text(service.label),
                  ),
                )
                .toList(),
            onChanged: (value) =>
                setState(() => _vehicleType = value ?? DriverService.ojek),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            key: const Key('driver_login_password'),
            controller: _password,
            decoration: const InputDecoration(
              labelText: 'Kata sandi DEMO',
              hintText: 'demo1234',
            ),
            obscureText: true,
            validator: (value) => (value == null || value.length < 6)
                ? 'Kata sandi DEMO minimal 6 karakter.'
                : null,
          ),
          if (_loginError != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _loginError!,
              key: const Key('driver_login_error'),
              style: AppTypography.bodyMd.copyWith(color: AppColors.error),
            ),
          ],
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _showResetInfo,
              child: const Text('Lupa kata sandi?'),
            ),
          ),
          AppPrimaryButton(
            key: const Key('driver_login_submit'),
            label: 'Masuk ke DEMO',
            icon: Icons.login,
            isLoading: _loading,
            onPressed: _login,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppSecondaryButton(
            label: 'Daftar sebagai Driver',
            onPressed: () => context.push(DriverRoutes.register),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Akun siap pakai menampilkan status dan kendaraan simulasi. Tidak ada status yang diverifikasi Admin.',
            style: AppTypography.bodySmall,
          ),
        ],
      ),
    ),
  );
}

class DriverRegistrationScreen extends StatefulWidget {
  const DriverRegistrationScreen({super.key});

  @override
  State<DriverRegistrationScreen> createState() =>
      _DriverRegistrationScreenState();
}

class _DriverRegistrationScreenState extends State<DriverRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController(text: 'Nara Demo');
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _consent = false;

  @override
  void dispose() {
    _name.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _register() {
    if (!_formKey.currentState!.validate() || !_consent) return;
    DriverScope.of(context).beginRegistration(name: _name.text);
    _password.clear();
    _confirmation.clear();
    context.push(DriverRoutes.otp);
  }

  @override
  Widget build(BuildContext context) => DriverScreenShell(
    title: 'Daftar Driver',
    subtitle: 'Pendaftaran hanya membentuk profil DEMO lokal.',
    child: Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppCard(
            backgroundColor: AppColors.navySoft,
            child: Text(
              'Gunakan nama fiktif. Kontak, dokumen, dan akun sungguhan tidak diminta atau disimpan.',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _field('Nama fiktif DEMO', _name, minLength: 2),
          const SizedBox(height: AppSpacing.md),
          _field(
            'Kata sandi sementara DEMO',
            _password,
            minLength: 6,
            obscure: true,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _confirmation,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Konfirmasi sandi sementara DEMO',
            ),
            validator: (value) =>
                value != _password.text ? 'Kata sandi belum cocok.' : null,
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _consent,
            onChanged: (value) => setState(() => _consent = value ?? false),
            title: const Text('Saya menggunakan data fiktif untuk DEMO lokal.'),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          AppPrimaryButton(
            key: const Key('driver_register_submit'),
            label: 'Lanjut ke OTP DEMO',
            icon: Icons.person_add_alt_1,
            onPressed: _consent ? _register : null,
          ),
        ],
      ),
    ),
  );

  Widget _field(
    String label,
    TextEditingController controller, {
    int minLength = 1,
    bool requiredField = true,
    bool obscure = false,
    TextInputType? keyboardType,
  }) => TextFormField(
    controller: controller,
    obscureText: obscure,
    keyboardType: keyboardType,
    decoration: InputDecoration(labelText: label),
    validator: (value) {
      if (!requiredField && (value == null || value.trim().isEmpty)) {
        return null;
      }
      if (value == null || value.trim().length < minLength) {
        return '$label belum valid.';
      }
      return null;
    },
  );
}

class DriverOtpScreen extends StatefulWidget {
  const DriverOtpScreen({super.key});

  @override
  State<DriverOtpScreen> createState() => _DriverOtpScreenState();
}

class _DriverOtpScreenState extends State<DriverOtpScreen> {
  final _code = TextEditingController();
  String? _error;
  String? _resendNotice;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _verify() {
    final controller = DriverScope.of(context);
    if (!controller.verifyDemoOtp(_code.text.trim())) {
      setState(() => _error = 'Kode DEMO tidak cocok.');
      return;
    }
    context.go(DriverRoutes.profileDocuments);
  }

  @override
  Widget build(BuildContext context) => DriverScreenShell(
    title: 'Verifikasi Kode',
    subtitle: 'Kode ini hanya untuk simulasi lokal. Tidak ada SMS atau WhatsApp dikirim.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppCard(
          backgroundColor: AppColors.accentTint,
          child: Text('Kode OTP DEMO: ${DriverAppController.demoOtpCode}'),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          key: const Key('driver_otp_code'),
          controller: _code,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: InputDecoration(
            labelText: 'Kode verifikasi',
            errorText: _error,
          ),
        ),
        AppPrimaryButton(label: 'Verifikasi DEMO', onPressed: _verify),
        if (_resendNotice != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(_resendNotice!, style: AppTypography.bodySmall),
        ],
        TextButton(
          key: const Key('driver_otp_resend_demo'),
          onPressed: () {
            setState(() {
              _code.clear();
              _error = null;
              _resendNotice =
                  'Kode DEMO tetap ${DriverAppController.demoOtpCode}; tidak ada pesan yang dikirim.';
            });
          },
          child: const Text('Kirim ulang simulasi DEMO'),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSecondaryButton(
          label: 'Kembali ke Masuk',
          onPressed: () => context.go(DriverRoutes.login),
        ),
      ],
    ),
  );
}
