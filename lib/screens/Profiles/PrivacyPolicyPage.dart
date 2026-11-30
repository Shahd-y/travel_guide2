import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Handle both real newlines and literal \n sequences
    final content = l10n.privacyPolicyContent.replaceAll('\\n', '\n');
    final lines = content.split('\n');

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.privacyPolicyTitle),
        backgroundColor: Colors.deepOrangeAccent,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: lines.map((line) => _PolicyTextLine(
            text: line.trim(),
            isMainTitle: l10n.privacyPolicyTitle,
          )).toList(),
        ),
      ),
    );
  }
}

class _PolicyTextLine extends StatelessWidget {
  final String text;
  final String isMainTitle;

  const _PolicyTextLine({required this.text, required this.isMainTitle});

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
