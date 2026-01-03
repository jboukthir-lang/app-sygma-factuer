import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sygma_invoice_app/core/theme/app_pallete.dart';
import 'package:go_router/go_router.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // In a real app, you would fetch notifications from a provider
    final notifications = [
      _NotificationItem(
        title: 'Facture en retard',
        message: 'La facture FACT-00005 est en retard de 3 jours.',
        date: DateTime.now().subtract(const Duration(hours: 2)),
        type: _NotificationType.overdue,
      ),
      _NotificationItem(
        title: 'Nouvelle fonctionnalité',
        message: 'Découvrez le nouveau tableau de bord !',
        date: DateTime.now().subtract(const Duration(days: 1)),
        type: _NotificationType.info,
      ),
      _NotificationItem(
        title: 'Bienvenue',
        message: 'Bienvenue sur Sygma Facture.',
        date: DateTime.now().subtract(const Duration(days: 5)),
        type: _NotificationType.success,
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppPallete.navyPrimary,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppPallete.navyPrimary),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final notification = notifications[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              vertical: 12,
              horizontal: 8,
            ),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: notification.type.color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                notification.type.icon,
                color: notification.type.color,
              ),
            ),
            title: Text(
              notification.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(notification.message),
                const SizedBox(height: 4),
                Text(
                  _formatDate(notification.date),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
              ],
            ),
            onTap: () {},
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours} h';
    return '${date.day}/${date.month}/${date.year}';
  }
}

enum _NotificationType {
  info(Icons.info_outline, Colors.blue),
  success(Icons.check_circle_outline, Colors.green),
  warning(Icons.warning_amber_rounded, Colors.orange),
  overdue(Icons.access_time, Colors.red);

  final IconData icon;
  final Color color;
  const _NotificationType(this.icon, this.color);
}

class _NotificationItem {
  final String title;
  final String message;
  final DateTime date;
  final _NotificationType type;

  _NotificationItem({
    required this.title,
    required this.message,
    required this.date,
    required this.type,
  });
}
