import 'package:flutter/material.dart';

import '../models/plate_analysis.dart';

class AnalysisScreen extends StatelessWidget {
  const AnalysisScreen({
    super.key,
    required this.analysis,
  });

  final PlateAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final isOriginal = analysis.result == PlateType.original;
    final color = isOriginal ? Colors.green : Colors.red;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analiz Sonucu'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Plaka:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              analysis.plateText.isEmpty
                  ? 'Plaka okunamadı'
                  : analysis.plateText,
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 24),
            const Text(
              'Sonuç:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  isOriginal ? Icons.verified : Icons.warning_amber_rounded,
                  color: color,
                ),
                const SizedBox(width: 8),
                Text(
                  analysis.resultLabel,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Güven oranı:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              analysis.confidencePercent,
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 24),
            const Text(
              'Analiz detayları:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      itemCount: analysis.details.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final detail = analysis.details[index];

                        IconData icon;
                        Color iconColor;

                        if (detail.startsWith('TR bandı tespit edildi')) {
                          icon = Icons.flag;
                          iconColor = Colors.blueAccent;
                        } else if (detail.startsWith('TR bandı bulunamadı')) {
                          icon = Icons.flag_outlined;
                          iconColor = Colors.grey;
                        } else if (detail.startsWith('Font kalınlığı standart görünüyor')) {
                          icon = Icons.text_fields;
                          iconColor = Colors.green;
                        } else if (detail.startsWith('Font kalınlığı standart dışı görünüyor')) {
                          icon = Icons.text_fields;
                          iconColor = Colors.redAccent;
                        } else if (detail.startsWith('Karakter aralığı normal')) {
                          icon = Icons.space_bar;
                          iconColor = Colors.green;
                        } else if (detail.startsWith('Karakter aralığı uyumsuz')) {
                          icon = Icons.space_bar;
                          iconColor = Colors.orange;
                        } else if (detail.startsWith('Karakter hizalanması düzgün')) {
                          icon = Icons.straighten;
                          iconColor = Colors.green;
                        } else if (detail.startsWith('Karakter hizalanması dengesiz')) {
                          icon = Icons.straighten;
                          iconColor = Colors.redAccent;
                        } else if (detail.startsWith('Orta bölgede hologram benzeri desen tespit edildi')) {
                          icon = Icons.brightness_5;
                          iconColor = Colors.blueGrey;
                        } else if (detail.startsWith('Orta bölgede belirgin hologram deseni görülmedi')) {
                          icon = Icons.brightness_5_outlined;
                          iconColor = Colors.grey;
                        } else if (detail.startsWith('Alt orta bölgede mühür/damga benzeri desen tespit edildi')) {
                          icon = Icons.verified;
                          iconColor = Colors.teal;
                        } else if (detail.startsWith('Alt orta bölgede belirgin mühür/damga deseni görülmedi')) {
                          icon = Icons.verified_outlined;
                          iconColor = Colors.grey;
                        } else {
                          icon = Icons.info_outline;
                          iconColor = Theme.of(context).colorScheme.primary;
                        }

                        return ListTile(
                          dense: true,
                          leading: Icon(icon, color: iconColor),
                          title: Text(detail),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Bu uygulama yalnızca bilgilendirme amaçlıdır; sonuçlar resmi kurum kararlarının yerine geçmez.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Not: Eski (2024 öncesi) orijinal plakalarda karekod bulunmaz. '
                    'Karekod zorunluluğu 1 Ocak 2024 sonrası tescil edilen yeni plakalar için geçerlidir.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

