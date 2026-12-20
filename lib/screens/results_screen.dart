import 'package:flutter/material.dart';
import '../data.dart';
import '../widgets.dart';

// Receives the selected AnalysisRecord through its constructor.
class ResultsScreen extends StatelessWidget {
  final AnalysisRecord record;

  const ResultsScreen({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    return medicalPage(Scaffold(
      appBar: AppBar(title: const Text('Analysis Results')),
      body: medicalContent(
        ListView(
          padding: const EdgeInsets.all(20),
          children: [
            medicalPhoto('assets/images/clinical_report.png'),
            const SizedBox(height: 16),
            Row(
              children: [
                SeverityBadge(level: record.severity),
                const SizedBox(width: 12),
                Expanded(child: Text(record.date)),
              ],
            ),
            const SizedBox(height: 12),
            SectionCard(title: 'Summary', child: Text(record.summary)),
            SectionCard(
              title: 'Medicines checked (${record.medications.length})',
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final m in record.medications) Chip(label: Text(m.name)),
                ],
              ),
            ),
            SectionCard(
              title: 'Interactions found (${record.interactions.length})',
              child: record.interactions.isEmpty
                  ? const Text('No known interactions found.')
                  : Column(
                      children: [
                        for (final item in record.interactions)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(item.drugs),
                            subtitle: item.detail.isEmpty
                                ? null
                                : Text(
                                    item.detail,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                            trailing: SeverityBadge(level: item.severity),
                          ),
                      ],
                    ),
            ),
            SectionCard(
              title: 'Questions for your doctor',
              child: Column(
                children: [
                  for (final q in record.questions)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.help_outline,
                        color: Colors.deepPurple,
                      ),
                      title: Text(q),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back'),
            ),
          ],
        ),
        maxWidth: 720,
      ),
    ));
  }
}
