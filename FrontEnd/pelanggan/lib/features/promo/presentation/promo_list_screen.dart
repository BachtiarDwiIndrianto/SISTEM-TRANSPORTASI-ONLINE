import 'package:flutter/material.dart';

import '../../../core/router/customer_routes.dart';
import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../common/flow_screen_shell.dart';
import '../models/customer_promo.dart';

class PromoListScreen extends StatefulWidget {
  const PromoListScreen({super.key});

  @override
  State<PromoListScreen> createState() => _PromoListScreenState();
}

class _PromoListScreenState extends State<PromoListScreen> {
  late Future<List<CustomerPromo>> _promos;

  @override
  void initState() {
    super.initState();
    _promos = ApiService.instance.promos.listPromos();
  }

  void _reload() {
    setState(() => _promos = ApiService.instance.promos.listPromos());
  }

  String _rupiah(int amount) {
    final digits = amount.toString();
    final result = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) result.write('.');
      result.write(digits[i]);
    }
    return 'Rp$result';
  }

  String _date(DateTime? value) => value == null
      ? 'Tanpa batas tanggal'
      : MaterialLocalizations.of(context).formatMediumDate(value.toLocal());

  String _serviceName(String code) => switch (code) {
    'OJEK' => 'Ojek',
    'MOBIL' => 'Mobil',
    'FOOD' => 'Makanan',
    'DELIVERY' => 'Kirim Barang',
    _ => code,
  };

  Widget _promoCard(CustomerPromo promo) {
    final discount = promo.discountType == 'PERCENT'
        ? '${promo.discountValue}% hingga Rp20.000'
        : _rupiah(promo.discountValue);
    final services = promo.serviceCodes.map(_serviceName).join(', ');
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.local_offer_outlined,
                color: AppColors.navyPrimary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(promo.title, style: AppTypography.titleMd)),
              Text(promo.code, style: AppTypography.headlineSm),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            discount,
            style: AppTypography.titleSm.copyWith(color: AppColors.navyPrimary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(promo.terms, style: AppTypography.bodyMd),
          const SizedBox(height: AppSpacing.sm),
          Text('Minimum ${_rupiah(promo.minimumOrder)}'),
          Text('Berlaku untuk $services'),
          Text('Berakhir ${_date(promo.endsAt)}'),
          Text(
            promo.remainingUses == null
                ? 'Kuota global tanpa batas'
                : 'Sisa kuota ${promo.remainingUses} kali',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FlowScreenShell(
      spec: CustomerRoutes.inventory[23],
      headline: 'Promo',
      subtitle: 'Promo aktif dari server. Kode diperiksa kembali saat estimasi pesanan dibuat.',
      actions: [
        IconButton(
          tooltip: 'Muat ulang Promo',
          onPressed: _reload,
          icon: const Icon(Icons.refresh),
        ),
      ],
      child: FutureBuilder<List<CustomerPromo>>(
        future: _promos,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: CircularProgressIndicator(),
              ),
            );
          }
          if (snapshot.hasError) {
            return ErrorStateView(
              title: 'Promo belum dapat dimuat',
              message: snapshot.error.toString().replaceFirst(
                'Exception: ',
                '',
              ),
              onRetry: _reload,
            );
          }
          final promos = snapshot.data ?? const <CustomerPromo>[];
          if (promos.isEmpty) {
            return const EmptyStateView(
              title: 'Belum ada Promo aktif',
              description: 'Promo yang sesuai akan muncul di sini setelah Admin mengaktifkannya.',
              icon: Icons.local_offer_outlined,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final promo in promos) ...[
                _promoCard(promo),
                const SizedBox(height: AppSpacing.md),
              ],
              const FlowNoticeCard(
                icon: Icons.info_outline,
                title: 'Pengecekan di checkout',
                message: 'Syarat, kuota, dan nominal dihitung kembali oleh server. Promo tidak ditumpuk.',
                tone: StatusTone.info,
              ),
            ],
          );
        },
      ),
    );
  }
}
