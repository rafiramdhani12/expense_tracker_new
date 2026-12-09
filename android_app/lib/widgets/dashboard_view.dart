import 'package:android_app/helper/rupiah_format.dart';
import 'package:android_app/pages/expense_detail_page.dart';
import 'package:android_app/providers/auth_provider.dart';
import 'package:android_app/providers/category_provider.dart';
import 'package:android_app/providers/expense_provider.dart';
import 'package:android_app/providers/wallet_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().user?.id;
      if (userId != null) {
        context.read<ExpenseProvider>().fetchTransactions(userId);
        context.read<WalletProvider>().fetchWallets(userId);
        context.read<CategoryProvider>().fetchCategories(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final walletProvider = context.watch<WalletProvider>();
    final expenseProvider = context.watch<ExpenseProvider>();

    final int totalExpense = expenseProvider.transactions.fold(
      0,
      (sum, tx) => sum + tx.nominal,
    );

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Card Total Pengeluaran
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.redAccent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Pengeluaran',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Text(
                  RupiahFormat.convertToIdr(totalExpense, 0),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 2. Header Transactions
          const Text(
            'Recent Transactions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // 3. List Transaksi dari Database
          Expanded(
            child: expenseProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : expenseProvider.transactions.isEmpty
                    ? const Center(child: Text('Belum ada riwayat transaksi.'))
                    : ListView.builder(
                        itemCount: expenseProvider.transactions.length,
                        itemBuilder: (context, index) {
                          final tx = expenseProvider.transactions[index];

                          final walletName = walletProvider.wallets
                                  .where((w) => w.id == tx.walletId)
                                  .map((w) => w.name)
                                  .firstOrNull ??
                              'Dompet';

                          final String subtitleText = tx.subtitle.isNotEmpty
                              ? '${tx.subtitle} • $walletName'
                              : walletName;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 8.0),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ExpenseDetailPage(expense: tx),
                                  ),
                                );
                              },
                              leading: CircleAvatar(
                                backgroundColor: Colors.red.shade50,
                                child: const Icon(
                                  Icons.arrow_upward,
                                  color: Colors.red,
                                ),
                              ),
                              title: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      tx.title.isNotEmpty
                                          ? tx.title
                                          : 'Pengeluaran',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  if (tx.image.isNotEmpty) ...[
                                    const SizedBox(width: 6),
                                    Icon(
                                      Icons.image_outlined,
                                      size: 16,
                                      color: Colors.grey.shade600,
                                    ),
                                  ],
                                ],
                              ),
                              subtitle: Text(
                                subtitleText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Text(
                                RupiahFormat.convertToIdr(tx.nominal, 0),
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}