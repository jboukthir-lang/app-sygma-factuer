import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sygma_invoice_app/features/clients/models/client.dart';
import 'package:sygma_invoice_app/repositories/client_repository.dart';
import 'package:sygma_invoice_app/features/clients/presentation/clients_list_screen.dart';
import 'package:go_router/go_router.dart';

class EditClientScreen extends ConsumerStatefulWidget {
  final Client client;

  const EditClientScreen({super.key, required this.client});

  @override
  ConsumerState<EditClientScreen> createState() => _EditClientScreenState();
}

class _EditClientScreenState extends ConsumerState<EditClientScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _siretController;
  late TextEditingController _sirenController;
  late TextEditingController _vatController;
  late bool _isProfessional;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.client.name);
    _emailController = TextEditingController(text: widget.client.email);
    _phoneController = TextEditingController(text: widget.client.phone ?? '');
    _addressController = TextEditingController(
      text: widget.client.address ?? '',
    );
    _siretController = TextEditingController(text: widget.client.siret ?? '');
    _sirenController = TextEditingController(text: widget.client.siren ?? '');
    _vatController = TextEditingController(text: widget.client.vatNumber ?? '');
    _isProfessional = widget.client.isProfessional;

    // Auto-fill listener
    _siretController.addListener(_onSiretChanged);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _siretController.dispose();
    _sirenController.dispose();
    _vatController.dispose();
    super.dispose();
  }

  void _onSiretChanged() {
    final siret = _siretController.text.trim();
    if (siret.length >= 9) {
      final siren = siret.substring(0, 9);
      if (_sirenController.text != siren) {
        _sirenController.text = siren;
      }
      if (siret.length == 14) {
        _autoFillTVA(siren);
      }
    }
  }

  void _autoFillTVA(String siren) {
    try {
      final sirenNum = int.parse(siren);
      final key = (12 + 3 * (sirenNum % 97)) % 97;
      final tva = 'FR${key.toString().padLeft(2, '0')}$siren';
      if (_vatController.text != tva) {
        _vatController.text = tva;
      }
    } catch (e) {
      // Invalid SIREN
    }
  }

  Future<void> _saveClient() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final updatedClient = widget.client.copyWith(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        address: _addressController.text.trim().isEmpty
            ? null
            : _addressController.text.trim(),
        siret: _siretController.text.trim().isEmpty
            ? null
            : _siretController.text.trim(),
        siren: _sirenController.text.trim().isEmpty
            ? null
            : _sirenController.text.trim(),
        vatNumber: _vatController.text.trim().isEmpty
            ? null
            : _vatController.text.trim(),
        isProfessional: _isProfessional,
        updatedAt: DateTime.now(),
      );

      final repo = ref.read(clientRepositoryProvider);
      await repo.updateClient(updatedClient);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Client mis à jour'),
            backgroundColor: Colors.green,
          ),
        );
        ref.invalidate(clientsProvider);
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier le client'),
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue[700]!, Colors.blue[500]!],
            ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Client Type Switch
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: SwitchListTile(
                title: const Text(
                  'Client professionnel',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text('Entreprise avec SIRET/TVA'),
                value: _isProfessional,
                onChanged: (value) => setState(() => _isProfessional = value),
                secondary: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _isProfessional ? Icons.business : Icons.person,
                    color: Colors.blue[700],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Basic Info
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: _isProfessional
                    ? 'Nom de l\'entreprise *'
                    : 'Nom du client *',
                prefixIcon: Icon(
                  _isProfessional ? Icons.business : Icons.person,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Le nom est obligatoire'
                  : null,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email *',
                prefixIcon: const Icon(Icons.email),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty)
                  return 'L\'email est obligatoire';
                if (!value.contains('@')) return 'Email invalide';
                return null;
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: 'Téléphone',
                prefixIcon: const Icon(Icons.phone),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _addressController,
              decoration: InputDecoration(
                labelText: 'Adresse',
                prefixIcon: const Icon(Icons.location_on),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              maxLines: 2,
            ),

            // Professional Info
            if (_isProfessional) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Le SIREN et le numéro de TVA seront remplis automatiquement',
                        style: TextStyle(fontSize: 12, color: Colors.blue[700]),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _siretController,
                decoration: InputDecoration(
                  labelText: 'SIRET',
                  helperText: '14 chiffres',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  suffixIcon: _siretController.text.length == 14
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : null,
                ),
                keyboardType: TextInputType.number,
                maxLength: 14,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _sirenController,
                decoration: InputDecoration(
                  labelText: 'SIREN',
                  helperText: 'Auto-rempli depuis SIRET',
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                readOnly: true,
                maxLength: 9,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _vatController,
                decoration: InputDecoration(
                  labelText: 'Numéro de TVA',
                  helperText: 'Auto-calculé depuis SIREN',
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                readOnly: true,
              ),
            ],

            const SizedBox(height: 32),

            // Save Button
            ElevatedButton(
              onPressed: _isLoading ? null : _saveClient,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Mettre à jour', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
