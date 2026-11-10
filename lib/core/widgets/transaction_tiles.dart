import 'package:flutter/material.dart';

import '../../data/app_database.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';

/// Ikon bundar untuk kategori / akun.
class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({
    super.key,
    required this.icon,
    required this.colorIndex,
    this.size = 40,
    this.foreground,
  });

  final String icon;
  final int colorIndex;
  final double size;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final Color color = AppColors.colorAt(colorIndex);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
      child: Icon(
        _iconFor(icon),
        size: size * 0.5,
        color: foreground ?? color,
      ),
    );
  }

  static IconData _iconFor(String key) {
    const Map<String, IconData> map = <String, IconData>{
      'restaurant': Icons.restaurant_rounded,
      'local_cafe': Icons.local_cafe_rounded,
      'cookie': Icons.cookie_rounded,
      'groups': Icons.groups_rounded,
      'directions_bus': Icons.directions_bus_rounded,
      'motorcycle': Icons.motorcycle_rounded,
      'two_wheeler': Icons.two_wheeler_rounded,
      'local_gas_station': Icons.local_gas_station_rounded,
      'menu_book': Icons.menu_book_rounded,
      'copy_all': Icons.copy_all_rounded,
      'print': Icons.print_rounded,
      'school': Icons.school_rounded,
      'apps': Icons.apps_rounded,
      'wifi': Icons.wifi_rounded,
      'phone_iphone': Icons.phone_iphone_rounded,
      'subscriptions': Icons.subscriptions_rounded,
      'movie': Icons.movie_rounded,
      'shopping_bag': Icons.shopping_bag_rounded,
      'palette': Icons.palette_rounded,
      'home': Icons.home_rounded,
      'bolt': Icons.bolt_rounded,
      'water_drop': Icons.water_drop_rounded,
      'redeem': Icons.redeem_rounded,
      'warning': Icons.warning_amber_rounded,
      'category': Icons.category_rounded,
      'payments': Icons.payments_rounded,
      'laptop': Icons.laptop_mac_rounded,
      'work': Icons.work_rounded,
      'storefront': Icons.storefront_rounded,
      'add_circle': Icons.add_circle_rounded,
      'savings': Icons.savings_rounded,
      'account_balance': Icons.account_balance_rounded,
      'account_balance_wallet': Icons.account_balance_wallet_rounded,
      'wallet': Icons.wallet_rounded,
      'crop_square': Icons.crop_square_rounded,
    };
    return map[key] ?? Icons.category_rounded;
  }
}

/// Warna berdasarkan jenis transaksi.
Color txColor(BuildContext context, TxType type) =>
    type == TxType.income ? AppColors.income : AppColors.expense;

/// Baris transaksi untuk daftar riwayat & dashboard.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    required this.category,
    this.accountName,
    this.onTap,
    this.showDate = true,
  });

  final Transaction transaction;
  final Category? category;
  final String? accountName;
  final VoidCallback? onTap;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final bool isIncome = transaction.type == TxType.income.value;
    final Category? cat = category;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: CategoryAvatar(
        icon: cat?.icon ?? 'category',
        colorIndex: cat?.colorIndex ?? 6,
      ),
      title: Text(
        cat?.name ?? 'Tanpa kategori',
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 15,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        <String>[
          if (transaction.description != null &&
              transaction.description!.isNotEmpty)
            transaction.description!,
          ?accountName,
          if (showDate)
            '${transaction.transactionDate.day}/${transaction.transactionDate.month}/${transaction.transactionDate.year}',
        ].join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12.5, color: AppColors.textTertiary),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${isIncome ? '+' : '-'}Rp${Format.number(transaction.amount)}',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isIncome ? AppColors.income : AppColors.expense,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            isIncome ? 'Masuk' : 'Keluar',
            style: const TextStyle(
                fontSize: 11, color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }

}
