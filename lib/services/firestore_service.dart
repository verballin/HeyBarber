import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../state/app_state.dart';

const String defaultBarberProfileAsset = 'assets/images/barber.jpg';
const String defaultBarberCoverAsset = 'assets/images/profil_barber_bg.jpg';
const String defaultDummyPortfolioAsset = 'assets/images/porto.jpg';
const String defaultProductMainAsset = 'assets/images/pomade_front.jpg';
const List<String> defaultProductGalleryAssets = [
  'assets/images/pomade_front.jpg',
  'assets/images/pomade_opened.jpg',
  'assets/images/pomade_used.jpg',
];

class FirestoreService {
  FirestoreService._();

  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _services => _db.collection('services');
  CollectionReference<Map<String, dynamic>> get _products => _db.collection('products');
  CollectionReference<Map<String, dynamic>> get _orders => _db.collection('orders');
  CollectionReference<Map<String, dynamic>> get _bookedSlots => _db.collection('booked_slots');

  Future<UserCredential> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
    required String whatsappNumber,
    required String role,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = credential.user!.uid;
    final data = <String, dynamic>{
      'fullName': fullName.trim(),
      'email': email.trim(),
      'whatsappNumber': whatsappNumber.trim(),
      'role': role,
      'addressLabel': 'Rumah',
      'addressDetail': '',
      'addressLandmark': '',
      'avatarUrl': '',
      'createdAt': FieldValue.serverTimestamp(),
    };
    if (role == 'barber') {
      data.addAll({
        'specialty': 'Barber',
        'experienceYears': 0,
        'isHygienicCertified': false,
        'plateNumber': '',
        'coverImageUrl': '',
        'ratingAvg': 0.0,
        'reviewCount': 0,
      });
    }
    await _users.doc(uid).set(data);
    return credential;
  }

  Future<UserCredential> loginWithEmail({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  Future<void> logout() => _auth.signOut();

  Future<Map<String, dynamic>?> fetchUser(String uid) async {
    final snap = await _users.doc(uid).get();
    if (!snap.exists) return null;
    return {'id': snap.id, ...?snap.data()};
  }

  Stream<Map<String, dynamic>?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map((snap) {
      if (!snap.exists) return null;
      return {'id': snap.id, ...?snap.data()};
    });
  }

  Future<void> updateCustomerProfile({
    required String uid,
    required String fullName,
    required String addressLabel,
    required String addressDetail,
    required String addressLandmark,
  }) async {
    await _users.doc(uid).set({
      'fullName': fullName.trim(),
      'addressLabel': addressLabel.trim(),
      'addressDetail': addressDetail.trim(),
      'addressLandmark': addressLandmark.trim(),
    }, SetOptions(merge: true));
  }

  Future<void> ensureBarberProfile(String uid) async {
    await _users.doc(uid).set({
      'role': 'barber',
      'specialty': FieldValue.delete(),
    }, SetOptions(merge: true)).catchError((_) {});
    // non-destructive ensure: only set defaults if missing
    final snap = await _users.doc(uid).get();
    final data = snap.data() ?? {};
    final defaults = <String, dynamic>{
      'specialty': data['specialty'] ?? 'Barber',
      'experienceYears': data['experienceYears'] ?? 0,
      'isHygienicCertified': data['isHygienicCertified'] ?? false,
      'plateNumber': data['plateNumber'] ?? '',
      'coverImageUrl': data['coverImageUrl'] ?? '',
      'ratingAvg': data['ratingAvg'] ?? 0.0,
      'reviewCount': data['reviewCount'] ?? 0,
    };
    await _users.doc(uid).set(defaults, SetOptions(merge: true));
  }

  Stream<List<BarberItem>> streamBarbers() {
    return _users.where('role', isEqualTo: 'barber').snapshots().map((snap) {
      final items = <BarberItem>[];
      for (final doc in snap.docs) {
        try {
          items.add(_barberFromDoc(doc));
        } catch (e, st) {
          debugPrint('Skipping barber doc ${doc.id}: $e');
          debugPrint('$st');
        }
      }
      items.sort((a, b) => b.rating.compareTo(a.rating));
      return items;
    });
  }

  Future<List<BarberItem>> fetchBarbers() async {
    final snap = await _users.where('role', isEqualTo: 'barber').get();
    final items = <BarberItem>[];
    for (final doc in snap.docs) {
      try {
        items.add(_barberFromDoc(doc));
      } catch (e, st) {
        debugPrint('Skipping barber doc ${doc.id}: $e');
        debugPrint('$st');
      }
    }
    items.sort((a, b) => b.rating.compareTo(a.rating));
    return items;
  }

  BarberItem _barberFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    final ratingRaw = d['ratingAvg'];
    final rating = ratingRaw is num ? ratingRaw.toDouble() : 0.0;
    final reviewsRaw = d['reviewCount'];
    final reviews = reviewsRaw is num ? reviewsRaw.toInt() : 0;
    final expRaw = d['experienceYears'];
    final startingPriceRaw = d['startingPrice'];
    final distanceKmRaw = d['distanceKm'];
    final name = (d['fullName'] as String?)?.trim();
    final rawDistanceLabel = (d['distanceLabel'] as String?)?.trim();
    final hasValidLabel =
        rawDistanceLabel != null && rawDistanceLabel.isNotEmpty && rawDistanceLabel != '-';
    final double distanceKm;
    if (distanceKmRaw is num && distanceKmRaw > 0 && hasValidLabel) {
      distanceKm = double.parse(distanceKmRaw.toDouble().toStringAsFixed(1));
    } else {
      distanceKm = _fallbackDistanceKm(doc.id);
    }
    final distanceLabel = _formatDistanceKm(distanceKm);
    final coverImageUrl = (d['coverImageUrl'] as String?)?.trim();
    final avatarUrl = (d['avatarUrl'] as String?)?.trim();
    return BarberItem(
      id: doc.id,
      name: (name != null && name.isNotEmpty) ? name : 'Barber',
      specialty: (d['specialty'] as String?)?.trim().isNotEmpty == true
          ? (d['specialty'] as String)
          : 'Barber',
      rating: rating > 0 ? rating : 5.0,
      reviews: reviews,
      distanceKm: distanceKm,
      distanceLabel: distanceLabel,
      availability: (d['availability'] as String?)?.trim().isNotEmpty == true
          ? (d['availability'] as String)
          : 'Tersedia',
      startingPrice: startingPriceRaw is num ? startingPriceRaw.toInt() : 90000,
      isHygienicCertified: d['isHygienicCertified'] == true,
      experienceYears: expRaw is num ? expRaw.toInt() : 0,
      plateNumber: (d['plateNumber'] as String?) ?? '',
      coverImageUrl: (coverImageUrl != null && coverImageUrl.isNotEmpty)
          ? coverImageUrl
          : defaultBarberCoverAsset,
      avatarUrl: (avatarUrl != null && avatarUrl.isNotEmpty)
          ? avatarUrl
          : defaultBarberProfileAsset,
    );
  }

  static double _fallbackDistanceKm(String id) {
    final seed = id.codeUnits.fold<int>(0, (a, b) => a + b + (a << 3));
    final tenths = 8 + (seed.abs() % 35);
    return tenths / 10.0;
  }

  static String _formatDistanceKm(double km) => '${km.toStringAsFixed(1)} km';

  // Portfolio
  CollectionReference<Map<String, dynamic>> _portfolio(String barberUid) =>
      _users.doc(barberUid).collection('portfolios');

  Stream<List<PortfolioItem>> streamBarberPortfolio(String barberUid) {
    return _portfolio(barberUid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) {
      final items = snap.docs.map(_portfolioFromDoc).toList();
      if (items.isEmpty && barberUid.startsWith('dummy_barber_')) {
        return const [
          PortfolioItem(
            id: 'default_dummy_portfolio_1',
            title: 'Portofolio 1',
            styleTag: 'Signature',
            imageUrl: defaultDummyPortfolioAsset,
          ),
          PortfolioItem(
            id: 'default_dummy_portfolio_2',
            title: 'Portofolio 2',
            styleTag: 'Signature',
            imageUrl: defaultDummyPortfolioAsset,
          ),
          PortfolioItem(
            id: 'default_dummy_portfolio_3',
            title: 'Portofolio 3',
            styleTag: 'Signature',
            imageUrl: defaultDummyPortfolioAsset,
          ),
        ];
      }
      return items;
    });
  }

  PortfolioItem _portfolioFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return PortfolioItem(
      id: doc.id,
      title: (d['title'] as String?) ?? '',
      styleTag: (d['styleTag'] as String?) ?? '',
      imageUrl: (d['imageUrl'] as String?) ?? '',
    );
  }

  Future<void> addPortfolioItem({
    required String barberUid,
    required String title,
    required String styleTag,
    required String imageUrl,
  }) async {
    await _portfolio(barberUid).add({
      'title': title.trim(),
      'styleTag': styleTag,
      'imageUrl': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deletePortfolioItem({
    required String barberUid,
    required String portfolioId,
  }) async {
    await _portfolio(barberUid).doc(portfolioId).delete();
  }

  // Catalog
  Future<void> seedCatalogIfEmpty() async {
    try {
      final servicesSnap = await _services.limit(1).get();
      if (servicesSnap.docs.isEmpty) {
        final batch = _db.batch();
        for (final s in _seedServices) {
          batch.set(_services.doc(s['id'] as String), {
            'name': s['name'],
            'priceLabel': s['priceLabel'],
            'basePrice': s['basePrice'],
            'rating': s['rating'],
            'duration': s['duration'],
            'description': s['description'],
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
        await batch.commit();
        debugPrint('Seeded ${_seedServices.length} services.');
      } else {
        debugPrint('seedCatalogIfEmpty: services already exist, skipping.');
      }
    } catch (e, st) {
      debugPrint('seedCatalogIfEmpty (services) failed: $e');
      debugPrint('$st');
    }
    try {
      final productsSnap = await _products.limit(1).get();
      if (productsSnap.docs.isEmpty) {
        final batch = _db.batch();
        for (final p in _seedProducts) {
          batch.set(_products.doc(p['id'] as String), {
            'name': p['name'],
            'price': p['price'],
            'originalPrice': p['originalPrice'],
            'discountLabel': p['discountLabel'],
            'description': p['description'],
            'variants': p['variants'],
            'sizeLabel': p['sizeLabel'],
            'category': p['category'],
            'bpom': p['bpom'],
            'brand': p['brand'],
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
        await batch.commit();
        debugPrint('Seeded ${_seedProducts.length} products.');
      } else {
        debugPrint('seedCatalogIfEmpty: products already exist, skipping.');
      }
    } catch (e, st) {
      debugPrint('seedCatalogIfEmpty (products) failed: $e');
      debugPrint('$st');
    }
    try {
      final barbersSnap = await _users.where('role', isEqualTo: 'barber').limit(1).get();
      if (barbersSnap.docs.isEmpty) {
        final batch = _db.batch();
        for (final b in _seedBarbers) {
          final id = b['id'] as String;
          batch.set(_users.doc(id), {
            'fullName': b['fullName'],
            'email': b['email'],
            'whatsappNumber': b['whatsappNumber'],
            'role': 'barber',
            'addressLabel': 'Studio',
            'addressDetail': b['addressDetail'],
            'addressLandmark': '',
            'avatarUrl': '',
            'specialty': b['specialty'],
            'experienceYears': b['experienceYears'],
            'isHygienicCertified': b['isHygienicCertified'],
            'plateNumber': b['plateNumber'],
            'coverImageUrl': '',
            'ratingAvg': b['ratingAvg'],
            'reviewCount': b['reviewCount'],
            'startingPrice': b['startingPrice'],
            'distanceKm': b['distanceKm'],
            'distanceLabel': b['distanceLabel'],
            'availability': b['availability'],
            'createdAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
        await batch.commit();
        debugPrint('Seeded ${_seedBarbers.length} barbers.');
      } else {
        debugPrint('seedCatalogIfEmpty: barbers already exist, skipping.');
      }
    } catch (e, st) {
      debugPrint('seedCatalogIfEmpty (barbers) failed: $e');
      debugPrint('$st');
    }
  }

  Future<List<HairstyleService>> fetchServices() async {
    final snap = await _services.get();
    return snap.docs.map(_serviceFromDoc).toList();
  }

  Future<List<ProductItem>> fetchProducts() async {
    final snap = await _products.get();
    return snap.docs.map(_productFromDoc).toList();
  }

  Stream<List<HairstyleService>> streamServices() {
    return _services.snapshots().map((s) {
      final items = <HairstyleService>[];
      for (final doc in s.docs) {
        try {
          items.add(_serviceFromDoc(doc));
        } catch (e, st) {
          debugPrint('Skipping service doc ${doc.id}: $e');
          debugPrint('$st');
        }
      }
      return items;
    });
  }

  Stream<List<ProductItem>> streamProducts() {
    return _products.snapshots().map((s) {
      final items = <ProductItem>[];
      for (final doc in s.docs) {
        try {
          items.add(_productFromDoc(doc));
        } catch (e, st) {
          debugPrint('Skipping product doc ${doc.id}: $e');
          debugPrint('$st');
        }
      }
      return items;
    });
  }

  HairstyleService _serviceFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    final basePriceRaw = d['basePrice'];
    final imageUrl = (d['imageUrl'] as String?)?.trim() ?? '';
    return HairstyleService(
      id: doc.id,
      name: (d['name'] as String?) ?? '',
      priceLabel: (d['priceLabel'] as String?) ?? '',
      basePrice: basePriceRaw is num ? basePriceRaw.toInt() : 0,
      rating: (d['rating'] as String?) ?? '5.0',
      duration: (d['duration'] as String?) ?? '',
      description: (d['description'] as String?) ?? '',
      imageUrl: imageUrl,
    );
  }

  ProductItem _productFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    final variants = (d['variants'] is List)
        ? (d['variants'] as List)
            .map((e) => e?.toString() ?? '')
            .where((e) => e.isNotEmpty)
            .toList()
        : const <String>[];
    final priceRaw = d['price'];
    final originalPriceRaw = d['originalPrice'];
    final rawImageUrl = (d['imageUrl'] as String?)?.trim() ?? '';
    final imageUrl = rawImageUrl.isNotEmpty ? rawImageUrl : defaultProductMainAsset;
    final parsedImages = (d['images'] is List)
        ? (d['images'] as List)
            .map((e) => e?.toString().trim() ?? '')
            .where((e) => e.isNotEmpty)
            .toList()
        : const <String>[];
    final images = parsedImages.isNotEmpty ? parsedImages : defaultProductGalleryAssets;
    return ProductItem(
      id: doc.id,
      name: (d['name'] as String?) ?? '',
      price: priceRaw is num ? priceRaw.toInt() : 0,
      originalPrice: originalPriceRaw is num ? originalPriceRaw.toInt() : 0,
      discountLabel: (d['discountLabel'] as String?) ?? '',
      description: (d['description'] as String?) ?? '',
      variants: variants,
      sizeLabel: (d['sizeLabel'] as String?) ?? '',
      category: (d['category'] as String?) ?? '',
      bpom: (d['bpom'] as String?) ?? '',
      brand: (d['brand'] as String?) ?? 'BarberCo',
      imageUrl: imageUrl,
      images: images,
    );
  }

  // Booked slots
  String slotId(String barberId, String dateLabel, String timeSlot) =>
      '${barberId}_${dateLabel}_$timeSlot';

  Future<bool> isSlotAvailable(String barberId, String dateLabel, String timeSlot) async {
    final snap = await _bookedSlots.doc(slotId(barberId, dateLabel, timeSlot)).get();
    return !snap.exists;
  }

  // Orders
  Future<String> createOrder({
    required String customerId,
    required String? barberId,
    required String? barberName,
    required String? serviceName,
    required int servicePrice,
    required String? scheduledDate,
    required String? scheduledTime,
    required List<Map<String, dynamic>> products,
    required String deliveryMethod,
    required String paymentMethod,
    required int subtotal,
    required int shippingFee,
    required int totalAmount,
    required Map<String, dynamic> addressSnapshot,
  }) async {
    final orderRef = _orders.doc();
    await _db.runTransaction((tx) async {
      DocumentReference<Map<String, dynamic>>? slotRef;
      if (serviceName != null && barberId != null && scheduledDate != null && scheduledTime != null) {
        final id = slotId(barberId, scheduledDate, scheduledTime);
        slotRef = _bookedSlots.doc(id);
        final existing = await tx.get(slotRef);
        if (existing.exists) {
          throw StateError('Jadwal yang dipilih sudah tidak tersedia.');
        }
      }
      tx.set(orderRef, {
        'customerId': customerId,
        'barberId': barberId,
        'barberName': barberName,
        'serviceName': serviceName,
        'servicePrice': servicePrice,
        'scheduledDate': scheduledDate,
        'scheduledTime': scheduledTime,
        'products': products,
        'deliveryMethod': deliveryMethod,
        'paymentMethod': paymentMethod,
        'subtotal': subtotal,
        'shippingFee': shippingFee,
        'totalAmount': totalAmount,
        'status': 'ongoing',
        'addressSnapshot': addressSnapshot,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (slotRef != null) {
        tx.set(slotRef, {
          'barberId': barberId,
          'orderId': orderRef.id,
          'dateLabel': scheduledDate,
          'timeSlot': scheduledTime,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    });
    return orderRef.id;
  }

  Future<void> cancelOrder({
    required String orderId,
    required String? barberId,
    required String? scheduledDate,
    required String? scheduledTime,
  }) async {
    final batch = _db.batch();
    final orderRef = _orders.doc(orderId);
    batch.set(orderRef, {
      'status': 'cancelled',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    if (barberId != null &&
        barberId.isNotEmpty &&
        scheduledDate != null &&
        scheduledDate.isNotEmpty &&
        scheduledTime != null &&
        scheduledTime.isNotEmpty) {
      final slotRef =
          _bookedSlots.doc(slotId(barberId, scheduledDate, scheduledTime));
      batch.delete(slotRef);
    }
    await batch.commit();
  }

  Stream<ActiveOrder?> streamActiveOrderForUser(String userId) {
    return _orders
        .where('customerId', isEqualTo: userId)
        .where('status', isEqualTo: 'ongoing')
        .limit(1)
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return null;
      return _activeOrderFromDoc(snap.docs.first);
    });
  }

  Stream<ActiveOrder?> streamActiveOrderForBarber(String barberId) {
    return _orders
        .where('barberId', isEqualTo: barberId)
        .where('status', isEqualTo: 'ongoing')
        .limit(1)
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return null;
      return _activeOrderFromDoc(snap.docs.first);
    });
  }

  Stream<List<ActiveOrder>> streamOrdersForUser(String userId) {
    return _orders.where('customerId', isEqualTo: userId).snapshots().map((snap) {
      final items = snap.docs.map(_activeOrderFromDoc).toList();
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return items;
    });
  }

  ActiveOrder _activeOrderFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final rawItems = (d['products'] is List) ? d['products'] as List : const [];
    final items = <({String name, String price})>[];
    final serviceName = d['serviceName'] as String?;
    final servicePrice = (d['servicePrice'] is num) ? (d['servicePrice'] as num).toInt() : 0;
    if (serviceName != null && serviceName.isNotEmpty) {
      items.add((name: '1x $serviceName', price: formatRupiah(servicePrice)));
    }
    for (final p in rawItems) {
      if (p is! Map) continue;
      final name = (p['name'] as String?) ?? '';
      final variant = (p['selectedVariant'] as String?) ?? '';
      final price = (p['unitPrice'] is num) ? (p['unitPrice'] as num).toInt() : 0;
      items.add((name: '1x $name${variant.isNotEmpty ? ' ($variant)' : ''}', price: formatRupiah(price)));
    }
    final total = (d['totalAmount'] is num) ? (d['totalAmount'] as num).toInt() : 0;
    final createdAt = d['createdAt'];
    return ActiveOrder(
      orderId: doc.id,
      customerId: (d['customerId'] as String?) ?? '',
      barberId: d['barberId'] as String?,
      barberName: d['barberName'] as String?,
      dateLabel: d['scheduledDate'] as String?,
      timeSlot: d['scheduledTime'] as String?,
      serviceName: serviceName ?? (items.isNotEmpty ? items.first.name : 'Pesanan'),
      items: items,
      totalFormatted: formatRupiah(total),
      paymentMethod: (d['paymentMethod'] as String?) ?? '',
      createdAt: createdAt is Timestamp ? createdAt.toDate() : DateTime.now(),
      status: (d['status'] as String?) ?? 'ongoing',
    );
  }

  // Chat
  Stream<List<ChatMessage>> streamOrderMessages(String orderId) {
    return _orders
        .doc(orderId)
        .collection('messages')
        .orderBy('createdAt')
        .snapshots()
        .map((snap) => snap.docs.map((doc) {
              final d = doc.data();
              final createdAt = d['createdAt'];
              final dt = createdAt is Timestamp ? createdAt.toDate() : DateTime.now();
              final hh = dt.hour.toString().padLeft(2, '0');
              final mm = dt.minute.toString().padLeft(2, '0');
              return ChatMessage(
                senderRole: (d['senderRole'] as String?) ?? 'customer',
                senderName: (d['senderRole'] as String?) == 'barber' ? 'Barber' : 'Pelanggan',
                text: (d['text'] as String?) ?? '',
                timeLabel: '$hh:$mm',
              );
            }).toList());
  }

  Future<void> sendOrderMessage({
    required String orderId,
    required String senderId,
    required String senderRole,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    await _orders.doc(orderId).collection('messages').add({
      'senderId': senderId,
      'senderRole': senderRole,
      'text': trimmed,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static const List<Map<String, Object>> _seedServices = [
    {
      'id': 'premium-gentleman-cut',
      'name': 'Premium Gentleman Cut',
      'priceLabel': 'Rp 90.000 - 110.000',
      'basePrice': 90000,
      'rating': '4.9',
      'duration': '60-75 menit',
      'description': 'Potongan premium dengan konsultasi menyeluruh, presisi gunting, dan finishing styling yang rapi untuk tampilan profesional sepanjang hari.',
    },
    {
      'id': 'gentleman-cut',
      'name': 'Gentleman Cut',
      'priceLabel': 'Rp 70.000',
      'basePrice': 70000,
      'rating': '4.9',
      'duration': '45-60 menit',
      'description': 'Potongan klasik yang bersih dan mudah ditata, disesuaikan dengan bentuk wajah untuk gaya rapi sehari-hari.',
    },
    {
      'id': 'skin-fade-beard-trim',
      'name': 'Skin Fade + Beard Trim',
      'priceLabel': 'Rp 120.000',
      'basePrice': 120000,
      'rating': '4.9',
      'duration': '60 menit',
      'description': 'Fade halus bertingkat dipadukan perapian jenggot, menghasilkan garis rahang tegas dan tampilan maskulin yang terawat.',
    },
    {
      'id': 'dreadlocks',
      'name': 'Dreadlocks',
      'priceLabel': 'Rp 350.000',
      'basePrice': 350000,
      'rating': '4.8',
      'duration': '120-150 menit',
      'description': 'Pembentukan dreadlock rapi dengan teknik penguncian bertahap, dirancang agar nyaman, kuat, dan konsisten dengan karakter Anda.',
    },
    {
      'id': 'perm-hair',
      'name': 'Perm Hair',
      'priceLabel': 'Rp 250.000',
      'basePrice': 250000,
      'rating': '4.9',
      'duration': '90-120 menit',
      'description': 'Perm dengan hasil gelombang natural dan volume seimbang, ditata bersama styling akhir agar terlihat lembut tanpa berlebihan.',
    },
    {
      'id': 'hair-coloring-treatment',
      'name': 'Hair Coloring & Treatment',
      'priceLabel': 'Rp 200.000',
      'basePrice': 200000,
      'rating': '4.8',
      'duration': '90 menit',
      'description': 'Pewarnaan rambut dengan sentuhan perawatan, membantu meratakan warna sekaligus menjaga kelembutan dan kilau rambut.',
    },
  ];

  static const List<Map<String, Object>> _seedProducts = [
    {
      'id': 'clay-pomade-matte',
      'name': 'Clay Pomade Matte',
      'price': 85000,
      'originalPrice': 105000,
      'discountLabel': '-19%',
      'description': 'Formula berbasis lilin alami memberikan ketahanan yang fleksibel sepanjang hari tanpa membuat rambut kaku. Cocok untuk gaya undercut, pompadour, dan textured look. Mudah dibersihkan dengan air.',
      'variants': ['Medium Hold', 'Strong Hold', 'Light Hold'],
      'sizeLabel': '100g',
      'category': 'Pomade',
      'bpom': 'NA18220401235',
      'brand': 'BarberCo',
    },
    {
      'id': 'sea-salt-texture-spray',
      'name': 'Sea Salt Texture Spray',
      'price': 75000,
      'originalPrice': 90000,
      'discountLabel': '-17%',
      'description': 'Butiran garam laut alami memberi tekstur pantai yang ringan dan tahan lama. Menambah volume tanpa rasa lengket, ideal untuk rambut pendek maupun medium.',
      'variants': ['100 ml', '200 ml', 'Natural Wave'],
      'sizeLabel': '200 ml',
      'category': 'Texture Spray',
      'bpom': 'NA18230502187',
      'brand': 'BarberCo',
    },
    {
      'id': 'cedarwood-beard-oil',
      'name': 'Cedarwood Beard Oil',
      'price': 95000,
      'originalPrice': 115000,
      'discountLabel': '-17%',
      'description': 'Campuran minyak cedarwood dan jojoba melembapkan jenggot, mengurangi gatal, dan meninggalkan aroma kayu yang hangat dan maskulin.',
      'variants': ['Cedarwood', 'Sandalwood'],
      'sizeLabel': '30ml',
      'category': 'Beard Oil',
      'bpom': 'NA18220103391',
      'brand': 'BarberCo',
    },
    {
      'id': 'water-based-pomade-shine',
      'name': 'Water-Based Pomade Shine',
      'price': 80000,
      'originalPrice': 95000,
      'discountLabel': '-16%',
      'description': 'Pomade berbasis air dengan kilau premium yang mudah ditata ulang. Tidak meninggalkan residu dan cukup dibilas dengan air hangat.',
      'variants': ['High Shine', 'Medium Shine'],
      'sizeLabel': '100g',
      'category': 'Pomade',
      'bpom': 'NA18220601442',
      'brand': 'BarberCo',
    },
    {
      'id': 'cooling-mint-hair-shampoo',
      'name': 'Cooling Mint Hair Shampoo',
      'price': 65000,
      'originalPrice': 80000,
      'discountLabel': '-19%',
      'description': 'Shampoo dengan mint dan tea tree yang menyegarkan kulit kepala, membantu mengurangi ketombe, dan menjaga akar rambut tetap bersih.',
      'variants': ['250 ml', '500 ml', 'Anti-Dandruff'],
      'sizeLabel': '500 ml',
      'category': 'Shampoo',
      'bpom': 'NA18230701904',
      'brand': 'BarberCo',
    },
    {
      'id': 'ginseng-hair-tonic',
      'name': 'Ginseng Hair Tonic',
      'price': 70000,
      'originalPrice': 85000,
      'discountLabel': '-18%',
      'description': 'Toner ginseng yang merangsang sirkulasi kulit kepala dan memperkuat akar rambut. Ringan, tidak berminyak, dan cocok untuk pemakaian harian.',
      'variants': ['100 ml', '150 ml', 'Scalp Care'],
      'sizeLabel': '150 ml',
      'category': 'Hair Tonic',
      'bpom': 'NA18230802756',
      'brand': 'BarberCo',
    },
  ];

  static const List<Map<String, Object>> _seedBarbers = [
    {
      'id': 'seed-barber-1',
      'fullName': 'Rizky Pratama',
      'email': 'rizky.barber@example.com',
      'whatsappNumber': '081200000001',
      'specialty': 'Fade & Classic Cut',
      'experienceYears': 5,
      'isHygienicCertified': true,
      'plateNumber': 'B 1234 RZK',
      'ratingAvg': 4.9,
      'reviewCount': 128,
      'startingPrice': 90000,
      'distanceKm': 1.2,
      'distanceLabel': '1.2 km',
      'availability': 'Tersedia',
      'addressDetail': 'Jakarta Selatan',
    },
    {
      'id': 'seed-barber-2',
      'fullName': 'Dimas Saputra',
      'email': 'dimas.barber@example.com',
      'whatsappNumber': '081200000002',
      'specialty': 'Beard & Styling',
      'experienceYears': 4,
      'isHygienicCertified': true,
      'plateNumber': 'B 5678 DMS',
      'ratingAvg': 4.8,
      'reviewCount': 96,
      'startingPrice': 80000,
      'distanceKm': 2.0,
      'distanceLabel': '2.0 km',
      'availability': 'Tersedia',
      'addressDetail': 'Jakarta Selatan',
    },
    {
      'id': 'seed-barber-3',
      'fullName': 'Fajar Nugroho',
      'email': 'fajar.barber@example.com',
      'whatsappNumber': '081200000003',
      'specialty': 'Modern & Texture',
      'experienceYears': 6,
      'isHygienicCertified': true,
      'plateNumber': 'B 9012 FJR',
      'ratingAvg': 4.9,
      'reviewCount': 154,
      'startingPrice': 100000,
      'distanceKm': 2.8,
      'distanceLabel': '2.8 km',
      'availability': 'Tersedia',
      'addressDetail': 'Jakarta Selatan',
    },
  ];
}
