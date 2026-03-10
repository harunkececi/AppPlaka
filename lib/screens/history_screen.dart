import 'package:flutter/material.dart';

import '../models/plate_analysis.dart';
import '../services/history_store.dart';
import 'analysis_screen.dart';

/// Basit bir bellek içi liste ile son analizleri gösteren ekran.
///
/// Gerçek bir uygulamada bu veriler kalıcı depolamada tutulmalıdır.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  Widget build(BuildContext context) {
    final items = HistoryStore.instance.items;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Son Analizler'),
      ),
      body: items.isEmpty
          ? const Center(
              child: Text('Henüz analiz geçmişi yok.'),
            )
          : ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = items[index];
                final isOriginal = item.result == PlateType.original;
                final color =
                    isOriginal ? Colors.green : Colors.red;

                return ListTile(
                  title: Text(item.plateText),
                  subtitle: Text(
                    '${item.resultLabel} • ${item.confidencePercent}',
                  ),
                  leading: Icon(
                    isOriginal ? Icons.verified : Icons.warning_amber_rounded,
                    color: color,
                  ),
                  trailing: Text(
                    '${item.createdAt.hour.toString().padLeft(2, '0')}:'
                    '${item.createdAt.minute.toString().padLeft(2, '0')}',
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AnalysisScreen(analysis: item),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}

