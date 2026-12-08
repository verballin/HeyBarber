import 'package:flutter/material.dart';

import '../services/firestore_service.dart';
import '../state/app_state.dart';
import '../utils/app_routes.dart';
import '../widgets/app_image.dart';
import 'checkout_screen.dart';

class BarberProfileScreen extends StatefulWidget {
  const BarberProfileScreen({
    super.key,
    this.barberId = '',
    this.barberName = 'Barber Rizky',
    this.specialty = 'Dreadlock & Classic Specialist',
    this.rating = '4.9',
    this.reviewCount = '25 ulasan',
    this.preselectedService,
    this.initialProducts = const [],
    this.isSelectingForCheckout = false,
  });

  final String barberId;
  final String barberName;
  final String specialty;
  final String rating;
  final String reviewCount;
  final HairstyleService? preselectedService;
  final List<SelectedProductItem> initialProducts;
  final bool isSelectingForCheckout;

  @override
  State<BarberProfileScreen> createState() => _BarberProfileScreenState();
}

class _BarberProfileScreenState extends State<BarberProfileScreen> {
  static const Color _background = Color(0xFFEBEBEB);
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _primaryText = Color(0xFF1C1917);
  static const Color _mutedText = Color(0xFF78716C);
  static const Color _cardBorder = Color(0xFFE0D9CE);
  static const Color _star = Color(0xFFF59E0B);
  static const Color _backPill = Color(0xFFB2B2B2);
  static const Color _button = Color(0xFF6B6B6B);
  static const Color _track = Color(0xFFE2E2E2);
  static const Color _dateIdleBorder = Color(0xFFD6D6D6);
  static const Color _unavailableFill = Color(0xFFA8A8A8);
  static const Color _unavailableText = Color(0xFF6E665E);

  static const List<({String label, String date, bool available})> _dates = [
    (label: 'Sen', date: '22', available: false),
    (label: 'Sel', date: '23', available: true),
    (label: 'Rab', date: '24', available: true),
    (label: 'Kam', date: '25', available: true),
    (label: 'Jum', date: '26', available: true),
    (label: 'Sab', date: '27', available: true),
  ];

  static const List<String> _timeSlots = [
    '09:00',
    '10:00',
    '11:00',
    '13:00',
    '14:00',
  ];

  int _activeTab = 0;
  int _selectedDateIndex = 1;
  int? _selectedTimeIndex;

  @override
  void initState() {
    super.initState();
    _selectedTimeIndex = _firstAvailableTimeIndex(_selectedDateLabel);
  }

  String _dateLabelAt(int index) {
    final item = _dates[index];
    return '${item.label} ${item.date} Sep';
  }

  String get _selectedDateLabel => _dateLabelAt(_selectedDateIndex);

  int? _firstAvailableTimeIndex(String dateLabel) {
    for (var i = 0; i < _timeSlots.length; i++) {
      if (_isTimeAvailable(i, dateLabel)) {
        return i;
      }
    }
    return null;
  }

  bool _isTimeAvailable(int index, String dateLabel) {
    // Availability is enforced atomically at booking time (Firestore transaction).
    // Local cache is not authoritative for other users' bookings.
    return true;
  }

  int? get _effectiveTimeIndex {
    final int? selected = _selectedTimeIndex;
    if (selected != null && _isTimeAvailable(selected, _selectedDateLabel)) {
      return selected;
    }
    return _firstAvailableTimeIndex(_selectedDateLabel);
  }

  String? get _selectedTime {
    final int? index = _effectiveTimeIndex;
    return index == null ? null : _timeSlots[index];
  }

  void _handleBack(BuildContext context) {
    if (widget.isSelectingForCheckout || widget.preselectedService != null) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _selectDate(int index) {
    if (!_dates[index].available) {
      return;
    }
    final String dateLabel = _dateLabelAt(index);
    setState(() {
      _selectedDateIndex = index;
      final int? current = _selectedTimeIndex;
      if (current == null || !_isTimeAvailable(current, dateLabel)) {
        _selectedTimeIndex = _firstAvailableTimeIndex(dateLabel);
      }
    });
  }

  Future<void> _handleBooking() async {
    final String? time = _selectedTime;
    if (time == null) {
      return;
    }

    if (widget.isSelectingForCheckout) {
      Navigator.of(
        context,
      ).pop<({String barberName, String dateLabel, String timeSlot})>((
        barberName: widget.barberName,
        dateLabel: _selectedDateLabel,
        timeSlot: time,
      ));
      return;
    }

    HairstyleService? service = widget.preselectedService;
    service ??= await showModalBottomSheet<HairstyleService>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => const _BookingServiceSheet(),
    );
    if (!mounted || service == null) {
      return;
    }

    Navigator.of(context).push(
      AppRoutes.pushSmooth(
        CheckoutScreen(
          serviceName: service.name,
          servicePrice: service.basePrice,
          serviceImageUrl: service.imageUrl,
          barberId: widget.barberId,
          barberName: widget.barberName,
          dateLabel: _selectedDateLabel,
          timeSlot: time,
          initialProducts: widget.initialProducts,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildCover(context),
          _buildHeader(),
          _buildTabSwitch(),
          _buildTabContent(),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) => _buildBookingFooter(context),
      ),
    );
  }

