import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';

class TermsOfServicePage extends StatelessWidget {
  const TermsOfServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final content = l10n.termsOfServiceContent.replaceAll('\\n', '\n');
    final lines = content.split('\n');

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.termsOfServiceTitle),
        backgroundColor: Colors.deepOrangeAccent,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: lines.map((line) => _TermsTextLine(
            text: line.trim(),
            isMainTitle: l10n.termsOfServiceTitle,
          )).toList(),
        ),
      ),
    );
  }
}

class _TermsTextLine extends StatelessWidget {
  final String text;
  final String isMainTitle;

  const _TermsTextLine({required this.text, required this.isMainTitle});

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox(height: 12);

    final bool isHeading = RegExp(r'^\d+[.\-) ]').hasMatch(text) || 
                          text.toLowerCase() == isMainTitle.toLowerCase();
    
    final bool isMetadata = text.toLowerCase().contains('last updated') || 
                            text.toLowerCase().contains('آخر تحديث');

    return Padding(
      padding: EdgeInsets.only(top: isHeading ? 16 : 4, bottom: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: isHeading ? 18 : 15,
          fontWeight: isHeading ? FontWeight.bold : FontWeight.normal,
          color: isHeading ? Colors.deepOrangeAccent : (isMetadata ? Colors.grey : Colors.black87),
          fontStyle: isMetadata ? FontStyle.italic : FontStyle.normal,
          height: 1.6,
        ),
      ),
    );
  }
}
