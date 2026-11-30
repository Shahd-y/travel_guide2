import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:travel_guide/l10n/generated/app_localizations.dart';
import '../../Services/language_service.dart';
import '../../Services/api_client.dart';
import '../../providers/language_provider.dart';

class LanguageSetting extends StatefulWidget {
  const LanguageSetting({super.key});

  @override
  State<LanguageSetting> createState() => _LanguageSettingState();
}

class _LanguageSettingState extends State<LanguageSetting> {
  static const _supportedCodes = {'en', 'ar'};

  final LanguageService _languageService = LanguageService();

  bool isLoading = true;
  bool isSaving = false;
  String? errorMessage;
  List<LanguageOption> languages = const [];

  @override
  void initState() {
    super.initState();
    loadLanguages();
  }

  Future<void> loadLanguages() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedLanguages = _decodeCachedLanguages(
      prefs.getString(LanguageService.cachedLanguagesKey),
    );

    if (!mounted) return;
    setState(() {
      languages = cachedLanguages.isEmpty
          ? _fallbackLanguages(AppLocalizations.of(context))
          : cachedLanguages;
      isLoading = false;
    });

    await fetchLanguages();
  }

  Future<void> fetchLanguages() async {
    try {
      final data = _filterSupportedLanguages(
        await _languageService.getLanguages(),
      );
      if (!mounted) return;

      if (data.isEmpty) {
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        LanguageService.cachedLanguagesKey,
        jsonEncode(data.map((language) => language.toJson()).toList()),
      );
      if (!mounted) return;

      final selectedCode = context.read<LanguageProvider>().languageCode;
      final selected = _findLanguage(data, selectedCode);
      if (selected != null) {
        await prefs.setString(
          LanguageService.selectedLanguageIdKey,
          selected.id,
        );
      }

      if (!mounted) return;
      setState(() {
        languages = data;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = apiErrorMessage(e);
      });
    }
  }

  Future<void> saveLanguage(LanguageOption language) async {
    final languageProvider = context.read<LanguageProvider>();
    final previousCode = languageProvider.languageCode;
    final previousLanguageId = languageProvider.languageId;

    if (previousCode == language.code || isSaving) {
      return;
    }

    setState(() => isSaving = true);

    try {
      await _languageService.updateLanguage(language);
      if (!mounted) return;

      await languageProvider.setLanguage(
        language.code,
        languageId: language.id,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).languageChangedSuccessfully,
          ),
          backgroundColor: Colors.green,
          duration: const Duration(milliseconds: 700),
        ),
      );
    } catch (e) {
      await languageProvider.setLanguage(
        previousCode,
        languageId: previousLanguageId,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(apiErrorMessage(e)),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  List<LanguageOption> _decodeCachedLanguages(String? cachedValue) {
    if (cachedValue == null || cachedValue.isEmpty) {
      return const [];
    }

    try {
      final decoded = jsonDecode(cachedValue);
      if (decoded is! List) {
        return const [];
      }

      return _filterSupportedLanguages(
        decoded
            .whereType<Map>()
            .map(
              (item) => LanguageOption.fromJson(item.cast<String, dynamic>()),
            )
            .toList(growable: false),
      );
    } catch (_) {
      return const [];
    }
  }

  List<LanguageOption> _filterSupportedLanguages(List<LanguageOption> options) {
    return options
        .where((language) => _supportedCodes.contains(language.code))
        .toList(growable: false);
  }

  List<LanguageOption> _fallbackLanguages(AppLocalizations l10n) {
    return [
      LanguageOption(
        id: '1',
        code: 'en',
        name: l10n.english,
        nativeName: l10n.english,
      ),
      LanguageOption(
        id: '2',
        code: 'ar',
        name: l10n.arabic,
        nativeName: l10n.arabic,
      ),
    ];
  }

  LanguageOption? _findLanguage(List<LanguageOption> options, String code) {
    for (final language in options) {
      if (language.code == code) {
        return language;
      }
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selectedLanguage = context.watch<LanguageProvider>().languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.language)),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.deepOrangeAccent),
            )
          : RefreshIndicator(
              onRefresh: fetchLanguages,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: languages.length + (errorMessage == null ? 0 : 1),
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  if (errorMessage != null && index == 0) {
                    return _LanguageErrorTile(
                      message: errorMessage!,
                      onRetry: fetchLanguages,
                    );
                  }

                  final languageIndex = errorMessage == null
                      ? index
                      : index - 1;
                  final language = languages[languageIndex];
                  final isSelected = language.code == selectedLanguage;

                  return ListTile(
                    leading: language.flag == null || language.flag!.isEmpty
                        ? Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.language, size: 20),
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Image.network(
                              language.flag!,
                              width: 32,
                              height: 24,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.language),
                            ),
                          ),
                    title: Text(language.name),
                    subtitle: Text(language.nativeName),
                    trailing: isSaving && isSelected
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : isSelected
                        ? const Icon(
                            Icons.check_circle,
                            color: Colors.deepOrangeAccent,
                          )
                        : null,
                    onTap: isSaving ? null : () => saveLanguage(language),
                  );
                },
              ),
            ),
    );
  }
}

class _LanguageErrorTile extends StatelessWidget {
  const _LanguageErrorTile({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.cloud_off_outlined, color: Colors.red),
      title: Text(message, style: const TextStyle(color: Colors.red)),
      trailing: TextButton(onPressed: onRetry, child: const Text("Retry")),
    );
  }
}
