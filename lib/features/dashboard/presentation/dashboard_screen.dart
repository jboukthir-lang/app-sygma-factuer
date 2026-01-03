import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sygma_invoice_app/core/theme/app_pallete.dart';
import 'package:sygma_invoice_app/features/invoice/models/invoice.dart';
import 'package:sygma_invoice_app/features/clients/models/client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

// Repositories
import 'package:sygma_invoice_app/repositories/client_repository.dart';
import 'package:sygma_invoice_app/features/invoice/presentation/invoices_list.dart';

// Providers
final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return DashboardStats.empty();

  // Watch invoicesProvider to sync with it
  final invoices = await ref.watch(invoicesProvider.future);

  // Clients are still fetched separately (could be optimized later)
  final clientRepo = ClientRepository(Supabase.instance.client);
  final clients = await clientRepo.getClients(user.id);

  final totalRevenue = invoices
      .where((inv) => inv.status == 'paid')
      .fold(0.0, (sum, inv) => sum + inv.totalAmount);

  // Consider 'draft', 'sent', and 'pending' as pending amount
  final pendingAmount = invoices
      .where((inv) => ['sent', 'draft', 'pending'].contains(inv.status))
      .fold(0.0, (sum, inv) => sum + inv.totalAmount);

  final overdueCount = invoices.where((inv) => inv.status == 'overdue').length;

  return DashboardStats(
    totalRevenue: totalRevenue,
    pendingAmount: pendingAmount,
    totalClients: clients.length,
    overdueInvoices: overdueCount,
    recentInvoices: invoices.take(5).toList(),
  );
});

final userProfileProvider = FutureProvider((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return null;
  final response = await Supabase.instance.client
      .from('company_profiles')
      .select('company_name, logo_url')
      .eq('user_id', user.id)
      .maybeSingle();
  return response;
});

class DashboardStats {
  final double totalRevenue;
  final double pendingAmount;
  final int totalClients;
  final int overdueInvoices;
  final List<Invoice> recentInvoices;

  DashboardStats({
    required this.totalRevenue,
    required this.pendingAmount,
    required this.totalClients,
    required this.overdueInvoices,
    required this.recentInvoices,
  });

  factory DashboardStats.empty() {
    return DashboardStats(
      totalRevenue: 0,
      pendingAmount: 0,
      totalClients: 0,
      overdueInvoices: 0,
      recentInvoices: [],
    );
  }
}

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final profileAsync = ref.watch(userProfileProvider);
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Slate 50
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(dashboardStatsProvider),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar(
              floating: true,
              pinned: true,
              backgroundColor: Colors.white,
              elevation: 0,
              toolbarHeight: 80,
              title: Row(
                children: [
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: AppPallete.navyPrimary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.dashboard_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tableau de bord',
                        style: TextStyle(
                          color: AppPallete.navyPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                      profileAsync.when(
                        data: (data) => Text(
                          data != null
                              ? data['company_name']
                              : 'Mon Entreprise',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        loading: () => const SizedBox(),
                        error: (_, __) => const SizedBox(),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                Container(
                  margin: const EdgeInsets.only(right: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.notifications_none_rounded,
                      color: Colors.grey.shade700,
                    ),
                    onPressed: () => context.push('/notifications'),
                  ),
                ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(color: Colors.grey.shade200, height: 1),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Overview Section
                    _buildSectionTitle('Aperçu Financier'),
                    const SizedBox(height: 16),
                    statsAsync.when(
                      data: (stats) => Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              title: 'Chiffre d\'affaires',
                              value: currencyFormat.format(stats.totalRevenue),
                              trend: '+12% ce mois',
                              isPositiveTrend: true,
                              icon: Icons.account_balance_wallet_outlined,
                              color: const Color(0xFF10B981), // Emerald
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildMetricCard(
                              title: 'En attente',
                              value: currencyFormat.format(stats.pendingAmount),
                              trend: '${stats.overdueInvoices} en retard',
                              isPositiveTrend: stats.overdueInvoices == 0,
                              icon: Icons.hourglass_empty_rounded,
                              color: const Color(0xFFF59E0B), // Amber
                            ),
                          ),
                        ],
                      ),
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Text('Erreur: $e'),
                    ),

                    const SizedBox(height: 32),

                    // Quick Actions
                    _buildSectionTitle('Actions Rapides'),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionBtn(
                            context,
                            'Facture',
                            Icons.add_circle_outline,
                            AppPallete.navyPrimary,
                            () => context.push('/invoices/create'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildActionBtn(
                            context,
                            'Devis',
                            Icons.post_add,
                            Colors.orange.shade700,
                            () => context.push('/quotes/create'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildActionBtn(
                            context,
                            'Client',
                            Icons.person_add_outlined,
                            Colors.blue.shade600,
                            () => context.push('/clients/create'),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Recent Activity
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildSectionTitle('Factures Récentes'),
                        TextButton(
                          onPressed: () => context.go('/invoices'),
                          child: const Text('Voir tout'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    statsAsync.when(
                      data: (stats) => _buildRecentInvoicesList(
                        stats.recentInvoices,
                        currencyFormat,
                      ),
                      loading: () => const SizedBox(),
                      error: (_, __) => const SizedBox(),
                    ),
                    const SizedBox(height: 80), // Bottom padding
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xFF0F172A), // Slate 900
        letterSpacing: -0.5,
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String trend,
    required bool isPositiveTrend,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 20),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isPositiveTrend
                  ? const Color(0xFFECFDF5)
                  : const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              trend,
              style: TextStyle(
                color: isPositiveTrend
                    ? const Color(0xFF059669)
                    : const Color(0xFFDC2626),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 12),
            Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade800,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentInvoicesList(
    List<Invoice> invoices,
    NumberFormat currencyFormat,
  ) {
    if (invoices.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 48,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              'Aucune facture récente',
              style: TextStyle(color: Colors.grey.shade400),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: invoices.length,
        separatorBuilder: (context, index) => Divider(
          height: 1,
          color: Colors.grey.shade100,
          indent: 20,
          endIndent: 20,
        ),
        itemBuilder: (context, index) {
          final invoice = invoices[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 8,
            ),
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Center(
                child: Text(
                  '#',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            title: Text(
              invoice.invoiceNumber,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            subtitle: Text(
              DateFormat('dd MMM yyyy', 'fr_FR').format(invoice.issueDate),
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  currencyFormat.format(invoice.totalAmount),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                _buildStatusBadge(invoice.status),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String text;

    switch (status.toLowerCase()) {
      case 'paid':
        color = const Color(0xFF10B981);
        text = 'Payée';
        break;
      case 'sent':
        color = const Color(0xFF3B82F6);
        text = 'Envoyée';
        break;
      case 'overdue':
        color = const Color(0xFFEF4444);
        text = 'En retard';
        break;
      default:
        color = const Color(0xFF64748B);
        text = 'Brouillon';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
