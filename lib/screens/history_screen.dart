import 'package:flutter/material.dart';
import '../data.dart';
import '../widgets.dart';
import 'results_screen.dart';

// ListView.builder of saved analyses. Swipe an item to delete it.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  void deleteItem(int index) {
    final removed = history[index];
    setState(() {
      history.removeAt(index);
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Analysis deleted'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () {
              setState(() {
                history.insert(index.clamp(0, history.length).toInt(), removed);
              });
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return medicalPage(Scaffold(
      appBar: AppBar(title: const Text('Analysis History')),
      drawer: const AppDrawer(),
      body: medicalContent(
        Column(
          children: [
            if (MediaQuery.sizeOf(context).height > 450)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: medicalPhoto('assets/images/clinical_report.png'),
              ),
            Expanded(
              child: history.isEmpty
            ? const Center(child: Text('No analyses yet.'))
            : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: history.length,
                itemBuilder: (context, index) {
                  final item = history[index];
                  final names = item.medications.map((m) => m.name).join(', ');
  
                  return Dismissible(
                    key: ObjectKey(item),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      color: Colors.red,
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    onDismissed: (_) => deleteItem(index),
                    child: Card(
                      child: ListTile(
                        title: Text(
                          names,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${item.date}\n${item.medications.length} medications',
                        ),
                        isThreeLine: true,
                        trailing: SeverityBadge(level: item.severity),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ResultsScreen(record: item),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        maxWidth: 720,
      ),
    ));
  }
}
