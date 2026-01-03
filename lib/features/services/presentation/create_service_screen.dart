import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sygma_invoice_app/core/l10n/localization_extension.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sygma_invoice_app/features/services/models/service.dart';
import 'package:sygma_invoice_app/features/services/presentation/services_list_screen.dart';

class CreateServiceScreen extends ConsumerStatefulWidget {
  const CreateServiceScreen({super.key});

  @override
  ConsumerState<CreateServiceScreen> createState() =>
      _CreateServiceScreenState();
}

class _CreateServiceScreenState extends ConsumerState<CreateServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  String _unit = 'hours'; // default
  bool _isLoading = false;

  Future<void> _saveService() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw 'User not logged in';

      final service = Service(
        id: '',
        userId: user.id,
        name: _nameController.text,
        description: _descriptionController.text.isEmpty
            ? null
            : _descriptionController.text,
        price: double.tryParse(_priceController.text) ?? 0,
        unit: _unit,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final repo = ref.read(serviceRepositoryProvider);
      await repo.createService(service);

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.loc.serviceCreated)));
        context.pop();
        ref.refresh(servicesProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.loc.newService)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: context.loc.serviceName),
                validator: (val) =>
                    val == null || val.isEmpty ? context.loc.required : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(labelText: context.loc.description),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      decoration: InputDecoration(labelText: context.loc.price),
                      keyboardType: TextInputType.number,
                      validator: (val) => val == null || val.isEmpty
                          ? context.loc.required
                          : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _unit,
                      decoration: InputDecoration(labelText: context.loc.unit),
                      items: [
                        DropdownMenuItem(
                          value: 'hours',
                          child: Text(context.loc.hours),
                        ),
                        DropdownMenuItem(
                          value: 'days',
                          child: Text(context.loc.days),
                        ),
                        DropdownMenuItem(
                          value: 'fixed',
                          child: Text(context.loc.fixed),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _unit = val);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveService,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : Text(context.loc.save),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
