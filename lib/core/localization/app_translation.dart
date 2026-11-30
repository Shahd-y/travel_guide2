

// import 'package:get/get.dart';

// class AppTranslations extends Translations {
//   @override
//   Map<String, Map<String, String>> get keys => {
//     //  الإنجليزية 
//     'en_US': {
//       // عام
//       'app_name': 'Syria Guide',
//       'loading': 'Loading...',
//       'error': 'Something went wrong',
//       'retry': 'Retry',
//       'cancel': 'Cancel',
//       'save': 'Save',
//       'delete': 'Delete',
//       'confirm': 'Confirm',
//       'yes': 'Yes',
//       'no': 'No',
//       'search': 'Search',
//       'no_results': 'No results found',
//       'see_all': 'See All',

//       // Auth
//       'sign_in': 'Sign In',
//       'sign_up': 'Sign Up',
//       'logout': 'Logout',
//       'email': 'Email',
//       'password': 'Password',
//       'confirm_password': 'Confirm Password',
//       'full_name': 'Full Name',
//       'welcome_back': 'Welcome back!',
//       'create_account': 'Create a new account',
//       'already_have_account': 'Already have an account?',
//       'dont_have_account': "Don't have an account?",
//       'sign_in_now': 'Sign In',
//       'sign_up_now': 'Sign Up',
//       'forgot_password': 'Forgot Password?',

//       // Validation
//       'required_field': 'This field is required',
//       'invalid_email': 'Enter a valid email',
//       'password_too_short': 'Password must be at least 6 characters',
//       'passwords_dont_match': "Passwords don't match",

//       // Home
//       'discover': 'Discover',
//       'where_to': 'Where to?',
//       'categories': 'Categories',
//       'popular_places': 'Popular Places',
//       'nearby': 'Nearby',
//       'welcome_title': 'Welcome to Syria Guide',
//       'welcome_subtitle': 'Discover the best hotels, restaurants and attractions',
//       'get_started': 'Get Started',

//       // Categories
//       'hotels': 'Hotels',
//       'restaurants': 'Restaurants',
//       'attractions': 'Attractions',
//       'tours': 'Tours',

//       // Place Detail
//       'overview': 'Overview',
//       'reviews': 'Reviews',
//       'photos': 'Photos',
//       'map': 'Map',
//       'call': 'Call',
//       'website': 'Website',
//       'share': 'Share',
//       'write_review': 'Write a Review',
//       'add_to_favorites': 'Add to Favorites',
//       'remove_from_favorites': 'Remove from Favorites',
//       'opening_hours': 'Opening Hours',
//       'address': 'Address',
//       'price_range': 'Price Range',
//       'no_reviews': 'No reviews yet. Be the first!',

//       // Favorites
//       'favorites': 'Favorites',
//       'no_favorites': 'No favorites yet',
//       'no_favorites_subtitle': 'Tap the heart icon on any place to save it here',

//       // Trips
//       'my_trips': 'My Trips',
//       'add_trip': 'Add Trip',
//       'upcoming': 'Upcoming',
//       'completed': 'Completed',
//       'ongoing': 'Ongoing',
//       'destination': 'Destination',
//       'start_date': 'Start Date',
//       'end_date': 'End Date',
//       'notes': 'Notes (optional)',
//       'create_trip': 'Create Trip',
//       'no_trips': 'No trips planned yet',
//       'no_trips_subtitle': 'Start planning your next adventure!',

//       // Profile
//       'profile': 'Profile',
//       'edit_profile': 'Edit Profile',
//       'trip_history': 'Trip History',
//       'settings': 'Settings',
//       'language': 'Language',
//       'phone': 'Phone',
//       'bio': 'Bio',
//       'update_profile': 'Update Profile',

//       // Search
//       'search_hint': 'Search hotels, restaurants, attractions...',
//       'recent_searches': 'Recent Searches',
//       'filter': 'Filter',
//       'sort_by': 'Sort By',
//       'rating': 'Rating',
//       'price': 'Price',
//       'distance': 'Distance',
//     },

//     //  العربية 
//     'ar_SA': {
//       // عام
//       'app_name': 'دليل سوريا',
//       'loading': 'جاري التحميل...',
//       'error': 'حدث خطأ ما',
//       'retry': 'إعادة المحاولة',
//       'cancel': 'إلغاء',
//       'save': 'حفظ',
//       'delete': 'حذف',
//       'confirm': 'تأكيد',
//       'yes': 'نعم',
//       'no': 'لا',
//       'search': 'بحث',
//       'no_results': 'لا توجد نتائج',
//       'see_all': 'عرض الكل',

