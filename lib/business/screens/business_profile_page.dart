import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';

import 'package:travel_guide/business/dashboard/business_main.dart';
import 'package:travel_guide/l10n/generated/app_localizations.dart';
import '../../Services/business_service.dart';
import '../../Services/api_client.dart';
import '../../Services/auth_service.dart';

// ============================================================
// BusinessProfilePage — صفحة الملف التجاري
// تعرض ويسمح بتعديل: اسم النشاط، الوصف، ساعات العمل، معلومات التواصل
// API_PROFILE: GET  /api/business/me
// API_UPDATE:  PUT  /api/business/me
// API_PHOTO:   POST /api/business/me/photo
// ============================================================

class BusinessProfilePage extends StatefulWidget {
  final String businessType; // 'hotel' | 'restaurant'
  final BusinessManager manager; // 'hotel' | 'restaurant'

  const BusinessProfilePage({
    super.key,
    required this.manager,
    required this.businessType,
  });

  @override
  State<BusinessProfilePage> createState() => _BusinessProfilePageState();
}

class _BusinessProfilePageState extends State<BusinessProfilePage> {
  bool _isLoading = true;
  bool _isSaving = false;
  File? _coverImage;
  final _picker = ImagePicker();
  final BusinessService _businessService = BusinessService();
  String? _errorMessage;

  // Controllers
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _websiteController = TextEditingController();
  final _priceRangeController = TextEditingController();

  // Working Hours (Internal English keys for backend consistency)
  final Map<String, Map<String, String>> _workingHours = {
    'Monday': {'open': '08:00', 'close': '22:00', 'closed': 'false'},
    'Tuesday': {'open': '08:00', 'close': '22:00', 'closed': 'false'},
    'Wednesday': {'open': '08:00', 'close': '22:00', 'closed': 'false'},
    'Thursday': {'open': '08:00', 'close': '22:00', 'closed': 'false'},
    'Friday': {'open': '10:00', 'close': '23:00', 'closed': 'false'},
    'Saturday': {'open': '10:00', 'close': '23:00', 'closed': 'false'},
    'Sunday': {'open': '00:00', 'close': '00:00', 'closed': 'true'},
  };

  List<String> _selectedAmenities = [];
  final List<String> _allAmenities = [];

  @override
  void initState() {
    super.initState();
    _allAmenities.addAll(
      widget.businessType == 'hotel'
          ? [
              'Free WiFi',
              'Parking',
              'Pool',
              'Gym',
              'Spa',
              'Restaurant',
              'Room Service',
              'Airport Shuttle',
              'Pet Friendly',
              'Bar',
            ]
          : [
              'Free WiFi',
              'Outdoor Seating',
              'Private Room',
              'Takeaway',
              'Delivery',
              'Valet Parking',
              'Live Music',
              'Family Friendly',
              'Halal',
              'Vegetarian Menu',
            ],
    );
    _fetchProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _websiteController.dispose();
    _priceRangeController.dispose();
    super.dispose();
  }

