import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sygma_invoice_app/core/l10n/localization_extension.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sygma_invoice_app/features/services/models/service.dart';
import 'package:sygma_invoice_app/repositories/service_repository.dart';

final serviceRepositoryProvider = Provider((ref) {
  return ServiceRepository(Supabase.instance.client);
});

final servicesProvider = FutureProvider<List<Service>>((ref) async {
  final repo = ref.watch(serviceRepositoryProvider);
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];
  return repo.getServices(user.id);
});

class ServicesListScreen extends ConsumerWidget {
  const ServicesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesAsync = ref.watch(servicesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.loc.servicesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/services/create'),
        label: Text(context.loc.newService),
        icon: const Icon(Icons.add),
      ),
      body: servicesAsync.when(
        data: (services) {
          if (services.isEmpty) {
            return Center(
              child: Text(context.loc.search),
            ); // Placeholder needs 'noServices'
          }
          return ListView.builder(
            itemCount: services.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final service = services[index];
              return Card(
                child: ListTile(
                  title: Text(service.name),
                  subtitle: Text('${service.price} € / ${service.unit}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(context.loc.delete),
                          content: const Text(
                            'Are you sure?',
                          ), // TODO: Localize
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(false),
                              child: Text(context.loc.cancel),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(true),
                              child: Text(
                                context.loc.delete,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        await ref
                            .read(serviceRepositoryProvider)
                            .deleteService(service.id);
                        ref.refresh(servicesProvider);
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) =>
            Center(child: Text('${context.loc.error}: $err')),
      ),
    );
  }
}
