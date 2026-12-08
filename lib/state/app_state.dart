import 'dart:async';
import 'dart:ui' show Color;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/firestore_service.dart';

String formatRupiah(int amount) {
  final digits = amount.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }
  final sign = amount < 0 ? '-' : '';
  return '${sign}Rp $buffer';
}

class ProductItem {
  const ProductItem({
    required this.id,
    required this.name,
    required this.price,
    required this.originalPrice,
    required this.discountLabel,
    required this.description,
    required this.variants,
    required this.sizeLabel,
    required this.category,
    required this.bpom,
    this.brand = 'BarberCo',
    this.imageUrl = '',
    this.images = const <String>[],
  });

  final String id;
  final String name;
  final int price;
  final int originalPrice;
  final String discountLabel;
  final String description;
  final List<String> variants;
  final String sizeLabel;
  final String category;
  final String bpom;
  final String brand;
  final String imageUrl;
  final List<String> images;

  String get priceLabel => formatRupiah(price);
  String get originalPriceLabel => formatRupiah(originalPrice);
  String get primaryVariant => variants.isEmpty ? '-' : variants.first;
  List<({String label, String value})> get specs => [
        (label: 'Ukuran Bersih', value: sizeLabel),
        (label: 'Kategori', value: category),
        (label: 'Brand', value: brand),
        (label: 'BPOM', value: bpom),
      ];
}

class SelectedProductItem {
  const SelectedProductItem({
    required this.product,
    required this.selectedVariant,
  });

  final ProductItem product;
  final String selectedVariant;
}

class HairstyleService {
  const HairstyleService({
    required this.id,
    required this.name,
    required this.priceLabel,
    required this.basePrice,
    required this.rating,
    required this.duration,
    required this.description,
    this.imageUrl = '',
  });

  final String id;
  final String name;
  final String priceLabel;
  final int basePrice;
  final String rating;
  final String duration;
  final String description;
  final String imageUrl;
}

class BarberItem {
  const BarberItem({
    required this.name,
    required this.specialty,
    required this.rating,
    required this.reviews,
    required this.distanceKm,
    required this.distanceLabel,
    required this.availability,
    required this.startingPrice,
    this.id = '',
    this.isHygienicCertified = true,
    this.experienceYears = 0,
    this.plateNumber = '',
    this.coverImageUrl = '',
    this.avatarUrl = '',
  });

  final String id;
  final String name;
  final String specialty;
  final double rating;
  final int reviews;
  final double distanceKm;
  final String distanceLabel;
  final String availability;
  final int startingPrice;
  final bool isHygienicCertified;
  final int experienceYears;
  final String plateNumber;
  final String coverImageUrl;
  final String avatarUrl;

  String get ratingLabel => rating.toStringAsFixed(1);
  String get reviewsLabel => '($reviews)';
  String get startingPriceLabel => 'Mulai ${formatRupiah(startingPrice)}';
}

class ActiveOrder {
  const ActiveOrder({
    this.orderId = '',
    this.customerId = '',
    this.barberId,
    this.barberName,
    this.dateLabel,
    this.timeSlot,
    required this.serviceName,
    required this.items,
    required this.totalFormatted,
    required this.paymentMethod,
    required this.createdAt,
    this.status = 'ongoing',
  });

  final String orderId;
  final String customerId;
  final String? barberId;
  final String? barberName;
  final String? dateLabel;
  final String? timeSlot;
  final String serviceName;
  final List<({String name, String price})> items;
  final String totalFormatted;
  final String paymentMethod;
  final DateTime createdAt;
  final String status;

  bool get isOngoing =>
      status != 'completed' && status != 'cancelled' && status.isNotEmpty;
}

class ChatMessage {
  const ChatMessage({
    required this.senderRole,
    required this.senderName,
    required this.text,
    required this.timeLabel,
  });

  final String senderRole;
  final String senderName;
  final String text;
  final String timeLabel;
}

