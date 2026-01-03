import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sygma_invoice_app/core/theme/app_pallete.dart';
import 'package:sygma_invoice_app/core/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'features/auth/presentation/login_screen.dart';

import 'features/auth/presentation/sign_up_screen.dart';
import 'features/onboarding/presentation/company_onboarding_screen.dart';
import 'features/dashboard/presentation/dashboard_screen.dart';
import 'features/clients/presentation/clients_list_screen.dart';
import 'features/clients/presentation/create_client_screen.dart';
import 'features/invoice/presentation/invoices_list.dart';
import 'features/invoice/presentation/create_invoice_screen.dart';
import 'features/services/presentation/services_list_screen.dart';
import 'features/services/presentation/create_service_screen.dart';
import 'core/presentation/main_layout_screen.dart';
import 'features/profile/presentation/company_settings_screen.dart';
import 'features/notifications/presentation/notifications_screen.dart';
import 'features/quotes/presentation/quotes_screen.dart';
import 'features/quotes/presentation/create_quote_screen.dart';
import 'features/quotes/presentation/quote_view_screen.dart';
import 'features/reports/presentation/reports_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final _router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  redirect: (context, state) {
    final session = Supabase.instance.client.auth.currentSession;
    final isLoggingIn =
        state.uri.toString() == '/login' || state.uri.toString() == '/signup';
    if (session == null && !isLoggingIn) return '/login';
    if (session != null && isLoggingIn) return '/';
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/signup', builder: (context, state) => const SignUpScreen()),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const CompanyOnboardingScreen(),
    ),
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return MainLayoutScreen(child: child);
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/clients',
          builder: (context, state) => const ClientsListScreen(),
          routes: [
            GoRoute(
              path: 'create',
              parentNavigatorKey: _rootNavigatorKey, // Hides bottom nav
              builder: (context, state) => const CreateClientScreen(),
            ),
          ],
        ),
        GoRoute(
          path: '/invoices',
          builder: (context, state) => const InvoicesListScreen(),
          routes: [
            GoRoute(
              path: 'create',
              parentNavigatorKey: _rootNavigatorKey, // Hides bottom nav
              builder: (context, state) => const CreateInvoiceScreen(),
            ),
          ],
        ),
        GoRoute(
          path: '/quotes',
          builder: (context, state) => const QuotesScreen(),
          routes: [
            GoRoute(
              path: 'create',
              parentNavigatorKey: _rootNavigatorKey,
              builder: (context, state) => const CreateQuoteScreen(),
            ),
            GoRoute(
              path: ':id',
              builder: (context, state) =>
                  QuoteViewScreen(quoteId: state.pathParameters['id']!),
            ),
          ],
        ),
        GoRoute(
          path: '/services',
          builder: (context, state) => const ServicesListScreen(),
          routes: [
            GoRoute(
              path: 'create',
              parentNavigatorKey: _rootNavigatorKey, // Hides bottom nav
              builder: (context, state) => const CreateServiceScreen(),
            ),
          ],
        ),
        GoRoute(
          path: '/notifications',
          builder: (context, state) => const NotificationsScreen(),
        ),
        GoRoute(
          path: '/reports',
          builder: (context, state) => const ReportsScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const CompanySettingsScreen(),
        ),
      ],
    ),
  ],
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase with production credentials
  await Supabase.initialize(
    url: 'https://ldbsacdpkinbpcguvgai.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxkYnNhY2Rwa2luYnBjZ3V2Z2FpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjU4OTUwNzgsImV4cCI6MjA4MTQ3MTA3OH0.Qib8uCPcd6CJypKa_oNEDThIQNfTluH2eJE0nsewwug',
  );

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Sygma Facture',
      debugShowCheckedModeBanner: false,
      theme: AppPallete.theme,
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router,
    );
  }
}
