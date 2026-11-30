import 'dart:async';
import 'package:flutter/material.dart';

import 'HomeScreen.dart';
import 'Home.dart';
import 'package:travel_guide/Services/auth_service.dart';

//  استيرادات الجهة التجارية
import 'package:travel_guide/business/dashboard/business_main.dart';
import 'package:travel_guide/business/dashboard/hotel_dashboard.dart';
import 'package:travel_guide/business/dashboard/restaurant_dashboard.dart';

class Start extends StatefulWidget {
  const Start({super.key});

  @override
  State<Start> createState() => _StartState();
}

class _StartState extends State<Start> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    //  Animation setup
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _scaleAnimation = Tween<double>(
      begin: 0.7,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _controller.forward();

    //  تحقق من الجلسة وانتقل
    _checkSessionAndNavigate();
  }

  //  التحقق من الجلسة المحفوظة
  Future<void> _checkSessionAndNavigate() async {
    // انتظر 3 ثوانٍ (وقت السبلاش)
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    // اقرأ البيانات المحفوظة
    final session = await AuthService.getSessionData();
    final token = session['token'] ?? '';
    final accountType = session['account_type'] ?? 'user';

    Widget nextScreen;

    if (token.isEmpty) {
      //  لا يوجد توكن  شاشة البداية (تسجيل/دخول)
      nextScreen = const HomeScreen();
    } else if (accountType == 'user') {
      //  يوزر عادي  للصفحة الرئيسية
      nextScreen = const Home();
    } else {
      //  جهة تجارية  يبني BusinessManager من المحفوظ
      final businessType = session['business_type'] ?? 'hotel';
      final businessName = session['business_name'] ?? '';
      final businessImage = session['business_image'] ?? '';
      final userName = session['user_name'] ?? '';
      final userEmail = session['user_email'] ?? '';
      final userId = session['user_id'] ?? '';
      final placeId = session['business_place_id'] ?? '';
      final profileId = session['business_profile_id'] ?? '';
      final rating = double.tryParse(session['business_rating'] ?? '0') ?? 0.0;
      final reviews = int.tryParse(session['business_reviews'] ?? '0') ?? 0;

      final manager = BusinessManager(
        id: userId,
        placeId: placeId, 
        profileId: profileId,
        name: userName,
        email: userEmail,
        businessType: businessType,
        businessName: businessName,
        businessImage: businessImage,
        phone: session['user_phone'] ?? '',
        rating: rating,
        totalReviews: reviews,
      );

      nextScreen = businessType == 'hotel'
          ? HotelDashboard(manager: manager)
          : RestaurantDashboard(manager: manager);
    }

    // انتقل مع fade transition
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 800),
        pageBuilder: (_, _, _) => nextScreen,
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepOrangeAccent,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.travel_explore,
                  size: 110,
                  color: Colors.white,
                ),
                const SizedBox(height: 30),
                Text(
                  'Syria Guide',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Explore • Discover • Enjoy',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 25),
                const CircularProgressIndicator(color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
