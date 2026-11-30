import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Services/currency_service.dart';
import '../../Services/api_client.dart';

class CurrencyPage extends StatefulWidget {
  const CurrencyPage({super.key});

  @override
  State<CurrencyPage> createState() => _CurrencyPageState();
}

class _CurrencyPageState extends State<CurrencyPage> {
  final CurrencyService _currencyService = CurrencyService();

  String selectedCurrency = "USD";
  String? selectedCurrencyId;
  bool isLoading = true;
  bool isSaving = false;
  String? errorMessage;
  List<CurrencyOption> currencies = const [
    CurrencyOption(
      id: '1',
      code: 'USD',
      name: 'US Dollar',
      symbol: r'$',
      exchangeRate: 1,
    ),
    CurrencyOption(id: '2', code: 'SYP', name: 'Syrian Pound', symbol: 'SYP'),
  ];

  @override
  void initState() {
    super.initState();
    loadSavedCurrency();
  }

  Future<void> loadSavedCurrency() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedCurrencies = _decodeCachedCurrencies(
      prefs.getString(CurrencyService.cachedCurrenciesKey),
    );

    if (!mounted) return;
    setState(() {
      selectedCurrency =
          prefs.getString(CurrencyService.selectedCurrencyCodeKey) ?? 'USD';
      selectedCurrencyId = prefs.getString(
        CurrencyService.selectedCurrencyIdKey,
      );
      if (cachedCurrencies.isNotEmpty) {
        currencies = cachedCurrencies;
      }
      isLoading = false;
    });

    await fetchCurrencies();
  }

  Future<void> fetchCurrencies() async {
    try {
      final data = await _currencyService.getCurrencies();
      if (data.isEmpty) {
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        CurrencyService.cachedCurrenciesKey,
        jsonEncode(data.map((currency) => currency.toJson()).toList()),
      );

      final selected = _findCurrency(data, selectedCurrency);
      if (selected != null) {
        selectedCurrencyId = selected.id;
        await prefs.setString(
          CurrencyService.selectedCurrencyIdKey,
          selected.id,
        );
      }

      if (!mounted) return;
      setState(() {
        currencies = data;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = apiErrorMessage(e);
      });
    }
  }

  Future<void> saveCurrency(CurrencyOption currency) async {
    if (selectedCurrency == currency.code || isSaving) {
      return;
    }

    final previousCurrency = selectedCurrency;
    final previousCurrencyId = selectedCurrencyId;

    setState(() {
      selectedCurrency = currency.code;
      selectedCurrencyId = currency.id;
      isSaving = true;
    });

    final prefs = await SharedPreferences.getInstance();

    try {
      await _currencyService.updateCurrency(currency);
      await prefs.setString(
        CurrencyService.selectedCurrencyCodeKey,
        currency.code,
      );
      await prefs.setString(CurrencyService.selectedCurrencyIdKey, currency.id);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).currencyChangedTo(currency.code)),
          backgroundColor: Colors.green,
          duration: const Duration(milliseconds: 800),
        ),
      );
    } catch (e) {
      await prefs.setString(
        CurrencyService.selectedCurrencyCodeKey,
        previousCurrency,
      );
      if (previousCurrencyId == null || previousCurrencyId.isEmpty) {
        await prefs.remove(CurrencyService.selectedCurrencyIdKey);
      } else {
        await prefs.setString(
          CurrencyService.selectedCurrencyIdKey,
          previousCurrencyId,
        );
      }

      if (!mounted) return;
      setState(() {
        selectedCurrency = previousCurrency;
        selectedCurrencyId = previousCurrencyId;
      });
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

  List<CurrencyOption> _decodeCachedCurrencies(String? cachedValue) {
    if (cachedValue == null || cachedValue.isEmpty) {
      return const [];
    }

    try {
      final decoded = jsonDecode(cachedValue);
      if (decoded is! List) {
        return const [];
      }

      return decoded
          .whereType<Map>()
          .map((item) => CurrencyOption.fromJson(item.cast<String, dynamic>()))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  CurrencyOption? _findCurrency(List<CurrencyOption> options, String code) {
    for (final currency in options) {
      if (currency.code == code) {
        return currency;
      }
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.currency)),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.deepOrangeAccent),
            )
          : RefreshIndicator(
              onRefresh: fetchCurrencies,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: currencies.length + (errorMessage == null ? 0 : 1),
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  if (errorMessage != null && index == 0) {
                    return _CurrencyErrorBanner(
                      message: errorMessage!,
                      onRetry: fetchCurrencies,
                    );
                  }

                  final currencyIndex = errorMessage == null
                      ? index
                      : index - 1;
                  final currency = currencies[currencyIndex];
                  final isSelected = currency.code == selectedCurrency;

                  return _CurrencyTile(
                    currency: currency,
                    isSelected: isSelected,
                    isSaving: isSaving,
                    onTap: () => saveCurrency(currency),
                  );
                },
              ),
            ),
    );
  }
}

class _CurrencyErrorBanner extends StatelessWidget {
  const _CurrencyErrorBanner({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.06),
        border: Border.all(color: Colors.red.withOpacity(0.25)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_outlined, color: Colors.red),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: const TextStyle(color: Colors.red)),
          ),
          TextButton(onPressed: onRetry, child: Text(AppLocalizations.of(context).retry)),
        ],
      ),
    );
  }
}

class _CurrencyTile extends StatelessWidget {
  const _CurrencyTile({
    required this.currency,
    required this.isSelected,
    required this.isSaving,
    required this.onTap,
  });

  final CurrencyOption currency;
  final bool isSelected;
  final bool isSaving;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isSaving ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? Colors.deepOrangeAccent : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isSelected
              ? Colors.deepOrangeAccent.withOpacity(0.05)
              : Colors.white,
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.deepOrangeAccent.withOpacity(0.1)
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  currency.symbol.isEmpty ? currency.code : currency.symbol,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.deepOrangeAccent : Colors.black,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    currency.name.isEmpty ? currency.code : currency.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? Colors.deepOrangeAccent
                          : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    currency.code,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            if (isSaving && isSelected)
              const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (isSelected)
              const Icon(Icons.check_circle, color: Colors.deepOrangeAccent),
          ],
        ),
      ),
    );
  }
}
