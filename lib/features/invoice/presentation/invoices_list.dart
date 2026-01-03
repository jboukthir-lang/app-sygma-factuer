import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sygma_invoice_app/core/l10n/localization_extension.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sygma_invoice_app/features/invoice/models/invoice.dart';
import 'package:sygma_invoice_app/repositories/invoice_repository.dart';
import 'package:intl/intl.dart';
import 'package:sygma_invoice_app/features/invoice/presentation/invoice_view_screen.dart';

final invoiceRepositoryProvider = Provider((ref) {
  return InvoiceRepository(Supabase.instance.client);
});

final invoicesProvider = FutureProvider<List<Invoice>>((ref) async {
  final repo = ref.watch(invoiceRepositoryProvider);
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];
  return repo.getInvoices(user.id);
});

// Search and filter state
final searchQueryProvider = StateProvider<String>((ref) => '');
final statusFilterProvider = StateProvider<String?>((ref) => null);

// Filtered invoices provider
final filteredInvoicesProvider = Provider<AsyncValue<List<Invoice>>>((ref) {
  final invoicesAsync = ref.watch(invoicesProvider);
  final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
  final statusFilter = ref.watch(statusFilterProvider);

  return invoicesAsync.whenData((invoices) {
    var filtered = invoices;

    // Apply search filter
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((invoice) {
        return invoice.invoiceNumber.toLowerCase().contains(searchQuery) ||
            invoice.totalAmount.toString().contains(searchQuery);
      }).toList();
    }

    // Apply status filter
    if (statusFilter != null && statusFilter.isNotEmpty) {
      filtered = filtered
          .where((invoice) => invoice.status == statusFilter)
          .toList();
    }

    return filtered;
  });
});