  Future<void> _confirmLogout() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.logout, color: Colors.redAccent),
            const SizedBox(width: 8),
            Text(
              l10n.logout,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(l10n.areYouSureLogout),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              l10n.cancel,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              l10n.logout,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await AuthService.logoutAndClear();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }

  Future<void> _fetchProfile() async {
    setState(() => _isLoading = true);
    try {
      final data = await _businessService.getProfile();
      final profile = (data['profile'] as Map?)?.cast<String, dynamic>() ?? {};
      final place =
          (data[widget.businessType] as Map?)?.cast<String, dynamic>() ?? {};

      if (!mounted) return;
      setState(() {
        _nameController.text = profile['business_name']?.toString() ?? '';
        _descController.text = profile['description']?.toString() ?? '';
        _addressController.text = profile['address']?.toString() ?? '';
        _phoneController.text = profile['phone_number']?.toString() ?? '';
        _emailController.text =
            profile['email']?.toString() ?? widget.manager.email;
        _websiteController.text = profile['website']?.toString() ?? '';

        // جلب السعر مع التحقق من عدة حقول محتملة في البروفايل أو المكان
        _priceRangeController.text =
            (profile['price_per_night'] ??
                    profile['price_range'] ??
                    profile['Avg_price_per_person'] ??
                    place['cost_per_night'] ??
                    place['price_range'] ??
                    place['Avg_price_per_person'])
                ?.toString() ??
            '';

        final amenities = profile['amenities'];
        if (amenities is List) {
          _selectedAmenities = amenities
              .map((item) => item.toString())
              .toList();
        } else if (amenities is String && amenities.isNotEmpty) {
          try {
            final decoded = jsonDecode(amenities);
            if (decoded is List) {
              _selectedAmenities = decoded
                  .map((item) => item.toString())
                  .toList();
            } else {
              _selectedAmenities = [];
            }
          } catch (_) {
            _selectedAmenities = [];
          }
        } else {
          _selectedAmenities = [];
        }

        final savedHours = profile['working_hours'];
        if (savedHours is Map) {
          for (final entry in savedHours.entries) {
            final day = entry.key.toString();
            final values = entry.value;
            if (_workingHours.containsKey(day) && values is Map) {
              _workingHours[day]!.addAll(
                values.map(
                  (key, value) => MapEntry(key.toString(), value.toString()),
                ),
              );
            }
          }
        }

        _errorMessage = null;
      });
    } catch (error) {
      if (mounted) setState(() => _errorMessage = apiErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickCoverImage() async {
    final XFile? img = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (img != null) {
      setState(() => _coverImage = File(img.path));
      widget.manager.localProfileImage = File(img.path);
    }
  }

  Future<void> _saveProfile() async {
    final l10n = AppLocalizations.of(context);
    final rawPrice = _priceRangeController.text.trim();
    final price = double.tryParse(rawPrice);
    if (widget.businessType == 'hotel' &&
        rawPrice.isNotEmpty &&
        price == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.pricePerNightWithCurrency)));
      return;
    }

    final website = _websiteController.text.trim();
    final normalizedWebsite =
        website.isEmpty ||
            website.startsWith('http://') ||
            website.startsWith('https://')
        ? website
        : 'https://$website';

    setState(() => _isSaving = true);
    try {
      await _businessService.updateProfile({
        'business_name': _nameController.text.trim(),
        'description': _descController.text.trim(),
        'address': _addressController.text.trim(),
        'phone_number': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'website': normalizedWebsite,
        if (widget.businessType == 'hotel') 'price_per_night': price,
        if (widget.businessType == 'restaurant')
          'Avg_price_per_person': _priceRangeController.text.trim(),
        'amenities': jsonEncode(_selectedAmenities),
        'working_hours': jsonEncode(_workingHours),
      }, logo: _coverImage);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.profileUpdated),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(apiErrorMessage(error)),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: Text(
          l10n.businessProfile,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            tooltip: l10n.logout,
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: _confirmLogout,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.deepOrangeAccent),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCoverSection(l10n),
                  const SizedBox(height: 16),
                  _buildSection(l10n.basicInformation, [
                    _buildField(
                      l10n.businessName,
                      _nameController,
                      Icons.business_outlined,
                    ),
                    const SizedBox(height: 12),
                    _buildField(
                      l10n.bio,
                      _descController,
                      Icons.description_outlined,
                      maxLines: 4,
                    ),
                    const SizedBox(height: 12),
                    _buildField(
                      widget.businessType == 'hotel'
                          ? l10n.pricePerNightWithCurrency
                          : l10n.avgPricePerPersonWithCurrency,
                      _priceRangeController,
                      Icons.attach_money,
                      keyboardType: TextInputType.text,
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _buildSection(l10n.contactInformation, [
                    _buildField(
                      l10n.address,
                      _addressController,
                      Icons.location_on_outlined,
                    ),
                    const SizedBox(height: 12),
                    _buildField(
                      l10n.phone,
                      _phoneController,
                      Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 12),
                    _buildField(
                      l10n.email,
                      _emailController,
                      Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    _buildField(
                      l10n.website,
                      _websiteController,
                      Icons.language_outlined,
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _buildAmenitiesSection(l10n),
                  const SizedBox(height: 16),
                  _buildWorkingHoursSection(l10n),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrangeAccent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSaving
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              l10n.saveChanges,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildCoverSection(AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6),
        ],
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: _pickCoverImage,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(14),
              ),
              child: Stack(
                children: [
                  _coverImage != null
                      ? Image.file(
                          _coverImage!,
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          height: 160,
                          color: Colors.deepOrangeAccent.withOpacity(0.15),
                          child: const Center(
                            child: Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 50,
                              color: Colors.deepOrangeAccent,
                            ),
                          ),
                        ),
                  Positioned(
                    bottom: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.deepOrangeAccent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.deepOrangeAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    widget.businessType == 'hotel'
                        ? Icons.hotel
                        : Icons.restaurant,
                    color: Colors.deepOrangeAccent,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _nameController.text.isNotEmpty
                          ? _nameController.text
                          : l10n.yourBusinessName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      widget.businessType == 'hotel'
                          ? l10n.hotel
                          : l10n.restaurant,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController ctrl,
    IconData icon, {
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: keyboardType,
      cursorColor: Colors.deepOrangeAccent,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        prefixIcon: Icon(icon, size: 20, color: Colors.grey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: Colors.deepOrangeAccent,
            width: 1.5,
          ),
        ),
        floatingLabelStyle: const TextStyle(color: Colors.deepOrangeAccent),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  String _translateAmenity(String amenity, AppLocalizations l10n) {
    switch (amenity) {
      case 'Free WiFi':
        return l10n.freeWiFi;
      case 'Parking':
        return l10n.parking;
      case 'Pool':
        return l10n.pool;
      case 'Gym':
        return l10n.gym;
      case 'Spa':
        return l10n.spa;
      case 'Restaurant':
        return l10n.restaurant;
      case 'Room Service':
        return l10n.roomService;
      case 'Airport Shuttle':
        return l10n.airportShuttle;
      case 'Pet Friendly':
        return l10n.petFriendly;
      case 'Bar':
        return l10n.bar;
      case 'Outdoor Seating':
        return l10n.outdoorSeating;
      case 'Private Room':
        return l10n.privateRoom;
      case 'Takeaway':
        return l10n.takeaway;
      case 'Delivery':
        return l10n.delivery;
      case 'Valet Parking':
        return l10n.valetParking;
      case 'Live Music':
        return l10n.liveMusic;
      case 'Family Friendly':
        return l10n.familyFriendly;
      case 'Halal':
        return l10n.halal;
      case 'Vegetarian Menu':
        return l10n.vegetarianMenu;
      default:
        return amenity;
    }
  }

  Widget _buildAmenitiesSection(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.amenitiesAndFeatures,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _allAmenities.map((a) {
              final isSelected = _selectedAmenities.contains(a);
              return GestureDetector(
                onTap: () => setState(() {
                  if (isSelected) {
                    _selectedAmenities.remove(a);
                  } else {
                    _selectedAmenities.add(a);
                  }
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.deepOrangeAccent
                        : Colors.grey[100],
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? Colors.deepOrangeAccent
                          : Colors.grey[300]!,
                    ),
                  ),
                  child: Text(
                    _translateAmenity(a, l10n),
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _translateDay(String day, AppLocalizations l10n) {
    switch (day) {
      case 'Monday':
        return l10n.monday;
      case 'Tuesday':
        return l10n.tuesday;
      case 'Wednesday':
        return l10n.wednesday;
      case 'Thursday':
        return l10n.thursday;
      case 'Friday':
        return l10n.friday;
      case 'Saturday':
        return l10n.saturday;
      case 'Sunday':
        return l10n.sunday;
      default:
        return day;
    }
  }

  Widget _buildWorkingHoursSection(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.workingHours,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          ..._workingHours.entries.map((entry) {
            final day = entry.key;
            final hours = entry.value;
            final isClosed = hours['closed'] == 'true';
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 90,
                    child: Text(
                      _translateDay(day, l10n),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Switch(
                    value: !isClosed,
                    activeThumbColor: Colors.deepOrangeAccent,
                    onChanged: (val) => setState(
                      () => _workingHours[day]!['closed'] = val
                          ? 'false'
                          : 'true',
                    ),
                  ),
                  if (!isClosed) ...[
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${hours['open']} – ${hours['close']}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _editHours(day),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.deepOrangeAccent,
                        padding: EdgeInsets.zero,
                      ),
                      child: Text(
                        l10n.edit,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ] else
                    Expanded(
                      child: Text(
                        l10n.closedLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _editHours(String day) async {
    TimeOfDay? open = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (open == null || !mounted) return;
    TimeOfDay? close = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (close == null || !mounted) return;
    setState(() {
      _workingHours[day]!['open'] =
          '${open.hour.toString().padLeft(2, '0')}:${open.minute.toString().padLeft(2, '0')}';
      _workingHours[day]!['close'] =
          '${close.hour.toString().padLeft(2, '0')}:${close.minute.toString().padLeft(2, '0')}';
    });
  }
}
