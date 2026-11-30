import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';

class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final List<_FaqItem> faqs = [
      _FaqItem(
        question: l10n.faq1Q,
        answer: l10n.faq1A,
      ),
      _FaqItem(
        question: l10n.faq2Q,
        answer: l10n.faq2A,
      ),
      _FaqItem(
        question: l10n.faq3Q,
        answer: l10n.faq3A,
      ),
      _FaqItem(
        question: l10n.faq4Q,
        answer: l10n.faq4A,
      ),
      _FaqItem(
        question: l10n.faq5Q,
        answer: l10n.faq5A,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.helpCenter)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.faqs,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...faqs.map(
            (faq) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              child: ExpansionTile(
                textColor: Colors.deepOrangeAccent,
                collapsedTextColor: Colors.black,
                title: Text(
                  faq.question,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Text(
                      faq.answer,
                      style: const TextStyle(height: 1.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FaqItem {
  const _FaqItem({required this.question, required this.answer});

  final String question;
  final String answer;
}
