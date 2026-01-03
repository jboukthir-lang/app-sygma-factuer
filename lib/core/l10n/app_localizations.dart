import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;
import 'french_texts.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  static const List<Locale> supportedLocales = <Locale>[
    Locale('fr'),
    Locale('en'),
  ];

  String get(String key) {
    if (locale.languageCode == 'fr') {
      return FrenchTexts.data[key] ?? key;
    }
    // Fallback to English (implied keys are English-like or we can add a map later)
    // For now, if we don't have an English map, we return the key or a basic transformation.
    // Ideally we should have an English map too, but user prioritized French.
    return key;
  }

  // Auth
  String get loginTitle => get('loginTitle');
  String get loginSubtitle => get('loginSubtitle');
  String get emailLabel => get('emailLabel');
  String get passwordLabel => get('passwordLabel');
  String get loginButton => get('loginButton');
  String get forgotPassword => get('forgotPassword');
  String get invalidEmail => get('invalidEmail');
  String get passwordRequired => get('passwordRequired');
  String get authError => get('authError');
  String get googleSignInError => get('googleSignInError');
  String get welcomeBack => get('welcomeBack');
  // Sign Up
  String get signUpTitle => get('signUpTitle');
  String get createAccount => get('createAccount');
  String get createAccountSubtitle => get('createAccountSubtitle');
  String get confirmPasswordLabel => get('confirmPasswordLabel');
  String get signUpButton => get('signUpButton');
  String get alreadyHaveAccount => get('alreadyHaveAccount');
  String get passwordsDoNotMatch => get('passwordsDoNotMatch');
  String get passwordTooShort => get('passwordTooShort');
  String get confirmPasswordRequired => get('confirmPasswordRequired');
  String get confirmationEmailSent => get('confirmationEmailSent');

  // Dashboard
  String get dashboardTitle => get('dashboardTitle');
  String get totalRevenue => get('totalRevenue');
  String get activeClients => get('activeClients');
  String get pendingInvoices => get('pendingInvoices');
  String get recentActivity => get('recentActivity');
  String get noRecentActivity => get('noRecentActivity');
  String get viewAll => get('viewAll');
  String get createInvoice => get('createInvoice');
  String get addClient => get('addClient');
  String get notifications => get('notifications');
  String get noNotifications => get('noNotifications');

  // Apps Navigation
  String get navDashboard => get('navDashboard');
  String get navClients => get('navClients');
  String get navInvoices => get('navInvoices');
  String get navServices => get('navServices');
  String get navProfile => get('navProfile');
  String get navSubscription => get('navSubscription');

  // Invoices
  String get invoicesTitle => get('invoicesTitle');
  String get newInvoice => get('newInvoice');
  String get invoiceNumber => get('invoiceNumber');
  String get invoiceDate => get('invoiceDate');
  String get dueDate => get('dueDate');
  String get client => get('client');
  String get items => get('items');
  String get total => get('total');
  String get status => get('status');
  String get draft => get('draft');
  String get sent => get('sent');
  String get paid => get('paid');
  String get overdue => get('overdue');
  String get cancelled => get('cancelled');
  String get markAsPaid => get('markAsPaid');
  String get sendEmail => get('sendEmail');
  String get downloadPdf => get('downloadPdf');
  String get deleteInvoice => get('deleteInvoice');
  String get deleteInvoiceConfirm => get('deleteInvoiceConfirm');
  String get delete => get('delete');
  String get cancel => get('cancel');
  String get save => get('save');
  String get edit => get('edit');
  String get share => get('share');
  String get addItem => get('addItem');
  String get selectClient => get('selectClient');
  String get invoiceCreated => get('invoiceCreated');
  String get invoiceUpdated => get('invoiceUpdated');
  String get invoiceDeleted => get('invoiceDeleted');
  String get addItemsRequired => get('addItemsRequired');

  // Clients
  String get clientsTitle => get('clientsTitle');
  String get newClient => get('newClient');
  String get editClient => get('editClient');
  String get companyName => get('companyName');
  String get contactName => get('contactName');
  String get phone => get('phone');
  String get address => get('address');
  String get siret => get('siret');
  String get siren => get('siren');
  String get vatNumber => get('vatNumber');
  String get email => get('email');
  String get isProfessional => get('isProfessional');
  String get clientCreated => get('clientCreated');
  String get clientUpdated => get('clientUpdated');
  String get noClients => get('noClients');

  // Services
  String get servicesTitle => get('servicesTitle');
  String get newService => get('newService');
  String get serviceName => get('serviceName');
  String get description => get('description');
  String get price => get('price');
  String get quantity => get('quantity');
  String get tvaRate => get('tvaRate');
  String get add => get('add');
  String get unit => get('unit'); // unit was already there? Yes in Step 23/161
  String get hours => get('hours');
  String get days => get('days');
  String get fixed => get('fixed');
  String get serviceCreated => get('serviceCreated');
  String get noServices => get('noServices');

  // Profile
  String get profileTitle => get('profileTitle');
  String get companySettings => get('companySettings');
  String get legalInfo => get('legalInfo');
  String get bankDetails => get('bankDetails');
  String get logout => get('logout');
  String get logoutConfirm => get('logoutConfirm');

  // Common
  String get loading => get('loading');
  String get error => get('error');
  String get success => get('success');
  String get search => get('search');
  String get required => get('required');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['fr', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