class PortfolioItem {
  const PortfolioItem({
    required this.id,
    required this.title,
    required this.styleTag,
    this.imageUrl = '',
    this.tintColor = const Color(0xFFD8CBB8),
  });

  final String id;
  final String title;
  final String styleTag;
  final String imageUrl;
  final Color tintColor;
}

class AppState extends ChangeNotifier {
  AppState._();

  static final AppState instance = AppState._();

  final FirestoreService _fs = FirestoreService.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _isInitializing = true;
  String? lastInitError;

  String? userId;
  String? userEmail;
  String userRole = 'customer';
  String customerName = '';
  String addressLabel = 'Rumah';
  String addressDetail = '';
  String addressLandmark = '';
  String whatsappNumber = '';
  String avatarUrl = '';

  // barber profile fields (for logged-in barber)
  String barberSpecialty = 'Barber';
  int barberExperienceYears = 0;
  bool barberIsHygienicCertified = false;
  String barberPlateNumber = '';
  String barberCoverImageUrl = '';
  double barberRatingAvg = 0.0;
  int barberReviewCount = 0;

  List<PortfolioItem> _barberPortfolio = [];
  List<HairstyleService> _services = [];
  List<ProductItem> _products = [];
  List<BarberItem> _barbers = [];
  ActiveOrder? _activeOrder;
  List<ActiveOrder> _bookingHistory = [];

  StreamSubscription? _userSub;
  StreamSubscription? _portfolioSub;
  StreamSubscription? _servicesSub;
  StreamSubscription? _productsSub;
  StreamSubscription? _barbersSub;
  StreamSubscription? _activeOrderSub;
  StreamSubscription? _activeOrderBarberSub;
  StreamSubscription? _bookingHistorySub;
  StreamSubscription<List<ChatMessage>>? _chatSub;
  StreamSubscription<User?>? _authSub;

  List<ChatMessage> _chatMessages = [];

  List<ProductItem> get products => _products;
  List<HairstyleService> get services => _services;
  List<BarberItem> get barbers => _barbers;
  ActiveOrder? get activeOrder => _activeOrder;
  List<ActiveOrder> get bookingHistory => List.unmodifiable(_bookingHistory);
  List<ChatMessage> get chatMessages => List.unmodifiable(_chatMessages);
  List<PortfolioItem> get barberPortfolio => List.unmodifiable(_barberPortfolio);

  bool get isInitializing => _isInitializing;
  bool get isLoggedIn => _auth.currentUser != null;
  bool get isBarber => userRole == 'barber';
  User? get firebaseUser => _auth.currentUser;

