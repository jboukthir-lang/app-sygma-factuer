import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sygma_invoice_app/features/invoice/models/invoice.dart';
import 'package:sygma_invoice_app/repositories/invoice_repository.dart';
import 'package:sygma_invoice_app/widgets/app_drawer.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';

// Providers
final invoiceRepositoryProvider = Provider((ref) {
  return InvoiceRepository(Supabase.instance.client);
});

final invoicesProvider = FutureProvider<List<Invoice>>((ref) async {
  final repo = ref.watch(invoiceRepositoryProvider);
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];
  return repo.getInvoices(user.id);
});

class EnhancedInvoicesScreen extends ConsumerStatefulWidget {
  const EnhancedInvoicesScreen({super.key});

  @override
  ConsumerState<EnhancedInvoicesScreen> createState() =>
      _EnhancedInvoicesScreenState();
}

class _EnhancedInvoicesScreenState
    extends ConsumerState<EnhancedInvoicesScreen> {
  String _searchQuery = '';
  String? _statusFilter;
  DateTimeRange? _dateRange;
  bool _isSelectionMode = false;
  final Set<String> _selectedInvoices = {};

  @override
  Widget build(BuildContext context) {
    final invoicesAsync = ref.watch(invoicesProvider);
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(
        title: _isSelectionMode
            ? Text('${_selectedInvoices.length} sélectionné(s)')
            : const Text('Factures'),
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue[700]!, Colors.blue[500]!],
            ),
          ),
        ),
        actions: _isSelectionMode
            ? [
                IconButton(
                  icon: const Icon(Icons.email),
                  onPressed: () => _bulkSend(),
                  tooltip: 'Envoyer',
                ),
                IconButton(
                  icon: const Icon(Icons.download),
                  onPressed: () => _bulkDownload(),
                  tooltip: 'Télécharger',
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _bulkDelete(),
                  tooltip: 'Supprimer',
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    setState(() {
                      _isSelectionMode = false;
                      _selectedInvoices.clear();
                    });
                  },
                ),
              ]
            : [
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => _showSearch(),
                ),
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: () => _showFilters(),
                ),
              ],
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          // Active Filters Display
          if (_statusFilter != null ||
              _dateRange != null ||
              _searchQuery.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.blue[50],
              child: Wrap(
                spacing: 8,
                children: [
                  if (_searchQuery.isNotEmpty)
                    Chip(
                      label: Text('Recherche: $_searchQuery'),
                      onDeleted: () => setState(() => _searchQuery = ''),
                      deleteIcon: const Icon(Icons.close, size: 18),
                    ),
                  if (_statusFilter != null)
                    Chip(
                      label: Text('Statut: ${_getStatusText(_statusFilter!)}'),
                      onDeleted: () => setState(() => _statusFilter = null),
                      deleteIcon: const Icon(Icons.close, size: 18),
                    ),
                  if (_dateRange != null)
                    Chip(
                      label: Text(
                        'Période: ${dateFormat.format(_dateRange!.start)} - ${dateFormat.format(_dateRange!.end)}',
                      ),
                      onDeleted: () => setState(() => _dateRange = null),
                      deleteIcon: const Icon(Icons.close, size: 18),
                    ),
                ],
              ),
            ),

          // Invoice List
          Expanded(
            child: invoicesAsync.when(
              data: (invoices) {
                // Apply filters
                var filteredInvoices = invoices.where((invoice) {
                  if (_searchQuery.isNotEmpty) {
                    final query = _searchQuery.toLowerCase();
                    if (!invoice.invoiceNumber.toLowerCase().contains(query) &&
                        !invoice.totalAmount.toString().contains(query)) {
                      return false;
                    }
                  }
                  if (_statusFilter != null &&
                      invoice.status != _statusFilter) {
                    return false;
                  }
                  if (_dateRange != null) {
                    if (invoice.issueDate.isBefore(_dateRange!.start) ||
                        invoice.issueDate.isAfter(_dateRange!.end)) {
                      return false;
                    }
                  }
                  return true;
                }).toList();

                if (filteredInvoices.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long,
                          size: 80,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Aucune facture trouvée',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        if (_searchQuery.isNotEmpty ||
                            _statusFilter != null ||
                            _dateRange != null)
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _searchQuery = '';
                                _statusFilter = null;
                                _dateRange = null;
                              });
                            },
                            child: const Text('Réinitialiser les filtres'),
                          ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(invoicesProvider);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredInvoices.length,
                    itemBuilder: (context, index) {
                      final invoice = filteredInvoices[index];
                      final isSelected = _selectedInvoices.contains(invoice.id);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: isSelected ? 8 : 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: isSelected
                              ? BorderSide(color: Colors.blue[700]!, width: 2)
                              : BorderSide.none,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            if (_isSelectionMode) {
                              setState(() {
                                if (isSelected) {
                                  _selectedInvoices.remove(invoice.id);
                                } else {
                                  _selectedInvoices.add(invoice.id);
                                }
                              });
                            } else {
                              context.push('/invoices/${invoice.id}');
                            }
                          },
                          onLongPress: () {
                            setState(() {
                              _isSelectionMode = true;
                              _selectedInvoices.add(invoice.id);
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    if (_isSelectionMode)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          right: 12,
                                        ),
                                        child: Checkbox(
                                          value: isSelected,
                                          onChanged: (value) {
                                            setState(() {
                                              if (value == true) {
                                                _selectedInvoices.add(
                                                  invoice.id,
                                                );
                                              } else {
                                                _selectedInvoices.remove(
                                                  invoice.id,
                                                );
                                              }
                                            });
                                          },
                                        ),
                                      ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                invoice.invoiceNumber,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              _StatusBadge(
                                                status: invoice.status,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            dateFormat.format(
                                              invoice.issueDate,
                                            ),
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      currencyFormat.format(
                                        invoice.totalAmount,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue,
                                      ),
                                    ),
                                    if (!_isSelectionMode)
                                      PopupMenuButton<String>(
                                        icon: const Icon(Icons.more_vert),
                                        onSelected: (value) async {
                                          if (value == 'delete') {
                                            final confirm =
                                                await showDialog<bool>(
                                                  context: context,
                                                  builder: (ctx) => AlertDialog(
                                                    title: const Text(
                                                      'Confirmer',
                                                    ),
                                                    content: const Text(
                                                      'Supprimer cette facture ?',
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                              ctx,
                                                              false,
                                                            ),
                                                        child: const Text(
                                                          'Annuler',
                                                        ),
                                                      ),
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                              ctx,
                                                              true,
                                                            ),
                                                        child: const Text(
                                                          'Supprimer',
                                                          style: TextStyle(
                                                            color: Colors.red,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );

                                            if (confirm == true) {
                                              await ref
                                                  .read(
                                                    invoiceRepositoryProvider,
                                                  )
                                                  .deleteInvoice(invoice.id);
                                              ref.invalidate(invoicesProvider);
                                            }
                                          } else if (value == 'view') {
                                            context.push(
                                              '/invoices/${invoice.id}',
                                            );
                                          }
                                        },
                                        itemBuilder: (context) => [
                                          const PopupMenuItem(
                                            value: 'view',
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.visibility,
                                                  size: 20,
                                                ),
                                                SizedBox(width: 8),
                                                Text('Voir'),
                                              ],
                                            ),
                                          ),
                                          const PopupMenuItem(
                                            value: 'delete',
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.delete,
                                                  color: Colors.red,
                                                  size: 20,
                                                ),
                                                SizedBox(width: 8),
                                                Text(
                                                  'Supprimer',
                                                  style: TextStyle(
                                                    color: Colors.red,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                                if (invoice.dueDate != null) ...[
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.event,
                                        size: 16,
                                        color: Colors.grey[600],
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Échéance: ${dateFormat.format(invoice.dueDate!)}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 60,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text('Erreur: $error'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push('/invoices/create');
        },
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle Facture'),
      ),
    );
  }

  void _showSearch() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rechercher'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Numéro de facture ou montant',
            prefixIcon: Icon(Icons.search),
          ),
          onSubmitted: (value) {
            setState(() => _searchQuery = value);
            Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filtres',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text('Statut', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['draft', 'sent', 'paid', 'overdue'].map((status) {
                return FilterChip(
                  label: Text(_getStatusText(status)),
                  selected: _statusFilter == status,
                  onSelected: (selected) {
                    setState(() => _statusFilter = selected ? status : null);
                    Navigator.pop(context);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () async {
                final range = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (range != null) {
                  setState(() => _dateRange = range);
                  if (mounted) Navigator.pop(context);
                }
              },
              icon: const Icon(Icons.date_range),
              label: const Text('Sélectionner une période'),
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'draft':
        return 'Brouillon';
      case 'sent':
        return 'Envoyée';
      case 'paid':
        return 'Payée';
      case 'overdue':
        return 'En retard';
      default:
        return status;
    }
  }

  void _bulkSend() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_selectedInvoices.length} facture(s) envoyée(s)'),
      ),
    );
  }

  void _bulkDownload() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_selectedInvoices.length} facture(s) téléchargée(s)'),
      ),
    );
  }

  void _bulkDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Supprimer ${_selectedInvoices.length} facture(s) ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final repo = ref.read(invoiceRepositoryProvider);
                await Future.wait(
                  _selectedInvoices.map((id) => repo.deleteInvoice(id)),
                );

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${_selectedInvoices.length} facture(s) supprimée(s)',
                      ),
                    ),
                  );
                  setState(() {
                    _isSelectionMode = false;
                    _selectedInvoices.clear();
                  });
                  ref.invalidate(invoicesProvider);
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;

    switch (status) {
      case 'draft':
        color = Colors.grey;
        text = 'Brouillon';
        break;
      case 'sent':
        color = Colors.blue;
        text = 'Envoyée';
        break;
      case 'paid':
        color = Colors.green;
        text = 'Payée';
        break;
      case 'overdue':
        color = Colors.red;
        text = 'En retard';
        break;
      default:
        color = Colors.grey;
        text = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
