import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sygma_invoice_app/core/l10n/localization_extension.dart';
import 'package:sygma_invoice_app/features/invoice/models/invoice.dart';
import 'package:sygma_invoice_app/features/clients/models/client.dart';
import 'package:sygma_invoice_app/features/clients/presentation/clients_list_screen.dart';
import 'package:sygma_invoice_app/features/invoice/presentation/invoices_list.dart';
import 'package:sygma_invoice_app/repositories/company_profile_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class CreateInvoiceScreen extends ConsumerStatefulWidget {
  const CreateInvoiceScreen({super.key});

  @override
  ConsumerState<CreateInvoiceScreen> createState() =>
      _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends ConsumerState<CreateInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  int _currentStep = 0;

  Client? _selectedClient;
  DateTime _issueDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 30));
  final List<InvoiceItem> _items = [];
  bool _isLoading = false;

  // French Legal Fields
  String _operationType = 'prestation_de_services';
  String _status = 'draft'; // Default status
  final _deliveryAddressController = TextEditingController();
  final _notesController = TextEditingController();
  int _paymentTerms = 30;
  double _latePenaltyRate = 10.0;
  double _recoveryFee = 40.0;

  @override
  void initState() {
    super.initState();
    _loadCompanyDefaults();
  }

  Future<void> _loadCompanyDefaults() async {
    try {
      final profileAsync = ref.read(companyProfileProvider);
      profileAsync.whenData((profile) {
        if (profile != null && mounted) {
          setState(() {
            _paymentTerms = profile.defaultPaymentTerms;
            _latePenaltyRate = profile.defaultLatePenaltyRate;
            _recoveryFee = profile.defaultRecoveryFee;
            if (profile.defaultNotes != null) {
              _notesController.text = profile.defaultNotes!;
            }
          });
        }
      });
    } catch (e) {
      // Ignore errors, use defaults
    }
  }

  void _addItem() async {
    final result = await showDialog<InvoiceItem>(
      context: context,
      builder: (context) => const _AddItemDialog(),
    );
    if (result != null) {
      setState(() => _items.add(result));
    }
  }

  double get _subtotal => _items.fold(0, (sum, item) {
    final itemSubtotal = item.quantity * item.unitPrice;
    return sum + itemSubtotal;
  });

  double get _totalTva => _items.fold(0, (sum, item) {
    final itemSubtotal = item.quantity * item.unitPrice;
    final itemTva = itemSubtotal * (item.tvaRate / 100);
    return sum + itemTva;
  });

  double get _totalAmount => _subtotal + _totalTva;

  Future<void> _saveInvoice() async {
    if (!_formKey.currentState!.validate() ||
        _selectedClient == null ||
        _items.isEmpty) {
      if (_selectedClient == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.loc.selectClient)));
      } else if (_items.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.loc.addItemsRequired)));
      }
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw 'User not logged in';

      // Generate invoice number
      final companyRepo = ref.read(companyProfileRepositoryProvider);
      final invoiceNumber = await companyRepo.incrementInvoiceNumber();

      // Calculate due date based on payment terms
      final calculatedDueDate = _issueDate.add(Duration(days: _paymentTerms));

      final invoice = Invoice(
        id: const Uuid().v4(),
        userId: user.id,
        clientId: _selectedClient!.id,
        invoiceNumber: invoiceNumber,
        issueDate: _issueDate,
        dueDate: calculatedDueDate,

        totalAmount: _totalAmount,
        status: _status,
        items: _items,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        operationType: _operationType,
        deliveryAddress:
            _operationType == 'livraison_de_bien' &&
                _deliveryAddressController.text.isNotEmpty
            ? _deliveryAddressController.text
            : null,
        paymentTermsDays: _paymentTerms,
        latePaymentPenaltyRate: _latePenaltyRate,
        recoveryFee: _recoveryFee,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final repo = ref.read(invoiceRepositoryProvider);
      await repo.createInvoice(invoice);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ ${context.loc.invoiceCreated}'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
        ref.refresh(invoicesProvider);
      }
    } catch (e) {
      if (mounted) {
        final errorMsg = e.toString();
        if (errorMsg.contains('Company profile not found')) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Profil entreprise manquant'),
              content: const Text(
                'Vous devez configurer les informations de votre entreprise avant de pouvoir créer une facture.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    context.push('/settings');
                  },
                  child: const Text('Configurer'),
                ),
              ],
            ),
          );
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('❌ Erreur: $e')));
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _deliveryAddressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.loc.newInvoice), elevation: 0),
      body: Form(
        key: _formKey,
        child: Stepper(
          currentStep: _currentStep,
          onStepContinue: () {
            if (_currentStep < 2) {
              setState(() => _currentStep++);
            } else {
              _saveInvoice();
            }
          },
          onStepCancel: () {
            if (_currentStep > 0) {
              setState(() => _currentStep--);
            }
          },
          controlsBuilder: (context, details) {
            return Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                children: [
                  ElevatedButton(
                    onPressed: _isLoading ? null : details.onStepContinue,
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            _currentStep == 2 ? 'Créer la facture' : 'Suivant',
                          ),
                  ),
                  const SizedBox(width: 12),
                  if (_currentStep > 0)
                    TextButton(
                      onPressed: details.onStepCancel,
                      child: const Text('Précédent'),
                    ),
                ],
              ),
            );
          },
          steps: [
            Step(
              title: const Text('Client & Dates'),
              isActive: _currentStep >= 0,
              state: _currentStep > 0 ? StepState.complete : StepState.indexed,
              content: _buildStep1(),
            ),
            Step(
              title: const Text('Articles'),
              isActive: _currentStep >= 1,
              state: _currentStep > 1 ? StepState.complete : StepState.indexed,
              content: _buildStep2(),
            ),
            Step(
              title: const Text('Détails & Conditions'),
              isActive: _currentStep >= 2,
              content: _buildStep3(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1() {
    final clientsAsync = ref.watch(clientsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                DropdownButtonFormField<Client>(
                  decoration: InputDecoration(
                    labelText: context.loc.client,
                    prefixIcon: const Icon(Icons.person),
                    border: const OutlineInputBorder(),
                  ),
                  value: _selectedClient,
                  items: clientsAsync.when(
                    data: (clients) => clients
                        .map(
                          (c) =>
                              DropdownMenuItem(value: c, child: Text(c.name)),
                        )
                        .toList(),
                    loading: () => [],
                    error: (_, __) => [],
                  ),
                  onChanged: (val) => setState(() => _selectedClient = val),
                  validator: (value) =>
                      value == null ? 'Sélectionnez un client' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _issueDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setState(() {
                              _issueDate = picked;
                              _dueDate = picked.add(
                                Duration(days: _paymentTerms),
                              );
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: context.loc.invoiceDate,
                            prefixIcon: const Icon(Icons.calendar_today),
                            border: const OutlineInputBorder(),
                          ),
                          child: Text(
                            "${_issueDate.day}/${_issueDate.month}/${_issueDate.year}",
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Échéance',
                          prefixIcon: const Icon(Icons.event),
                          border: const OutlineInputBorder(),
                        ),
                        child: Text(
                          "${_dueDate.day}/${_dueDate.month}/${_dueDate.year}",
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.shopping_cart, color: Colors.blue),
                title: const Text(
                  'Articles de la facture',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.add_circle, color: Colors.blue),
                  onPressed: _addItem,
                ),
              ),
              const Divider(height: 1),
              if (_items.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(Icons.inbox, size: 64, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text(
                        'Aucun article ajouté',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: _addItem,
                        icon: const Icon(Icons.add),
                        label: const Text('Ajouter un article'),
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    final itemSubtotal = item.quantity * item.unitPrice;
                    final itemTva = itemSubtotal * (item.tvaRate / 100);

                    return ListTile(
                      title: Text(
                        item.description,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      subtitle: Text(
                        '${item.quantity} × ${item.unitPrice.toStringAsFixed(2)}€ (TVA ${item.tvaRate}%)',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${item.total.toStringAsFixed(2)}€',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                'dont ${itemTva.toStringAsFixed(2)}€ TVA',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () =>
                                setState(() => _items.removeAt(index)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              if (_items.isNotEmpty) ...[
                const Divider(height: 1, thickness: 2),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Sous-total HT:'),
                          Text(
                            '${_subtotal.toStringAsFixed(2)}€',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('TVA:'),
                          Text(
                            '${_totalTva.toStringAsFixed(2)}€',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total TTC:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${_totalAmount.toStringAsFixed(2)}€',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Statut',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _status,
                  decoration: const InputDecoration(
                    labelText: 'Statut de la facture',
                    prefixIcon: Icon(Icons.info_outline),
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'draft', child: Text('Brouillon')),
                    DropdownMenuItem(value: 'sent', child: Text('Envoyée')),
                    DropdownMenuItem(value: 'paid', child: Text('Payée')),
                    DropdownMenuItem(
                      value: 'overdue',
                      child: Text('En retard'),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _status = val);
                  },
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
                const Text(
                  'Type d\'opération',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'prestation_de_services',
                      label: Text('Services'),
                      icon: Icon(Icons.work),
                    ),
                    ButtonSegment(
                      value: 'livraison_de_bien',
                      label: Text('Biens'),
                      icon: Icon(Icons.inventory),
                    ),
                  ],
                  selected: {_operationType},
                  onSelectionChanged: (Set<String> newSelection) {
                    setState(() => _operationType = newSelection.first);
                  },
                ),
                if (_operationType == 'livraison_de_bien') ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _deliveryAddressController,
                    decoration: const InputDecoration(
                      labelText: 'Adresse de livraison',
                      prefixIcon: Icon(Icons.local_shipping),
                      border: OutlineInputBorder(),
                      hintText: 'Si différente de l\'adresse du client',
                    ),
                    maxLines: 2,
                  ),
                ],
              ],
            ),
          ),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Conditions de paiement',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  value: _paymentTerms,
                  decoration: const InputDecoration(
                    labelText: 'Délai de paiement',
                    prefixIcon: Icon(Icons.calendar_month),
                    border: OutlineInputBorder(),
                  ),
                  items: [15, 30, 45, 60]
                      .map(
                        (days) => DropdownMenuItem(
                          value: days,
                          child: Text('$days jours'),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _paymentTerms = value ?? 30;
                      _dueDate = _issueDate.add(Duration(days: _paymentTerms));
                    });
                  },
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.orange.shade700,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Pénalités de retard: $_latePenaltyRate% + Indemnité forfaitaire: ${_recoveryFee.toStringAsFixed(2)}€',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.orange.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Notes et conditions',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    prefixIcon: Icon(Icons.note),
                    border: OutlineInputBorder(),
                    hintText:
                        'Informations complémentaires, conditions particulières...',
                  ),
                  maxLines: 4,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AddItemDialog extends StatefulWidget {
  const _AddItemDialog();

  @override
  State<_AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<_AddItemDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descController = TextEditingController();
  final _qtyController = TextEditingController(text: '1');
  final _priceController = TextEditingController();
  final _tvaController = TextEditingController(text: '20');

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final qty = double.tryParse(_qtyController.text) ?? 1;
    final price = double.tryParse(_priceController.text) ?? 0;
    final tva = double.tryParse(_tvaController.text) ?? 20;
    final subtotal = qty * price;
    final total = subtotal * (1 + tva / 100);

    Navigator.of(context).pop(
      InvoiceItem(
        description: _descController.text,
        quantity: qty,
        unitPrice: price,
        tvaRate: tva,
        total: total,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.add_shopping_cart, color: Colors.blue),
          SizedBox(width: 12),
          Text('Ajouter un article'),
        ],
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'Description *',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Champ requis' : null,
                autofocus: true,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _qtyController,
                      decoration: const InputDecoration(
                        labelText: 'Quantité *',
                        prefixIcon: Icon(Icons.numbers),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isEmpty ?? true) return 'Requis';
                        if (double.tryParse(value!) == null) return 'Invalide';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      decoration: const InputDecoration(
                        labelText: 'Prix HT *',
                        prefixIcon: Icon(Icons.euro),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isEmpty ?? true) return 'Requis';
                        if (double.tryParse(value!) == null) return 'Invalide';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _tvaController.text,
                decoration: const InputDecoration(
                  labelText: 'Taux de TVA',
                  prefixIcon: Icon(Icons.percent),
                  border: OutlineInputBorder(),
                ),
                items: ['0', '5.5', '10', '20']
                    .map(
                      (rate) =>
                          DropdownMenuItem(value: rate, child: Text('$rate%')),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _tvaController.text = value);
                  }
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        ElevatedButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.check),
          label: const Text('Ajouter'),
        ),
      ],
    );
  }
}