  Future<void> initialize() async {
    _isInitializing = true;
    lastInitError = null;
    notifyListeners();
    try {
      _bindCatalog();
      await _refreshCatalogIfEmpty();
      _authSub?.cancel();
      _authSub = _auth.authStateChanges().listen((user) async {
        try {
          if (user == null) {
            _clearSession();
            notifyListeners();
            return;
          }
          await _bindUser(user.uid);
        } catch (e, st) {
          debugPrint('authStateChanges handler failed: $e');
          debugPrint('$st');
        }
      });
      final current = _auth.currentUser;
      if (current != null) {
        try {
          await _bindUser(current.uid);
        } catch (e, st) {
          debugPrint('bind current user failed: $e');
          debugPrint('$st');
          lastInitError = e.toString();
        }
      }
    } catch (e, st) {
      debugPrint('AppState.initialize failed: $e');
      debugPrint('$st');
      lastInitError = e.toString();
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<void> _refreshCatalogIfEmpty() async {
    if (_services.isEmpty) {
      try {
        final items = await _fs.fetchServices();
        if (items.isNotEmpty) {
          _services = items;
          notifyListeners();
        }
      } catch (e, st) {
        debugPrint('fetchServices fallback failed: $e');
        debugPrint('$st');
      }
    }
    if (_products.isEmpty) {
      try {
        final items = await _fs.fetchProducts();
        if (items.isNotEmpty) {
          _products = items;
          notifyListeners();
        }
      } catch (e, st) {
        debugPrint('fetchProducts fallback failed: $e');
        debugPrint('$st');
      }
    }
    if (_barbers.isEmpty) {
      try {
        final items = await _fs.fetchBarbers();
        if (items.isNotEmpty) {
          _barbers = items;
          notifyListeners();
        }
      } catch (e, st) {
        debugPrint('fetchBarbers fallback failed: $e');
        debugPrint('$st');
      }
    }
  }

  void _bindCatalog() {
    _servicesSub?.cancel();
    _productsSub?.cancel();
    _barbersSub?.cancel();
    _servicesSub = _fs.streamServices().listen((items) {
      _services = items;
      notifyListeners();
    }, onError: (e, st) {
      debugPrint('streamServices error: $e');
      debugPrint('$st');
    });
    _productsSub = _fs.streamProducts().listen((items) {
      _products = items;
      notifyListeners();
    }, onError: (e, st) {
      debugPrint('streamProducts error: $e');
      debugPrint('$st');
    });
    _barbersSub = _fs.streamBarbers().listen((items) {
      _barbers = items;
      notifyListeners();
    }, onError: (e, st) {
      debugPrint('streamBarbers error: $e');
      debugPrint('$st');
    });
  }

  Future<void> _bindUser(String uid) async {
    _userSub?.cancel();
    _activeOrderSub?.cancel();
    _activeOrderBarberSub?.cancel();
    _bookingHistorySub?.cancel();
    _portfolioSub?.cancel();
    userId = uid;
    _userSub = _fs.watchUser(uid).listen((data) async {
      if (data == null) return;
      userRole = (data['role'] as String?) ?? 'customer';
      customerName = (data['fullName'] as String?) ?? '';
      addressLabel = (data['addressLabel'] as String?) ?? 'Rumah';
      addressDetail = (data['addressDetail'] as String?) ?? '';
      addressLandmark = (data['addressLandmark'] as String?) ?? '';
      whatsappNumber = (data['whatsappNumber'] as String?) ?? '';
      avatarUrl = (data['avatarUrl'] as String?) ?? '';
      userEmail = (data['email'] as String?) ?? _auth.currentUser?.email;
      barberSpecialty = (data['specialty'] as String?) ?? 'Barber';
      barberExperienceYears = (data['experienceYears'] is num)
          ? (data['experienceYears'] as num).toInt()
          : 0;
      barberIsHygienicCertified = data['isHygienicCertified'] == true;
      barberPlateNumber = (data['plateNumber'] as String?) ?? '';
      barberCoverImageUrl = (data['coverImageUrl'] as String?) ?? '';
      barberRatingAvg = (data['ratingAvg'] is num)
          ? (data['ratingAvg'] as num).toDouble()
          : 0.0;
      barberReviewCount = (data['reviewCount'] is num)
          ? (data['reviewCount'] as num).toInt()
          : 0;
      notifyListeners();
    }, onError: (e, st) {
      debugPrint('watchUser error: $e');
      debugPrint('$st');
    });
    _bindActiveOrder(uid);
    _bindBookingHistory(uid);
    _bindPortfolio(uid);
  }

  void _bindPortfolio(String uid) {
    _portfolioSub?.cancel();
    _portfolioSub = _fs.streamBarberPortfolio(uid).listen((items) {
      _barberPortfolio = items;
      notifyListeners();
    }, onError: (e, st) {
      debugPrint('streamBarberPortfolio error: $e');
      debugPrint('$st');
    });
  }

  void _bindBookingHistory(String uid) {
    _bookingHistorySub?.cancel();
    _bookingHistorySub = _fs.streamOrdersForUser(uid).listen((orders) {
      _bookingHistory = orders;
      notifyListeners();
    }, onError: (e, st) {
      debugPrint('streamOrdersForUser error: $e');
      debugPrint('$st');
    });
  }

  void _bindActiveOrder(String uid) {
    _activeOrderSub?.cancel();
    _activeOrderBarberSub?.cancel();
    _activeOrderSub = _fs.streamActiveOrderForUser(uid).listen((order) {
      if (userRole != 'barber') {
        _activeOrder = order;
        _bindChatForActiveOrder();
        notifyListeners();
      }
    }, onError: (e, st) {
      debugPrint('streamActiveOrderForUser error: $e');
      debugPrint('$st');
    });
    _activeOrderBarberSub = _fs.streamActiveOrderForBarber(uid).listen((order) {
      if (userRole == 'barber') {
        _activeOrder = order;
        _bindChatForActiveOrder();
        notifyListeners();
      }
    }, onError: (e, st) {
      debugPrint('streamActiveOrderForBarber error: $e');
      debugPrint('$st');
    });
  }

  void _bindChatForActiveOrder() {
    _chatSub?.cancel();
    _chatMessages = [];
    final orderId = _activeOrder?.orderId;
    if (orderId == null || orderId.isEmpty) return;
    _chatSub = _fs.streamOrderMessages(orderId).listen((msgs) {
      _chatMessages = msgs;
      notifyListeners();
    }, onError: (e, st) {
      debugPrint('streamOrderMessages error: $e');
      debugPrint('$st');
    });
  }

  void _clearSession() {
    _userSub?.cancel();
    _activeOrderSub?.cancel();
    _activeOrderBarberSub?.cancel();
    _bookingHistorySub?.cancel();
    _portfolioSub?.cancel();
    _chatSub?.cancel();
    userId = null;
    userEmail = null;
    userRole = 'customer';
    customerName = '';
    addressLabel = 'Rumah';
    addressDetail = '';
    addressLandmark = '';
    whatsappNumber = '';
    avatarUrl = '';
    barberSpecialty = 'Barber';
    barberExperienceYears = 0;
    barberIsHygienicCertified = false;
    barberPlateNumber = '';
    barberCoverImageUrl = '';
    barberRatingAvg = 0.0;
    barberReviewCount = 0;
    _barberPortfolio = [];
    _activeOrder = null;
    _bookingHistory = [];
    _chatMessages = [];
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _fs.loginWithEmail(email: email, password: password);
      final data = await _fs.fetchUser(cred.user!.uid);
      userRole = (data?['role'] as String?) ?? 'customer';
      await _bindUser(cred.user!.uid);
      return null;
    } on FirebaseAuthException catch (e) {
      return _authMessage(e);
    } catch (e) {
      debugPrint('login failed: $e');
      return 'Gagal masuk. Periksa koneksi Anda.';
    }
  }

  Future<String?> register({
    required String fullName,
    required String email,
    required String whatsappNumber,
    required String password,
    String role = 'customer',
  }) async {
    try {
      final cred = await _fs.registerWithEmail(
        fullName: fullName,
        email: email,
        password: password,
        whatsappNumber: whatsappNumber,
        role: role,
      );
      userRole = role;
      await _bindUser(cred.user!.uid);
      return null;
    } on FirebaseAuthException catch (e) {
      return _authMessage(e);
    } catch (e) {
      debugPrint('register failed: $e');
      return 'Gagal mendaftar. Periksa koneksi Anda.';
    }
  }

  Future<void> logout() async {
    try {
      await _fs.logout();
    } catch (e) {
      debugPrint('logout failed: $e');
    }
    _clearSession();
    notifyListeners();
  }

  String _authMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah.';
      case 'network-request-failed':
        return 'Koneksi jaringan bermasalah.';
      default:
        return 'Terjadi kesalahan. Coba lagi.';
    }
  }

  Future<void> updateCustomerProfile({
    required String customerName,
    required String addressLabel,
    required String addressDetail,
    required String addressLandmark,
  }) async {
    final uid = userId ?? _auth.currentUser?.uid;
    if (uid == null) return;
    await _fs.updateCustomerProfile(
      uid: uid,
      fullName: customerName,
      addressLabel: addressLabel,
      addressDetail: addressDetail,
      addressLandmark: addressLandmark,
    );
    this.customerName = customerName.trim();
    this.addressLabel = addressLabel.trim();
    this.addressDetail = addressDetail.trim();
    this.addressLandmark = addressLandmark.trim();
    notifyListeners();
  }

  Future<void> addPortfolioItem(PortfolioItem item) async {
    final uid = userId ?? _auth.currentUser?.uid;
    if (uid == null) return;
    await _fs.addPortfolioItem(
      barberUid: uid,
      title: item.title,
      styleTag: item.styleTag,
      imageUrl: item.imageUrl,
    );
  }

  Future<void> removePortfolioItem(String id) async {
    final uid = userId ?? _auth.currentUser?.uid;
    if (uid == null) return;
    await _fs.deletePortfolioItem(barberUid: uid, portfolioId: id);
  }

  Stream<List<PortfolioItem>> watchPortfolio(String barberUid) {
    return _fs.streamBarberPortfolio(barberUid);
  }

  void setActiveOrder(ActiveOrder order) {
    _activeOrder = order;
    notifyListeners();
  }

  Future<bool> isSlotAvailable(String barberName, String dateLabel, String timeSlot) async {
    // barberName here is used as display name in old code; prefer id when available
    final barber = _barbers.where((b) => b.name == barberName).toList();
    final barberId = barber.isNotEmpty && barber.first.id.isNotEmpty
        ? barber.first.id
        : barberName; // fallback to name for legacy
    return _fs.isSlotAvailable(barberId, dateLabel, timeSlot);
  }

  Future<bool> isSlotAvailableById(String barberId, String dateLabel, String timeSlot) {
    return _fs.isSlotAvailable(barberId, dateLabel, timeSlot);
  }

  Future<String?> createOrder({
    required String? barberId,
    required String? barberName,
    required String? serviceName,
    required int servicePrice,
    required String? dateLabel,
    required String? timeSlot,
    required List<SelectedProductItem> products,
    required String deliveryMethod,
    required String paymentMethod,
    required int subtotal,
    required int shippingFee,
    required int totalAmount,
  }) async {
    final uid = userId ?? _auth.currentUser?.uid;
    if (uid == null) return 'Anda belum masuk.';
    try {
      await _fs.createOrder(
        customerId: uid,
        barberId: barberId,
        barberName: barberName,
        serviceName: serviceName,
        servicePrice: servicePrice,
        scheduledDate: dateLabel,
        scheduledTime: timeSlot,
        products: products
            .map((p) => {
                  'productId': p.product.id,
                  'name': p.product.name,
                  'brand': p.product.brand,
                  'selectedVariant': p.selectedVariant,
                  'unitPrice': p.product.price,
                })
            .toList(),
        deliveryMethod: deliveryMethod,
        paymentMethod: paymentMethod,
        subtotal: subtotal,
        shippingFee: shippingFee,
        totalAmount: totalAmount,
        addressSnapshot: {
          'label': addressLabel,
          'detail': addressDetail,
          'landmark': addressLandmark,
          'customerName': customerName,
        },
      );
      return null;
    } on StateError catch (e) {
      return e.message;
    } catch (e) {
      debugPrint('createOrder failed: $e');
      return 'Gagal membuat pesanan. Coba lagi.';
    }
  }

  Future<void> cancelActiveOrder() async {
    final order = _activeOrder;
    if (order == null || order.orderId.isEmpty) {
      _activeOrder = null;
      notifyListeners();
      return;
    }
    _activeOrder = null;
    notifyListeners();
    try {
      await _fs.cancelOrder(
        orderId: order.orderId,
        barberId: order.barberId,
        scheduledDate: order.dateLabel,
        scheduledTime: order.timeSlot,
      );
    } catch (_) {
      _activeOrder = order;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> sendMessage({
    required String senderRole,
    required String senderName,
    required String text,
  }) async {
    final order = _activeOrder;
    final uid = userId ?? _auth.currentUser?.uid;
    if (order == null || order.orderId.isEmpty || uid == null) return;
    await _fs.sendOrderMessage(
      orderId: order.orderId,
      senderId: uid,
      senderRole: senderRole,
      text: text,
    );
  }
}
