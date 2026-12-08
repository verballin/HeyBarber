import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../utils/app_routes.dart';
import '../widgets/app_image.dart';
import 'barber_profile_screen.dart';
import 'catalog_screen.dart';
import 'customer_profile_screen.dart';

class BarberListScreen extends StatefulWidget {
  const BarberListScreen({
    super.key,
    this.preselectedService,
    this.initialProducts = const [],
    this.isSelectingForCheckout = false,
  });

  final HairstyleService? preselectedService;
  final List<SelectedProductItem> initialProducts;
  final bool isSelectingForCheckout;

  @override
  State<BarberListScreen> createState() => _BarberListScreenState();
}

class _BarberListScreenState extends State<BarberListScreen> {
  static const Color _headerBackground = Color(0xFFEBEBEB);
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _primaryText = Color(0xFF1C1917);
  static const Color _secondaryText = Color(0xFF78716C);
  static const Color _metaText = Color(0xFF6E665E);
  static const Color _muted = Color(0xFFA8A099);
  static const Color _eyebrow = Color(0xFFA1988E);
  static const Color _border = Color(0xFFE0D9CE);
  static const Color _resultsStrip = Color(0xFFF5F2ED);
  static const Color _stripDivider = Color(0xFFE8E2D9);
  static const Color _bannerFill = Color(0xFFF5F2ED);

  static const List<_NavItem> _navItems = [
    _NavItem(label: 'Beranda', icon: Icons.home_outlined),
    _NavItem(label: 'Jelajah', icon: Icons.explore_outlined),
    _NavItem(label: 'Booking Barber', icon: Icons.calendar_today_outlined),
    _NavItem(label: 'Profil', icon: Icons.person_outline),
  ];

  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _SortMode _sortMode = _SortMode.none;

