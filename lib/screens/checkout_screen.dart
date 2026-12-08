import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../utils/app_routes.dart';
import '../widgets/app_image.dart';
import 'barber_list_screen.dart';
import 'catalog_screen.dart';
import 'live_tracking_screen.dart';

enum DeliveryOption { titipBarber, kurirReguler }

enum PaymentMethod { qris, transferBank, cash }

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    this.serviceName,
    this.servicePrice = 0,
    this.serviceImageUrl = '',
    this.barberId,
    this.barberName,
    this.dateLabel,
    this.timeSlot,
    this.initialProducts = const [],
  });

  final String? serviceName;
  final int servicePrice;
  final String serviceImageUrl;
  final String? barberId;
  final String? barberName;
  final String? dateLabel;
  final String? timeSlot;
  final List<SelectedProductItem> initialProducts;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const Color _background = Color(0xFFFAFAF7);
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _primaryText = Color(0xFF1C1917);
  static const Color _mutedText = Color(0xFF78716C);
  static const Color _cardBorder = Color(0xFFE0D9CE);
  static const Color _rule = Color(0xFFE8E2D9);
  static const Color _selectedFill = Color(0xFFF0EFEA);
  static const Color _radioIdle = Color(0xFFD6D6D6);
  static const Color _placeholderFill = Color(0xFFE0D9CE);
  static const Color _placeholderIcon = Color(0xFFA1988E);
  static const Color _button = Color(0xFF6B6B6B);
  static const Color _backPill = Color(0xFFB2B2B2);
  static const Color _green = Color(0xFF16A34A);
  static const Color _iconMuted = Color(0xFF6E665E);

  static const int _shippingCost = 15000;
  static const int _maxDiscount = 15000;

  late final List<SelectedProductItem> _products;
  String? _serviceName;
  int _servicePrice = 0;
  String _serviceImageUrl = '';
  String? _barberId;
  String? _barberName;
  String? _dateLabel;
  String? _timeSlot;
  DeliveryOption _deliveryOption = DeliveryOption.titipBarber;
  PaymentMethod _paymentMethod = PaymentMethod.qris;
  bool _isProcessing = false;

  bool get _hasService =>
      _serviceName != null && _serviceName!.trim().isNotEmpty;

  bool get _hasSchedule =>
      _barberName != null &&
      _barberName!.trim().isNotEmpty &&
      _dateLabel != null &&
      _dateLabel!.trim().isNotEmpty &&
      _timeSlot != null &&
      _timeSlot!.trim().isNotEmpty;

  String get _scheduleLabel {
    if (_hasSchedule) {
      return '$_barberName \u00B7 $_dateLabel \u00B7 $_timeSlot';
    }
    return 'Jadwal barber belum dipilih';
  }

  HairstyleService? get _selectedService {
    final String? name = _serviceName;
    if (name == null || name.trim().isEmpty) {
      return null;
    }
    for (final service in AppState.instance.services) {
      if (service.name == name) {
        return service;
      }
    }
    return HairstyleService(
      id: 'checkout-service',
      name: name,
      priceLabel: _formatRupiah(_servicePrice),
      basePrice: _servicePrice,
      rating: '-',
      duration: '-',
      description: '',
      imageUrl: _serviceImageUrl,
    );
  }

  @override
  void initState() {
    super.initState();
    _products = List<SelectedProductItem>.of(widget.initialProducts);
    _serviceName = widget.serviceName;
    _servicePrice = widget.servicePrice;
    _serviceImageUrl = widget.serviceImageUrl;
    if (_serviceImageUrl.trim().isEmpty && _serviceName != null) {
      for (final service in AppState.instance.services) {
        if (service.name == _serviceName) {
          _serviceImageUrl = service.imageUrl;
          break;
        }
      }
    }
    _barberId = widget.barberId;
    _barberName = widget.barberName;
    _dateLabel = widget.dateLabel;
    _timeSlot = widget.timeSlot;
    _deliveryOption = _hasService
        ? DeliveryOption.titipBarber
        : DeliveryOption.kurirReguler;
  }

  String _formatRupiah(int amount) {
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

  int get _productsPrice =>
      _products.fold(0, (sum, item) => sum + item.product.price);

  int get _subtotal => (_hasService ? _servicePrice : 0) + _productsPrice;

  int get _shipping =>
      (_products.isEmpty || _deliveryOption == DeliveryOption.titipBarber)
      ? 0
      : _shippingCost;

  int get _discount {
    if (_subtotal <= 0) {
      return 0;
    }
    return _subtotal < _maxDiscount ? _subtotal : _maxDiscount;
  }

  int get _total => _subtotal + _shipping - _discount;

  int get _itemCount => (_hasService ? 1 : 0) + _products.length;

  String get _paymentLabel {
    switch (_paymentMethod) {
      case PaymentMethod.qris:
        return 'QRIS / E-Wallet';
      case PaymentMethod.transferBank:
        return 'Transfer Bank';
      case PaymentMethod.cash:
        return 'Bayar di Tempat (Cash)';
    }
  }

  List<ProductItem> get _recommendations => AppState.instance.products
      .where(
        (product) => !_products.any((item) => item.product.id == product.id),
      )
      .take(4)
      .toList();

  void _addSelectedProduct(SelectedProductItem selectedProduct) {
    if (_products.any(
      (item) => item.product.id == selectedProduct.product.id,
    )) {
      return;
    }
    setState(() => _products.add(selectedProduct));
  }

  Future<void> _showRecommendationVariantPicker(ProductItem product) async {
    final String? variant = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _VariantPickerSheet(product: product),
    );
    if (!mounted || variant == null) {
      return;
    }
    _addSelectedProduct(
      SelectedProductItem(product: product, selectedVariant: variant),
    );
  }

  void _removeProduct(SelectedProductItem selectedProduct) {
    final bool willHaveProducts = _products.any(
      (item) => item.product.id != selectedProduct.product.id,
    );
    setState(
      () => _products.removeWhere(
        (item) => item.product.id == selectedProduct.product.id,
      ),
    );

    if (!_hasService && !willHaveProducts) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pesanan dibatalkan karena tidak ada item tersisa'),
        ),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> _handleTitipBarberTap() async {
    if (_hasService) {
      setState(() => _deliveryOption = DeliveryOption.titipBarber);
      return;
    }

    final bool? shouldPickService = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: _cardBorder, width: 1.3),
          ),
          title: const Text(
            'Perlu Layanan Pangkas',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 18,
              fontWeight: FontWeight.w400,
              color: _primaryText,
            ),
          ),
          content: const Text(
            'Opsi Titip Barber (Gratis Ongkir) memerlukan layanan pangkas dan '
            'jadwal barber. Pilih layanan sekarang?',
            style: TextStyle(fontSize: 13, height: 1.5, color: _mutedText),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal', style: TextStyle(color: _mutedText)),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(
                'Pilih Layanan',
                style: TextStyle(
                  color: _primaryText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldPickService != true || !mounted) {
      return;
    }

    final HairstyleService? pickedService =
        await Navigator.push<HairstyleService>(
          context,
          AppRoutes.pushSmooth<HairstyleService>(
            const CatalogScreen(
              initialTab: CatalogTab.jasaSalon,
              isSelectingServiceForCheckout: true,
            ),
          ),
        );

    if (pickedService == null || !mounted) {
      return;
    }

    final ({String barberName, String dateLabel, String timeSlot})? booking =
        await Navigator.push<
          ({String barberName, String dateLabel, String timeSlot})
        >(
          context,
          AppRoutes.pushSmooth<
            ({String barberName, String dateLabel, String timeSlot})
          >(
            BarberListScreen(
              preselectedService: pickedService,
              isSelectingForCheckout: true,
            ),
          ),
        );

    if (booking == null || !mounted) {
      return;
    }

    setState(() {
      _serviceName = pickedService.name;
      _servicePrice = pickedService.basePrice;
      _serviceImageUrl = pickedService.imageUrl;
      _barberName = booking.barberName;
      _dateLabel = booking.dateLabel;
      _timeSlot = booking.timeSlot;
      _deliveryOption = DeliveryOption.titipBarber;
    });
  }

  Future<void> _handleChangeSchedule() async {
    final HairstyleService? service = _selectedService;
    if (service == null) {
      return;
    }

    final ({String barberName, String dateLabel, String timeSlot})? booking =
        await Navigator.push<
          ({String barberName, String dateLabel, String timeSlot})
        >(
          context,
          AppRoutes.pushSmooth<
            ({String barberName, String dateLabel, String timeSlot})
          >(
            BarberListScreen(
              preselectedService: service,
              isSelectingForCheckout: true,
            ),
          ),
        );

    if (booking == null || !mounted) {
      return;
    }

    setState(() {
      _barberName = booking.barberName;
      _dateLabel = booking.dateLabel;
      _timeSlot = booking.timeSlot;
    });
  }

  Future<void> _handlePay() async {
    final int totalItems = (_hasService ? 1 : 0) + _products.length;
    if (totalItems == 0 || _total <= 0) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }

    if (_hasService) {
      if (!_hasSchedule) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pilih barber, tanggal, dan jam terlebih dahulu.'),
          ),
        );
        return;
      }
      final available = await AppState.instance.isSlotAvailable(
        _barberName!,
        _dateLabel!,
        _timeSlot!,
      );
      if (!mounted) return;
      if (!available) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Jadwal yang dipilih sudah tidak tersedia. '
              'Silakan pilih jadwal lain.',
            ),
          ),
        );
        return;
      }
    }

    final ActiveOrder? activeOrder = AppState.instance.activeOrder;
    if (activeOrder != null) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: _background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: _cardBorder, width: 1.3),
            ),
            title: const Text(
              'Pesanan Aktif Masih Berjalan',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 18,
                fontWeight: FontWeight.w400,
                color: _primaryText,
              ),
            ),
            content: Text(
              'Anda masih memiliki pesanan yang sedang berlangsung '
              '(${activeOrder.serviceName}). Batalkan pesanan sebelumnya '
              'terlebih dahulu untuk melanjutkan checkout ini.',
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: _mutedText,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text(
                  'Kembali',
                  style: TextStyle(color: _mutedText),
                ),
              ),
              TextButton(
                onPressed: () async {
                  await AppState.instance.cancelActiveOrder();
                  if (!dialogContext.mounted) return;
                  Navigator.of(dialogContext).pop();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Pesanan sebelumnya dibatalkan. '
                        'Silakan lanjutkan pembayaran.',
                      ),
                    ),
                  );
                },
                child: const Text(
                  'Batalkan Pesanan Lama',
                  style: TextStyle(
                    color: _primaryText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          );
        },
      );
      return;
    }

    if (_isProcessing) {
      return;
    }
    _isProcessing = true;

    final List<({String name, String price})> items = [
      if (_hasService)
        (name: '1x $_serviceName', price: _formatRupiah(_servicePrice)),
      for (final item in _products)
        (
          name: '1x ${item.product.name} (${item.selectedVariant})',
          price: item.product.priceLabel,
        ),
    ];

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color(0x661C1917),
      builder: (dialogContext) {
        return PopScope(
          canPop: false,
          child: Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 44,
                    height: 44,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      backgroundColor: Color(0xFFEBEBEB),
                      valueColor: AlwaysStoppedAnimation(Color(0xFF1C1917)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Memproses pembayaran...',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _hasService
                        ? 'Menghubungkan ke barber Anda'
                        : 'Menyiapkan pesanan Anda',
                    style: const TextStyle(fontSize: 12, color: _mutedText),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    final barber = AppState.instance.barbers
        .where((b) => b.name == _barberName)
        .toList();
    final resolvedBarberId = _barberId?.isNotEmpty == true
        ? _barberId
        : (barber.isNotEmpty ? barber.first.id : null);
    final result = await AppState.instance.createOrder(
      barberId: _hasService ? resolvedBarberId : null,
      barberName: _hasService ? _barberName : null,
      serviceName: _hasService ? _serviceName : null,
      servicePrice: _hasService ? _servicePrice : 0,
      dateLabel: _hasService ? _dateLabel : null,
      timeSlot: _hasService ? _timeSlot : null,
      products: _products,
      deliveryMethod: _deliveryOption == DeliveryOption.titipBarber
          ? 'titip_barber'
          : 'kurir_reguler',
      paymentMethod: _paymentLabel,
      subtotal: _subtotal,
      shippingFee: _shipping,
      totalAmount: _total,
    );

    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    _isProcessing = false;

    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result)),
      );
      return;
    }

    Navigator.of(context).push(
      AppRoutes.pushSmooth(
        LiveTrackingScreen(
          barberName: _hasService ? (_barberName ?? 'Barber') : 'Kurir Reguler',
          items: items,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            _buildHeader(context),
            const SizedBox(height: 16),
            _buildOrderItemCard(),
            const SizedBox(height: 16),
            _buildRecommendationCard(),
            if (_products.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildDeliveryCard(),
            ],
            const SizedBox(height: 16),
            _buildPaymentCard(),
            const SizedBox(height: 16),
            _buildCostCard(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: const Text(
              'Ringkasan Pesanan',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 22,
                fontWeight: FontWeight.w400,
                color: _primaryText,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          height: 36,
          child: Material(
            color: _backPill,
            borderRadius: BorderRadius.circular(50),
            child: InkWell(
              borderRadius: BorderRadius.circular(50),
              onTap: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.subdirectory_arrow_left_rounded,
                      size: 14,
                      color: Colors.black,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Kembali ke Beranda',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCard({required Widget child, bool clip = false}) {
    return Container(
      width: double.infinity,
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder, width: 1.3),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.06),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildOrderItemCard() {
    final List<Widget> rows = [];
    if (_hasService) {
      rows.add(
        _buildProductLikeRow(
          icon: Icons.content_cut,
          name: _serviceName!,
          subtitle: _scheduleLabel,
          price: _servicePrice,
          imageUrl: _serviceImageUrl,
          onChangeSchedule: _handleChangeSchedule,
        ),
      );
    }
    for (final item in _products) {
      rows.add(
        _buildProductLikeRow(
          icon: Icons.inventory_2_outlined,
          name: item.product.name,
          subtitle: '${item.product.brand} \u00B7 ${item.selectedVariant}',
          price: item.product.price,
          imageUrl: item.product.imageUrl,
          onRemove: () => _removeProduct(item),
        ),
      );
    }

    return _buildCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Item Pesanan',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _primaryText,
              ),
            ),
            const SizedBox(height: 14),
            if (rows.isEmpty)
              const Text(
                'Belum ada item. Tambahkan produk dari rekomendasi di bawah.',
                style: TextStyle(fontSize: 12, height: 1.4, color: _mutedText),
              ),
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) ...[
                const SizedBox(height: 12),
                const Divider(height: 1, thickness: 1, color: _rule),
                const SizedBox(height: 12),
              ],
              rows[i],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationCard() {
    final List<ProductItem> recommendations = _recommendations;
    return _buildCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rekomendasi Produk (Bisa Titip Barber)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _primaryText,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tambahkan produk yang bisa dibawa langsung oleh barber.',
              style: TextStyle(fontSize: 12, height: 1.4, color: _mutedText),
            ),
            const SizedBox(height: 12),
            if (recommendations.isEmpty)
              const Text(
                'Semua produk sudah ada di pesanan Anda.',
                style: TextStyle(fontSize: 12, color: _mutedText),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < recommendations.length; i++) ...[
                      _buildRecommendationItem(recommendations[i]),
                      if (i != recommendations.length - 1)
                        const SizedBox(width: 10),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationItem(ProductItem product) {
    return Container(
      width: 156,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: _selectedFill,
              borderRadius: BorderRadius.circular(10),
            ),
            child: AppImage(
              source: product.imageUrl,
              fit: BoxFit.cover,
              placeholder: const Icon(
                Icons.inventory_2_outlined,
                size: 20,
                color: _placeholderIcon,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 34,
            child: Text(
              product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: _primaryText,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            product.priceLabel,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _primaryText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            product.originalPriceLabel,
            style: const TextStyle(
              fontSize: 10,
              color: _placeholderIcon,
              decoration: TextDecoration.lineThrough,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 30,
            child: Material(
              color: _primaryText,
              borderRadius: BorderRadius.circular(50),
              child: InkWell(
                borderRadius: BorderRadius.circular(50),
                onTap: () => _showRecommendationVariantPicker(product),
                child: const Center(
                  child: Text(
                    'Tambah',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductLikeRow({
    required IconData icon,
    required String name,
    required String subtitle,
    required int price,
    String imageUrl = '',
    VoidCallback? onRemove,
    VoidCallback? onChangeSchedule,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPlaceholder(icon, imageUrl: imageUrl),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _primaryText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: _mutedText,
                ),
              ),
              if (onChangeSchedule != null) ...[
                const SizedBox(height: 4),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onChangeSchedule,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      'Ubah Jadwal',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _primaryText,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _formatRupiah(price),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _primaryText,
              ),
            ),
            if (onRemove != null) ...[
              const SizedBox(height: 6),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onRemove,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    'Hapus',
                    style: TextStyle(fontSize: 11, color: _mutedText),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildPlaceholder(IconData icon, {String imageUrl = ''}) {
    final bool hasImage = imageUrl.trim().isNotEmpty;
    return Container(
      width: 48,
      height: 48,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _placeholderFill,
        borderRadius: BorderRadius.circular(10),
      ),
      child: hasImage
          ? AppImage(
              source: imageUrl,
              fit: BoxFit.cover,
              placeholder: Icon(icon, size: 22, color: _placeholderIcon),
            )
          : Icon(icon, size: 22, color: _placeholderIcon),
    );
  }

  Widget _buildDeliveryCard() {
    return _buildCard(
      clip: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Text(
              'Pengiriman Produk',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _primaryText,
              ),
            ),
          ),
          _buildOptionRow(
            selected: _deliveryOption == DeliveryOption.titipBarber,
            onTap: _handleTitipBarberTap,
            title: 'Titip Barber',
            subtitle: 'Barber membawa produk saat kunjungan',
            trailing: const Text(
              'Gratis',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _primaryText,
              ),
            ),
          ),
          _buildOptionRow(
            selected:
                !_hasService && _deliveryOption == DeliveryOption.kurirReguler,
            enabled: !_hasService,
            onTap: () =>
                setState(() => _deliveryOption = DeliveryOption.kurirReguler),
            title: 'Kurir Reguler',
            subtitle: 'Estimasi 1\u20132 hari kerja',
            trailing: const Text(
              'Rp 15.000',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: _mutedText,
              ),
            ),
          ),
          if (_hasService)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 2, 16, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 14, color: _mutedText),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Otomatis Titip Barber (Gratis) karena pesanan '
                      'termasuk layanan pangkas.',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        fontWeight: FontWeight.w400,
                        color: _mutedText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard() {
    return _buildCard(
      clip: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Text(
              'Pilih Pembayaran',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _primaryText,
              ),
            ),
          ),
          _buildOptionRow(
            selected: _paymentMethod == PaymentMethod.qris,
            onTap: () => setState(() => _paymentMethod = PaymentMethod.qris),
            title: 'QRIS / E-Wallet',
            subtitle: 'GoPay, OVO, Dana, ShopeePay',
            trailing: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: const [
                _PaymentBadge(label: 'OVO', color: Color(0xFF4C3494)),
                _PaymentBadge(label: 'Gopay', color: Color(0xFF00AED6)),
                _PaymentBadge(label: 'Dana', color: Color(0xFF118EEA)),
              ],
            ),
          ),
          _buildOptionRow(
            selected: _paymentMethod == PaymentMethod.transferBank,
            onTap: () =>
                setState(() => _paymentMethod = PaymentMethod.transferBank),
            title: 'Transfer Bank',
            subtitle: 'BCA, Mandiri, BNI, BRI',
            trailing: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: const [
                _PaymentBadge(label: 'BCA', color: Color(0xFF003D79)),
                _PaymentBadge(label: 'MNR', color: Color(0xFF003366)),
              ],
            ),
          ),
          _buildOptionRow(
            selected: _paymentMethod == PaymentMethod.cash,
            onTap: () => setState(() => _paymentMethod = PaymentMethod.cash),
            title: 'Bayar di Tempat (Cash)',
            subtitle: 'Bayar langsung ke barber',
            trailing: const Icon(
              Icons.payments_outlined,
              size: 20,
              color: _iconMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionRow({
    required bool selected,
    required VoidCallback onTap,
    required String title,
    required String subtitle,
    required Widget trailing,
    bool enabled = true,
  }) {
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Material(
        color: selected ? _selectedFill : _surface,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                _buildRadio(selected),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _primaryText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: _mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRadio(bool selected) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: _surface,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? _primaryText : _radioIdle,
          width: 1.5,
        ),
      ),
      child: selected
          ? Center(
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: _primaryText,
                  shape: BoxShape.circle,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildCostCard() {
    final shippingValue = _shipping == 0 ? 'Gratis' : _formatRupiah(_shipping);
    return _buildCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rincian Biaya',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _primaryText,
              ),
            ),
            const SizedBox(height: 14),
            _buildCostRow(
              'Subtotal ($_itemCount item)',
              _formatRupiah(_subtotal),
            ),
            const SizedBox(height: 10),
            _buildCostRow(
              'Ongkos Kirim',
              shippingValue,
              valueColor: _shipping == 0 ? _green : _primaryText,
            ),
            const SizedBox(height: 10),
            _buildCostRow(
              'Diskon Poin',
              '-${_formatRupiah(_discount)}',
              valueColor: _green,
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, thickness: 1, color: _rule),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Bayar',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _primaryText,
                  ),
                ),
                Text(
                  _formatRupiah(_total),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _primaryText,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCostRow(
    String label,
    String value, {
    Color valueColor = _primaryText,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: _mutedText)),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: _background,
          border: Border(top: BorderSide(color: _cardBorder, width: 1.3)),
        ),
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.10),
                  blurRadius: 15,
                  offset: Offset(0, 10),
                  spreadRadius: -3,
                ),
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.10),
                  blurRadius: 6,
                  offset: Offset(0, 4),
                  spreadRadius: -4,
                ),
              ],
            ),
            child: Material(
              color: _button,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _handlePay,
                child: Center(
                  child: Text(
                    'Bayar Sekarang \u2014 ${_formatRupiah(_total)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VariantPickerSheet extends StatefulWidget {
  const _VariantPickerSheet({required this.product});

  final ProductItem product;

  @override
  State<_VariantPickerSheet> createState() => _VariantPickerSheetState();
}

class _VariantPickerSheetState extends State<_VariantPickerSheet> {
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _primaryText = Color(0xFF1C1917);
  static const Color _mutedText = Color(0xFF78716C);
  static const Color _eyebrow = Color(0xFFA1988E);
  static const Color _border = Color(0xFFD6D6D6);
  static const Color _chipFill = Color(0xFFF5F2ED);
  static const Color _button = Color(0xFF6B6B6B);

  late String _selectedVariant;

  @override
  void initState() {
    super.initState();
    _selectedVariant = widget.product.primaryVariant;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD6D6D6),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: _chipFill,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.inventory_2_outlined,
                        size: 22,
                        color: _eyebrow,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.product.name,
                            style: const TextStyle(
                              fontFamily: 'serif',
                              fontSize: 18,
                              fontWeight: FontWeight.w400,
                              color: _primaryText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.product.priceLabel,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Text(
                  'Pilih Varian',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _primaryText,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final variant in widget.product.variants)
                      _buildVariantChip(variant),
                  ],
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: Material(
                    color: _button,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.of(context).pop(_selectedVariant),
                      child: const Center(
                        child: Text(
                          'Tambahkan ke Pesanan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVariantChip(String variant) {
    final bool selected = _selectedVariant == variant;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _selectedVariant = variant),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? _button : _chipFill,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? _primaryText : _border,
            width: 1,
          ),
        ),
        child: Text(
          variant,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? Colors.white : _mutedText,
          ),
        ),
      ),
    );
  }
}

class _PaymentBadge extends StatelessWidget {
  const _PaymentBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}
