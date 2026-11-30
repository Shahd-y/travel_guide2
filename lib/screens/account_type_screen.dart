import 'package:flutter/material.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import 'package:travel_guide/screens/Home.dart';

//  AccountType enum

enum AccountType { traveler, businessOwner }

//  Screen

class AccountTypeScreen extends StatefulWidget {
  /// Data passed from SignUpScreen — will be sent to the API
  final String name;
  final String email;
  final String password;

  const AccountTypeScreen({
    super.key,
    required this.name,
    required this.email,
    required this.password,
  });

  @override
  State<AccountTypeScreen> createState() => _AccountTypeScreenState();
}

class _AccountTypeScreenState extends State<AccountTypeScreen> {
  AccountType? _selected;
  bool _isLoading = false;

  //  Continue handler

  Future<void> _handleContinue() async {
    if (_selected == null) return;

    setState(() => _isLoading = true);

    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (_selected == AccountType.traveler) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const Home()),
        (_) => false,
      );
    } else {
      // مؤقت: انتقال مباشر لل Home
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const Home()),
        (_) => false,
      );
    }
  }

  //  Build
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Back button
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),

                    //  Title
                    Text(
                      AppLocalizations.of(context).allStep,
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      AppLocalizations.of(context).howUseApp,
                      style: TextStyle(fontSize: 17),
                    ),

                    const SizedBox(height: 40),

                    //  Traveler card
                    _AccountTypeCard(
                      type: AccountType.traveler,
                      selected: _selected,
                      icon: Icons.explore_rounded,
                      title: AppLocalizations.of(context).traveler,
                      subtitle: AppLocalizations.of(context).travelerSubtitle,
                      onTap: () =>
                          setState(() => _selected = AccountType.traveler),
                    ),

                    const SizedBox(height: 16),

                    //  Business owner card
                    _AccountTypeCard(
                      type: AccountType.businessOwner,
                      selected: _selected,
                      icon: Icons.storefront_rounded,
                      title: AppLocalizations.of(context).businessOwner,
                      subtitle: AppLocalizations.of(context).businessOwnerSubtitle,
                      onTap: () =>
                          setState(() => _selected = AccountType.businessOwner),
                    ),

                    const SizedBox(height: 12),

                    if (_selected == AccountType.businessOwner)
                      Container(
                        margin: const EdgeInsets.only(top: 4, bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.deepOrangeAccent.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.deepOrangeAccent.withOpacity(0.25),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              color: Colors.deepOrangeAccent,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                AppLocalizations.of(context).businessSetupNote,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.deepOrange.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 32),

                    //  Continue button
                    GestureDetector(
                      onTap: (_selected == null || _isLoading)
                          ? null
                          : _handleContinue,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _selected == null
                              ? Colors.grey.shade400
                              : _isLoading
                              ? Colors.deepOrangeAccent.withOpacity(0.6)
                              : Colors.deepOrangeAccent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  _selected == AccountType.businessOwner
                                      ? AppLocalizations.of(context).continueBusinessSetup
                                      : AppLocalizations.of(context).getStarted,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//  Account type card

class _AccountTypeCard extends StatelessWidget {
  final AccountType type;
  final AccountType? selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AccountTypeCard({
    required this.type,
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  bool get _isSelected => selected == type;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _isSelected ? Colors.deepOrangeAccent : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isSelected ? Colors.deepOrangeAccent : Colors.grey.shade300,
            width: _isSelected ? 2 : 1,
          ),
          boxShadow: _isSelected
              ? [
                  BoxShadow(
                    color: Colors.deepOrangeAccent.withOpacity(0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: _isSelected
                    ? Colors.white.withOpacity(0.2)
                    : Colors.deepOrangeAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                size: 26,
                color: _isSelected ? Colors.white : Colors.deepOrangeAccent,
              ),
            ),

            const SizedBox(width: 16),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _isSelected
                          ? Colors.white
                          : const Color(0xff111827),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: _isSelected
                          ? Colors.white.withOpacity(0.85)
                          : Colors.grey.shade600,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            // Check indicator
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isSelected ? Colors.white : Colors.transparent,
                border: Border.all(
                  color: _isSelected ? Colors.white : Colors.grey.shade400,
                  width: 2,
                ),
              ),
              child: _isSelected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Colors.deepOrange,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
