import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../utils/app_routes.dart';
import '../widgets/app_image.dart';
import 'hairstyle_detail_screen.dart';
import 'product_detail_screen.dart';

enum CatalogTab { jasaSalon, tokoProduk }

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({
    super.key,
    this.initialTab = CatalogTab.jasaSalon,
    this.isSelectingServiceForCheckout = false,
  });

  final CatalogTab initialTab;
  final bool isSelectingServiceForCheckout;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  static const Color _background = Color(0xFFE9E9E9);
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _track = Color(0xFFEBEBEB);
  static const Color _primaryText = Color(0xFF1C1917);
  static const Color _secondaryText = Color(0xFF78716C);
  static const Color _placeholder = Color(0xFFA8A099);
  static const Color _searchIcon = Color(0xFFA1A1A1);
  static const Color _border = Color(0xFFD6D6D6);
  static const Color _backButton = Color(0xFFB2B2B2);

  late CatalogTab _selectedTab;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.isSelectingServiceForCheckout
        ? CatalogTab.jasaSalon
        : widget.initialTab;
    _searchController.addListener(() {
      setState(() {
        _query = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  void _handleServiceTap(HairstyleService service) {
    if (widget.isSelectingServiceForCheckout) {
      Navigator.of(context).pop<HairstyleService>(service);
      return;
    }
    Navigator.of(context).push(
      AppRoutes.pushSmooth(
        HairstyleDetailScreen(
          title: service.name,
          priceLabel: service.priceLabel,
          basePrice: service.basePrice,
          rating: service.rating,
          duration: service.duration,
          description: service.description,
          imageUrl: service.imageUrl,
        ),
      ),
    );
  }

  void _handleProductTap(ProductItem product) {
    Navigator.of(
      context,
    ).push(AppRoutes.pushSmooth(ProductDetailScreen(product: product)));
  }

  @override
  Widget build(BuildContext context) {
    final List<HairstyleService> filtered = AppState.instance.services
        .where((s) => s.name.toLowerCase().contains(_query))
        .toList();
    final List<ProductItem> filteredProducts = AppState.instance.products
        .where((p) => p.name.toLowerCase().contains(_query))
        .toList();

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 16),
              _buildSearchBar(),
              const SizedBox(height: 16),
              _buildCategorySwitch(),
              const SizedBox(height: 16),
              Expanded(
                child: _selectedTab == CatalogTab.jasaSalon
                    ? _buildHairstyleGrid(filtered)
                    : _buildProductGrid(filteredProducts),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Text(
            widget.isSelectingServiceForCheckout ? 'Pilih Layanan' : 'Jelajahi',
            style: const TextStyle(
              fontFamily: 'serif',
              fontSize: 24,
              height: 32 / 24,
              fontWeight: FontWeight.w400,
              color: _primaryText,
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          height: 36,
          child: Material(
            color: _backButton,
            borderRadius: BorderRadius.circular(50),
            child: InkWell(
              onTap: widget.isSelectingServiceForCheckout
                  ? () => Navigator.of(context).pop()
                  : _handleBack,
              borderRadius: BorderRadius.circular(50),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.subdirectory_arrow_left_rounded,
                      size: 14,
                      color: Colors.black,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.isSelectingServiceForCheckout
                          ? 'Kembali'
                          : 'Kembali ke Beranda',
                      style: const TextStyle(
                        fontSize: 12,
                        height: 16 / 12,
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

  Widget _buildSearchBar() {
    return SizedBox(
      height: 48,
      child: TextField(
        controller: _searchController,
        style: const TextStyle(
          fontSize: 14,
          height: 20 / 14,
          color: _primaryText,
          fontWeight: FontWeight.w400,
        ),
        decoration: InputDecoration(
          hintText: 'Cari jasa atau produk...',
          hintStyle: const TextStyle(
            fontSize: 14,
            height: 20 / 14,
            color: _placeholder,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: const Icon(Icons.search, size: 18, color: _searchIcon),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 44,
            minHeight: 48,
          ),
          filled: true,
          fillColor: _surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _border, width: 1.33),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _secondaryText, width: 1.33),
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySwitch() {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _track,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _CategoryTab(
              label: 'Jasa Salon',
              selected: _selectedTab == CatalogTab.jasaSalon,
              onTap: () => setState(() => _selectedTab = CatalogTab.jasaSalon),
            ),
          ),
          if (!widget.isSelectingServiceForCheckout)
            Expanded(
              child: _CategoryTab(
                label: 'Toko Produk',
                selected: _selectedTab == CatalogTab.tokoProduk,
                onTap: () =>
                    setState(() => _selectedTab = CatalogTab.tokoProduk),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHairstyleGrid(List<HairstyleService> items) {
    if (items.isEmpty) {
      return const Center(
        child: Text(
          'Layanan tidak ditemukan',
          style: TextStyle(fontSize: 14, color: _secondaryText),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 248,
      ),
      itemBuilder: (context, index) {
        final service = items[index];
        return _ServiceCard(
          service: service,
          onTap: () => _handleServiceTap(service),
        );
      },
    );
  }

  Widget _buildProductGrid(List<ProductItem> items) {
    if (items.isEmpty) {
      return const Center(
        child: Text(
          'Produk tidak ditemukan',
          style: TextStyle(fontSize: 14, color: _secondaryText),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 232,
      ),
      itemBuilder: (context, index) {
        final product = items[index];
        return _ProductCard(
          product: product,
          onTap: () => _handleProductTap(product),
        );
      },
    );
  }
}

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color.fromRGBO(0, 0, 0, 0.10),
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                  BoxShadow(
                    color: Color.fromRGBO(0, 0, 0, 0.10),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                    spreadRadius: -1,
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            height: 20 / 14,
            fontWeight: FontWeight.w500,
            color: selected ? const Color(0xFF1C1917) : const Color(0xFF78716C),
          ),
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service, required this.onTap});

  final HairstyleService service;
  final VoidCallback onTap;

  static const Color _primaryText = Color(0xFF1C1917);
  static const Color _border = Color(0xFFD6D6D6);
  static const Color _placeholder = Color(0xFFD6D6D6);
  static const Color _rating = Color(0xFFA8A099);
  static const Color _gold = Color(0xFFF59E0B);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _border, width: 1.33),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.10),
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.10),
                blurRadius: 2,
                offset: Offset(0, 1),
                spreadRadius: -1,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 128,
                width: double.infinity,
                color: _placeholder,
                child: AppImage(
                  source: service.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: const Center(
                    child: Icon(
                      Icons.content_cut,
                      size: 40,
                      color: Color(0xFF9A9A9A),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 34,
                      child: Text(
                        service.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 16.5 / 12,
                          fontWeight: FontWeight.w500,
                          color: _primaryText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      service.priceLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 20 / 14,
                        fontWeight: FontWeight.w600,
                        color: _primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, size: 14, color: _gold),
                        const SizedBox(width: 4),
                        Text(
                          service.rating,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 16 / 12,
                            fontWeight: FontWeight.w400,
                            color: _rating,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.onTap});

  final ProductItem product;
  final VoidCallback onTap;

  static const Color _primaryText = Color(0xFF1C1917);
  static const Color _border = Color(0xFFD6D6D6);
  static const Color _placeholder = Color(0xFFD6D6D6);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _border, width: 1.33),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.10),
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.10),
                blurRadius: 2,
                offset: Offset(0, 1),
                spreadRadius: -1,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 128,
                width: double.infinity,
                color: _placeholder,
                child: AppImage(
                  source: product.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: const Center(
                    child: Icon(
                      Icons.inventory_2_outlined,
                      size: 40,
                      color: Color(0xFF9A9A9A),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 32,
                      child: Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 16 / 12,
                          fontWeight: FontWeight.w500,
                          color: _primaryText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      product.priceLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 20 / 14,
                        fontWeight: FontWeight.w600,
                        color: _primaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