  Widget _buildCover(BuildContext context) {
    return SizedBox(
      height: 150,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Builder(
            builder: (context) {
              final barbers = AppState.instance.barbers.where((b) => b.id == widget.barberId);
              final cover = barbers.isNotEmpty ? barbers.first.coverImageUrl : defaultBarberCoverAsset;
              return Container(
                color: const Color(0xFF3A3A3A),
                child: AppImage(
                  source: cover,
                  placeholder: const Center(
                    child: Icon(
                      Icons.content_cut,
                      size: 44,
                      color: Color(0x33FFFFFF),
                    ),
                  ),
                ),
              );
            },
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
                            widget.isSelectingForCheckout ||
                                    widget.preselectedService != null
                                ? 'Kembali'
                                : 'Kembali ke Beranda',
                            style: const TextStyle(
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
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: _background,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: _dateIdleBorder,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromRGBO(0, 0, 0, 0.10),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Builder(
                  builder: (context) {
                    final barbers = AppState.instance.barbers.where((b) => b.id == widget.barberId);
                    final avatar = barbers.isNotEmpty ? barbers.first.avatarUrl : defaultBarberProfileAsset;
                    return AppImage(
                      source: avatar,
                      placeholder: const Icon(
                        Icons.person,
                        size: 38,
                        color: Color(0xFFA8A099),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.barberName,
                      style: const TextStyle(
                        fontFamily: 'serif',
                        fontSize: 20,
                        fontWeight: FontWeight.w400,
                        color: _primaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.specialty,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: _mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildBadge(
                icon: Icons.check,
                iconColor: _primaryText,
                label: 'Hygienic Certified',
              ),
              _buildBadge(
                icon: Icons.star_rounded,
                iconColor: _star,
                label: '${widget.rating} \u00B7 ${widget.reviewCount}',
              ),
              _buildBadge(label: '3 thn pengalaman'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge({
    IconData? icon,
    Color? iconColor,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E2E2),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: iconColor ?? _primaryText),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _primaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabSwitch() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 44,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: _track,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(child: _buildTab('Portofolio', 0)),
            Expanded(child: _buildTab('Ulasan', 1)),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    final bool selected = _activeTab == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _activeTab = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? _surface : Colors.transparent,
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
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? _primaryText : _mutedText,
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: _activeTab == 0 ? _buildPortfolioGrid() : _buildReviewsCard(),
    );
  }

  Widget _buildPortfolioGrid() {
    if (widget.barberId.isEmpty) {
      return _staticPortfolioGrid();
    }
    return StreamBuilder<List<PortfolioItem>>(
      stream: AppState.instance.watchPortfolio(widget.barberId),
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <PortfolioItem>[];
        if (items.isEmpty) {
          return _staticPortfolioGrid();
        }
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.0,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: _dateIdleBorder,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFC4C4C4), width: 1),
              ),
              child: item.imageUrl.isNotEmpty
                  ? AppImage(
                      source: item.imageUrl,
                      placeholder: const Icon(
                        Icons.image_outlined,
                        size: 26,
                        color: Color(0xFFA8A099),
                      ),
                    )
                  : const Icon(
                      Icons.image_outlined,
                      size: 26,
                      color: Color(0xFFA8A099),
                    ),
            );
          },
        );
      },
    );
  }

  Widget _staticPortfolioGrid() {
    final isDummy = widget.barberId.startsWith('dummy_barber_');
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.0,
      ),
      itemCount: isDummy ? 3 : 6,
      itemBuilder: (context, index) {
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: _dateIdleBorder,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFC4C4C4), width: 1),
          ),
          child: isDummy
              ? const AppImage(
                  source: defaultDummyPortfolioAsset,
                  placeholder: Icon(
                    Icons.image_outlined,
                    size: 26,
                    color: Color(0xFFA8A099),
                  ),
                )
              : const Icon(
                  Icons.image_outlined,
                  size: 26,
                  color: Color(0xFFA8A099),
                ),
        );
      },
    );
  }

  Widget _buildReviewsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder, width: 1.3),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.06),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < 4; i++)
                const Icon(Icons.star_rounded, size: 20, color: _star),
              const Icon(Icons.star_border_rounded, size: 20, color: _star),
              const SizedBox(width: 8),
              Text(
                '${widget.rating} (${widget.reviewCount})',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _primaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildReview(
            author: 'Rafi A.',
            time: 'Hari ini',
            text:
                'Potongan rambutnya sangat rapi dan sesuai dengan keinginan. '
                'Barbernya ramah dan profesional. Sangat puas!',
          ),
          const SizedBox(height: 16),
          _buildReview(
            author: 'Anonymous',
            time: 'Kemarin',
            text:
                'Layanan cepat dan bersih. Saya memesan perm hair dan hasilnya '
                'sangat bagus. Akan kembali lagi!',
          ),
        ],
      ),
    );
  }

  Widget _buildReview({
    required String author,
    required String time,
    required String text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _primaryText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    time,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFFA8A099),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 5; i++)
                  const Icon(Icons.star_rounded, size: 14, color: _star),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            height: 1.5,
            fontWeight: FontWeight.w400,
            color: _primaryText,
          ),
        ),
      ],
    );
  }

  Widget _buildBookingFooter(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: _surface,
          border: Border(top: BorderSide(color: _cardBorder, width: 1)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pilih Jadwal',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: _mutedText,
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < _dates.length; i++) ...[
                    _buildDateTile(i),
                    if (i != _dates.length - 1) const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < _timeSlots.length; i++) ...[
                    _buildTimePill(i),
                    if (i != _timeSlots.length - 1) const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: Material(
                color: _selectedTime == null ? _unavailableFill : _button,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: _selectedTime == null ? null : _handleBooking,
                  child: Center(
                    child: Text(
                      _selectedTime == null
                          ? 'Jadwal Penuh'
                          : 'Booking Barber Ini',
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
          ],
        ),
      ),
    );
  }

  Widget _buildDateTile(int index) {
    final item = _dates[index];
    final bool selected = _selectedDateIndex == index && item.available;

    final Color fill;
    final Color border;
    final Color textColor;
    if (!item.available) {
      fill = _unavailableFill;
      border = _unavailableFill;
      textColor = _unavailableText;
    } else if (selected) {
      fill = _button;
      border = _primaryText;
      textColor = Colors.white;
    } else {
      fill = _surface;
      border = _dateIdleBorder;
      textColor = _primaryText;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: item.available ? () => _selectDate(index) : null,
      child: Container(
        width: 50,
        height: 52,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              item.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              item.date,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimePill(int index) {
    final String label = _timeSlots[index];
    final bool available = _isTimeAvailable(index, _selectedDateLabel);
    final bool selected = available && _effectiveTimeIndex == index;

    final Color fill;
    final Color border;
    final Color textColor;
    if (!available) {
      fill = _unavailableFill;
      border = _unavailableFill;
      textColor = _unavailableText;
    } else if (selected) {
      fill = _button;
      border = _primaryText;
      textColor = Colors.white;
    } else {
      fill = _surface;
      border = _dateIdleBorder;
      textColor = _primaryText;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: available
          ? () => setState(() => _selectedTimeIndex = index)
          : null,
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: 1),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

class _BookingServiceSheet extends StatelessWidget {
  const _BookingServiceSheet();

  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _primaryText = Color(0xFF1C1917);
  static const Color _mutedText = Color(0xFF78716C);
  static const Color _eyebrow = Color(0xFFA1988E);
  static const Color _border = Color(0xFFE0D9CE);
  static const Color _fieldFill = Color(0xFFFAFAF7);

  @override
  Widget build(BuildContext context) {
    final List<HairstyleService> services = AppState.instance.services;
    return Container(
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
                'Pilih layanan untuk melanjutkan dengan barber dan jadwal ini.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  fontWeight: FontWeight.w400,
                  color: _mutedText,
                ),
              ),
              const SizedBox(height: 16),
              for (final service in services)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: _fieldFill,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => Navigator.of(context).pop(service),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: _border, width: 1),
                        ),
                        child: Row(
                          children: [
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
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: _mutedText,
                                    ),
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
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.chevron_right,
                              size: 18,
                              color: _eyebrow,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
