import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';
import '../../../core/services/api_service.dart';
import '../../../core/state/customer_session_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_surfaces.dart';

bool customerCanRate(BuildContext context) =>
    CustomerSessionScope.maybeOf(context)?.isAuthenticated == true;

class CustomerOrderRatingCard extends StatefulWidget {
  const CustomerOrderRatingCard({super.key, required this.orderId});

  final String orderId;

  @override
  State<CustomerOrderRatingCard> createState() =>
      _CustomerOrderRatingCardState();
}

class _CustomerOrderRatingCardState extends State<CustomerOrderRatingCard> {
  bool _loading = true;
  bool _saving = false;
  int? _rating;
  int? _selected;
  DateTime? _editableUntil;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final response = await ApiService.instance.orders.getRating(
        widget.orderId,
      );
      if (!mounted) return;
      final value = int.tryParse(response['rating']?.toString() ?? '');
      setState(() {
        _rating = value;
        _selected = value;
        _editableUntil = DateTime.tryParse(
          response['editableUntil']?.toString() ?? '',
        )?.toLocal();
        _loading = false;
        _error = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Rating belum dapat dimuat. Coba lagi.';
      });
    }
  }

  Future<void> _save() async {
    final value = _selected;
    if (value == null || _saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final response = await ApiService.instance.orders.submitRating(
        orderId: widget.orderId,
        rating: value,
      );
      if (!mounted) return;
      setState(() {
        _rating = int.tryParse(response['rating']?.toString() ?? '$value');
        _editableUntil = DateTime.tryParse(
          response['editableUntil']?.toString() ?? '',
        )?.toLocal();
        _saving = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Rating belum tersimpan. Coba lagi.';
      });
    }
  }

  String _untilText(DateTime value) {
    final local = value.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year}, $hour.$minute';
  }

  @override
  Widget build(BuildContext context) {
    final canEdit =
        _editableUntil == null || DateTime.now().isBefore(_editableUntil!);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.star_outline, color: AppColors.navyPrimary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  _rating == null ? 'Nilai perjalanan' : 'Rating Anda',
                  style: AppTypography.titleMd,
                ),
              ),
              if (_rating != null)
                Text('$_rating/5', style: AppTypography.titleSm),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            _rating == null
                ? 'Bagaimana pengalaman Anda bersama Driver?'
                : 'Anda dapat mengubah rating sampai ${_editableUntil == null ? '24 jam setelah selesai' : _untilText(_editableUntil!)}.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.charcoalMuted,
            ),
          ),
          if (_loading) ...[
            const SizedBox(height: AppSpacing.md),
            const LinearProgressIndicator(),
          ] else if (_error != null && _rating == null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              _error!,
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: AppTextButton(label: 'Coba lagi', onPressed: _load),
            ),
          ] else if (canEdit) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var score = 1; score <= 5; score++)
                  IconButton(
                    tooltip: '$score dari 5',
                    onPressed: _saving
                        ? null
                        : () => setState(() => _selected = score),
                    icon: Icon(
                      score <= (_selected ?? 0)
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 34,
                      color: score <= (_selected ?? 0)
                          ? AppColors.accent
                          : AppColors.charcoalMuted,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            AppPrimaryButton(
              label: _saving
                  ? 'Menyimpan...'
                  : _rating == null
                  ? 'Kirim rating'
                  : 'Simpan perubahan',
              icon: Icons.check,
              onPressed: _selected == null || _saving ? null : _save,
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall.copyWith(color: AppColors.error),
              ),
            ],
          ] else ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Masa perubahan rating sudah berakhir.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.charcoalMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