//       // Auth
//       'sign_in': 'تسجيل الدخول',
//       'sign_up': 'إنشاء حساب',
//       'logout': 'تسجيل الخروج',
//       'email': 'البريد الإلكتروني',
//       'password': 'كلمة المرور',
//       'confirm_password': 'تأكيد كلمة المرور',
//       'full_name': 'الاسم الكامل',
//       'welcome_back': 'مرحباً بك مجدداً!',
//       'create_account': 'إنشاء حساب جديد',
//       'already_have_account': 'لديك حساب بالفعل؟',
//       'dont_have_account': 'ليس لديك حساب؟',
//       'sign_in_now': 'سجّل الدخول',
//       'sign_up_now': 'سجّل الآن',
//       'forgot_password': 'نسيت كلمة المرور؟',

//       // Validation
//       'required_field': 'هذا الحقل مطلوب',
//       'invalid_email': 'أدخل بريداً إلكترونياً صحيحاً',
//       'password_too_short': 'كلمة المرور يجب أن تكون 6 أحرف على الأقل',
//       'passwords_dont_match': 'كلمتا المرور غير متطابقتان',

//       // Home
//       'discover': 'اكتشف',
//       'where_to': 'إلى أين؟',
//       'categories': 'الفئات',
//       'popular_places': 'الأماكن الشهيرة',
//       'nearby': 'قريب منك',
//       'welcome_title': 'مرحباً بك في دليل سوريا',
//       'welcome_subtitle': 'اكتشف أفضل الفنادق والمطاعم والمعالم السياحية',
//       'get_started': 'ابدأ الآن',

//       // Categories
//       'hotels': 'الفنادق',
//       'restaurants': 'المطاعم',
//       'attractions': 'المعالم',
//       'tours': 'الجولات',

//       // Place Detail
//       'overview': 'نظرة عامة',
//       'reviews': 'التقييمات',
//       'photos': 'الصور',
//       'map': 'الخريطة',
//       'call': 'اتصل',
//       'website': 'الموقع',
//       'share': 'مشاركة',
//       'write_review': 'اكتب تقييماً',
//       'add_to_favorites': 'إضافة للمفضلة',
//       'remove_from_favorites': 'إزالة من المفضلة',
//       'opening_hours': 'أوقات العمل',
//       'address': 'العنوان',
//       'price_range': 'نطاق السعر',
//       'no_reviews': 'لا توجد تقييمات بعد. كن الأول!',

//       // Favorites
//       'favorites': 'المفضلة',
//       'no_favorites': 'لا توجد مفضلة بعد',
//       'no_favorites_subtitle': 'اضغط على أيقونة القلب لحفظ أي مكان هنا',

//       // Trips
//       'my_trips': 'رحلاتي',
//       'add_trip': 'إضافة رحلة',
//       'upcoming': 'قادمة',
//       'completed': 'مكتملة',
//       'ongoing': 'جارية',
//       'destination': 'الوجهة',
//       'start_date': 'تاريخ البداية',
//       'end_date': 'تاريخ النهاية',
//       'notes': 'ملاحظات (اختياري)',
//       'create_trip': 'إنشاء الرحلة',
//       'no_trips': 'لا توجد رحلات مخططة بعد',
//       'no_trips_subtitle': 'ابدأ التخطيط لمغامرتك القادمة!',

//       // Profile
//       'profile': 'الملف الشخصي',
//       'edit_profile': 'تعديل الملف',
//       'trip_history': 'سجل الرحلات',
//       'settings': 'الإعدادات',
//       'language': 'اللغة',
//       'phone': 'الهاتف',
//       'bio': 'نبذة عني',
//       'update_profile': 'تحديث الملف',

//       // Search
//       'search_hint': 'ابحث عن فنادق، مطاعم، معالم...',
//       'recent_searches': 'عمليات البحث الأخيرة',
//       'filter': 'تصفية',
//       'sort_by': 'ترتيب حسب',
//       'rating': 'التقييم',
//       'price': 'السعر',
//       'distance': 'المسافة',
//     },
//   };
// }