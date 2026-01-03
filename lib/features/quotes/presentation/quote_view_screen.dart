import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:sygma_invoice_app/core/theme/app_pallete.dart';
import 'package:sygma_invoice_app/features/quotes/models/quote.dart';
import 'package:sygma_invoice_app/features/clients/models/client.dart';
import 'package:sygma_invoice_app/features/clients/presentation/clients_list_screen.dart';
import 'package:sygma_invoice_app/features/invoice/models/invoice.dart';
import 'package:sygma_invoice_app/features/invoice/presentation/invoices_list.dart';
import 'package:sygma_invoice_app/repositories/client_repository.dart';
import 'package:sygma_invoice_app/repositories/company_profile_repository.dart';
import 'package:sygma_invoice_app/repositories/quote_repository.dart';
import 'package:sygma_invoice_app/repositories/invoice_repository.dart';
import 'package:uuid/uuid.dart';

class QuoteViewScreen extends ConsumerWidget {
  final String quoteId;

  const QuoteViewScreen({super.key, required this.quoteId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quotesAsync = ref.watch(quotesProvider);
    final clientsAsync = ref.watch(clientsProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Détails du Devis'),
        backgroundColor: AppPallete.navyPrimary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // TODO: Share logic
            },
          ),
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () {
              // TODO: Print logic
            },
          ),
        ],
      ),
      body: quotesAsync.when(
        data: (quotes) {
          final quote = quotes.firstWhere(
            (q) => q.id == quoteId,
            orElse: () => throw Exception('Devis non trouvé'),
          );

          // Handle client finding safely
          Client? client;
          if (clientsAsync.value != null) {
            try {
              client = clientsAsync.value!.firstWhere(
                (c) => c.id == quote.clientId,
              );
            } catch (_) {}
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildStatusCard(quote, context, ref, client),
                const SizedBox(height: 16),
                _buildPreviewCard(quote, client, context),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
    );
  }

  Widget _buildStatusCard(
    Quote quote,
    BuildContext context,
    WidgetRef ref,
    Client? client,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quote.quoteNumber,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppPallete.navyPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Total: ${NumberFormat.currency(locale: 'fr_FR', symbol: '€').format(quote.totalAmount)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                _buildStatusBadge(quote.status),
              ],
            ),
            if (quote.status != 'accepted' && quote.status != 'rejected') ...[
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _updateStatus(ref, quote.id, 'rejected'),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Refuser'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _updateStatus(ref, quote.id, 'accepted'),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Accepter'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (quote.status == 'accepted' &&
                quote.convertedToInvoiceId == null) ...[
              const Divider(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () =>
                      _convertToInvoice(context, ref, quote, client),
                  icon: const Icon(Icons.transform),
                  label: const Text('Convertir en Facture'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppPallete.navyPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
            if (quote.convertedToInvoiceId != null) ...[
              const Divider(height: 24),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green),
                    const SizedBox(width: 8),
                    const Text(
                      'Ce devis a été converti en facture.',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewCard(Quote quote, Client? client, BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.visibility),
                const SizedBox(width: 8),
                const Text(
                  'Aperçu',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                const Text('(PDF généré automatiquement)'),
              ],
            ),
          ),
          Container(
            height: 400,
            alignment: Alignment.center,
            child: PdfPreview(
              build: (format) => _generatePdf(format, quote, client),
              canChangeOrientation: false,
              canChangePageFormat: false,
              canDebug: false,
              maxPageWidth: 700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String text;
    switch (status) {
      case 'draft':
        color = Colors.grey;
        text = 'BROUILLON';
        break;
      case 'sent':
        color = Colors.blue;
        text = 'ENVOYÉ';
        break;
      case 'accepted':
        color = Colors.green;
        text = 'ACCEPTÉ';
        break;
      case 'rejected':
        color = Colors.red;
        text = 'REFUSÉ';
        break;
      case 'expired':
        color = Colors.orange;
        text = 'EXPIRÉ';
        break;
      default:
        color = Colors.grey;
        text = status.toUpperCase();
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Future<void> _updateStatus(WidgetRef ref, String id, String status) async {
    final repo = ref.read(quoteRepositoryProvider);
    if (status == 'accepted') {
      await repo.markAsAccepted(id);
    } else if (status == 'rejected') {
      await repo.markAsRejected(id);
    }
    // Refresh list
    ref.invalidate(quotesProvider);
  }

  Future<void> _convertToInvoice(
    BuildContext context,
    WidgetRef ref,
    Quote quote,
    Client? client,
  ) async {
    try {
      final invoiceRepo = ref.read(invoiceRepositoryProvider);
      final quoteRepo = ref.read(quoteRepositoryProvider);
      final companyRepo = ref.read(companyProfileRepositoryProvider);

      final invoiceNumber = await companyRepo.incrementInvoiceNumber();

      // Create Invoice from Quote
      final invoice = Invoice(
        id: const Uuid().v4(),
        userId: quote.userId,
        clientId: quote.clientId,
        invoiceNumber: invoiceNumber,
        issueDate: DateTime.now(),
        dueDate: DateTime.now().add(
          const Duration(days: 30),
        ), // Default 30 days
        totalAmount: quote.totalAmount,
        status: 'draft',
        items: quote.items
            .map(
              (qi) => InvoiceItem(
                description: qi.description,
                quantity: qi.quantity,
                unitPrice: qi.unitPrice,
                tvaRate: qi.tvaRate,
                total: qi.total,
              ),
            )
            .toList(),
        notes: quote.notes,
        operationType: 'prestation_de_services', // Default
        paymentTermsDays: 30,
        latePaymentPenaltyRate: 10,
        recoveryFee: 40,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await invoiceRepo.createInvoice(invoice);
      await quoteRepo.linkToInvoice(quote.id, invoice.id);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Devis converti en facture !')),
        );
        context.push('/invoices/${invoice.id}');
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    }
  }

  Future<Uint8List> _generatePdf(
    PdfPageFormat format,
    Quote quote,
    Client? client,
  ) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.openSansRegular();
    final boldFont = await PdfGoogleFonts.openSansBold();

    pdf.addPage(
      pw.Page(
        pageFormat: format,
        theme: pw.ThemeData.withFont(base: font, bold: boldFont),
        build: (context) {
          return pw.Column(
            children: [
              pw.Header(
                level: 0,
                child: pw.Text(
                  'DEVIS ${quote.quoteNumber}',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),
              if (client != null) pw.Text('Pour: ${client.name}'),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                context: context,
                data: <List<String>>[
                  <String>['Description', 'Qté', 'Prix U.', 'Total'],
                  ...quote.items.map(
                    (item) => [
                      item.description,
                      item.quantity.toString(),
                      '${item.unitPrice}€',
                      '${item.total}€',
                    ],
                  ),
                ],
              ),
              pw.Spacer(),
              pw.Text(
                'Total TTC: ${quote.totalAmount}€',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          );
        },
      ),
    );
    return pdf.save();
  }
}
