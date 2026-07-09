import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:get_slip_mobile_application/core/constants/app_colors.dart';
import 'package:get_slip_mobile_application/core/constants/app_strings.dart';
import 'package:get_slip_mobile_application/core/utils/date_formatters.dart';
import 'package:get_slip_mobile_application/models/models.dart';
import 'package:get_slip_mobile_application/providers/app_provider.dart';
import 'package:get_slip_mobile_application/screens/shell/main_shell.dart';
import 'package:get_slip_mobile_application/widgets/receipt_list_tile.dart';

class MyReceiptsScreen extends StatefulWidget {
  const MyReceiptsScreen({super.key});

  @override
  State<MyReceiptsScreen> createState() => _MyReceiptsScreenState();
}

class _MyReceiptsScreenState extends State<MyReceiptsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, app, _) {
        return ShellScaffold(
          title: AppStrings.myReceipts,
          body: Column(
            children: [
              TabBar(
                controller: _tabController,
                labelColor: AppColors.primaryPurple,
                unselectedLabelColor: AppColors.textMuted,
                indicatorColor: AppColors.primaryPurple,
                tabs: const [
                  Tab(text: AppStrings.all),
                  Tab(text: AppStrings.pending),
                  Tab(text: AppStrings.processed),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _ReceiptList(receipts: app.receipts),
                    _ReceiptList(
                      receipts: app.receiptsByStatus(ReceiptStatus.pending),
                    ),
                    _ReceiptList(
                      receipts: app.receiptsByStatus(ReceiptStatus.processed),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ReceiptList extends StatelessWidget {
  const _ReceiptList({required this.receipts});

  final List<Receipt> receipts;

  @override
  Widget build(BuildContext context) {
    if (receipts.isEmpty) {
      return const Center(
        child: Text(
          'No receipts in this category',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    final grouped = <String, List<Receipt>>{};
    for (final receipt in receipts) {
      final key = DateFormatters.monthYear(receipt.date);
      grouped.putIfAbsent(key, () => []).add(receipt);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: grouped.length,
      itemBuilder: (context, index) {
        final month = grouped.keys.elementAt(index);
        final monthReceipts = grouped[month]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8, top: 8),
              child: Text(
                month,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: monthReceipts
                    .map(
                      (receipt) => ReceiptListTile(
                        storeName: receipt.storeName,
                        dateLabel: DateFormatters.shortDate(receipt.date),
                        pointsLabel: receipt.status == ReceiptStatus.processed
                            ? '+ ${DateFormatters.points(receipt.pointsEarned)} pts'
                            : 'Pending',
                        amountLabel: '\$${receipt.total.toStringAsFixed(2)}',
                        showPoints: receipt.status == ReceiptStatus.processed,
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }
}
