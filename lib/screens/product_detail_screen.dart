import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../utils/app_routes.dart';
import '../widgets/app_image.dart';
import 'barber_list_screen.dart';
import 'checkout_screen.dart';

class _ServicePickerSheet extends StatefulWidget {
  const _ServicePickerSheet({required this.services});

  final List<HairstyleService> services;

  @override
  State<_ServicePickerSheet> createState() => _ServicePickerSheetState();
}

class _ServicePickerSheetState extends State<_ServicePickerSheet> {
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _primaryText = Color(0xFF1C1917);
  static const Color _mutedText = Color(0xFF78716C);
  static const Color _border = Color(0xFFE0D9CE);
  static const Color _selectedFill = Color(0xFFF0EFEA);
  static const Color _fieldFill = Color(0xFFFAFAF7);
  static const Color _button = Color(0xFF6B6B6B);

  int _selectedIndex = 0;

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
                const Text(
                  'Pilih Layanan Pangkas',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    color: _primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Pilih layanan sebelum melanjutkan ke pembayaran.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    fontWeight: FontWeight.w400,
                    color: _mutedText,
                  ),
                ),
                const SizedBox(height: 16),
                for (var i = 0; i < widget.services.length; i++)
                  _buildServiceRow(i),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: Material(
                    color: _button,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.of(
                        context,
                      ).pop(widget.services[_selectedIndex]),
                      child: const Center(
                        child: Text(
                          'Lanjut Pilih Barber',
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

  Widget _buildServiceRow(int index) {
    final HairstyleService service = widget.services[index];
    final bool selected = _selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected ? _selectedFill : _fieldFill,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => _selectedIndex = index),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? _primaryText : _border,
                width: selected ? 1.3 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: _surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? _primaryText : const Color(0xFFD6D6D6),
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
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _primaryText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        service.duration,
                        style: const TextStyle(fontSize: 11, color: _mutedText),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  service.priceLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _mutedText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final ProductItem product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  static const Color _background = Color(0xFFFAFAF7);
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _heroFill = Color(0xFF2C2C2C);
  static const Color _thumbFill = Color(0xFF3D3D3D);
  static const Color _primaryText = Color(0xFF1C1917);
  static const Color _mutedText = Color(0xFF78716C);
  static const Color _eyebrow = Color(0xFFA1988E);
  static const Color _border = Color(0xFFE0D9CE);
  static const Color _rule = Color(0xFFE8E2D9);
  static const Color _noteBg = Color(0xFFF5F2ED);
  static const Color _button = Color(0xFF6B6B6B);
  static const Color _backPill = Color(0xFFB2B2B2);

  int _selectedImageIndex = 0;
  late String _selectedVariant;

  @override
  void initState() {
    super.initState();
    _selectedVariant = widget.product.variants.isEmpty
        ? ''
        : widget.product.variants.first;
  }

  void _handleBack(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _openProductCheckout(BuildContext context) {
    Navigator.of(context).push(
      AppRoutes.pushSmooth(
        CheckoutScreen(
          serviceName: null,
          servicePrice: 0,
          barberName: null,
          dateLabel: null,
          timeSlot: null,
          initialProducts: [
            SelectedProductItem(
              product: widget.product,
              selectedVariant: _selectedVariant,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openReservationCheckout(BuildContext context) async {
    final HairstyleService? service =
        await showModalBottomSheet<HairstyleService>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (sheetContext) =>
              _ServicePickerSheet(services: AppState.instance.services),
        );
    if (!context.mounted || service == null) {
      return;
    }
    Navigator.of(context).push(
      AppRoutes.pushSmooth(
        BarberListScreen(
          preselectedService: service,
          initialProducts: [
            SelectedProductItem(
              product: widget.product,
              selectedVariant: _selectedVariant,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHero(context),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${widget.product.brand.toUpperCase()} \u00B7 BPOM CERTIFIED',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.0,
                      color: _eyebrow,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.product.name,
                    style: const TextStyle(
                      fontFamily: 'serif',
                      fontSize: 26,
                      fontWeight: FontWeight.w400,
                      color: _primaryText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildPriceRow(),
                  const SizedBox(height: 14),
                  Text(
                    widget.product.description,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.6,
                      fontWeight: FontWeight.w400,
                      color: _mutedText,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildVariantSelector(),
                  const SizedBox(height: 16),
                  _buildSpecsCard(),
                  const SizedBox(height: 14),
                  _buildShippingBanner(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildFooter(context),
    );
  }

  Widget _buildHero(BuildContext context) {
    final images = widget.product.images;
    final safeIndex = images.isEmpty
        ? 0
        : _selectedImageIndex.clamp(0, images.length - 1);
    final mainSource = images.isEmpty ? widget.product.imageUrl : images[safeIndex];

    return SizedBox(
      height: 280,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            color: _heroFill,
            child: AppImage(
              source: mainSource,
              fit: BoxFit.cover,
              placeholder: const Center(
                child: Icon(
                  Icons.inventory_2_outlined,
                  size: 64,
                  color: Color(0x33FFFFFF),
                ),
              ),
            ),
          ),
          Positioned(
            top: 14,
            right: 16,
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: 36,
                child: Material(
                  color: _backPill,
                  borderRadius: BorderRadius.circular(50),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(50),
                    onTap: () => _handleBack(context),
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
            ),
          ),
          Positioned(
            left: 16,
            bottom: 14,
            child: Row(
              children: [
                for (var i = 0; i < images.length && i < 3; i++) ...[
                  _buildThumbnail(i, images[i]),
                  if (i != (images.length < 3 ? images.length - 1 : 2))
                    const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThumbnail(int index, String source) {
    final bool selected = _selectedImageIndex == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _selectedImageIndex = index),
      child: Container(
        width: 44,
        height: 44,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: _thumbFill,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? _primaryText : Colors.white,
            width: selected ? 2 : 1,
          ),
        ),
        child: AppImage(
          source: source,
          fit: BoxFit.cover,
          placeholder: const Icon(
            Icons.inventory_2_outlined,
            size: 20,
            color: Color(0xFFA8A099),
          ),
        ),
      ),
    );
  }

  Widget _buildPriceRow() {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          widget.product.priceLabel,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: _primaryText,
          ),
        ),
        Text(
          widget.product.originalPriceLabel,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: Color(0xFFA8A099),
            decoration: TextDecoration.lineThrough,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: _button,
            borderRadius: BorderRadius.circular(50),
          ),
          child: Text(
            widget.product.discountLabel,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVariantSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              const TextSpan(
                text: 'Varian: ',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _primaryText,
                ),
              ),
              TextSpan(
                text: _selectedVariant,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: _mutedText,
                ),
              ),
            ],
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
      ],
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
          color: selected ? _button : _noteBg,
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

  Widget _buildSpecsCard() {
    final List<({String label, String value})> specs = widget.product.specs;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border, width: 1.3),
      ),
      child: Column(
        children: [
          for (var i = 0; i < specs.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    specs[i].label,
                    style: const TextStyle(fontSize: 12, color: _mutedText),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      specs[i].value,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _primaryText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (i != specs.length - 1)
              const Divider(height: 1, thickness: 1, color: _rule),
          ],
        ],
      ),
    );
  }

  Widget _buildShippingBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _noteBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border, width: 1),
      ),
      child: const Row(
        children: [
          Icon(Icons.local_shipping_outlined, size: 18, color: _primaryText),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Gratis ongkir jika dibeli bersama booking barber.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: _mutedText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFFAFAF7),
          border: Border(top: BorderSide(color: _border, width: 1)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              height: 50,
              child: Material(
                color: _button,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _openReservationCheckout(context),
                  child: const Center(
                    child: Text(
                      'Beli dengan Reservasi \u2014 Gratis Ongkir',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: Material(
                color: _surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: _primaryText, width: 1.3),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _openProductCheckout(context),
                  child: const Center(
                    child: Text(
                      'Beli Sekarang',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _primaryText,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
