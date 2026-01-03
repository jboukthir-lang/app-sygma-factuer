import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sygma_invoice_app/features/clients/models/client.dart';

import 'package:sygma_invoice_app/features/clients/presentation/clients_list_screen.dart';
import 'package:uuid/uuid.dart';

class EnhancedCreateClientScreen extends ConsumerStatefulWidget {
  final Client? client; // For editing

  const EnhancedCreateClientScreen({super.key, this.client});

  @override
  ConsumerState<EnhancedCreateClientScreen> createState() =>
      _EnhancedCreateClientScreenState();
}

class _EnhancedCreateClientScreenState
    extends ConsumerState<EnhancedCreateClientScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _siretController = TextEditingController();
  final _sirenController = TextEditingController();
  final _vatController = TextEditingController();

  bool _isProfessional = false;
  bool _isLoading = false;
  bool _isAutoFilling = false;

  @override
  void initState() {
    super.initState();
    if (widget.client != null) {
      _nameController.text = widget.client!.name;
      _emailController.text = widget.client!.email;
      _phoneController.text = widget.client!.phone ?? '';
      _addressController.text = widget.client!.address ?? '';
      _siretController.text = widget.client!.siret ?? '';
      _sirenController.text = widget.client!.siren ?? '';
      _vatController.text = widget.client!.vatNumber ?? '';
      _isProfessional = widget.client!.isProfessional;
    }

    // Auto-fill SIREN and TVA when SIRET changes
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

    // Auto-fill SIREN from SIRET (first 9 digits)
    if (siret.length >= 9) {
      final siren = siret.substring(0, 9);
      if (_sirenController.text != siren) {
        _sirenController.text = siren;
      }

      // Auto-fill TVA number (FR + key + SIREN)
      if (siret.length == 14) {
        _autoFillTVA(siren);
      }
    }
  }

  void _autoFillTVA(String siren) {
    // Calculate TVA number: FR + key + SIREN
    // Key = (12 + 3 * (SIREN % 97)) % 97
    try {
      final sirenNum = int.parse(siren);
      final key = (12 + 3 * (sirenNum % 97)) % 97;
      final tva = 'FR${key.toString().padLeft(2, '0')}$siren';

      if (_vatController.text != tva) {
        _vatController.text = tva;
      }
    } catch (e) {
      // Invalid SIREN, skip auto-fill
    }
  }

  Future<void> _saveClient() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final repo = ref.read(clientRepositoryProvider);
      final client = Client(
        id: widget.client?.id ?? const Uuid().v4(),
        userId: widget.client?.userId ?? '',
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
        createdAt: widget.client?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.client == null) {
        await repo.createClient(client);
      } else {
        await repo.updateClient(client);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.client == null
                  ? '✅ Client créé avec succès'
                  : '✅ Client mis à jour',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.client == null ? 'Nouveau Client' : 'Modifier Client',
        ),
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
                onChanged: (value) {
                  setState(() => _isProfessional = value);
                },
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

            // Basic Info Section
            _SectionHeader(title: 'Informations de base'),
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
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Le nom est obligatoire';
                }
                return null;
              },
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
                if (value == null || value.trim().isEmpty) {
                  return 'L\'email est obligatoire';
                }
                if (!value.contains('@')) {
                  return 'Email invalide';
                }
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

            // Professional Info Section (only if professional)
            if (_isProfessional) ...[
              const SizedBox(height: 24),
              _SectionHeader(title: 'Informations professionnelles'),

              // Info banner about auto-fill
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
                  prefixIcon: const Icon(Icons.badge),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  helperText: '14 chiffres',
                  suffixIcon: _siretController.text.length == 14
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : null,
                ),
                keyboardType: TextInputType.number,
                maxLength: 14,
                validator: (value) {
                  if (_isProfessional && value != null && value.isNotEmpty) {
                    if (value.length != 14) {
                      return 'Le SIRET doit contenir 14 chiffres';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _sirenController,
                decoration: InputDecoration(
                  labelText: 'SIREN',
                  prefixIcon: const Icon(Icons.business_center),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  helperText: 'Auto-rempli depuis SIRET',
                  filled: true,
                  fillColor: Colors.grey[100],
                ),
                readOnly: true,
                maxLength: 9,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _vatController,
                decoration: InputDecoration(
                  labelText: 'Numéro de TVA',
                  prefixIcon: const Icon(Icons.receipt),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  helperText: 'Auto-calculé depuis SIREN',
                  filled: true,
                  fillColor: Colors.grey[100],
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
                  : Text(
                      widget.client == null
                          ? 'Créer le client'
                          : 'Mettre à jour',
                      style: const TextStyle(fontSize: 16),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}
