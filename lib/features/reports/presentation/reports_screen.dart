import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:intl/intl.dart';

import 'package:sygma_invoice_app/core/theme/app_pallete.dart';
import 'package:sygma_invoice_app/features/invoice/presentation/enhanced_invoices_screen.dart';
import 'package:sygma_invoice_app/features/clients/presentation/clients_list_screen.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoicesAsync = ref.watch(invoicesProvider);
    final clientsAsync = ref.watch(clientsProvider);
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Rapports & Analyses'),
        elevation: 0,
        backgroundColor: AppPallete.navyPrimary,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {
              // TODO: Export reports
            },
            tooltip: 'Exporter',
          ),
        ],
      ),
      body: invoicesAsync.when(
        data: (invoices) {
          // Calculate statistics
          final totalRevenue = invoices.fold<double>(
            0,
            (sum, inv) => sum + (inv.status == 'paid' ? inv.totalAmount : 0),
          );
          final outstanding = invoices.fold<double>(
            0,
            (sum, inv) => sum + (inv.status == 'sent' ? inv.totalAmount : 0),
          );
          final paidCount = invoices.where((i) => i.status == 'paid').length;
          final overdueCount = invoices.where((inv) {
            if (inv.status != 'paid' && inv.dueDate != null) {
              return inv.dueDate!.isBefore(DateTime.now());
            }
            return false;
          }).length;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary Cards
                const Text(
                  'Vue d\'ensemble',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    _StatCard(
                      title: 'Revenu Total',
                      value: currencyFormat.format(totalRevenue),
                      icon: Icons.trending_up,
                      color: Colors.green,
                    ),
                    _StatCard(
                      title: 'En Attente',
                      value: currencyFormat.format(outstanding),
                      icon: Icons.hourglass_empty,
                      color: Colors.orange,
                    ),
                    _StatCard(
                      title: 'Factures Payées',
                      value: '$paidCount',
                      icon: Icons.check_circle,
                      color: Colors.blue,
                    ),
                    _StatCard(
                      title: 'En Retard',
                      value: '$overdueCount',
                      icon: Icons.warning,
                      color: Colors.red,
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Reports List
                const Text(
                  'Rapports Disponibles',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                _ReportCard(
                  icon: Icons.bar_chart,
                  title: 'Rapport de Revenus',
                  description: 'Analyse détaillée des revenus par période',
                  color: Colors.green,
                  onTap: () {},
                ),
                _ReportCard(
                  icon: Icons.people,
                  title: 'Rapport Clients',
                  description: 'Statistiques et activité des clients',
                  color: Colors.purple,
                  onTap: () {},
                ),
                _ReportCard(
                  icon: Icons.receipt,
                  title: 'Rapport de Facturation',
                  description: 'Détails de toutes les factures émises',
                  color: Colors.blue,
                  onTap: () {},
                ),
                _ReportCard(
                  icon: Icons.percent,
                  title: 'Rapport TVA',
                  description: 'Résumé de la TVA collectée et déductible',
                  color: Colors.orange,
                  onTap: () {},
                ),
                _ReportCard(
                  icon: Icons.calendar_month,
                  title: 'Rapport Mensuel',
                  description: 'Synthèse mensuelle de l\'activité',
                  color: Colors.teal,
                  onTap: () {},
                ),
                _ReportCard(
                  icon: Icons.trending_down,
                  title: 'Créances Âgées',
                  description: 'Analyse des factures impayées par ancienneté',
                  color: Colors.red,
                  onTap: () {},
                ),

                const SizedBox(height: 32),

                // Quick Stats
                const Text(
                  'Statistiques Rapides',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _QuickStat(
                          label: 'Facture Moyenne',
                          value: currencyFormat.format(
                            invoices.isEmpty ? 0 : totalRevenue / paidCount,
                          ),
                        ),
                        const Divider(),
                        _QuickStat(
                          label: 'Taux de Paiement',
                          value:
                              '${invoices.isEmpty ? 0 : (paidCount / invoices.length * 100).toStringAsFixed(1)}%',
                        ),
                        const Divider(),
                        clientsAsync.when(
                          data: (clients) => _QuickStat(
                            label: 'Revenu par Client',
                            value: currencyFormat.format(
                              clients.isEmpty
                                  ? 0
                                  : totalRevenue / clients.length,
                            ),
                          ),
                          loading: () => const CircularProgressIndicator(),
                          error: (_, __) => const SizedBox(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erreur: $error')),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 32),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback onTap;

  const _ReportCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickStat extends StatelessWidget {
  final String label;
  final String value;

  const _QuickStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[700], fontSize: 15)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
