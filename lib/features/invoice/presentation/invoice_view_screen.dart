import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sygma_invoice_app/core/l10n/localization_extension.dart';
import 'package:sygma_invoice_app/features/invoice/models/invoice.dart';
import 'package:sygma_invoice_app/features/clients/models/client.dart';
import 'package:sygma_invoice_app/features/clients/presentation/clients_list_screen.dart';
import 'package:sygma_invoice_app/repositories/company_profile_repository.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:sygma_invoice_app/repositories/invoice_repository.dart';
import 'package:sygma_invoice_app/features/invoice/presentation/enhanced_invoices_screen.dart'; // For invoicesProvider

// Providers
final invoiceRepositoryProvider = Provider((ref) {
  return InvoiceRepository(Supabase.instance.client);
});

class InvoiceViewScreen extends ConsumerWidget {
  final Invoice invoice;

  const InvoiceViewScreen({super.key, required this.invoice});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
    final dateFormat = DateFormat.yMMMd('fr_FR');

    return Scaffold(
      appBar: AppBar(
        title: Text('${context.loc.invoiceNumber} ${invoice.invoiceNumber}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareInvoice(context, ref),
            tooltip: context.loc.share,
          ),
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () => _printInvoice(context, ref),
            tooltip: 'Imprimer',
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _confirmDelete(context, ref),
            tooltip: 'Supprimer',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // PDF Preview
            Container(
              height: 500,
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: PdfPreview(
                  build: (format) => _generatePdf(format, ref),
                  canChangePageFormat: false,
                  canChangeOrientation: false,
                  canDebug: false,
                  allowPrinting: true,
                  allowSharing: true,
                ),
              ),
            ),

            // Invoice Details Card
            Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Détails de la facture',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildDetailRow('Numéro', invoice.invoiceNumber, theme),
                    _buildDetailRow(
                      'Date d\'émission',
                      dateFormat.format(invoice.issueDate),
                      theme,
                    ),
                    _buildDetailRow(
                      'Date d\'échéance',
                      invoice.dueDate != null
                          ? dateFormat.format(invoice.dueDate!)
                          : 'N/A',
                      theme,
                    ),
                    _buildDetailRow(
                      'Statut',
                      _getStatusText(invoice.status),
                      theme,
                      valueColor: _getStatusColor(invoice.status),
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      'Montant total',
                      currencyFormat.format(invoice.totalAmount),
                      theme,
                      isBold: true,
                    ),
                  ],
                ),
              ),
            ),

            // Items List
            Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Articles',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...invoice.items.map(
                      (item) => _buildItemRow(item, currencyFormat, theme),
                    ),
                  ],
                ),
              ),
            ),

            // Notes
            if (invoice.notes != null && invoice.notes!.isNotEmpty)
              Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notes',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(invoice.notes!),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 80),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _downloadPdf(context, ref),
        icon: const Icon(Icons.download),
        label: const Text('Télécharger PDF'),
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value,
    ThemeData theme, {
    Color? valueColor,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemRow(
    InvoiceItem item,
    NumberFormat currencyFormat,
    ThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.description,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${item.quantity} × ${currencyFormat.format(item.unitPrice)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                currencyFormat.format(item.total),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'paid':
        return 'Payée';
      case 'pending':
        return 'En attente';
      case 'overdue':
        return 'En retard';
      case 'draft':
        return 'Brouillon';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'paid':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'overdue':
        return Colors.red;
      case 'draft':
        return Colors.grey;
      default:
        return Colors.black;
    }
  }

  Future<Uint8List> _generatePdf(PdfPageFormat format, WidgetRef ref) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('dd/MM/yyyy');

    // Load a font that supports special characters (like €)
    final font = await PdfGoogleFonts.openSansRegular();
    final boldFont = await PdfGoogleFonts.openSansBold();
    final italicFont = await PdfGoogleFonts.openSansItalic();

    // Use standard Euro symbol
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

    // Load company profile
    final companyProfileAsync = ref.read(companyProfileProvider);
    final companyProfile = companyProfileAsync.value;

    // Load client data safely
    final clientsAsync = ref.read(clientsProvider);
    Client? client;
    try {
      client = clientsAsync.value?.firstWhere((c) => c.id == invoice.clientId);
    } catch (_) {
      // Client not found, we will display a placeholder
      client = null;
    }

    // Calculate subtotal and TVA
    double subtotal = 0;
    double totalTva = 0;
    for (var item in invoice.items) {
      final itemSubtotal = item.quantity * item.unitPrice;
      subtotal += itemSubtotal;
      totalTva += itemSubtotal * (item.tvaRate / 100);
    }

    pdf.addPage(
      pw.Page(
        pageFormat: format,
        theme: pw.ThemeData.withFont(
          base: font,
          bold: boldFont,
          italic: italicFont,
        ),
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header with Company Info
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Company Details
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        if (companyProfile != null) ...[
                          pw.Text(
                            companyProfile.companyName,
                            style: pw.TextStyle(
                              fontSize: 18,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.blue900,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          if (companyProfile.legalForm != null)
                            pw.Text(
                              companyProfile.legalForm!,
                              style: const pw.TextStyle(
                                fontSize: 10,
                                color: PdfColors.grey700,
                              ),
                            ),
                          if (companyProfile.address != null)
                            pw.Text(
                              companyProfile.fullAddress,
                              style: const pw.TextStyle(
                                fontSize: 9,
                                color: PdfColors.grey700,
                              ),
                            ),
                          if (companyProfile.phone != null ||
                              companyProfile.email != null) ...[
                            pw.SizedBox(height: 2),
                            if (companyProfile.phone != null)
                              pw.Text(
                                'Tél: ${companyProfile.phone}',
                                style: const pw.TextStyle(fontSize: 9),
                              ),
                            if (companyProfile.email != null)
                              pw.Text(
                                'Email: ${companyProfile.email}',
                                style: const pw.TextStyle(fontSize: 9),
                              ),
                          ],
                          pw.SizedBox(height: 4),
                          pw.Text(
                            companyProfile.legalIdentification,
                            style: const pw.TextStyle(
                              fontSize: 8,
                              color: PdfColors.grey600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Invoice Title
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        decoration: pw.BoxDecoration(
                          color: PdfColors.blue900,
                          borderRadius: pw.BorderRadius.circular(8),
                        ),
                        child: pw.Text(
                          'FACTURE',
                          style: pw.TextStyle(
                            fontSize: 24,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        'N° ${invoice.invoiceNumber}',
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Date: ${dateFormat.format(invoice.issueDate)}',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                      pw.Text(
                        'Échéance: ${invoice.dueDate != null ? dateFormat.format(invoice.dueDate!) : "N/A"}',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),

              pw.SizedBox(height: 30),

              // Client Information
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: pw.BorderRadius.circular(8),
                  color: PdfColors.grey50,
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'FACTURÉ À:',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue900,
                      ),
                    ),
                    pw.SizedBox(height: 6),
                    if (client != null) ...[
                      pw.Text(
                        client.name,
                        style: pw.TextStyle(
                          fontSize: 12,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      if (client.address != null)
                        pw.Text(
                          client.address!,
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      if (client.siret != null)
                        pw.Text(
                          'SIRET: ${client.siret}',
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                      if (client.vatNumber != null)
                        pw.Text(
                          'TVA: ${client.vatNumber}',
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                    ] else ...[
                      pw.Text(
                        'Client inconnu ou supprimé',
                        style: pw.TextStyle(
                          fontSize: 12,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.red900,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              pw.SizedBox(height: 20),

              // Items Table
              pw.Table(
                border: pw.TableBorder.all(
                  color: PdfColors.grey400,
                  width: 0.5,
                ),
                columnWidths: {
                  0: const pw.FlexColumnWidth(3),
                  1: const pw.FlexColumnWidth(1),
                  2: const pw.FlexColumnWidth(1.5),
                  3: const pw.FlexColumnWidth(1),
                  4: const pw.FlexColumnWidth(1.5),
                },
                children: [
                  // Header
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(
                      color: PdfColors.blue900,
                    ),
                    children: [
                      _pdfTableCell(
                        'Description',
                        isHeader: true,
                        isWhite: true,
                      ),
                      _pdfTableCell('Qté', isHeader: true, isWhite: true),
                      _pdfTableCell('P.U. HT', isHeader: true, isWhite: true),
                      _pdfTableCell('TVA', isHeader: true, isWhite: true),
                      _pdfTableCell('Total TTC', isHeader: true, isWhite: true),
                    ],
                  ),
                  // Items
                  ...invoice.items.map(
                    (item) => pw.TableRow(
                      decoration: const pw.BoxDecoration(
                        color: PdfColors.white,
                      ),
                      children: [
                        _pdfTableCell(item.description),
                        _pdfTableCell(item.quantity.toString()),
                        _pdfTableCell(currencyFormat.format(item.unitPrice)),
                        _pdfTableCell('${item.tvaRate}%'),
                        _pdfTableCell(currencyFormat.format(item.total)),
                      ],
                    ),
                  ),
                ],
              ),

              pw.SizedBox(height: 20),

              // Totals
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Container(
                    width: 250,
                    padding: const pw.EdgeInsets.all(12),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey300),
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Column(
                      children: [
                        _pdfTotalRow(
                          'Sous-total HT',
                          currencyFormat.format(subtotal),
                        ),
                        _pdfTotalRow('TVA', currencyFormat.format(totalTva)),
                        pw.Divider(color: PdfColors.grey400),
                        _pdfTotalRow(
                          'Total TTC',
                          currencyFormat.format(invoice.totalAmount),
                          isBold: true,
                          fontSize: 14,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              pw.Spacer(),

              // Notes
              if (invoice.notes != null && invoice.notes!.isNotEmpty) ...[
                pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.blue50,
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Notes:',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        invoice.notes!,
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 12),
              ],

              // Legal Mentions
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'CONDITIONS DE PAIEMENT ET MENTIONS LÉGALES',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 9,
                        color: PdfColors.blue900,
                      ),
                    ),
                    pw.SizedBox(height: 6),
                    pw.Text(
                      'Paiement à ${invoice.paymentTermsDays} jours${invoice.dueDate != null ? ", soit le ${dateFormat.format(invoice.dueDate!)}" : ""}.',
                      style: const pw.TextStyle(fontSize: 8),
                    ),
                    pw.Text(
                      'En cas de retard de paiement, seront exigibles, conformément à l\'article L441-10 du code de commerce, une indemnité calculée sur la base de trois fois le taux de l\'intérêt légal en vigueur ainsi qu\'une indemnité forfaitaire pour frais de recouvrement de ${currencyFormat.format(invoice.recoveryFee)}.',
                      style: const pw.TextStyle(fontSize: 8),
                    ),
                    if (companyProfile?.isTvaExempt == true &&
                        companyProfile?.tvaExemptionReason != null) ...[
                      pw.SizedBox(height: 4),
                      pw.Text(
                        companyProfile!.tvaExemptionReason!,
                        style: pw.TextStyle(
                          fontSize: 8,
                          fontStyle: pw.FontStyle.italic,
                        ),
                      ),
                    ],
                    if (companyProfile?.rcsCity != null &&
                        companyProfile?.rcsNumber != null) ...[
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'RCS ${companyProfile!.rcsCity} ${companyProfile.rcsNumber}',
                        style: const pw.TextStyle(fontSize: 8),
                      ),
                    ],
                    if (companyProfile?.capital != null) ...[
                      pw.Text(
                        'Capital social: ${currencyFormat.format(companyProfile!.capital)}',
                        style: const pw.TextStyle(fontSize: 8),
                      ),
                    ],
                  ],
                ),
              ),

              pw.SizedBox(height: 10),

              // Bank Details
              if (companyProfile?.iban != null) ...[
                pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.blue200),
                    borderRadius: pw.BorderRadius.circular(6),
                    color: PdfColors.blue50,
                  ),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'COORDONNÉES BANCAIRES',
                              style: pw.TextStyle(
                                fontWeight: pw.FontWeight.bold,
                                fontSize: 9,
                                color: PdfColors.blue900,
                              ),
                            ),
                            pw.SizedBox(height: 4),
                            if (companyProfile?.bankName != null)
                              pw.Text(
                                'Banque: ${companyProfile!.bankName}',
                                style: const pw.TextStyle(fontSize: 8),
                              ),
                            pw.Text(
                              'IBAN: ${companyProfile!.iban}',
                              style: const pw.TextStyle(fontSize: 8),
                            ),
                            if (companyProfile?.bic != null)
                              pw.Text(
                                'BIC: ${companyProfile!.bic}',
                                style: const pw.TextStyle(fontSize: 8),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Footer
              if (companyProfile?.invoiceFooterText != null) ...[
                pw.SizedBox(height: 10),
                pw.Center(
                  child: pw.Text(
                    companyProfile!.invoiceFooterText!,
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontStyle: pw.FontStyle.italic,
                      color: PdfColors.grey600,
                    ),
                    textAlign: pw.TextAlign.center,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _pdfTableCell(
    String text, {
    bool isHeader = false,
    bool isWhite = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          fontSize: isHeader ? 12 : 10,
          color: isWhite ? PdfColors.white : PdfColors.black,
        ),
      ),
    );
  }

  pw.Widget _pdfTotalRow(
    String label,
    String value, {
    bool isBold = false,
    double fontSize = 12,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _printInvoice(BuildContext context, WidgetRef ref) async {
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) => _generatePdf(format, ref),
    );
  }

  Future<void> _shareInvoice(BuildContext context, WidgetRef ref) async {
    await Printing.sharePdf(
      bytes: await _generatePdf(PdfPageFormat.a4, ref),
      filename: 'facture_${invoice.invoiceNumber}.pdf',
    );
  }

  Future<void> _downloadPdf(BuildContext context, WidgetRef ref) async {
    final bytes = await _generatePdf(PdfPageFormat.a4, ref);
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'facture_${invoice.invoiceNumber}.pdf',
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Voulez-vous vraiment supprimer cette facture ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      try {
        await ref.read(invoiceRepositoryProvider).deleteInvoice(invoice.id);
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Facture supprimée')));
          ref.invalidate(invoicesProvider); // Refresh list
          context.pop(); // Go back to list
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur lors de la suppression: $e')),
          );
        }
      }
    }
  }
}
