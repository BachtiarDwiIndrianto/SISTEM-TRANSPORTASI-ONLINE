import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/state/customer_session_controller.dart';
import '../../../core/state/customer_session_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../common/legal_documents_sheet.dart';
import '../widgets/brand_mark.dart';

enum _AuthEntryMode { login, register, forgotPassword }

class LoginOtpScreen extends StatefulWidget {
  const LoginOtpScreen({super.key});

  @override
  State<LoginOtpScreen> createState() => _LoginOtpScreenState();
}

class _LoginOtpScreenState extends State<LoginOtpScreen> {
  final _identityController = TextEditingController();
  final _passwordController = TextEditingController();
  final _registerNameController = TextEditingController();
  final _registerIdentityController = TextEditingController();
  final _registerPasswordController = TextEditingController();
  final _resetIdentityController = TextEditingController();
  final _resetNewPasswordController = TextEditingController();
  final _otpController = TextEditingController();
  final _otpFocusNode = FocusNode();

  _AuthEntryMode _entryMode = _AuthEntryMode.login;
  bool _obscurePassword = true;
  bool _obscureRegisterPassword = true;
  bool _obscureResetPassword = true;
  Timer? _cooldownTimer;
  int _resendSeconds = 0;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _identityController.dispose();
    _passwordController.dispose();
    _registerNameController.dispose();
    _registerIdentityController.dispose();
    _registerPasswordController.dispose();
    _resetIdentityController.dispose();
    _resetNewPasswordController.dispose();
    _otpController.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  void _startCooldown([int seconds = 60]) {
    _cooldownTimer?.cancel();
    setState(() => _resendSeconds = seconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds -= 1);
      }
    });
  }

  String _formatCountdown(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String _postLoginDestination({bool isNewRegistration = false}) {
    if (isNewRegistration) return CustomerRoutes.locationPermission;
    final requestedLocation = GoRouterState.of(context)
        .uri
        .queryParameters['from'];
    return CustomerRoutes.isProtectedLocation(requestedLocation ?? '')
        ? requestedLocation!
        : CustomerRoutes.home;
  }

  Future<void> _submitLogin() async {
    final session = CustomerSessionScope.of(context);
    final signedIn = await session.loginWithBackend(
      identity: _identityController.text,
      password: _passwordController.text,
    );
    if (!mounted || !signedIn) return;

    _passwordController.clear();
    context.go(_postLoginDestination());
  }

  Future<void> _submitRegister() async {
    final session = CustomerSessionScope.of(context);
    final ok = await session.registerCustomerWithBackend(
      name: _registerNameController.text,
      identity: _registerIdentityController.text,
      password: _registerPasswordController.text,
    );
    if (!mounted || !ok) return;

    _otpController.clear();
    _startCooldown(session.otpResendCooldownSeconds);
  }

  Future<void> _submitForgotPasswordRequest() async {
    final session = CustomerSessionScope.of(context);
    final ok = await session.requestBackendPasswordReset(
      identity: _resetIdentityController.text,
    );
    if (!mounted || !ok) return;

    _otpController.clear();
    _resetNewPasswordController.clear();
    _startCooldown(session.otpResendCooldownSeconds);
  }

  Future<void> _submitOtp() async {
    final session = CustomerSessionScope.of(context);
    if (session.backendOtpPurpose == 'PASSWORD_RESET') {
      final ok = await session.confirmBackendPasswordReset(
        code: _otpController.text,
        newPassword: _resetNewPasswordController.text,
      );
      if (!mounted || !ok) return;
      _otpController.clear();
      _resetNewPasswordController.clear();
      _cooldownTimer?.cancel();
      setState(() {
        _resendSeconds = 0;
        _entryMode = _AuthEntryMode.login;
        _identityController.text = _resetIdentityController.text.trim();
      });
      return;
    }

    final ok = await session.verifyBackendRegistrationOtp(_otpController.text);
    if (!mounted) return;
    if (!ok) {
      // OTP verification clears the challenge before attempting auto-login.
      // If that login fails, leave registration and let the verified user sign in.
      if (_entryMode == _AuthEntryMode.register &&
          !session.hasPendingBackendOtp) {
        _otpController.clear();
        _registerPasswordController.clear();
        setState(() {
          _entryMode = _AuthEntryMode.login;
          _identityController.text = _registerIdentityController.text.trim();
          _resendSeconds = 0;
        });
      }
      return;
    }

    _otpController.clear();
    _registerPasswordController.clear();
    _cooldownTimer?.cancel();
    if (session.isAuthenticated) {
      context.go(_postLoginDestination(isNewRegistration: true));
    } else {
      setState(() => _entryMode = _AuthEntryMode.login);
    }
  }

  Future<void> _resendOtp() async {
    final session = CustomerSessionScope.of(context);
    if (_resendSeconds > 0 || session.isAuthLoading) return;
    final ok = session.backendOtpPurpose == 'PASSWORD_RESET'
        ? await session.requestBackendPasswordReset(
            identity: _resetIdentityController.text,
          )
        : await session.resendBackendOtp();
    if (!mounted || !ok) return;
    _startCooldown(session.otpResendCooldownSeconds);
  }

  void _backToEntryStep(CustomerSessionController session) {
    _cooldownTimer?.cancel();
    _otpController.clear();
    session.clearBackendOtpState();
    session.clearAuthError();
    setState(() => _resendSeconds = 0);
  }

  void _switchMode(_AuthEntryMode mode, CustomerSessionController session) {
    session.clearAuthError();
    if (mode == _AuthEntryMode.forgotPassword &&
        _resetIdentityController.text.trim().isEmpty &&
        _identityController.text.trim().isNotEmpty) {
      _resetIdentityController.text = _identityController.text.trim();
    }
    setState(() => _entryMode = mode);
  }

  @override
  Widget build(BuildContext context) {
    final session = CustomerSessionScope.of(context);
    final isOtpStep = session.hasPendingBackendOtp;

    return Scaffold(
      backgroundColor: AppColors.warmBg,
      body: StitchCanvasBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - AppSpacing.pageMargin * 2,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const OjekBrandMark(size: 42),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'OJEK ONLINE',
                                    style: AppTypography.titleLg.copyWith(
                                      color: AppColors.navyPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const Text(
                                    'Aplikasi Pelanggan',
                                    style: AppTypography.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        _StepIndicatorBar(
                          isOtpStep: isOtpStep,
                          onSelectEntry: isOtpStep
                              ? () => _backToEntryStep(session)
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppCard(
                          padding: const EdgeInsets.all(AppSpacing.pageMargin),
                          child: isOtpStep
                              ? _buildOtpStep(session)
                              : _buildEntryStep(session),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        _LegalFooter(
                          onOpenTerms: () => showLegalDocumentsSheet(
                            context,
                            initialTab: LegalDocumentTab.terms,
                          ),
                          onOpenPrivacy: () => showLegalDocumentsSheet(
                            context,
                            initialTab: LegalDocumentTab.privacy,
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
    );
  }

  Widget _buildEntryStep(CustomerSessionController session) {
    return switch (_entryMode) {
      _AuthEntryMode.login => _buildLoginForm(session),
      _AuthEntryMode.register => _buildRegisterForm(session),
      _AuthEntryMode.forgotPassword => _buildForgotPasswordForm(session),
    };
  }

  Widget _buildLoginForm(CustomerSessionController session) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Masuk ke OJEK ONLINE', style: AppTypography.headlineLg),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Masukkan nomor ponsel atau email terdaftar untuk melanjutkan pemesanan.',
          style: AppTypography.bodyMd.copyWith(color: AppColors.charcoalMuted),
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          key: const Key('database_login_identity'),
          controller: _identityController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          enabled: !session.isAuthLoading,
          onChanged: (_) => session.clearAuthError(),
          decoration: const InputDecoration(
            labelText: 'Nomor HP atau Email',
            hintText: '08xx, +628xx, atau nama@email.com',
            prefixIcon: Icon(Icons.alternate_email),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          key: const Key('database_login_password'),
          controller: _passwordController,
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.done,
          enabled: !session.isAuthLoading,
          onChanged: (_) => session.clearAuthError(),
          onSubmitted: (_) => _submitLogin(),
          decoration: InputDecoration(
            labelText: 'Kata sandi',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              tooltip: _obscurePassword
                  ? 'Tampilkan kata sandi'
                  : 'Sembunyikan kata sandi',
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            TextButton(
              key: const Key('forgot_password_link'),
              style: TextButton.styleFrom(
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: session.isAuthLoading
                  ? null
                  : () => _switchMode(_AuthEntryMode.forgotPassword, session),
              child: const Text('Lupa kata sandi?'),
            ),
            TextButton(
              key: const Key('register_mode_link'),
              style: TextButton.styleFrom(
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: session.isAuthLoading
                  ? null
                  : () => _switchMode(_AuthEntryMode.register, session),
              child: const Text('Pelanggan baru? Daftar otomatis'),
            ),
          ],
        ),
        if (session.authNotice != null) ...[
          const SizedBox(height: AppSpacing.sm),
          _AuthNoticeBanner(message: session.authNotice!),
        ],
        if (session.authError != null) ...[
          const SizedBox(height: AppSpacing.sm),
          _LoginError(message: session.authError!),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppPrimaryButton(
          key: const Key('database_login_submit'),
          label: 'Masuk',
          icon: Icons.login,
          isLoading: session.isAuthLoading,
          onPressed: _submitLogin,
        ),
      ],
    );
  }

  Widget _buildRegisterForm(CustomerSessionController session) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Daftar Pelanggan Baru', style: AppTypography.headlineLg),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Akun baru akan diverifikasi menggunakan kode OTP 6 digit sebelum masuk ke aplikasi.',
          style: AppTypography.bodyMd.copyWith(color: AppColors.charcoalMuted),
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          key: const Key('register_name_input'),
          controller: _registerNameController,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          enabled: !session.isAuthLoading,
          onChanged: (_) => session.clearAuthError(),
          decoration: const InputDecoration(
            labelText: 'Nama lengkap',
            hintText: 'Masukkan nama Anda',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          key: const Key('register_identity_input'),
          controller: _registerIdentityController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          enabled: !session.isAuthLoading,
          onChanged: (_) => session.clearAuthError(),
          decoration: const InputDecoration(
            labelText: 'Nomor HP atau Email',
            hintText: '0812xxxx atau nama@email.com',
            prefixIcon: Icon(Icons.alternate_email),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          key: const Key('register_password_input'),
          controller: _registerPasswordController,
          obscureText: _obscureRegisterPassword,
          textInputAction: TextInputAction.done,
          enabled: !session.isAuthLoading,
          onChanged: (_) => session.clearAuthError(),
          onSubmitted: (_) => _submitRegister(),
          decoration: InputDecoration(
            labelText: 'Kata sandi (minimal 8 karakter)',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              tooltip: _obscureRegisterPassword
                  ? 'Tampilkan kata sandi'
                  : 'Sembunyikan kata sandi',
              onPressed: () => setState(
                () => _obscureRegisterPassword = !_obscureRegisterPassword,
              ),
              icon: Icon(
                _obscureRegisterPassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
        ),
        if (session.authError != null) ...[
          const SizedBox(height: AppSpacing.md),
          _LoginError(message: session.authError!),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppPrimaryButton(
          key: const Key('register_submit_button'),
          label: 'Lanjut & Kirim Kode',
          icon: Icons.arrow_forward,
          isLoading: session.isAuthLoading,
          onPressed: _submitRegister,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextButton(
          label: 'Sudah punya akun? Masuk',
          onPressed: session.isAuthLoading
              ? null
              : () => _switchMode(_AuthEntryMode.login, session),
        ),
      ],
    );
  }

  Widget _buildForgotPasswordForm(CustomerSessionController session) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Pulihkan Kata Sandi', style: AppTypography.headlineLg),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Masukkan nomor HP atau email terdaftar untuk menerima kode OTP 6 digit pemulihan sandi.',
          style: AppTypography.bodyMd.copyWith(color: AppColors.charcoalMuted),
        ),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          key: const Key('reset_identity_input'),
          controller: _resetIdentityController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          enabled: !session.isAuthLoading,
          onChanged: (_) => session.clearAuthError(),
          onSubmitted: (_) => _submitForgotPasswordRequest(),
          decoration: const InputDecoration(
            labelText: 'Nomor HP atau Email terdaftar',
            hintText: '0812xxxx atau nama@email.com',
            prefixIcon: Icon(Icons.alternate_email),
          ),
        ),
        if (session.authError != null) ...[
          const SizedBox(height: AppSpacing.md),
          _LoginError(message: session.authError!),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppPrimaryButton(
          key: const Key('reset_request_button'),
          label: 'Kirim Kode OTP',
          icon: Icons.mark_email_read_outlined,
          isLoading: session.isAuthLoading,
          onPressed: _submitForgotPasswordRequest,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextButton(
          label: 'Kembali ke Masuk',
          onPressed: session.isAuthLoading
              ? null
              : () => _switchMode(_AuthEntryMode.login, session),
        ),
      ],
    );
  }

  Widget _buildOtpStep(CustomerSessionController session) {
    final isReset = session.backendOtpPurpose == 'PASSWORD_RESET';
    final maskedTarget = session.backendOtpIdentifier ?? 'kontak terdaftar';
    final devCode = session.backendOtpDevCode;
    final digits = _otpController.text.padRight(6).split('');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          isReset ? 'Verifikasi Reset Sandi' : 'Masukkan kode verifikasi',
          style: AppTypography.headlineLg,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Kode OTP 6 digit dikirim ke $maskedTarget.',
          style: AppTypography.bodyMd.copyWith(color: AppColors.charcoalMuted),
        ),
        const SizedBox(height: AppSpacing.lg),
        GestureDetector(
          onTap: () => _otpFocusNode.requestFocus(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(6, (index) {
              final char = index < digits.length ? digits[index].trim() : '';
              final isFocused =
                  _otpFocusNode.hasFocus &&
                  (_otpController.text.length == index ||
                      (_otpController.text.length == 6 && index == 5));
              return Expanded(
                child: Container(
                  height: 52,
                  margin: EdgeInsets.only(right: index == 5 ? 0 : 6),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.warmWell,
                    borderRadius: AppRadius.inputBorder,
                    border: Border.all(
                      color: isFocused
                          ? AppColors.navyPrimary
                          : AppColors.warmBorder,
                      width: isFocused ? 2 : 1,
                    ),
                  ),
                  child: Text(
                    char.isEmpty ? '•' : char,
                    style: AppTypography.headlineSm.copyWith(
                      color: char.isEmpty
                          ? AppColors.charcoalMuted
                          : AppColors.navyPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          key: const Key('otp_code_input'),
          controller: _otpController,
          focusNode: _otpFocusNode,
          keyboardType: TextInputType.number,
          textInputAction: isReset
              ? TextInputAction.next
              : TextInputAction.done,
          maxLength: 6,
          enabled: !session.isAuthLoading,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) {
            session.clearAuthError();
            setState(() {});
          },
          onSubmitted: isReset ? null : (_) => _submitOtp(),
          decoration: const InputDecoration(
            labelText: 'Kode OTP 6 digit',
            hintText: 'Masukkan 6 angka OTP',
            counterText: '',
            prefixIcon: Icon(Icons.pin_outlined),
          ),
        ),
        if (devCode != null && devCode.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.infoBg,
              borderRadius: AppRadius.inputBorder,
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 18, color: AppColors.info),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Kode OTP server dev: $devCode',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.info,
                    ),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(44, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  onPressed: () {
                    setState(() => _otpController.text = devCode);
                  },
                  child: Text('Isi $devCode'),
                ),
              ],
            ),
          ),
        ],
        if (isReset) ...[
          const SizedBox(height: AppSpacing.md),
          TextField(
            key: const Key('reset_new_password_input'),
            controller: _resetNewPasswordController,
            obscureText: _obscureResetPassword,
            textInputAction: TextInputAction.done,
            enabled: !session.isAuthLoading,
            onChanged: (_) => session.clearAuthError(),
            onSubmitted: (_) => _submitOtp(),
            decoration: InputDecoration(
              labelText: 'Kata sandi baru (minimal 8 karakter)',
              prefixIcon: const Icon(Icons.lock_reset_outlined),
              suffixIcon: IconButton(
                tooltip: _obscureResetPassword
                    ? 'Tampilkan kata sandi'
                    : 'Sembunyikan kata sandi',
                onPressed: () => setState(
                  () => _obscureResetPassword = !_obscureResetPassword,
                ),
                icon: Icon(
                  _obscureResetPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            if (_resendSeconds > 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  'Kirim ulang dalam ${_formatCountdown(_resendSeconds)}',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.charcoalMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              )
            else
              TextButton(
                key: const Key('otp_resend_button'),
                style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
                onPressed: session.isAuthLoading ? null : _resendOtp,
                child: const Text('Kirim ulang OTP'),
              ),
            TextButton(
              key: const Key('otp_change_identity_button'),
              style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
              onPressed: session.isAuthLoading
                  ? null
                  : () => _backToEntryStep(session),
              child: const Text('Ubah nomor'),
            ),
          ],
        ),
        if (session.authNotice != null) ...[
          const SizedBox(height: AppSpacing.sm),
          _AuthNoticeBanner(message: session.authNotice!),
        ],
        if (session.authError != null) ...[
          const SizedBox(height: AppSpacing.sm),
          _LoginError(message: session.authError!),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppPrimaryButton(
          key: const Key('otp_verify_button'),
          label: isReset ? 'Simpan Kata Sandi Baru' : 'Verifikasi & Masuk',
          icon: Icons.verified_user_outlined,
          isLoading: session.isAuthLoading,
          onPressed: _submitOtp,
        ),
      ],
    );
  }
}

class _StepIndicatorBar extends StatelessWidget {
  const _StepIndicatorBar({required this.isOtpStep, this.onSelectEntry});

  final bool isOtpStep;
  final VoidCallback? onSelectEntry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StepPill(
            label: '1. Masuk / Daftar',
            active: !isOtpStep,
            onTap: onSelectEntry,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StepPill(
            label: '2. Verifikasi OTP',
            active: isOtpStep,
            onTap: null,
          ),
        ),
      ],
    );
  }
}

class _StepPill extends StatelessWidget {
  const _StepPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final child = Container(
      constraints: const BoxConstraints(minHeight: 44),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: active ? AppColors.navyPrimary : AppColors.warmSurface,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(
          color: active ? AppColors.navyPrimary : AppColors.warmBorder,
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.labelMd.copyWith(
          color: active ? AppColors.onPrimary : AppColors.charcoalMuted,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
    if (onTap == null) return child;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.pillBorder,
      child: child,
    );
  }
}

class _LegalFooter extends StatelessWidget {
  const _LegalFooter({required this.onOpenTerms, required this.onOpenPrivacy});

  final VoidCallback onOpenTerms;
  final VoidCallback onOpenPrivacy;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: AppTypography.bodySmall.copyWith(color: AppColors.charcoalMuted),
        children: [
          const TextSpan(text: 'Dengan masuk, Anda menyetujui '),
          TextSpan(
            text: 'Syarat & Ketentuan',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.navyPrimary,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()..onTap = onOpenTerms,
          ),
          const TextSpan(text: ' serta '),
          TextSpan(
            text: 'Kebijakan Privasi',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.navyPrimary,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()..onTap = onOpenPrivacy,
          ),
          const TextSpan(text: ' OJEK ONLINE.'),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

class _AuthNoticeBanner extends StatelessWidget {
  const _AuthNoticeBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.infoBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.info),
      ),
      child: Text(
        message,
        style: AppTypography.bodySmall.copyWith(
          color: AppColors.info,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

class _LoginError extends StatelessWidget {
  const _LoginError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.errorBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.error),
      ),
      child: Text(
        message,
        style: AppTypography.bodySmall.copyWith(
          color: AppColors.onErrorBg,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
