import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';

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
  });

  final String id;
  final String name;
  final String priceLabel;
  final int basePrice;
  final String rating;
  final String duration;
  final String description;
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
  });

  final String name;
  final String specialty;
  final double rating;
  final int reviews;
  final double distanceKm;
  final String distanceLabel;
  final String availability;
  final int startingPrice;

  String get ratingLabel => rating.toStringAsFixed(1);

  String get reviewsLabel => '($reviews)';

  String get startingPriceLabel => 'Mulai ${formatRupiah(startingPrice)}';
}

class ActiveOrder {
  const ActiveOrder({
    this.barberName,
    this.dateLabel,
    this.timeSlot,
    required this.serviceName,
    required this.items,
    required this.totalFormatted,
    required this.paymentMethod,
    required this.createdAt,
  });

  final String? barberName;
  final String? dateLabel;
  final String? timeSlot;
  final String serviceName;
  final List<({String name, String price})> items;
  final String totalFormatted;
  final String paymentMethod;
  final DateTime createdAt;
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
    required this.tintColor,
  });

  final String id;
  final String title;
  final String styleTag;
  final Color tintColor;
}

class AppState extends ChangeNotifier {
  AppState._();

  static final AppState instance = AppState._();

  String customerName = 'Rico';
  String addressLabel = 'Rumah';
  String addressDetail = 'Jl. Jamin Ginting No. 18, Padang Bulan, Medan';
  String addressLandmark = 'pagar kayu cokelat';

  final List<PortfolioItem> _barberPortfolio = [
    const PortfolioItem(
      id: 'portfolio-1',
      title: 'Low Taper Fade',
      styleTag: 'Fade',
      tintColor: Color(0xFFD8CBB8),
    ),
    const PortfolioItem(
      id: 'portfolio-2',
      title: 'Classic Side Part',
      styleTag: 'Classic',
      tintColor: Color(0xFFC8C3B8),
    ),
    const PortfolioItem(
      id: 'portfolio-3',
      title: 'Textured Crop',
      styleTag: 'Fade',
      tintColor: Color(0xFFDED3C4),
    ),
    const PortfolioItem(
      id: 'portfolio-4',
      title: 'Crown Braids',
      styleTag: 'Dreadlocks',
      tintColor: Color(0xFFBCB4A6),
    ),
    const PortfolioItem(
      id: 'portfolio-5',
      title: 'Soft Wave Perm',
      styleTag: 'Perm',
      tintColor: Color(0xFFE0D9CE),
    ),
    const PortfolioItem(
      id: 'portfolio-6',
      title: 'Mid Fade Pompadour',
      styleTag: 'Fade',
      tintColor: Color(0xFFCFC3B2),
    ),
  ];

  static const List<HairstyleService> _services = [
    HairstyleService(
      id: 'premium-gentleman-cut',
      name: 'Premium Gentleman Cut',
      priceLabel: 'Rp 90.000 - 110.000',
      basePrice: 90000,
      rating: '4.9',
      duration: '60\u201375 menit',
      description:
          'Potongan premium dengan konsultasi menyeluruh, presisi gunting, '
          'dan finishing styling yang rapi untuk tampilan profesional '
          'sepanjang hari.',
    ),
    HairstyleService(
      id: 'gentleman-cut',
      name: 'Gentleman Cut',
      priceLabel: 'Rp 70.000',
      basePrice: 70000,
      rating: '4.9',
      duration: '45\u201360 menit',
      description:
          'Potongan klasik yang bersih dan mudah ditata, disesuaikan dengan '
          'bentuk wajah untuk gaya rapi sehari-hari.',
    ),
    HairstyleService(
      id: 'skin-fade-beard-trim',
      name: 'Skin Fade + Beard Trim',
      priceLabel: 'Rp 120.000',
      basePrice: 120000,
      rating: '4.9',
      duration: '60 menit',
      description:
          'Fade halus bertingkat dipadukan perapian jenggot, menghasilkan '
          'garis rahang tegas dan tampilan maskulin yang terawat.',
    ),
    HairstyleService(
      id: 'dreadlocks',
      name: 'Dreadlocks',
      priceLabel: 'Rp 350.000',
      basePrice: 350000,
      rating: '4.8',
      duration: '120\u2013150 menit',
      description:
          'Pembentukan dreadlock rapi dengan teknik penguncian bertahap, '
          'dirancang agar nyaman, kuat, dan konsisten dengan karakter Anda.',
    ),
    HairstyleService(
      id: 'perm-hair',
      name: 'Perm Hair',
      priceLabel: 'Rp 250.000',
      basePrice: 250000,
      rating: '4.9',
      duration: '90\u2013120 menit',
      description:
          'Perm dengan hasil gelombang natural dan volume seimbang, ditata '
          'bersama styling akhir agar terlihat lembut tanpa berlebihan.',
    ),
    HairstyleService(
      id: 'hair-coloring-treatment',
      name: 'Hair Coloring & Treatment',
      priceLabel: 'Rp 200.000',
      basePrice: 200000,
      rating: '4.8',
      duration: '90 menit',
      description:
          'Pewarnaan rambut dengan sentuhan perawatan, membantu meratakan '
          'warna sekaligus menjaga kelembutan dan kilau rambut.',
    ),
  ];

