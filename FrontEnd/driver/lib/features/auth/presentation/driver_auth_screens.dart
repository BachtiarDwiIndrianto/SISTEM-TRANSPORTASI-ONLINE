import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_client.dart';
import '../../../core/router/driver_routes.dart';
import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../common/driver_screen_shell.dart';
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
    backgroundColor: AppColors.warmBg,
    body: StitchCanvasBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMargin,
            vertical: AppSpacing.section,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(height: AppSpacing.lg),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const OjekBrandMark(size: 80, elevated: true),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'OJEK ONLINE',
                    textAlign: TextAlign.center,
                    style: AppTypography.headlineLg.copyWith(
                      color: AppColors.navyPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Mitra Driver',
                    textAlign: TextAlign.center,
                    style: AppTypography.titleMd.copyWith(
                      color: AppColors.charcoalMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const StatusBadge(
                    label: 'Aplikasi Operasional Resmi',
                    icon: Icons.verified_user_outlined,
                    tone: StatusTone.info,
                  ),
                ],
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppCard(
                    radius: AppRadius.pill,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.navyPrimary,
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Flexible(
                          child: Text(
                            'Memeriksa sesi akun & status verifikasi...',
                            style: AppTypography.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text(
                    'Urban Prestige · Mitra Driver',
                    style: AppTypography.labelMd,
                  ),
                ],
              ),
            ],
          ),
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
  bool _checkingApi = false;
  bool _obscurePassword = true;
  String? _loginError;
  String _apiStatus = 'Server backend belum diperiksa.';

  @override
  void dispose() {
    _identity.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _loginError = null;
    });
    final error = await DriverScope.of(context)
        .loginWithBackend(identity: _identity.text, password: _password.text);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _loading = false;
        _loginError = error;
      });
      return;
    }
    _password.clear();
    context.go(DriverRoutes.home);
  }

  Future<void> _checkBackend() async {
    setState(() => _checkingApi = true);
    try {
      final health = await ApiService.instance.driver.checkHealth();
      if (!mounted) return;
      final service = health['service']?.toString() ?? 'backend';
      setState(
        () => _apiStatus = 'Terhubung ke $service. Login Supabase siap.',
      );
    } on ApiException catch (error) {
      if (mounted) setState(() => _apiStatus = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _apiStatus =
              'Backend tidak dapat dijangkau. Periksa server dan alamat API.',
        );
      }
    } finally {
      if (mounted) setState(() => _checkingApi = false);
    }
  }

  void _showResetDialog() {
    final identityCtrl = TextEditingController(text: _identity.text.trim());
    final codeCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    String? challengeId;
    String? info;
    String? error;
    bool busy = false;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Atur ulang kata sandi'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: identityCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Email atau nomor HP akun',
                  ),
                  enabled: challengeId == null && !busy,
                ),
                if (challengeId != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: codeCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Kode OTP'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: newPassCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Kata sandi baru (min. 8 karakter)',
                    ),
                  ),
                ],
                if (info != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(info!, style: AppTypography.bodySmall),
                ],
                if (error != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    error!,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.pop(dialogContext),
              child: const Text('Tutup'),
            ),
            FilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      final driver = DriverScope.of(context);
                      setDialogState(() {
                        busy = true;
                        error = null;
                      });
                      if (challengeId == null) {
                        final res = await driver.requestPasswordReset(
                          identityCtrl.text,
                        );
                        if (!dialogContext.mounted) return;
                        if (res == null || res['challengeId'] == null) {
                          setDialogState(() {
                            busy = false;
                            error =
                                driver.actionError ??
                                'Permintaan reset tidak dapat diproses.';
                          });
                          return;
                        }
                        final devCode = res['devCode']?.toString();
                        setDialogState(() {
                          busy = false;
                          challengeId = res['challengeId']?.toString();
                          info = devCode != null ? 'Kode OTP dev: $devCode' : 'Masukkan kode OTP yang dikirim ke kontak Anda.';
                        });
                      } else {
                        final err = await driver.confirmPasswordReset(
                          challengeId: challengeId!,
                          code: codeCtrl.text,
                          newPassword: newPassCtrl.text,
                        );
                        if (!dialogContext.mounted) return;
                        if (err != null) {
                          setDialogState(() {
                            busy = false;
                            error = err;
                          });
                          return;
                        }
                        Navigator.pop(dialogContext);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Kata sandi berhasil diperbarui. Silakan masuk.',
                              ),
                            ),
                          );
                        }
                      }
                    },
              child: Text(challengeId == null ? 'Kirim OTP' : 'Simpan sandi'),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      identityCtrl.dispose();
      codeCtrl.dispose();
      newPassCtrl.dispose();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.warmBg,
    body: StitchCanvasBackground(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.xl,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - AppSpacing.xl * 2,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Row(
                              children: [
                                OjekBrandMark(size: 44),
                                SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'OJEK ONLINE',
                                        style: TextStyle(
                                          fontFamily: AppTypography.displayFamily,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.navyPrimary,
                                        ),
                                      ),
                                      Text(
                                        'Portal Mitra Pengemudi',
                                        style: AppTypography.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            const Text('Masuk Driver', style: AppTypography.headlineMd),
                            const SizedBox(height: 6),
                            Text(
                              'Masuk menggunakan akun mitra terdaftar untuk mulai menerima pesanan.',
                              style: AppTypography.bodyMd.copyWith(
                                color: AppColors.charcoalMuted,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            AppCard(
                              elevated: true,
                              radius: AppRadius.lg,
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  TextFormField(
                                    key: const Key('driver_login_identity'),
                                    controller: _identity,
                                    decoration: const InputDecoration(
                                      labelText: 'Email atau nomor HP',
                                      hintText: 'raka.driver@example.com',
                                      prefixIcon: Icon(Icons.badge_outlined),
                                    ),
                                    keyboardType: TextInputType.emailAddress,
                                    textCapitalization: TextCapitalization.none,
                                    autocorrect: false,
                                    validator: (value) =>
                                        (value == null || value.trim().isEmpty)
                                        ? 'Masukkan email atau nomor HP akun.'
                                        : null,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  TextFormField(
                                    key: const Key('driver_login_password'),
                                    controller: _password,
                                    decoration: InputDecoration(
                                      labelText: 'Kata sandi akun',
                                      prefixIcon: const Icon(Icons.lock_outline),
                                      suffixIcon: IconButton(
                                        tooltip: _obscurePassword
                                            ? 'Tampilkan kata sandi'
                                            : 'Sembunyikan kata sandi',
                                        onPressed: () => setState(
                                          () => _obscurePassword =
                                              !_obscurePassword,
                                        ),
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                        ),
                                      ),
                                    ),
                                    obscureText: _obscurePassword,
                                    validator: (value) =>
                                        (value == null || value.length < 8)
                                        ? 'Kata sandi minimal 8 karakter.'
                                        : null,
                                  ),
                                  if (_loginError != null) ...[
                                    const SizedBox(height: AppSpacing.sm),
                                    Container(
                                      padding: const EdgeInsets.all(AppSpacing.md),
                                      decoration: BoxDecoration(
                                        color: AppColors.errorBg,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.sm,
                                        ),
                                        border: Border.all(
                                          color: AppColors.error,
                                        ),
                                      ),
                                      child: Text(
                                        _loginError!,
                                        key: const Key('driver_login_error'),
                                        style: AppTypography.bodySmall.copyWith(
                                          color: AppColors.onErrorBg,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: _showResetDialog,
                                      child: const Text('Lupa kata sandi?'),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Container(
                                    padding: const EdgeInsets.all(AppSpacing.md),
                                    decoration: const BoxDecoration(
                                      color: AppColors.infoBg,
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(AppRadius.sm),
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.info_outline,
                                          size: 18,
                                          color: AppColors.info,
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        Expanded(
                                          child: Text(
                                            'Khusus akun dengan peran Driver yang terdaftar di backend.',
                                            style: AppTypography.bodySmall.copyWith(
                                              color: AppColors.info,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  AppPrimaryButton(
                                    key: const Key('driver_login_submit'),
                                    label: 'Masuk',
                                    icon: Icons.arrow_forward,
                                    isLoading: _loading,
                                    onPressed: _login,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppSecondaryButton(
                              label: 'Daftar sebagai Driver',
                              onPressed: () => context.push(DriverRoutes.register),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppCard(
                          backgroundColor: AppColors.warmWell,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Status koneksi server',
                                style: AppTypography.labelMd,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  _apiStatus,
                                  style: AppTypography.bodySmall,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              TextButton.icon(
                                onPressed: _checkingApi ? null : _checkBackend,
                                icon: _checkingApi
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.wifi_tethering),
                                label: Text(
                                  _checkingApi
                                      ? 'Memeriksa koneksi'
                                      : 'Periksa koneksi API',
                                ),
                              ),
                            ],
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
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _consent = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate() || !_consent) return;
    setState(() => _error = null);
    final driver = DriverScope.of(context);
    final err = await driver.registerWithBackend(
      name: _name.text,
      phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      email: _email.text.trim().isEmpty ? null : _email.text.trim(),
      password: _password.text,
    );
    if (!mounted) return;
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    _password.clear();
    _confirmation.clear();
    context.push(DriverRoutes.otp);
  }

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    return DriverScreenShell(
      title: 'Daftar Driver',
      subtitle: 'Buat akun mitra baru pada backend.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const Key('driver_register_name'),
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nama lengkap'),
              validator: (value) => (value == null || value.trim().length < 2)
                  ? 'Nama minimal 2 karakter.'
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const Key('driver_register_phone'),
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Nomor HP (format 628xx atau +628xx)',
                hintText: '+6281234567890',
              ),
              validator: (value) {
                final phone = value?.trim() ?? '';
                final email = _email.text.trim();
                if (phone.isEmpty && email.isEmpty) {
                  return 'Isi nomor HP atau email.';
                }
                if (phone.isNotEmpty &&
                    !RegExp(r'^\+?[1-9]\d{7,14}$').hasMatch(phone)) {
                  return 'Gunakan format E.164, mis. +6281234567890.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const Key('driver_register_email'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email (opsional jika nomor HP diisi)',
                hintText: 'mitra@example.com',
              ),
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isNotEmpty && !email.contains('@')) {
                  return 'Format email tidak valid.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const Key('driver_register_password'),
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Kata sandi (min. 8 karakter)',
              ),
              validator: (value) {
                const minLen = 8;
                if (value == null || value.length < minLen) {
                  return 'Kata sandi minimal $minLen karakter.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              key: const Key('driver_register_confirm_password'),
              controller: _confirmation,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Konfirmasi kata sandi',
              ),
              validator: (value) =>
                  value != _password.text ? 'Kata sandi belum cocok.' : null,
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _error!,
                style: AppTypography.bodyMd.copyWith(color: AppColors.error),
              ),
            ],
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _consent,
              onChanged: (value) => setState(() => _consent = value ?? false),
              title: const Text(
                'Saya menyetujui pendaftaran akun mitra Driver.',
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            AppPrimaryButton(
              key: const Key('driver_register_submit'),
              label: 'Daftar & Lanjut ke OTP',
              icon: Icons.person_add_alt_1,
              isLoading: driver.isBusy,
              onPressed: _consent ? _register : null,
            ),
          ],
        ),
      ),
    );
  }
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

  Future<void> _verify() async {
    final driver = DriverScope.of(context);
    final code = _code.text.trim();
    if (driver.pendingChallengeId != null) {
      setState(() => _error = null);
      final err = await driver.verifyBackendOtp(code);
      if (!mounted) return;
      if (err != null) {
        setState(() => _error = err);
        return;
      }
      context.go(DriverRoutes.profileDocuments);
      return;
    }

    setState(
      () => _error = 'Sesi OTP backend tidak ditemukan. Daftar kembali.',
    );
  }

  Future<void> _resend() async {
    final driver = DriverScope.of(context);
    if (driver.pendingChallengeId != null) {
      final err = await driver.resendBackendOtp();
      if (!mounted) return;
      setState(() {
        _error = err;
        if (err == null) {
          _resendNotice = driver.pendingDevOtp != null
              ? 'Kode OTP diperbarui (dev): ${driver.pendingDevOtp}'
              : 'Permintaan kirim ulang OTP dikirim.';
        }
      });
      return;
    }

    setState(
      () => _error = 'Sesi OTP backend tidak ditemukan. Daftar kembali.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final driver = DriverScope.of(context);
    final isBackend = driver.pendingChallengeId != null;

    return DriverScreenShell(
      title: 'Verifikasi Kode',
      subtitle:
          'Masukkan kode OTP yang dikirim untuk mengaktifkan akun Driver Anda.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isBackend && driver.pendingDevOtp != null)
            AppCard(
              backgroundColor: AppColors.accentTint,
              child: Text(
                'Kode OTP pengembangan (devCode): ${driver.pendingDevOtp}',
              ),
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
          AppPrimaryButton(
            label: 'Verifikasi & Aktifkan Akun',
            isLoading: driver.isBusy,
            onPressed: _verify,
          ),
          if (_resendNotice != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(_resendNotice!, style: AppTypography.bodySmall),
          ],
          TextButton(
            key: const Key('driver_otp_resend'),
            onPressed: driver.isBusy ? null : _resend,
            child: Text('Kirim ulang OTP'),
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
}
