// ============================================================
// business_main.dart
// ============================================================

import 'dart:io';
import 'package:flutter/material.dart';


class BusinessManager {
  final String id;
  final String name;
  final String email;
  final String businessType;
  final String businessName;
  final String businessImage;
  final String phone;
  final double rating;
  final int totalReviews;

  // ✅ placeId: معرّف الفندق/المطعم في قاعدة البيانات — يطابق hotel.id عند المستخدم
  final String placeId;
  
  // ✅ profileId: معرّف الملف التجاري (business_profiles.id)
  final String profileId;

  File? localProfileImage;

  BusinessManager({
    required this.id,
    required this.name,
    required this.email,
    required this.businessType,
    required this.businessName,
    required this.businessImage,
    required this.phone,
    required this.rating,
    required this.totalReviews,
    required this.placeId, 
    required this.profileId,
    this.localProfileImage,
  });

  bool get isHotelManager => businessType == 'hotel';
  bool get isRestaurantManager => businessType == 'restaurant';

  ImageProvider get profileImageProvider {
    if (localProfileImage != null) return FileImage(localProfileImage!);
    if (businessImage.isNotEmpty && businessImage.startsWith('http')) {
      return NetworkImage(businessImage);
    }
    return const AssetImage('images/icon1.jpg');
  }

  factory BusinessManager.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map
        ? (json['user'] as Map).cast<String, dynamic>()
        : json;
    final profile = json['profile'] is Map
        ? (json['profile'] as Map).cast<String, dynamic>()
        : json;
    final place = json['hotel'] is Map
        ? (json['hotel'] as Map).cast<String, dynamic>()
        : json['restaurant'] is Map
        ? (json['restaurant'] as Map).cast<String, dynamic>()
        : <String, dynamic>{};
    return BusinessManager(
      id: user['id']?.toString() ?? profile['user_id']?.toString() ?? '',
      name: user['name']?.toString() ?? '',
      email: user['email']?.toString() ?? profile['email']?.toString() ?? '',
      businessType: profile['business_type']?.toString() ?? 'hotel',
      businessName: profile['business_name']?.toString() ?? place['name']?.toString() ?? '',
      businessImage: profile['logo']?.toString() ?? place['image']?.toString() ?? '',
      phone: profile['phone_number']?.toString() ?? user['phone']?.toString() ?? '',
      rating: double.tryParse((place['rating'] ?? json['rating'] ?? 0).toString()) ?? 0,
      totalReviews: int.tryParse((json['total_reviews'] ?? 0).toString()) ?? 0,
      // API_FIELD: الـ API يرجع place_id مرتبط بالفندق
      placeId: place['id']?.toString() ?? json['place_id']?.toString() ?? '',
      profileId: profile['id']?.toString() ?? json['business_profile_id']?.toString() ?? '',
    );
  }
}

String detectBusinessTypeFromEmail(String email) {
  if (email.contains('hotel') || email.contains('htl')) return 'hotel';
  if (email.contains('restaurant') ||
      email.contains('rst') ||
      email.contains('cafe')) {
    return 'restaurant';
  }
  return 'hotel';
}