  static const List<BarberItem> _barbers = [
    BarberItem(
      name: 'Barber Rizky',
      specialty: 'Dreadlock & Classic Specialist',
      rating: 4.9,
      reviews: 25,
      distanceKm: 1.2,
      distanceLabel: '1,2 km',
      availability: 'Tersedia 10.00',
      startingPrice: 90000,
    ),
    BarberItem(
      name: 'Barber Rizal',
      specialty: 'Classic Specialist',
      rating: 4.0,
      reviews: 12,
      distanceKm: 1.5,
      distanceLabel: '1,5 km',
      availability: 'Tersedia 11.00',
      startingPrice: 90000,
    ),
    BarberItem(
      name: 'Barber Udin',
      specialty: 'Dreadlock & Classic Specialist',
      rating: 4.8,
      reviews: 19,
      distanceKm: 2.2,
      distanceLabel: '2,2 km',
      availability: 'Tersedia 13.00',
      startingPrice: 90000,
    ),
    BarberItem(
      name: 'Barber Agus',
      specialty: 'Fade & Classic Specialist',
      rating: 4.5,
      reviews: 28,
      distanceKm: 4.4,
      distanceLabel: '4,4 km',
      availability: 'Tersedia 12.00',
      startingPrice: 90000,
    ),
  ];

  static const List<ProductItem> _products = [
    ProductItem(
      id: 'clay-pomade-matte',
      name: 'Clay Pomade Matte',
      price: 85000,
      originalPrice: 105000,
      discountLabel: '-19%',
      description:
          'Formula berbasis lilin alami memberikan ketahanan yang fleksibel '
          'sepanjang hari tanpa membuat rambut kaku. Cocok untuk gaya undercut, '
          'pompadour, dan textured look. Mudah dibersihkan dengan air.',
      variants: ['Medium Hold', 'Strong Hold', 'Light Hold'],
      sizeLabel: '100g',
      category: 'Pomade',
      bpom: 'NA18220401235',
    ),
    ProductItem(
      id: 'sea-salt-texture-spray',
      name: 'Sea Salt Texture Spray',
      price: 75000,
      originalPrice: 90000,
      discountLabel: '-17%',
      description:
          'Butiran garam laut alami memberi tekstur pantai yang ringan dan '
          'tahan lama. Menambah volume tanpa rasa lengket, ideal untuk rambut '
          'pendek maupun medium.',
      variants: ['100 ml', '200 ml', 'Natural Wave'],
      sizeLabel: '200 ml',
      category: 'Texture Spray',
      bpom: 'NA18230502187',
    ),
    ProductItem(
      id: 'cedarwood-beard-oil',
      name: 'Cedarwood Beard Oil',
      price: 95000,
      originalPrice: 115000,
      discountLabel: '-17%',
      description:
          'Campuran minyak cedarwood dan jojoba melembapkan jenggot, mengurangi '
          'gatal, dan meninggalkan aroma kayu yang hangat dan maskulin.',
      variants: ['Cedarwood', 'Sandalwood'],
      sizeLabel: '30ml',
      category: 'Beard Oil',
      bpom: 'NA18220103391',
    ),
    ProductItem(
      id: 'water-based-pomade-shine',
      name: 'Water-Based Pomade Shine',
      price: 80000,
      originalPrice: 95000,
      discountLabel: '-16%',
      description:
          'Pomade berbasis air dengan kilau premium yang mudah ditata ulang. '
          'Tidak meninggalkan residu dan cukup dibilas dengan air hangat.',
      variants: ['High Shine', 'Medium Shine'],
      sizeLabel: '100g',
      category: 'Pomade',
      bpom: 'NA18220601442',
    ),
    ProductItem(
      id: 'cooling-mint-hair-shampoo',
      name: 'Cooling Mint Hair Shampoo',
      price: 65000,
      originalPrice: 80000,
      discountLabel: '-19%',
      description:
          'Shampoo dengan mint dan tea tree yang menyegarkan kulit kepala, '
          'membantu mengurangi ketombe, dan menjaga akar rambut tetap bersih.',
      variants: ['250 ml', '500 ml', 'Anti-Dandruff'],
      sizeLabel: '500 ml',
      category: 'Shampoo',
      bpom: 'NA18230701904',
    ),
    ProductItem(
      id: 'ginseng-hair-tonic',
      name: 'Ginseng Hair Tonic',
      price: 70000,
      originalPrice: 85000,
      discountLabel: '-18%',
      description:
          'Toner ginseng yang merangsang sirkulasi kulit kepala dan memperkuat '
          'akar rambut. Ringan, tidak berminyak, dan cocok untuk pemakaian harian.',
      variants: ['100 ml', '150 ml', 'Scalp Care'],
      sizeLabel: '150 ml',
      category: 'Hair Tonic',
      bpom: 'NA18230802756',
    ),
  ];

