import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/state/customer_session_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../data/demo_auth_repository.dart';
import '../models/demo_auth_models.dart';
import '../widgets/brand_mark.dart';

/// Screen 2: Pelanggan Masuk & Verifikasi OTP (single route /auth/login).
class LoginOtpScreen extends StatefulWidget {
  const LoginOtpScreen({super.key});

  @override
  State<LoginOtpScreen> createState() => _LoginOtpScreenState();
}

class _LoginOtpScreenState extends State<LoginOtpScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final List<TextEditingController> _otpControllers = List.generate(
    LocalDemoAuthRepository.otpLength,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _otpFocusNodes = List.generate(
    LocalDemoAuthRepository.otpLength,
    (_) => FocusNode(),
  );

  Timer? _resendTimer;
  int _secondsRemaining = 0;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _phoneController.dispose();
    _nameController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _currentOtp => _otpControllers.map((c) => c.text).join();

  void _startResendCooldown([int seconds = 30]) {
    _resendTimer?.cancel();
    setState(() => _secondsRemaining = seconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining -= 1);
      }
    });
  }

  void _clearOtpInputs() {
    for (final controller in _otpControllers) {
      controller.clear();
    }
  }

  void _fillOtpCode(String code) {
    final digits = code.replaceAll(RegExp(r'[^0-9]'), '');
    for (var i = 0; i < _otpControllers.length; i++) {
      _otpControllers[i].text = i < digits.length ? digits[i] : '';
    }
    setState(() {});
  }

  Future<void> _handlePhoneSubmit() async {
    final controller = CustomerSessionScope.of(context);
    final ok = await controller.submitPhoneForOtp(
      phoneInput: _phoneController.text,
      customerName: _nameController.text,
    );
    if (!mounted || !ok) return;

    _clearOtpInputs();
    _startResendCooldown(controller.otpChallenge?.resendCooldownSeconds ?? 30);
    _otpFocusNodes.first.requestFocus();
  }

  Future<void> _handleOtpVerify() async {
    final controller = CustomerSessionScope.of(context);
    final ok = await controller.verifyDemoOtp(_currentOtp);
    if (!mounted || !ok) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Verifikasi OTP demo berhasil.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    final requestedLocation = GoRouterState.of(context)
        .uri
        .queryParameters['from'];
    final nextLocation =
        CustomerRoutes.isProtectedLocation(requestedLocation ?? '')
        ? requestedLocation!
        : CustomerRoutes.locationPermission;
    context.go(nextLocation);
  }

  Future<void> _handleResendOtp() async {
    final controller = CustomerSessionScope.of(context);
    await controller.resendDemoOtp();
    if (!mounted) return;
    _startResendCooldown(30);
  }

  void _handleOtpDigitChanged(int index, String value) {
    final controller = CustomerSessionScope.of(context);
    controller.clearAuthError();

    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 1) {
      for (var offset = 0; offset < digits.length; offset++) {
        final targetIndex = index + offset;
        if (targetIndex >= _otpControllers.length) break;
        _otpControllers[targetIndex].text = digits[offset];
      }
      final nextIndex = (index + digits.length).clamp(
        0,
        _otpControllers.length - 1,
      );
      _otpFocusNodes[nextIndex].requestFocus();
      setState(() {});
      return;
    }

    if (digits.isNotEmpty) {
      _otpControllers[index].text = digits;
      _otpControllers[index].selection = const TextSelection.collapsed(
        offset: 1,
      );
      if (index + 1 < _otpFocusNodes.length) {
        _otpFocusNodes[index + 1].requestFocus();
      }
    } else if (index > 0) {
      _otpFocusNodes[index - 1].requestFocus();
    }
    setState(() {});
  }

  void _showDemoLegalSheet(String title, String body) {
    AppBottomSheet.show<void>(
      context: context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: AppTypography.headlineSm),
          const SizedBox(height: AppSpacing.sm),
          Text(body, style: AppTypography.bodyMd),
          const SizedBox(height: AppSpacing.lg),
          AppPrimaryButton(
            label: 'Tutup',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = CustomerSessionScope.of(context);
    final isOtpStep = controller.authStep == AuthFlowStep.otpVerification;

    return Scaffold(
      backgroundColor: AppColors.warmBg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
                vertical: AppSpacing.lg,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - AppSpacing.xl,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildBrandHeader(),
                        const SizedBox(height: AppSpacing.lg),
                        _buildStepSwitcher(controller, isOtpStep),
                        const SizedBox(height: AppSpacing.lg),
                        if (!isOtpStep)
                          _buildPhoneStepCard(controller)
                        else
                          _buildOtpStepCard(controller),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.section),
                      child: _buildLegalFooter(),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Row(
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
              const Text('Aplikasi Pelanggan', style: AppTypography.bodySmall),
            ],
          ),
        ),
        const DemoModeBadge(),
      ],
    );
  }

  Widget _buildStepSwitcher(dynamic controller, bool isOtpStep) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.warmWell,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: AppColors.warmBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StepTabButton(
              label: '1. Masuk',
              selected: !isOtpStep,
              onTap: controller.isAuthLoading
                  ? null
                  : () {
                      _resendTimer?.cancel();
                      controller.switchToPhoneStep();
                    },
            ),
          ),
          Expanded(
            child: _StepTabButton(
              label: '2. Verifikasi OTP',
              selected: isOtpStep,
              onTap: controller.isAuthLoading
                  ? null
                  : () {
                      if (controller.pendingPhone.isNotEmpty) return;
                      _handlePhoneSubmit();
                    },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneStepCard(dynamic controller) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.pageMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Masuk ke OJEK ONLINE', style: AppTypography.headlineLg),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Masukkan nomor telepon aktif untuk masuk menggunakan simulasi autentikasi demo lokal.',
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.charcoalMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            key: const Key('login_phone_input'),
            label: 'Nomor Telepon',
            controller: _phoneController,
            hintText: 'Contoh: 081234567890',
            helperText: 'Format nomor HP Indonesia: 08xx atau +628xx',
            keyboardType: TextInputType.phone,
            prefixIcon: Icons.phone_android_outlined,
            enabled: !controller.isAuthLoading,
            onChanged: (_) => controller.clearAuthError(),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            key: const Key('login_name_input'),
            label: 'Nama Pelanggan (Opsional)',
            controller: _nameController,
            hintText: 'Contoh: Nadia Pratama',
            helperText: 'Jika dikosongkan, memakai nama demo Nadia Pratama.',
            keyboardType: TextInputType.name,
            prefixIcon: Icons.person_outline,
            enabled: !controller.isAuthLoading,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppChip(
                label: 'Isi Nomor Demo',
                selected:
                    _phoneController.text.trim() ==
                    LocalDemoAuthRepository.defaultDemoPhone,
                onTap: controller.isAuthLoading
                    ? null
                    : () {
                        setState(() {
                          _phoneController.text =
                              LocalDemoAuthRepository.defaultDemoPhone;
                          if (_nameController.text.trim().isEmpty) {
                            _nameController.text =
                                LocalDemoAuthRepository.defaultDemoName;
                          }
                        });
                        controller.clearAuthError();
                      },
              ),
            ],
          ),
          if (controller.authError != null) ...[
            const SizedBox(height: AppSpacing.md),
            _AuthInlineError(message: controller.authError!),
          ],
          if (controller.authNotice != null &&
              controller.authError == null) ...[
            const SizedBox(height: AppSpacing.md),
            _AuthNoticeCard(message: controller.authNotice!),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppPrimaryButton(
            key: const Key('login_submit_button'),
            label: 'Lanjut ke Verifikasi OTP',
            icon: Icons.arrow_forward,
            isLoading: controller.isAuthLoading,
            onPressed: _handlePhoneSubmit,
          ),
        ],
      ),
    );
  }

  Widget _buildOtpStepCard(dynamic controller) {
    final challenge = controller.otpChallenge;
    final maskedPhone = challenge?.maskedPhone ?? controller.pendingPhone;
    final formattedTimer = '00:${_secondsRemaining.toString().padLeft(2, '0')}';

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.pageMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Masukkan Kode Verifikasi',
            style: AppTypography.headlineLg,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Simulasi OTP lokal untuk nomor $maskedPhone. Tidak ada SMS atau WhatsApp yang dikirim.',
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.charcoalMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.accentTint,
              borderRadius: AppRadius.inputBorder,
              border: Border.all(color: AppColors.accentBright),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  color: AppColors.accentOnTint,
                  size: 18,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Kode OTP Demo untuk pengujian: ${LocalDemoAuthRepository.demoOtpCode}',
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.accentOnTint,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Kode OTP (6 Digit)', style: AppTypography.titleSm),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: List.generate(LocalDemoAuthRepository.otpLength, (index) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index == LocalDemoAuthRepository.otpLength - 1
                        ? 0
                        : 6,
                  ),
                  child: Semantics(
                    label: 'Digit OTP ${index + 1} dari 6',
                    child: SizedBox(
                      height: 54,
                      child: TextField(
                        key: Key('otp_digit_$index'),
                        controller: _otpControllers[index],
                        focusNode: _otpFocusNodes[index],
                        enabled: !controller.isAuthLoading,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: index == 0 ? 6 : 1,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: AppTypography.headlineMd.copyWith(
                          color: AppColors.navyPrimary,
                        ),
                        decoration: InputDecoration(
                          counterText: '',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 0,
                            vertical: 12,
                          ),
                          filled: true,
                          fillColor: AppColors.warmSurface,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: AppRadius.inputBorder,
                            borderSide: BorderSide(
                              color: _otpControllers[index].text.isNotEmpty
                                  ? AppColors.navyPrimary
                                  : AppColors.outline,
                              width: _otpControllers[index].text.isNotEmpty
                                  ? 1.5
                                  : 1,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: AppRadius.inputBorder,
                            borderSide: const BorderSide(
                              color: AppColors.navyPrimary,
                              width: 2,
                            ),
                          ),
                        ),
                        onChanged: (value) =>
                            _handleOtpDigitChanged(index, value),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppChip(
                label: 'Gunakan Kode 123456',
                selected: _currentOtp == LocalDemoAuthRepository.demoOtpCode,
                onTap: controller.isAuthLoading
                    ? null
                    : () {
                        controller.clearAuthError();
                        _fillOtpCode(LocalDemoAuthRepository.demoOtpCode);
                      },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              if (_secondsRemaining > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    'Kirim ulang simulasi dalam $formattedTimer',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.charcoalMuted,
                    ),
                  ),
                )
              else
                AppTextButton(
                  label: 'Kirim Ulang Kode Demo',
                  onPressed: controller.isAuthLoading ? null : _handleResendOtp,
                ),
              AppTextButton(
                label: 'Ubah Nomor',
                onPressed: controller.isAuthLoading
                    ? null
                    : () {
                        _resendTimer?.cancel();
                        _clearOtpInputs();
                        controller.switchToPhoneStep();
                      },
              ),
            ],
          ),
          if (controller.authError != null) ...[
            const SizedBox(height: AppSpacing.sm),
            _AuthInlineError(message: controller.authError!),
          ] else if (controller.authNotice != null) ...[
            const SizedBox(height: AppSpacing.sm),
            _AuthNoticeCard(message: controller.authNotice!),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppPrimaryButton(
            key: const Key('otp_verify_button'),
            label: 'Verifikasi & Masuk',
            isLoading: controller.isAuthLoading,
            onPressed: _handleOtpVerify,
          ),
        ],
      ),
    );
  }

  Widget _buildLegalFooter() {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text('Mode demo lokal: ', style: AppTypography.bodySmall),
        TextButton(
          onPressed: () => _showDemoLegalSheet(
            'Syarat & Ketentuan (Mode Demo)',
            'Autentikasi, kode OTP, lokasi, dan layanan pada Tahap 3C menggunakan simulasi data dummy lokal tanpa transaksi nyata.',
          ),
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 44),
            padding: const EdgeInsets.symmetric(horizontal: 6),
          ),
          child: const Text('Syarat & Ketentuan'),
        ),
        const Text('dan', style: AppTypography.bodySmall),
        TextButton(
          onPressed: () => _showDemoLegalSheet(
            'Kebijakan Privasi (Mode Demo)',
            'Tidak ada kata sandi, SMS OTP, atau pelacakan GPS perangkat yang dikirim atau disimpan ke server eksternal pada mode demo.',
          ),
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 44),
            padding: const EdgeInsets.symmetric(horizontal: 6),
          ),
          child: const Text('Kebijakan Privasi'),
        ),
      ],
    );
  }
}

class _StepTabButton extends StatelessWidget {
  const _StepTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.navyPrimary : Colors.transparent,
      borderRadius: AppRadius.pillBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pillBorder,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelMd.copyWith(
              color: selected ? AppColors.onPrimary : AppColors.charcoalMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthInlineError extends StatelessWidget {
  const _AuthInlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.errorBg,
          borderRadius: AppRadius.inputBorder,
          border: Border.all(color: AppColors.error),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.error_outline,
              size: 18,
              color: AppColors.onErrorBg,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.onErrorBg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthNoticeCard extends StatelessWidget {
  const _AuthNoticeCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.infoBg,
        borderRadius: AppRadius.inputBorder,
        border: Border.all(color: AppColors.info),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 18,
            color: AppColors.info,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.info,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
