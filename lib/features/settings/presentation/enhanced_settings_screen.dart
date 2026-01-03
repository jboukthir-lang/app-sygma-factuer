import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sygma_invoice_app/features/profile/models/company_profile.dart';
import 'package:sygma_invoice_app/repositories/company_profile_repository.dart';

class EnhancedSettingsScreen extends ConsumerStatefulWidget {
  const EnhancedSettingsScreen({super.key});

  @override
  ConsumerState<EnhancedSettingsScreen> createState() =>
      _EnhancedSettingsScreenState();
}

class _EnhancedSettingsScreenState extends ConsumerState<EnhancedSettingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue[700]!, Colors.blue[500]!],
            ),
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          tabs: const [
            Tab(icon: Icon(Icons.business), text: 'Entreprise'),
            Tab(icon: Icon(Icons.receipt), text: 'Facturation'),
            Tab(icon: Icon(Icons.person), text: 'Profil'),
            Tab(icon: Icon(Icons.palette), text: 'Apparence'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _CompanyTab(),
          _InvoiceSettingsTab(),
          _ProfileTab(),
          _AppearanceTab(),
        ],
      ),
    );
  }
}

class _CompanyTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(companyProfileProvider);

    return profileAsync.when(
      data: (profile) => SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo Section
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: profile?.logoUrl != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                profile!.logoUrl!,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Icon(
                              Icons.business,
                              size: 60,
                              color: Colors.grey[400],
                            ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        // TODO: Upload logo
                      },
                      icon: const Icon(Icons.upload),
                      label: const Text('Changer le logo'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Company Info
            _SectionHeader(title: 'Informations Entreprise'),
            _InfoCard(
              icon: Icons.business,
              title: 'Nom de l\'entreprise',
              value: profile?.companyName ?? 'Non défini',
              onEdit: () {},
            ),
            _InfoCard(
              icon: Icons.location_on,
              title: 'Adresse',
              value: profile?.address ?? 'Non défini',
              onEdit: () {},
            ),
            _InfoCard(
              icon: Icons.phone,
              title: 'Téléphone',
              value: profile?.phone ?? 'Non défini',
              onEdit: () {},
            ),
            _InfoCard(
              icon: Icons.email,
              title: 'Email',
              value: profile?.email ?? 'Non défini',
              onEdit: () {},
            ),

            const SizedBox(height: 20),

            // Legal Info
            _SectionHeader(title: 'Informations Légales'),
            _InfoCard(
              icon: Icons.badge,
              title: 'SIRET',
              value: profile?.siret ?? 'Non défini',
              onEdit: () {},
            ),
            _InfoCard(
              icon: Icons.account_balance,
              title: 'TVA',
              value: profile?.tvaNumber ?? 'Non défini',
              onEdit: () {},
            ),
            _InfoCard(
              icon: Icons.gavel,
              title: 'Forme juridique',
              value: profile?.legalForm ?? 'Non défini',
              onEdit: () {},
            ),

            const SizedBox(height: 20),

            // Bank Info
            _SectionHeader(title: 'Coordonnées Bancaires'),
            _InfoCard(
              icon: Icons.account_balance_wallet,
              title: 'IBAN',
              value: profile?.iban ?? 'Non défini',
              onEdit: () {},
            ),
            _InfoCard(
              icon: Icons.credit_card,
              title: 'BIC',
              value: profile?.bic ?? 'Non défini',
              onEdit: () {},
            ),
          ],
        ),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const Center(child: Text('Erreur de chargement')),
    );
  }
}

class _InvoiceSettingsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(title: 'Numérotation'),
          _SettingCard(
            icon: Icons.tag,
            title: 'Préfixe des factures',
            subtitle: 'FACT',
            onTap: () {},
          ),
          _SettingCard(
            icon: Icons.numbers,
            title: 'Prochain numéro',
            subtitle: '00001',
            onTap: () {},
          ),

          const SizedBox(height: 20),
          _SectionHeader(title: 'Valeurs par défaut'),
          _SettingCard(
            icon: Icons.calendar_today,
            title: 'Délai de paiement',
            subtitle: '30 jours',
            onTap: () {},
          ),
          _SettingCard(
            icon: Icons.percent,
            title: 'Pénalités de retard',
            subtitle: '10%',
            onTap: () {},
          ),
          _SettingCard(
            icon: Icons.euro,
            title: 'Frais de recouvrement',
            subtitle: '40€',
            onTap: () {},
          ),

          const SizedBox(height: 20),
          _SectionHeader(title: 'Mentions légales'),
          _SettingCard(
            icon: Icons.description,
            title: 'Notes par défaut',
            subtitle: 'Modifier les notes de pied de page',
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Profile Picture
          CircleAvatar(
            radius: 60,
            backgroundColor: Colors.blue[100],
            child: Icon(Icons.person, size: 60, color: Colors.blue[700]),
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.camera_alt),
            label: const Text('Changer la photo'),
          ),

          const SizedBox(height: 24),
          _SectionHeader(title: 'Informations personnelles'),
          _SettingCard(
            icon: Icons.person,
            title: 'Nom complet',
            subtitle: 'Utilisateur',
            onTap: () {},
          ),
          _SettingCard(
            icon: Icons.email,
            title: 'Email',
            subtitle: 'user@example.com',
            onTap: () {},
          ),
          _SettingCard(
            icon: Icons.phone,
            title: 'Téléphone',
            subtitle: '+33 6 12 34 56 78',
            onTap: () {},
          ),

          const SizedBox(height: 20),
          _SectionHeader(title: 'Préférences'),
          _SettingCard(
            icon: Icons.language,
            title: 'Langue',
            subtitle: 'Français',
            onTap: () {},
          ),
          _SettingCard(
            icon: Icons.notifications,
            title: 'Notifications',
            subtitle: 'Activées',
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _AppearanceTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(title: 'Thème'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode),
                  title: const Text('Mode sombre'),
                  subtitle: const Text('Activer le thème sombre'),
                  value: false,
                  onChanged: (value) {},
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.auto_awesome),
                  title: const Text('Thème automatique'),
                  subtitle: const Text('Suivre le système'),
                  value: true,
                  onChanged: (value) {},
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          _SectionHeader(title: 'Couleurs'),
          _SettingCard(
            icon: Icons.palette,
            title: 'Couleur principale',
            subtitle: 'Bleu',
            onTap: () {},
          ),
          _SettingCard(
            icon: Icons.color_lens,
            title: 'Couleur secondaire',
            subtitle: 'Personnaliser',
            onTap: () {},
          ),
        ],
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
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onEdit;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.blue[700]),
        ),
        title: Text(title, style: const TextStyle(fontSize: 14)),
        subtitle: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit, size: 20),
          onPressed: onEdit,
        ),
      ),
    );
  }
}

class _SettingCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.blue[700]),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
