import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../utils/app_routes.dart';
import 'barber_list_screen.dart';
import 'catalog_screen.dart';
import 'live_tracking_screen.dart';
import 'login_screen.dart';

class CustomerProfileScreen extends StatelessWidget {
  const CustomerProfileScreen({super.key});

  static const Color _background = Color(0xFFEBEBEB);
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _band = Color(0xFFF5F2ED);
  static const Color _primaryText = Color(0xFF1C1917);
  static const Color _mutedText = Color(0xFF78716C);
  static const Color _eyebrow = Color(0xFFA1988E);
  static const Color _cardBorder = Color(0xFFE0D9CE);
  static const Color _rule = Color(0xFFE8E2D9);
  static const Color _avatarFill = Color(0xFFE0D9CE);
  static const Color _avatarIcon = Color(0xFFB8B0A4);

  static const List<_NavItem> _navItems = [
    _NavItem(label: 'Beranda', icon: Icons.home_outlined),
    _NavItem(label: 'Jelajah', icon: Icons.explore_outlined),
    _NavItem(label: 'Booking', icon: Icons.calendar_today_outlined),
    _NavItem(label: 'Profil', icon: Icons.person_outline),
  ];

  void _openEditProfileSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => const _EditProfileSheet(),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    await AppState.instance.logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      AppRoutes.pushSmooth(const LoginScreen()),
      (route) => false,
    );
  }

  void _handleNavTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        Navigator.of(context).popUntil((route) => route.isFirst);
        break;
      case 1:
        Navigator.of(context).push(
          AppRoutes.slideUp(
            const CatalogScreen(initialTab: CatalogTab.jasaSalon),
          ),
        );
        break;
      case 2:
        Navigator.of(
          context,
        ).push(AppRoutes.pushSmooth(const BarberListScreen()));
        break;
      case 3:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: _background,
          body: SafeArea(
            bottom: false,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildTopSection(context),
                _buildAddressBand(context),
                _buildActivitySection(context),
              ],
            ),
          ),
          bottomNavigationBar: _buildBottomNav(context),
        );
      },
    );
  }

  Widget _buildTopSection(BuildContext context) {
    return Container(
      color: _background,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Profil saya',
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 24,
                  fontWeight: FontWeight.w400,
                  color: _primaryText,
                ),
              ),
              SizedBox(
                height: 36,
                child: Material(
                  color: _surface,
                  elevation: 1,
                  shadowColor: const Color(0x33000000),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                    side: const BorderSide(color: _cardBorder, width: 1),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(50),
                    onTap: () => _openEditProfileSheet(context),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Center(
                        child: Text(
                          'Edit Profil',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _primaryText,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: _cardDecoration,
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: _avatarFill,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.person, size: 34, color: _avatarIcon),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppState.instance.customerName,
                        style: const TextStyle(
                          fontFamily: 'serif',
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                          color: _primaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppState.instance.whatsappNumber.isNotEmpty
                            ? AppState.instance.whatsappNumber
                            : (AppState.instance.userEmail ?? '-'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: _mutedText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Pelanggan sejak 2025',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: _eyebrow,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressBand(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: _band,
        border: Border(
          top: BorderSide(color: _rule, width: 1),
          bottom: BorderSide(color: _rule, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ALAMAT TERSIMPAN',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              color: _eyebrow,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Digunakan untuk layanan home service',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: _mutedText,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: _cardDecoration,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _openEditProfileSheet(context),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _primaryText,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.home_outlined,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppState.instance.addressLabel,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _primaryText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppState.instance.addressDetail,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            fontWeight: FontWeight.w400,
                            color: _mutedText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Patokan: ${AppState.instance.addressLandmark}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            color: _eyebrow,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivitySection(BuildContext context) {
    return Container(
      color: _background,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: AnimatedBuilder(
        animation: AppState.instance,
        builder: (context, _) {
          final orders = [...AppState.instance.bookingHistory];
          orders.sort((a, b) {
            if (a.isOngoing != b.isOngoing) return a.isOngoing ? -1 : 1;
            return b.createdAt.compareTo(a.createdAt);
          });
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'AKTIVITAS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  color: _eyebrow,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  const Text(
                    'Riwayat booking',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 22,
                      fontWeight: FontWeight.w400,
                      color: _primaryText,
                    ),
                  ),
                  Text(
                    '${orders.length} booking',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: _mutedText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (orders.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Belum ada riwayat booking.',
                    style: TextStyle(fontSize: 12, color: _mutedText),
                  ),
                )
              else
                for (var i = 0; i < orders.length; i++) ...[
                  _BookingCard(
                    order: orders[i],
                    onTap: () => _handleBookingTap(context, orders[i]),
                  ),
                  if (i != orders.length - 1) const SizedBox(height: 12),
                ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: Material(
                  color: _surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: _cardBorder, width: 1.3),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _handleLogout(context),
                    child: const Center(
                      child: Text(
                        'Keluar',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _primaryText,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _handleBookingTap(BuildContext context, ActiveOrder order) {
    if (!order.isOngoing) return;
    AppState.instance.setActiveOrder(order);
    Navigator.of(context).push(
      AppRoutes.pushSmooth(
        LiveTrackingScreen(
          barberName: order.barberName ?? 'Barber',
          items: order.items,
        ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 62,
        decoration: const BoxDecoration(
          color: _surface,
          border: Border(top: BorderSide(color: _rule, width: 1)),
        ),
        child: Row(
          children: [
            for (var i = 0; i < _navItems.length; i++)
              Expanded(
                child: _BottomNavItem(
                  item: _navItems[i],
                  selected: i == 3,
                  onTap: () => _handleNavTap(context, i),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static const BoxDecoration _cardDecoration = BoxDecoration(
    color: _surface,
    borderRadius: BorderRadius.all(Radius.circular(16)),
    border: Border.fromBorderSide(BorderSide(color: _cardBorder, width: 1.3)),
    boxShadow: [
      BoxShadow(
        color: Color.fromRGBO(0, 0, 0, 0.06),
        blurRadius: 10,
        offset: Offset(0, 3),
      ),
    ],
  );
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet();

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _primaryText = Color(0xFF1C1917);
  static const Color _border = Color(0xFFE0D9CE);
  static const Color _fieldFill = Color(0xFFFAFAF7);
  static const Color _button = Color(0xFF6B6B6B);

  late final TextEditingController _nameController;
  late final TextEditingController _labelController;
  late final TextEditingController _addressController;
  late final TextEditingController _landmarkController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: AppState.instance.customerName,
    );
    _labelController = TextEditingController(
      text: AppState.instance.addressLabel,
    );
    _addressController = TextEditingController(
      text: AppState.instance.addressDetail,
    );
    _landmarkController = TextEditingController(
      text: AppState.instance.addressLandmark,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _labelController.dispose();
    _addressController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  void _handleSave() {
    final messenger = ScaffoldMessenger.of(context);
    AppState.instance.updateCustomerProfile(
      customerName: _nameController.text.trim(),
      addressLabel: _labelController.text.trim(),
      addressDetail: _addressController.text.trim(),
      addressLandmark: _landmarkController.text.trim(),
    );
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Profil dan lokasi berhasil diperbarui')),
    );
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
                const Text(
                  'Edit Profil',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    color: _primaryText,
                  ),
                ),
                const SizedBox(height: 18),
                _buildField(
                  label: 'Nama lengkap',
                  hint: 'Masukkan nama lengkap',
                  controller: _nameController,
                ),
                const SizedBox(height: 14),
                _buildField(
                  label: 'Label Alamat',
                  hint: 'Contoh: Rumah',
                  controller: _labelController,
                ),
                const SizedBox(height: 14),
                _buildField(
                  label: 'Alamat Lengkap',
                  hint: 'Jalan, nomor, kelurahan, kota',
                  controller: _addressController,
                  minLines: 2,
                  maxLines: 3,
                ),
                const SizedBox(height: 14),
                _buildField(
                  label: 'Patokan Lokasi',
                  hint: 'Contoh: pagar kayu cokelat',
                  controller: _landmarkController,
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
                      onTap: _handleSave,
                      child: const Center(
                        child: Text(
                          'Simpan Perubahan',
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

  Widget _buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    int minLines = 1,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: _primaryText,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          minLines: minLines,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 13, color: _primaryText),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFA1988E)),
            filled: true,
            fillColor: _fieldFill,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _border, width: 1.2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _primaryText, width: 1.2),
            ),
          ),
        ),
      ],
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.order, this.onTap});

  final ActiveOrder order;
  final VoidCallback? onTap;

  static const Color _primaryText = Color(0xFF1C1917);
  static const Color _mutedText = Color(0xFF78716C);
  static const Color _eyebrow = Color(0xFFA1988E);
  static const Color _cardBorder = Color(0xFFE0D9CE);
  static const Color _rule = Color(0xFFE8E2D9);
  static const Color _completedPill = Color(0xFFF0ECE5);

  String get _statusLabel {
    switch (order.status) {
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      case 'pending':
        return 'Menunggu';
      case 'confirmed':
        return 'Dikonfirmasi';
      case 'on_the_way':
        return 'Di jalan';
      case 'in_progress':
        return 'Sedang berlangsung';
      case 'ongoing':
      default:
        return 'Berlangsung';
    }
  }

  String get _dateLabel {
    final date = order.dateLabel?.trim() ?? '';
    final time = order.timeSlot?.trim() ?? '';
    if (date.isEmpty && time.isEmpty) return 'Jadwal belum ditentukan';
    if (date.isEmpty) return time;
    if (time.isEmpty) return date;
    return '$date \u00B7 $time';
  }

  @override
  Widget build(BuildContext context) {
    final isOngoing = order.isOngoing;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: isOngoing ? onTap : null,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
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
                  Expanded(
                    child: Text(
                      order.barberName?.isNotEmpty == true
                          ? order.barberName!
                          : 'Pesanan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _primaryText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isOngoing ? _primaryText : _completedPill,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Text(
                      _statusLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isOngoing ? Colors.white : _mutedText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                order.serviceName,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: _mutedText,
                ),
              ),
              if (isOngoing) ...[
                const SizedBox(height: 6),
                const Text(
                  'Ketuk untuk lihat live tracking',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: _primaryText,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              const Divider(height: 1, thickness: 1, color: _rule),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _dateLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: _eyebrow,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    order.totalFormatted,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _primaryText,
                    ),
                  ),
                ],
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