class InvoicesListScreen extends ConsumerWidget {
  const InvoicesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredInvoicesAsync = ref.watch(filteredInvoicesProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    final statusFilter = ref.watch(statusFilterProvider);
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.loc.invoicesTitle),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(120),
          child: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: TextField(
                  onChanged: (value) =>
                      ref.read(searchQueryProvider.notifier).state = value,
                  decoration: InputDecoration(
                    hintText: 'Rechercher une facture...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () =>
                                ref.read(searchQueryProvider.notifier).state =
                                    '',
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              // Status Filters
              SizedBox(
                height: 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _buildFilterChip(
                      context,
                      ref,
                      'Tous',
                      null,
                      statusFilter,
                      theme,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      context,
                      ref,
                      'Payée',
                      'paid',
                      statusFilter,
                      theme,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      context,
                      ref,
                      'En attente',
                      'pending',
                      statusFilter,
                      theme,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      context,
                      ref,
                      'En retard',
                      'overdue',
                      statusFilter,
                      theme,
                      color: Colors.red,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      context,
                      ref,
                      'Brouillon',
                      'draft',
                      statusFilter,
                      theme,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/invoices/create'),
        label: Text(context.loc.newInvoice),
        icon: const Icon(Icons.add),
      ),
      body: filteredInvoicesAsync.when(
        data: (invoices) {
          if (invoices.isEmpty) {
            return _buildEmptyState(context, searchQuery.isNotEmpty);
          }
          return Column(
            children: [
              // Statistics Summary
              _buildStatisticsSummary(invoices, currencyFormat, theme),
              // Invoice List
              Expanded(
                child: ListView.builder(
                  itemCount: invoices.length,
                  padding: const EdgeInsets.all(16),
                  itemBuilder: (context, index) {
                    final invoice = invoices[index];
                    return _buildInvoiceCard(
                      context,
                      ref,
                      invoice,
                      currencyFormat,
                      theme,
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) =>
            Center(child: Text('${context.loc.error}: $err')),
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    WidgetRef ref,
    String label,
    String? value,
    String? currentFilter,
    ThemeData theme, {
    Color? color,
  }) {
    final isSelected = currentFilter == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        ref.read(statusFilterProvider.notifier).state = selected ? value : null;
      },
      backgroundColor: Colors.white,
      selectedColor:
          color?.withOpacity(0.2) ?? theme.colorScheme.primary.withOpacity(0.2),
      checkmarkColor: color ?? theme.colorScheme.primary,
      labelStyle: TextStyle(
        color: isSelected
            ? (color ?? theme.colorScheme.primary)
            : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildStatisticsSummary(
    List<Invoice> invoices,
    NumberFormat currencyFormat,
    ThemeData theme,
  ) {
    final totalRevenue = invoices
        .where((inv) => inv.status == 'paid')
        .fold(0.0, (sum, inv) => sum + inv.totalAmount);
    final pendingAmount = invoices
        .where((inv) => inv.status == 'pending')
        .fold(0.0, (sum, inv) => sum + inv.totalAmount);
    final overdueCount = invoices
        .where((inv) => inv.status == 'overdue')
        .length;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'Revenus',
              currencyFormat.format(totalRevenue),
              Icons.euro,
              Colors.green,
              theme,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'En attente',
              currencyFormat.format(pendingAmount),
              Icons.pending_actions,
              Colors.orange,
              theme,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'En retard',
              overdueCount.toString(),
              Icons.warning,
              Colors.red,
              theme,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
    ThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceCard(
    BuildContext context,
    WidgetRef ref,
    Invoice invoice,
    NumberFormat currencyFormat,
    ThemeData theme,
  ) {
    final dateFormat = DateFormat.yMMMd('fr_FR');
    final statusColor = _getStatusColor(invoice.status);
    final statusText = _getStatusText(invoice.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => InvoiceViewScreen(invoice: invoice),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          invoice.invoiceNumber,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dateFormat.format(invoice.issueDate),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor.withOpacity(0.3)),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Échéance: ${invoice.dueDate != null ? dateFormat.format(invoice.dueDate!) : "N/A"}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        currencyFormat.format(invoice.totalAmount),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, size: 20),
                        padding: EdgeInsets.zero,
                        onSelected: (value) async {
                          if (value == 'delete') {
                            await _deleteInvoice(context, ref, invoice);
                          } else {
                            await _updateInvoiceStatus(
                              context,
                              ref,
                              invoice,
                              value,
                            );
                          }
                        },
                        itemBuilder: (context) => [
                          if (invoice.status != 'paid')
                            const PopupMenuItem(
                              value: 'paid',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text('Marquer comme Payée'),
                                ],
                              ),
                            ),
                          if (invoice.status != 'sent')
                            const PopupMenuItem(
                              value: 'sent',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.send,
                                    color: Colors.blue,
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text('Marquer comme Envoyée'),
                                ],
                              ),
                            ),
                          if (invoice.status != 'draft')
                            const PopupMenuItem(
                              value: 'draft',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.edit_document,
                                    color: Colors.grey,
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text('Mettre en Brouillon'),
                                ],
                              ),
                            ),
                          const PopupMenuDivider(),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete, color: Colors.red, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Supprimer',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _updateInvoiceStatus(
    BuildContext context,
    WidgetRef ref,
    Invoice invoice,
    String newStatus,
  ) async {
    try {
      final updatedInvoice = invoice.copyWith(status: newStatus);
      await ref.read(invoiceRepositoryProvider).updateInvoice(updatedInvoice);
      ref.invalidate(invoicesProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Statut mis à jour: ${_getStatusText(newStatus)}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
    }
  }

  Future<void> _deleteInvoice(
    BuildContext context,
    WidgetRef ref,
    Invoice invoice,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la facture ?'),
        content: Text(
          'Voulez-vous vraiment supprimer la facture ${invoice.invoiceNumber} ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ref.read(invoiceRepositoryProvider).deleteInvoice(invoice.id);
        ref.invalidate(invoicesProvider);
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Facture supprimée')));
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
        }
      }
    }
  }

  Widget _buildEmptyState(BuildContext context, bool isSearching) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSearching ? Icons.search_off : Icons.receipt_long,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            isSearching
                ? 'Aucune facture trouvée'
                : context.loc.noRecentActivity,
            style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
          ),
          if (!isSearching) ...[
            const SizedBox(height: 8),
            Text(
              'Créez votre première facture',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
          ],
        ],
      ),
    );
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'paid':
        return 'Payée';
      case 'pending':
        return 'En attente';
      case 'overdue':
        return 'En retard';
      case 'draft':
        return 'Brouillon';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'paid':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'overdue':
        return Colors.red;
      case 'draft':
        return Colors.grey;
      default:
        return Colors.black;
    }
  }
}