  final List<ChatMessage> _chatMessages = [
    const ChatMessage(
      senderRole: 'barber',
      senderName: 'Barber Rizky',
      text: 'Halo kak, saya sudah berangkat ke lokasi ya.',
      timeLabel: '10:15',
    ),
    const ChatMessage(
      senderRole: 'customer',
      senderName: 'Bima Arya',
      text: 'Siap bang, patokan pagar kayu cokelat.',
      timeLabel: '10:17',
    ),
  ];

  final Set<String> _bookedSlots = {
    'Barber Rizky|Sel 23 Sep|09:00',
    'Barber Rizky|Sel 23 Sep|11:00',
    'Barber Rizal|Sel 23 Sep|10:00',
  };

  ActiveOrder? _activeOrder;

  List<ProductItem> get products => _products;

  List<HairstyleService> get services => _services;

  List<BarberItem> get barbers => _barbers;

  ActiveOrder? get activeOrder => _activeOrder;

  List<ChatMessage> get chatMessages => List.unmodifiable(_chatMessages);

  List<PortfolioItem> get barberPortfolio =>
      List.unmodifiable(_barberPortfolio);

  void updateCustomerProfile({
    required String customerName,
    required String addressLabel,
    required String addressDetail,
    required String addressLandmark,
  }) {
    this.customerName = customerName.trim();
    this.addressLabel = addressLabel.trim();
    this.addressDetail = addressDetail.trim();
    this.addressLandmark = addressLandmark.trim();
    notifyListeners();
  }

  void addPortfolioItem(PortfolioItem item) {
    _barberPortfolio.add(item);
    notifyListeners();
  }

  void removePortfolioItem(String id) {
    _barberPortfolio.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void setActiveOrder(ActiveOrder order) {
    _activeOrder = order;
    notifyListeners();
  }

  bool isSlotAvailable(String barberName, String dateLabel, String timeSlot) {
    return !_bookedSlots.contains('$barberName|$dateLabel|$timeSlot');
  }

  void bookSlot(String barberName, String dateLabel, String timeSlot) {
    _bookedSlots.add('$barberName|$dateLabel|$timeSlot');
    notifyListeners();
  }

  void releaseSlot(String barberName, String dateLabel, String timeSlot) {
    _bookedSlots.remove('$barberName|$dateLabel|$timeSlot');
    notifyListeners();
  }

  void cancelActiveOrder() {
    final ActiveOrder? order = _activeOrder;
    if (order != null &&
        order.barberName != null &&
        order.dateLabel != null &&
        order.timeSlot != null) {
      releaseSlot(order.barberName!, order.dateLabel!, order.timeSlot!);
    }
    _activeOrder = null;
    notifyListeners();
  }

  void sendMessage({
    required String senderRole,
    required String senderName,
    required String text,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _chatMessages.add(
      ChatMessage(
        senderRole: senderRole,
        senderName: senderName,
        text: trimmed,
        timeLabel: _currentTimeLabel(),
      ),
    );
    notifyListeners();
  }

  String _currentTimeLabel() {
    final now = DateTime.now();
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
