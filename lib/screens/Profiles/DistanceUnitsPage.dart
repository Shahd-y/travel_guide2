import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DistanceUnitsPage extends StatefulWidget {
  const DistanceUnitsPage({super.key});

  @override
  State<DistanceUnitsPage> createState() => _DistanceUnitsPageState();
}

class _DistanceUnitsPageState extends State<DistanceUnitsPage> {
  String selectedUnit = "km"; // القيمة الافتراضية
  bool isLoading = true;

  final List<Map<String, String>> units = [
    {"code": "km", "name": "Kilometers", "desc": "Kilometer — Metric System"},
    {"code": "mi", "name": "Miles", "desc": "Mile — Imperial System"},
  ];

  @override
  void initState() {
    super.initState();
    loadSavedUnit();
  }

  Future<void> loadSavedUnit() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      setState(() {
        selectedUnit = prefs.getString('distance_unit') ?? 'km';
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  Future<void> saveUnit(String code) async {
    if (selectedUnit == code) return; // لا تعيد الحفظ إذا لم يتغير

    setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('distance_unit', code);

      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      setState(() => selectedUnit = code);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).distanceUnitChangedTo(code)),
          backgroundColor: Colors.green,
          duration: const Duration(milliseconds: 500),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      //  إذا فشل يرجع القيمة السابقة
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('distance_unit', selectedUnit);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: ${e.toString()}"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final List<Map<String, String>> units = [
      {"code": "km", "name": l10n.kilometers, "desc": l10n.kilometersDesc},
      {"code": "mi", "name": l10n.miles, "desc": l10n.milesDesc},
    ];

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 239, 224, 202),
      appBar: AppBar(title: Text(l10n.distanceUnits)),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.deepOrangeAccent),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: units.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final unit = units[index];
                final isSelected = unit["code"] == selectedUnit;

                return GestureDetector(
                  onTap: () => saveUnit(unit["code"]!),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isSelected
                            ? Colors.deepOrangeAccent
                            : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      color: isSelected
                          ? Colors.deepOrangeAccent.withOpacity(0.05)
                          : Colors.white,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                unit["name"]!,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.deepOrangeAccent
                                      : Colors.black,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                unit["desc"]!,
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_circle,
                            color: Colors.deepOrangeAccent,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

//  كيف نستخدم الوحدة في أي صفحة أخرى

//  final prefs = await SharedPreferences.getInstance();
//  final unit = prefs.getString('distance_unit') ?? 'km';

//  Text("Distance: 5 $unit")
//  Distance: 5 km  أو  Distance: 5 mi
