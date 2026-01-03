import 'package:go_router/go_router.dart';
import 'package:sygma_invoice_app/features/dashboard/presentation/enhanced_dashboard_screen.dart';
import 'package:sygma_invoice_app/features/invoice/presentation/enhanced_invoices_screen.dart';
import 'package:sygma_invoice_app/features/clients/presentation/clients_list_screen.dart';
import 'package:sygma_invoice_app/features/settings/presentation/enhanced_settings_screen.dart';
import 'package:sygma_invoice_app/features/reports/presentation/reports_screen.dart';
import 'package:sygma_invoice_app/features/about/presentation/about_sygma_screen.dart';

// Router configuration for all new screens
final router = GoRouter(
  initialLocation: '/',
  routes: [
    // Dashboard (Home)
    GoRoute(
      path: '/',
      builder: (context, state) => const EnhancedDashboardScreen(),
    ),

    // Invoices
    GoRoute(
      path: '/invoices',
      builder: (context, state) => const EnhancedInvoicesScreen(),
    ),

    // Clients
    GoRoute(
      path: '/clients',
      builder: (context, state) => const ClientsListScreen(),
    ),

    // Reports
    GoRoute(
      path: '/reports',
      builder: (context, state) => const ReportsScreen(),
    ),

    // Settings
    GoRoute(
      path: '/settings',
      builder: (context, state) => const EnhancedSettingsScreen(),
    ),

    // About
    GoRoute(
      path: '/about',
      builder: (context, state) => const AboutSygmaScreen(),
    ),
  ],
);
