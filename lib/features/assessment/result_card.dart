import 'package:flutter/material.dart';
import '../../models/mcq.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

class ResultCard extends StatelessWidget {
  const ResultCard({super.key, required this.session});

  final MCQSession session;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('${session.scorePercent}/100', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const Spacer(),
              _chip(context, session.category),
              const SizedBox(width: 8),
              _chip(context, session.subtopic),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: session.badges.map((b) => _badge(context, b)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text, style: TextStyle(color: Theme.of(context).colorScheme.primary)),
    );
  }

  Widget _badge(BuildContext context, String b) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.military_tech, size: 14, color: Colors.amber),
          const SizedBox(width: 6),
          Text(b, style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

Future<void> shareResultPdf(MCQSession session) async {
  final pdf = pw.Document();
  pdf.addPage(
    pw.Page(
      build: (pw.Context context) {
        return pw.Container(
          padding: const pw.EdgeInsets.all(24),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Assessment Result', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),
              pw.Text('Category: ${session.category} • ${session.subtopic} • Difficulty: ${session.difficulty.name}'),
              pw.SizedBox(height: 16),
              pw.Text('Score: ${session.scorePercent}/100', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 12),
              if (session.badges.isNotEmpty)
                pw.Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: session.badges.map((b) => pw.Container(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.amber100,
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Text(b, style: const pw.TextStyle(color: PdfColors.amber800)),
                  )).toList(),
                ),
            ],
          ),
        );
      },
    ),
  );

  final bytes = await pdf.save();
  await Printing.sharePdf(bytes: bytes, filename: 'assessment_result.pdf');
}