  @override
  void initState() {
    super.initState();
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

  List<BarberItem> get _visibleBarbers {
    final List<BarberItem> items = AppState.instance.barbers.where((b) {
      if (_query.isEmpty) return true;
      return b.name.toLowerCase().contains(_query) ||
          b.specialty.toLowerCase().contains(_query);
    }).toList();

    switch (_sortMode) {
      case _SortMode.nearest:
        items.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
        break;
      case _SortMode.rating:
        items.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case _SortMode.none:
        break;
    }
    return items;
  }

  void _toggleSort(_SortMode mode) {
    setState(() {
      _sortMode = _sortMode == mode ? _SortMode.none : mode;
    });
  }

  Future<void> _handleBarberTap(BarberItem barber) async {
    final reviewCount = '${barber.reviews} ulasan';
    final result = await Navigator.of(context)
        .push<({String barberName, String dateLabel, String timeSlot})>(
          AppRoutes.pushSmooth(
            BarberProfileScreen(
              barberId: barber.id,
              barberName: barber.name,
              specialty: barber.specialty,
              rating: barber.ratingLabel,
              reviewCount: reviewCount,
              preselectedService: widget.preselectedService,
              initialProducts: widget.initialProducts,
              isSelectingForCheckout: widget.isSelectingForCheckout,
            ),
          ),
        );
    if (!mounted || !widget.isSelectingForCheckout) {
      return;
    }
    Navigator.of(context).pop(result);
  }

  void _handleNavTap(int index) {
    if (index == 0) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
    if (index == 1) {
      Navigator.of(context).push(
        AppRoutes.slideUp(
          const CatalogScreen(initialTab: CatalogTab.jasaSalon),
        ),
      );
      return;
    }
    if (index == 2) {
      return;
    }
    if (index == 3) {
      Navigator.of(
        context,
      ).push(AppRoutes.pushSmooth(const CustomerProfileScreen()));
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<BarberItem> items = _visibleBarbers;

    return Scaffold(
      backgroundColor: _surface,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildHeader(),
          _buildResultsStrip(items.length),
          Container(
            color: _surface,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  _BarberCard(
                    barber: items[i],
                    onTap: () => _handleBarberTap(items[i]),
                  ),
                  if (i != items.length - 1) const SizedBox(height: 12),
                ],
                if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      'Barber tidak ditemukan',
                      style: TextStyle(fontSize: 14, color: _secondaryText),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar:
          widget.preselectedService == null && !widget.isSelectingForCheckout
          ? _buildBottomNav()
          : null,
    );
  }

  Widget _buildHeader() {
    return Container(
      color: _headerBackground,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'LIST BARBER',
                style: TextStyle(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.92,
                  color: _eyebrow,
                ),
              ),
              if (widget.preselectedService != null) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: _bannerFill,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _border, width: 1),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.content_cut, size: 15, color: _metaText),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Memilih barber untuk: '
                          '${widget.preselectedService!.name}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.35,
                            fontWeight: FontWeight.w500,
                            color: _primaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 4),
              const Text(
                'Temukan barber\nyang tepat untukmu',
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 30,
                  height: 37.5 / 30,
                  fontWeight: FontWeight.w400,
                  color: _primaryText,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Barber terverifikasi, higienis, dan siap datang ke lokasi Anda.',
                style: TextStyle(
                  fontSize: 14,
                  height: 22.75 / 14,
                  fontWeight: FontWeight.w400,
                  color: _secondaryText,
                ),
              ),
              const SizedBox(height: 20),
              _buildSearchField(),
              const SizedBox(height: 12),
              _buildSortPills(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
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
      child: TextField(
        controller: _searchController,
        style: const TextStyle(
          fontSize: 14,
          height: 20 / 14,
          color: _primaryText,
          fontWeight: FontWeight.w400,
        ),
        decoration: InputDecoration(
          hintText: 'Cari nama atau spesialisasi',
          hintStyle: const TextStyle(
            fontSize: 14,
            height: 20 / 14,
            color: _muted,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: const Icon(Icons.search, size: 18, color: _secondaryText),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 46,
            minHeight: 56,
          ),
          filled: true,
          fillColor: _surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: _border, width: 1.3),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: _metaText, width: 1.3),
          ),
        ),
      ),
    );
  }

  Widget _buildSortPills() {
    return Row(
      children: [
        _SortPill(
          label: 'Terdekat',
          selected: _sortMode == _SortMode.nearest,
          onTap: () => _toggleSort(_SortMode.nearest),
        ),
        const SizedBox(width: 8),
        _SortPill(
          label: 'Rating Paling Tinggi',
          selected: _sortMode == _SortMode.rating,
          onTap: () => _toggleSort(_SortMode.rating),
        ),
      ],
    );
  }

  Widget _buildResultsStrip(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: _resultsStrip,
        border: Border(
          top: BorderSide(color: _stripDivider, width: 1),
          bottom: BorderSide(color: _stripDivider, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$count barber tersedia',
            style: const TextStyle(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w600,
              color: _primaryText,
            ),
          ),
          const Text(
            'Medan',
            style: TextStyle(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w400,
              color: _secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return SafeArea(
      top: false,
      child: Container(
        height: 62,
        decoration: const BoxDecoration(
          color: _surface,
          border: Border(top: BorderSide(color: _stripDivider, width: 1)),
        ),
        child: Row(
          children: [
            for (var i = 0; i < _navItems.length; i++)
              Expanded(
                child: _BottomNavItem(
                  item: _navItems[i],
                  selected: i == 2,
                  onTap: () => _handleNavTap(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

enum _SortMode { none, nearest, rating }

class _SortPill extends StatelessWidget {
  const _SortPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color textColor = selected
        ? const Color(0xFF1C1917)
        : const Color(0xFF78716C);
    final Color borderColor = selected
        ? const Color(0xFF1C1917)
        : const Color(0xFFE0D9CE);
    return SizedBox(
      height: 48,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(50),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(50),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50),
              border: Border.all(color: borderColor, width: 1.3),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                height: 16 / 12,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BarberCard extends StatelessWidget {
  const _BarberCard({required this.barber, required this.onTap});

  final BarberItem barber;
  final VoidCallback onTap;

  static const Color _primaryText = Color(0xFF1C1917);
  static const Color _secondaryText = Color(0xFF78716C);
  static const Color _metaText = Color(0xFF6E665E);
  static const Color _muted = Color(0xFFA8A099);
  static const Color _availability = Color(0xFF6F8062);
  static const Color _border = Color(0xFFE0D9CE);
  static const Color _photoBg = Color(0xFFE0D9CE);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _border, width: 1.3),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.08),
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.06),
                blurRadius: 2,
                offset: Offset(0, 1),
                spreadRadius: -1,
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 96,
                height: 112,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: _photoBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: AppImage(
                  source: barber.avatarUrl,
                  placeholder: const Icon(
                    Icons.person,
                    size: 40,
                    color: Color(0xFFB8B0A4),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            barber.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              height: 24 / 16,
                              fontWeight: FontWeight.w600,
                              color: _primaryText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.chevron_right,
                          size: 18,
                          color: _muted,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      barber.specialty,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 16 / 12,
                        fontWeight: FontWeight.w400,
                        color: _secondaryText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: _primaryText,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          barber.ratingLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 16 / 12,
                            fontWeight: FontWeight.w600,
                            color: _primaryText,
                          ),
                        ),
                        if (barber.reviews > 0) ...[
                          const SizedBox(width: 6),
                          Text(
                            barber.reviewsLabel,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 16 / 12,
                              fontWeight: FontWeight.w400,
                              color: _metaText,
                            ),
                          ),
                        ],
                        if (barber.distanceLabel.trim().isNotEmpty &&
                            barber.distanceLabel.trim() != '-') ...[
                          const SizedBox(width: 6),
                          const Text(
                            '•',
                            style: TextStyle(
                              fontSize: 12,
                              height: 16 / 12,
                              color: _metaText,
                            ),
                          ),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              barber.distanceLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                height: 16 / 12,
                                fontWeight: FontWeight.w400,
                                color: _metaText,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      barber.availability,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 16 / 12,
                        fontWeight: FontWeight.w500,
                        color: _availability,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      barber.startingPriceLabel,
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

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Material(
        color: selected ? const Color(0xFFCFCFCF) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 46,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? Colors.black : Colors.transparent,
                width: 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  item.icon,
                  size: 20,
                  color: selected ? Colors.black : const Color(0xFF3D3D3D),
                ),
                const SizedBox(height: 4),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    height: 15 / 10,
                    fontWeight: FontWeight.w500,
                    color: selected ? Colors.black : const Color(0xFF3D3D3D),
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

class _NavItem {
  const _NavItem({required this.label, required this.icon});

  final String label;
  final IconData icon;
}
