import 'package:flutter/material.dart';

/// 🌐 Manual App Localizations
/// 
/// Alternative to flutter_localizations for Flutter SDK < 3.24
/// Supports Vietnamese and English
class AppLocalizations {
  final Locale locale;
  
  AppLocalizations(this.locale);
  
  /// Get AppLocalizations from context
  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }
  
  /// Localization delegate
  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();
  
  /// Current language code
  String get languageCode => locale.languageCode;
  
  /// Check if Vietnamese
  bool get isVietnamese => locale.languageCode == 'vi';
  
  /// Check if English  
  bool get isEnglish => locale.languageCode == 'en';
  
  // ============ TRANSLATIONS ============
  
  static final Map<String, Map<String, String>> _localizedValues = {
    'vi': {
      // App
      'appName': 'Lalamove',
      'welcomeMessage': 'Giao hàng nhanh - An toàn - Tiện lợi',
      
      // Auth
      'login': 'Đăng nhập',
      'register': 'Đăng ký',
      'logout': 'Đăng xuất',
      'email': 'Email',
      'emailHint': 'Nhập email của bạn',
      'password': 'Mật khẩu',
      'passwordHint': 'Nhập mật khẩu',
      'confirmPassword': 'Xác nhận mật khẩu',
      'fullName': 'Họ và tên',
      'fullNameHint': 'Nhập họ và tên',
      'phone': 'Số điện thoại',
      'phoneHint': 'Nhập số điện thoại',
      'address': 'Địa chỉ',
      'addressHint': 'Nhập địa chỉ',
      'forgotPassword': 'Quên mật khẩu?',
      'noAccount': 'Chưa có tài khoản?',
      'hasAccount': 'Đã có tài khoản?',
      
      // Navigation
      'home': 'Trang chủ',
      'createOrder': 'Tạo đơn giao hàng',
      'myOrders': 'Đơn hàng của tôi',
      'tracking': 'Theo dõi đơn hàng',
      'profile': 'Hồ sơ',
      'notifications': 'Thông báo',
      'settings': 'Cài đặt',
      
      // Language
      'language': 'Ngôn ngữ',
      'selectLanguage': 'Chọn ngôn ngữ',
      'vietnamese': 'Tiếng Việt',
      'english': 'Tiếng Anh',
      
      // Order
      'orderNumber': 'Mã đơn hàng',
      'orderStatus': 'Trạng thái đơn hàng',
      'deliveryStatus': 'Trạng thái giao hàng',
      'orderDate': 'Ngày tạo đơn',
      'pickupAddress': 'Địa chỉ lấy hàng',
      'deliveryAddress': 'Địa chỉ giao hàng',
      'recipientPhone': 'Số điện thoại người nhận',
      'senderPhone': 'Số điện thoại người gửi',
      'notes': 'Ghi chú',
      'notesHint': 'Nhập ghi chú (tùy chọn)',
      
      // Package
      'packages': 'Kiện hàng',
      'quantity': 'Số lượng',
      'weight': 'Khối lượng',
      'price': 'Giá',
      'subtotal': 'Tạm tính',
      'deliveryFee': 'Phí giao hàng',
      'total': 'Tổng cộng',
      'addPackage': 'Thêm kiện hàng',
      
      // Vehicle & Driver
      'vehicleType': 'Loại xe',
      'distance': 'Khoảng cách',
      'estimatedTime': 'Thời gian dự kiến',
      'driverInfo': 'Thông tin tài xế',
      'driverName': 'Tên tài xế',
      'driverPhone': 'SĐT tài xế',
      'vehicleNumber': 'Biển số xe',
      
      // Tracking
      'realTimeTracking': 'Theo dõi thời gian thực',
      'currentLocation': 'Vị trí hiện tại',
      
      // Common Actions
      'loading': 'Đang tải...',
      'error': 'Lỗi',
      'success': 'Thành công',
      'retry': 'Thử lại',
      'cancel': 'Hủy',
      'confirm': 'Xác nhận',
      'save': 'Lưu',
      'edit': 'Chỉnh sửa',
      'delete': 'Xóa',
      'view': 'Xem',
      'back': 'Quay lại',
      'next': 'Tiếp theo',
      'finish': 'Hoàn thành',
      'refresh': 'Làm mới',
      'search': 'Tìm kiếm',
      'filter': 'Lọc',
      'sort': 'Sắp xếp',
      'all': 'Tất cả',
      
      // Status
      'pending': 'Chờ xử lý',
      'processing': 'Đang xử lý',
      'shipped': 'Đang giao',
      'delivered': 'Đã giao',
      'cancelled': 'Đã hủy',
      
      // Empty States
      'noOrders': 'Không có đơn hàng nào',
      'noNotifications': 'Không có thông báo',
      
      // Success/Error Messages
      'orderCreatedSuccess': 'Đơn hàng đã được tạo thành công!',
      'orderCancelledSuccess': 'Đơn hàng đã được hủy',
      'loginSuccess': 'Đăng nhập thành công!',
      'loginFailed': 'Đăng nhập thất bại',
      'registerSuccess': 'Đăng ký thành công!',
      'registerFailed': 'Đăng ký thất bại',
      'connectionError': 'Lỗi kết nối',
      'tryAgain': 'Vui lòng thử lại',
      
      // Validation
      'emailRequired': 'Email không được để trống',
      'emailInvalid': 'Email không hợp lệ',
      'passwordRequired': 'Mật khẩu không được để trống',
      'passwordTooShort': 'Mật khẩu phải có ít nhất 6 ký tự',
      'phoneRequired': 'Số điện thoại không được để trống',
      'phoneInvalid': 'Số điện thoại không hợp lệ',
      'addressRequired': 'Địa chỉ không được để trống',
      
      // Warehouse
      'warehouse': 'Kho hàng',
      'scanQR': 'Quét QR',
      
      // Complaints
      'complaints': 'Khiếu nại',
      'createComplaint': 'Tạo khiếu nại',
      
      // Support
      'support': 'Hỗ trợ',
      'chatbot': 'Trợ lý ảo',
      
      // Biometric
      'biometricLogin': 'Đăng nhập sinh trắc học',
      'enableBiometric': 'Bật đăng nhập sinh trắc học',
      
      // Theme
      'darkMode': 'Chế độ tối',
      'lightMode': 'Chế độ sáng',
      
      // About
      'version': 'Phiên bản',
      'aboutUs': 'Về chúng tôi',
      'privacyPolicy': 'Chính sách bảo mật',
      'termsOfService': 'Điều khoản sử dụng',
      'contactUs': 'Liên hệ',
      'hotline': 'Hotline',
      
      // Order Details
      'orderDetails': 'Chi tiết đơn hàng',
      'orderInfo': 'Thông tin đơn hàng',
      'orderTime': 'Thời gian đặt',
      'qrCode': 'Mã QR đơn hàng',
      'route': 'Tuyến đường',
      'pickupPoint': 'Điểm đón hàng',
      'deliveryPoint': 'Điểm giao hàng',
      'noInfo': 'Không có thông tin',
      'packageInfo': 'Thông tin kiện hàng',
      'recipientInfo': 'Thông tin người nhận',
      'recipientName': 'Tên người nhận',
      'paymentInfo': 'Thanh toán',
      'paymentMethod': 'Phương thức',
      'cod': 'Thanh toán khi nhận hàng (COD)',
      'online': 'Thanh toán trực tuyến',
      'trackOrder': 'Theo dõi đơn hàng',
      'cancelOrder': 'Hủy đơn hàng',
      'confirmCancel': 'Xác nhận hủy đơn hàng này?',
      'statusHistory': 'Lịch sử trạng thái',
      
      // Tracking
      'noTrackingOrders': 'Không có đơn hàng nào đang giao',
      'trackingHint': 'Các đơn hàng đang giao sẽ hiển thị ở đây',
      'orderConfirmed': 'Đơn hàng đã được xác nhận',
      'preparingOrder': 'Nhà hàng đang chuẩn bị món ăn',
      'driverPickedUp': 'Tài xế đã nhận hàng',
      'onTheWay': 'Đơn hàng đang trên đường giao',
      'restaurant': 'Nhà hàng',
      
      // Login/Register
      'quickLogin': 'Đăng nhập nhanh',
      'enableQuickLogin': 'Bật đăng nhập bằng',
      'forFasterLogin': 'để đăng nhập nhanh hơn lần sau?',
      'later': 'Để sau',
      'enableNow': 'Bật ngay',
      'authFailed': 'Xác thực thất bại',
      'enabled': 'Đã bật đăng nhập bằng',
      'biometric': 'Sinh trắc học',
      'faceId': 'Face ID',
      'fingerprint': 'Vân tay',
      'welcomeBack': 'Chào mừng trở lại!',
      'loginToContinue': 'Đăng nhập để tiếp tục',
      'or': 'Hoặc',
      'loginWith': 'Đăng nhập bằng',
      'createNewAccount': 'Tạo tài khoản mới',
      'signUpToContinue': 'Đăng ký để bắt đầu',
      'iAgree': 'Tôi đồng ý với',
      'and': 'và',
      
      // Scan
      'scanOrderQR': 'Quét mã đơn hàng',
      'sessionExpired': 'Phiên đăng nhập đã hết hạn',
      'pleaseLoginAgain': 'Vui lòng đăng nhập lại',
      'invalidQR': 'Mã QR không hợp lệ',
      'scanFailed': 'Quét mã thất bại',
      'orderNotFound': 'Không tìm thấy đơn hàng',
      
      // Complaints
      'complaintList': 'Danh sách khiếu nại',
      'noComplaints': 'Không có khiếu nại nào',
      'complaintCreated': 'Khiếu nại đã được tạo',
      'complaintTitle': 'Tiêu đề khiếu nại',
      'complaintContent': 'Nội dung khiếu nại',
      'complaintStatus': 'Trạng thái khiếu nại',
      'sendComplaint': 'Gửi khiếu nại',
      
      // Profile
      'editProfile': 'Chỉnh sửa hồ sơ',
      'changePassword': 'Đổi mật khẩu',
      'orderHistory': 'Lịch sử đơn hàng',
      'myAccount': 'Tài khoản của tôi',
      'securitySettings': 'Bảo mật',
      'helpCenter': 'Trung tâm trợ giúp',
      'appSettings': 'Cài đặt ứng dụng',
      'logoutConfirm': 'Bạn có chắc chắn muốn đăng xuất?',
      
      // Vehicle Types
      'motorcycle': 'Xe máy',
      'car': 'Ô tô',
      'van': 'Xe tải nhẏ',
      'truck': 'Xe tải',
      
      // Status Descriptions
      'pendingDesc': 'Đơn hàng đang chờ xử lý',
      'processingDesc': 'Đơn hàng đang được chuẩn bị',
      'shippedDesc': 'Đơn hàng đang được giao',
      'deliveredDesc': 'Đơn hàng đã được giao thành công',
      'cancelledDesc': 'Đơn hàng đã bị hủy',
      
      // Warehouse
      'warehouseManagement': 'Quản lý kho',
      'incomingPackages': 'Hàng đến',
      'outgoingPackages': 'Hàng đi',
      'inventory': 'Tồn kho',
      'scanToProcess': 'Quét để xử lý',
      
      // Create Order
      'senderInfo': 'Thông tin người gửi',
      'selectVehicle': 'Chọn loại xe',
      'packageDetails': 'Chi tiết kiện hàng',
      'packageName': 'Tên kiện hàng',
      'packageWeight': 'Cân nặng (kg)',
      'packageSize': 'Kích thước',
      'orderSummary': 'Tóm tắt đơn hàng',
      'placeOrder': 'Đặt hàng',
      'estimatedDelivery': 'Giao hàng dự kiến',
      'selectLocation': 'Chọn vị trí',
      'useCurrentLocation': 'Sử dụng vị trí hiện tại',
      'searchAddress': 'Tìm kiếm địa chỉ',
    },
    
    'en': {
      // App
      'appName': 'Lalamove',
      'welcomeMessage': 'Fast - Safe - Convenient Delivery',
      
      // Auth
      'login': 'Login',
      'register': 'Register',
      'logout': 'Logout',
      'email': 'Email',
      'emailHint': 'Enter your email',
      'password': 'Password',
      'passwordHint': 'Enter your password',
      'confirmPassword': 'Confirm Password',
      'fullName': 'Full Name',
      'fullNameHint': 'Enter your full name',
      'phone': 'Phone Number',
      'phoneHint': 'Enter your phone number',
      'address': 'Address',
      'addressHint': 'Enter your address',
      'forgotPassword': 'Forgot password?',
      'noAccount': "Don't have an account?",
      'hasAccount': 'Already have an account?',
      
      // Navigation
      'home': 'Home',
      'createOrder': 'Create Delivery Order',
      'myOrders': 'My Orders',
      'tracking': 'Track Order',
      'profile': 'Profile',
      'notifications': 'Notifications',
      'settings': 'Settings',
      
      // Language
      'language': 'Language',
      'selectLanguage': 'Select Language',
      'vietnamese': 'Vietnamese',
      'english': 'English',
      
      // Order
      'orderNumber': 'Order Number',
      'orderStatus': 'Order Status',
      'deliveryStatus': 'Delivery Status',
      'orderDate': 'Order Date',
      'pickupAddress': 'Pickup Address',
      'deliveryAddress': 'Delivery Address',
      'recipientPhone': 'Recipient Phone',
      'senderPhone': 'Sender Phone',
      'notes': 'Notes',
      'notesHint': 'Enter notes (optional)',
      
      // Package
      'packages': 'Packages',
      'quantity': 'Quantity',
      'weight': 'Weight',
      'price': 'Price',
      'subtotal': 'Subtotal',
      'deliveryFee': 'Delivery Fee',
      'total': 'Total',
      'addPackage': 'Add Package',
      
      // Vehicle & Driver
      'vehicleType': 'Vehicle Type',
      'distance': 'Distance',
      'estimatedTime': 'Estimated Time',
      'driverInfo': 'Driver Information',
      'driverName': 'Driver Name',
      'driverPhone': 'Driver Phone',
      'vehicleNumber': 'License Plate',
      
      // Tracking
      'realTimeTracking': 'Real-time Tracking',
      'currentLocation': 'Current Location',
      
      // Common Actions
      'loading': 'Loading...',
      'error': 'Error',
      'success': 'Success',
      'retry': 'Retry',
      'cancel': 'Cancel',
      'confirm': 'Confirm',
      'save': 'Save',
      'edit': 'Edit',
      'delete': 'Delete',
      'view': 'View',
      'back': 'Back',
      'next': 'Next',
      'finish': 'Finish',
      'refresh': 'Refresh',
      'search': 'Search',
      'filter': 'Filter',
      'sort': 'Sort',
      'all': 'All',
      
      // Status
      'pending': 'Pending',
      'processing': 'Processing',
      'shipped': 'Shipping',
      'delivered': 'Delivered',
      'cancelled': 'Cancelled',
      
      // Empty States
      'noOrders': 'No orders found',
      'noNotifications': 'No notifications',
      
      // Success/Error Messages
      'orderCreatedSuccess': 'Order created successfully!',
      'orderCancelledSuccess': 'Order has been cancelled',
      'loginSuccess': 'Login successful!',
      'loginFailed': 'Login failed',
      'registerSuccess': 'Registration successful!',
      'registerFailed': 'Registration failed',
      'connectionError': 'Connection error',
      'tryAgain': 'Please try again',
      
      // Validation
      'emailRequired': 'Email is required',
      'emailInvalid': 'Invalid email format',
      'passwordRequired': 'Password is required',
      'passwordTooShort': 'Password must be at least 6 characters',
      'phoneRequired': 'Phone number is required',
      'phoneInvalid': 'Invalid phone number',
      'addressRequired': 'Address is required',
      
      // Warehouse
      'warehouse': 'Warehouse',
      'scanQR': 'Scan QR',
      
      // Complaints
      'complaints': 'Complaints',
      'createComplaint': 'Create Complaint',
      
      // Support
      'support': 'Support',
      'chatbot': 'AI Assistant',
      
      // Biometric
      'biometricLogin': 'Biometric Login',
      'enableBiometric': 'Enable Biometric Login',
      
      // Theme
      'darkMode': 'Dark Mode',
      'lightMode': 'Light Mode',
      
      // About
      'version': 'Version',
      'aboutUs': 'About Us',
      'privacyPolicy': 'Privacy Policy',
      'termsOfService': 'Terms of Service',
      'contactUs': 'Contact Us',
      'hotline': 'Hotline',
      
      // Order Details
      'orderDetails': 'Order Details',
      'orderInfo': 'Order Information',
      'orderTime': 'Order Time',
      'qrCode': 'Order QR Code',
      'route': 'Route',
      'pickupPoint': 'Pickup Point',
      'deliveryPoint': 'Delivery Point',
      'noInfo': 'No information',
      'packageInfo': 'Package Information',
      'recipientInfo': 'Recipient Information',
      'recipientName': 'Recipient Name',
      'paymentInfo': 'Payment',
      'paymentMethod': 'Method',
      'cod': 'Cash on Delivery (COD)',
      'online': 'Online Payment',
      'trackOrder': 'Track Order',
      'cancelOrder': 'Cancel Order',
      'confirmCancel': 'Confirm cancel this order?',
      'statusHistory': 'Status History',
      
      // Tracking
      'noTrackingOrders': 'No orders in transit',
      'trackingHint': 'Orders in transit will appear here',
      'orderConfirmed': 'Order confirmed',
      'preparingOrder': 'Restaurant is preparing your order',
      'driverPickedUp': 'Driver picked up order',
      'onTheWay': 'Order is on the way',
      'restaurant': 'Restaurant',
      
      // Login/Register
      'quickLogin': 'Quick Login',
      'enableQuickLogin': 'Enable login with',
      'forFasterLogin': 'for faster login next time?',
      'later': 'Later',
      'enableNow': 'Enable Now',
      'authFailed': 'Authentication failed',
      'enabled': 'Enabled login with',
      'biometric': 'Biometric',
      'faceId': 'Face ID',
      'fingerprint': 'Fingerprint',
      'welcomeBack': 'Welcome back!',
      'loginToContinue': 'Login to continue',
      'or': 'Or',
      'loginWith': 'Login with',
      'createNewAccount': 'Create new account',
      'signUpToContinue': 'Sign up to get started',
      'iAgree': 'I agree to the',
      'and': 'and',
      
      // Scan
      'scanOrderQR': 'Scan Order QR',
      'sessionExpired': 'Session expired',
      'pleaseLoginAgain': 'Please login again',
      'invalidQR': 'Invalid QR code',
      'scanFailed': 'Scan failed',
      'orderNotFound': 'Order not found',
      
      // Complaints
      'complaintList': 'Complaint List',
      'noComplaints': 'No complaints',
      'complaintCreated': 'Complaint created',
      'complaintTitle': 'Complaint Title',
      'complaintContent': 'Complaint Content',
      'complaintStatus': 'Complaint Status',
      'sendComplaint': 'Send Complaint',
      
      // Profile
      'editProfile': 'Edit Profile',
      'changePassword': 'Change Password',
      'orderHistory': 'Order History',
      'myAccount': 'My Account',
      'securitySettings': 'Security',
      'helpCenter': 'Help Center',
      'appSettings': 'App Settings',
      'logoutConfirm': 'Are you sure you want to logout?',
      
      // Vehicle Types
      'motorcycle': 'Motorcycle',
      'car': 'Car',
      'van': 'Van',
      'truck': 'Truck',
      
      // Status Descriptions
      'pendingDesc': 'Order is pending',
      'processingDesc': 'Order is being prepared',
      'shippedDesc': 'Order is being delivered',
      'deliveredDesc': 'Order has been delivered successfully',
      'cancelledDesc': 'Order has been cancelled',
      
      // Warehouse
      'warehouseManagement': 'Warehouse Management',
      'incomingPackages': 'Incoming',
      'outgoingPackages': 'Outgoing',
      'inventory': 'Inventory',
      'scanToProcess': 'Scan to process',
      
      // Create Order
      'senderInfo': 'Sender Information',
      'selectVehicle': 'Select Vehicle',
      'packageDetails': 'Package Details',
      'packageName': 'Package Name',
      'packageWeight': 'Weight (kg)',
      'packageSize': 'Size',
      'orderSummary': 'Order Summary',
      'placeOrder': 'Place Order',
      'estimatedDelivery': 'Estimated Delivery',
      'selectLocation': 'Select Location',
      'useCurrentLocation': 'Use Current Location',
      'searchAddress': 'Search Address',
    },
  };
  
  String _translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? 
           _localizedValues['vi']?[key] ?? 
           key;
  }
  
  // ============ GETTERS ============
  
  // App
  String get appName => _translate('appName');
  String get welcomeMessage => _translate('welcomeMessage');
  
  // Auth
  String get login => _translate('login');
  String get register => _translate('register');
  String get logout => _translate('logout');
  String get email => _translate('email');
  String get emailHint => _translate('emailHint');
  String get password => _translate('password');
  String get passwordHint => _translate('passwordHint');
  String get confirmPassword => _translate('confirmPassword');
  String get fullName => _translate('fullName');
  String get fullNameHint => _translate('fullNameHint');
  String get phone => _translate('phone');
  String get phoneHint => _translate('phoneHint');
  String get address => _translate('address');
  String get addressHint => _translate('addressHint');
  String get forgotPassword => _translate('forgotPassword');
  String get noAccount => _translate('noAccount');
  String get hasAccount => _translate('hasAccount');
  
  // Navigation
  String get home => _translate('home');
  String get createOrder => _translate('createOrder');
  String get myOrders => _translate('myOrders');
  String get tracking => _translate('tracking');
  String get profile => _translate('profile');
  String get notifications => _translate('notifications');
  String get settings => _translate('settings');
  
  // Language
  String get language => _translate('language');
  String get selectLanguage => _translate('selectLanguage');
  String get vietnamese => _translate('vietnamese');
  String get english => _translate('english');
  
  // Order
  String get orderNumber => _translate('orderNumber');
  String get orderStatus => _translate('orderStatus');
  String get deliveryStatus => _translate('deliveryStatus');
  String get orderDate => _translate('orderDate');
  String get pickupAddress => _translate('pickupAddress');
  String get deliveryAddress => _translate('deliveryAddress');
  String get recipientPhone => _translate('recipientPhone');
  String get senderPhone => _translate('senderPhone');
  String get notes => _translate('notes');
  String get notesHint => _translate('notesHint');
  
  // Package
  String get packages => _translate('packages');
  String get quantity => _translate('quantity');
  String get weight => _translate('weight');
  String get price => _translate('price');
  String get subtotal => _translate('subtotal');
  String get deliveryFee => _translate('deliveryFee');
  String get total => _translate('total');
  String get addPackage => _translate('addPackage');
  
  // Vehicle & Driver
  String get vehicleType => _translate('vehicleType');
  String get distance => _translate('distance');
  String get estimatedTime => _translate('estimatedTime');
  String get driverInfo => _translate('driverInfo');
  String get driverName => _translate('driverName');
  String get driverPhone => _translate('driverPhone');
  String get vehicleNumber => _translate('vehicleNumber');
  
  // Tracking
  String get realTimeTracking => _translate('realTimeTracking');
  String get currentLocation => _translate('currentLocation');
  
  // Common Actions
  String get loading => _translate('loading');
  String get error => _translate('error');
  String get success => _translate('success');
  String get retry => _translate('retry');
  String get cancel => _translate('cancel');
  String get confirm => _translate('confirm');
  String get save => _translate('save');
  String get edit => _translate('edit');
  String get delete => _translate('delete');
  String get view => _translate('view');
  String get back => _translate('back');
  String get next => _translate('next');
  String get finish => _translate('finish');
  String get refresh => _translate('refresh');
  String get search => _translate('search');
  String get filter => _translate('filter');
  String get sort => _translate('sort');
  String get all => _translate('all');
  
  // Status
  String get pending => _translate('pending');
  String get processing => _translate('processing');
  String get shipped => _translate('shipped');
  String get delivered => _translate('delivered');
  String get cancelled => _translate('cancelled');
  
  // Empty States
  String get noOrders => _translate('noOrders');
  String get noNotifications => _translate('noNotifications');
  
  // Success/Error Messages
  String get orderCreatedSuccess => _translate('orderCreatedSuccess');
  String get orderCancelledSuccess => _translate('orderCancelledSuccess');
  String get loginSuccess => _translate('loginSuccess');
  String get loginFailed => _translate('loginFailed');
  String get registerSuccess => _translate('registerSuccess');
  String get registerFailed => _translate('registerFailed');
  String get connectionError => _translate('connectionError');
  String get tryAgain => _translate('tryAgain');
  
  // Validation
  String get emailRequired => _translate('emailRequired');
  String get emailInvalid => _translate('emailInvalid');
  String get passwordRequired => _translate('passwordRequired');
  String get passwordTooShort => _translate('passwordTooShort');
  String get phoneRequired => _translate('phoneRequired');
  String get phoneInvalid => _translate('phoneInvalid');
  String get addressRequired => _translate('addressRequired');
  
  // Warehouse
  String get warehouse => _translate('warehouse');
  String get scanQR => _translate('scanQR');
  
  // Complaints
  String get complaints => _translate('complaints');
  String get createComplaint => _translate('createComplaint');
  
  // Support
  String get support => _translate('support');
  String get chatbot => _translate('chatbot');
  
  // Biometric
  String get biometricLogin => _translate('biometricLogin');
  String get enableBiometric => _translate('enableBiometric');
  
  // Theme
  String get darkMode => _translate('darkMode');
  String get lightMode => _translate('lightMode');
  
  // About
  String get version => _translate('version');
  String get aboutUs => _translate('aboutUs');
  String get privacyPolicy => _translate('privacyPolicy');
  String get termsOfService => _translate('termsOfService');
  String get contactUs => _translate('contactUs');
  String get hotline => _translate('hotline');
  
  // Order Details
  String get orderDetails => _translate('orderDetails');
  String get orderInfo => _translate('orderInfo');
  String get orderTime => _translate('orderTime');
  String get qrCode => _translate('qrCode');
  String get route => _translate('route');
  String get pickupPoint => _translate('pickupPoint');
  String get deliveryPoint => _translate('deliveryPoint');
  String get noInfo => _translate('noInfo');
  String get packageInfo => _translate('packageInfo');
  String get recipientInfo => _translate('recipientInfo');
  String get recipientName => _translate('recipientName');
  String get paymentInfo => _translate('paymentInfo');
  String get paymentMethod => _translate('paymentMethod');
  String get cod => _translate('cod');
  String get online => _translate('online');
  String get trackOrder => _translate('trackOrder');
  String get cancelOrder => _translate('cancelOrder');
  String get confirmCancel => _translate('confirmCancel');
  String get statusHistory => _translate('statusHistory');
  
  // Tracking
  String get noTrackingOrders => _translate('noTrackingOrders');
  String get trackingHint => _translate('trackingHint');
  String get orderConfirmed => _translate('orderConfirmed');
  String get preparingOrder => _translate('preparingOrder');
  String get driverPickedUp => _translate('driverPickedUp');
  String get onTheWay => _translate('onTheWay');
  String get restaurant => _translate('restaurant');
  
  // Login/Register
  String get quickLogin => _translate('quickLogin');
  String get enableQuickLogin => _translate('enableQuickLogin');
  String get forFasterLogin => _translate('forFasterLogin');
  String get later => _translate('later');
  String get enableNow => _translate('enableNow');
  String get authFailed => _translate('authFailed');
  String get enabled => _translate('enabled');
  String get biometric => _translate('biometric');
  String get faceId => _translate('faceId');
  String get fingerprint => _translate('fingerprint');
  String get welcomeBack => _translate('welcomeBack');
  String get loginToContinue => _translate('loginToContinue');
  String get or => _translate('or');
  String get loginWith => _translate('loginWith');
  String get createNewAccount => _translate('createNewAccount');
  String get signUpToContinue => _translate('signUpToContinue');
  String get iAgree => _translate('iAgree');
  String get and => _translate('and');
  
  // Scan
  String get scanOrderQR => _translate('scanOrderQR');
  String get sessionExpired => _translate('sessionExpired');
  String get pleaseLoginAgain => _translate('pleaseLoginAgain');
  String get invalidQR => _translate('invalidQR');
  String get scanFailed => _translate('scanFailed');
  String get orderNotFound => _translate('orderNotFound');
  
  // Complaints
  String get complaintList => _translate('complaintList');
  String get noComplaints => _translate('noComplaints');
  String get complaintCreated => _translate('complaintCreated');
  String get complaintTitle => _translate('complaintTitle');
  String get complaintContent => _translate('complaintContent');
  String get complaintStatus => _translate('complaintStatus');
  String get sendComplaint => _translate('sendComplaint');
  
  // Profile
  String get editProfile => _translate('editProfile');
  String get changePassword => _translate('changePassword');
  String get orderHistory => _translate('orderHistory');
  String get myAccount => _translate('myAccount');
  String get securitySettings => _translate('securitySettings');
  String get helpCenter => _translate('helpCenter');
  String get appSettings => _translate('appSettings');
  String get logoutConfirm => _translate('logoutConfirm');
  
  // Vehicle Types
  String get motorcycle => _translate('motorcycle');
  String get car => _translate('car');
  String get van => _translate('van');
  String get truck => _translate('truck');
  
  // Status Descriptions
  String get pendingDesc => _translate('pendingDesc');
  String get processingDesc => _translate('processingDesc');
  String get shippedDesc => _translate('shippedDesc');
  String get deliveredDesc => _translate('deliveredDesc');
  String get cancelledDesc => _translate('cancelledDesc');
  
  // Warehouse
  String get warehouseManagement => _translate('warehouseManagement');
  String get incomingPackages => _translate('incomingPackages');
  String get outgoingPackages => _translate('outgoingPackages');
  String get inventory => _translate('inventory');
  String get scanToProcess => _translate('scanToProcess');
  
  // Create Order
  String get senderInfo => _translate('senderInfo');
  String get selectVehicle => _translate('selectVehicle');
  String get packageDetails => _translate('packageDetails');
  String get packageName => _translate('packageName');
  String get packageWeight => _translate('packageWeight');
  String get packageSize => _translate('packageSize');
  String get orderSummary => _translate('orderSummary');
  String get placeOrder => _translate('placeOrder');
  String get estimatedDelivery => _translate('estimatedDelivery');
  String get selectLocation => _translate('selectLocation');
  String get useCurrentLocation => _translate('useCurrentLocation');
  String get searchAddress => _translate('searchAddress');
  
  // ============ METHODS WITH PARAMETERS ============
  
  /// Hello with name placeholder
  String hello(String name) {
    return isVietnamese ? 'Xin chào, $name!' : 'Hello, $name!';
  }
  
  /// Order count with plural
  String orderCount(int count) {
    if (isVietnamese) {
      return count == 0 ? 'Không có đơn hàng' : '$count đơn hàng';
    } else {
      if (count == 0) return 'No orders';
      if (count == 1) return '1 order';
      return '$count orders';
    }
  }
  
  /// Price format
  String priceFormat(String amount) {
    return isVietnamese ? '$amount đ' : '$amount VND';
  }
  
  /// Distance format
  String distanceFormat(String km) {
    return '$km km';
  }
}

/// Localization delegate
class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();
  
  @override
  bool isSupported(Locale locale) {
    return ['vi', 'en'].contains(locale.languageCode);
  }
  
  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }
  
  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
