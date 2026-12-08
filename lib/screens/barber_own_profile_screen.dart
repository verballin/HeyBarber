import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../utils/app_routes.dart';
import 'chat_screen.dart';
import 'live_tracking_screen.dart';
import 'login_screen.dart';

class BarberOwnProfileScreen extends StatefulWidget {
  const BarberOwnProfileScreen({super.key});

  @override
  State<BarberOwnProfileScreen> createState() => _BarberOwnProfileScreenState();
}

class _BarberOwnProfileScreenState extends State<BarberOwnProfileScreen> {
  static const Color _background = Color(0xFFFAFAF7);
  static const Color _profileSurface = Color(0xFFEBEBEB);
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _primaryText = Color(0xFF1C1917);
  static const Color _mutedText = Color(0xFF78716C);
  static const Color _eyebrow = Color(0xFFA1988E);
  static const Color _cardBorder = Color(0xFFE0D9CE);
  static const Color _rule = Color(0xFFE8E2D9);
  static const Color _button = Color(0xFF6B6B6B);
  static const Color _star = Color(0xFFF59E0B);
  static const Color _upcomingDot = Color(0xFF6F8062);
  static const Color _completedDot = Color(0xFFA8A099);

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

  void _handleAddPortfolio() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => const _AddPortfolioSheet(),
    );
  }

  Future<void> _previewPortfolioItem(PortfolioItem item) async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAFAF7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: _cardBorder, width: 1.3),
          ),
          title: Text(
            item.title,
            style: const TextStyle(
              fontFamily: 'serif',
              fontSize: 18,
              fontWeight: FontWeight.w400,
              color: _primaryText,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                height: 140,
                decoration: BoxDecoration(
                  color: item.tintColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.content_cut,
                  size: 36,
                  color: Color(0x661C1917),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                item.styleTag,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: _mutedText,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Tutup', style: TextStyle(color: _mutedText)),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(
                'Hapus',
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

    if (shouldDelete == true) {
      AppState.instance.removePortfolioItem(item.id);
    }
  }

  void _handleOpenRoute() {
    Navigator.of(context).push(
      AppRoutes.pushSmooth(
        const LiveTrackingScreen(
          destinationLabel: 'Lokasi Pelanggan',
          isBarberView: true,
          items: [(name: '1x Premium Gentleman Cut', price: 'Rp 90.000')],
        ),
      ),
    );
  }

  void _handleChatCustomer() {
    Navigator.of(context).push(
      AppRoutes.pushSmooth(
        const ChatScreen(currentUserRole: 'barber', peerName: 'Bima Arya'),
      ),
    );
  }

  void _handleLogout() {
    Navigator.of(context).pushAndRemoveUntil(
      AppRoutes.pushSmooth(const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [_buildCoverAndHeader(), _buildAgendaSection()],
      ),
    );
  }

  Widget _buildCoverAndHeader() {
    return Container(
      color: _profileSurface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 150,
            width: double.infinity,
            color: const Color(0xFF3A3A3A),
            child: const Center(
              child: Icon(
                Icons.content_cut,
                size: 44,
                color: Color(0x33FFFFFF),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD6D6D6),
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
                      child: const Icon(
                        Icons.person,
                        size: 38,
                        color: Color(0xFFA8A099),
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Barber Rizky',
                            style: TextStyle(
                              fontFamily: 'serif',
                              fontSize: 20,
                              fontWeight: FontWeight.w400,
                              color: _primaryText,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Dreadlock & Classic Specialist',
                            style: TextStyle(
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
                      label: '4.9 \u00B7 25 ulasan',
                    ),
                    _buildBadge(label: '3 thn pengalaman'),
                  ],
                ),
                const SizedBox(height: 16),
                _buildPortfolioBar(),
                const SizedBox(height: 14),
                _buildPortfolioGrid(),
              ],
            ),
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

  Widget _buildPortfolioBar() {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E2E2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(
                    color: Color.fromRGBO(0, 0, 0, 0.10),
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Text(
                'Portofolio',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _primaryText,
                ),
              ),
            ),
          ),
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: _handleAddPortfolio,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.add, size: 15, color: _mutedText),
                        SizedBox(width: 4),
                        Text(
                          'Tambah Portofolio',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: _mutedText,
                          ),
                        ),
                      ],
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

  Widget _buildPortfolioGrid() {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final items = AppState.instance.barberPortfolio;
        if (items.isEmpty) {
          return Container(
            height: 120,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F2ED),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE0D9CE), width: 1),
            ),
            child: const Text(
              'Belum ada portofolio. Tambahkan hasil potongan Anda.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Color(0xFF78716C)),
            ),
          );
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
            return _PortfolioTile(
              item: item,
              onTap: () => _previewPortfolioItem(item),
            );
          },
        );
      },
    );
  }

  Widget _buildAgendaSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      decoration: const BoxDecoration(
        color: _background,
        border: Border(top: BorderSide(color: _rule, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'AGENDA LAYANAN',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              color: _eyebrow,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Riwayat booking',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 22,
              fontWeight: FontWeight.w400,
              color: _primaryText,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Lihat tujuan berikutnya dan lokasi yang sudah dikunjungi.',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: _mutedText,
            ),
          ),
          const SizedBox(height: 16),
          _buildUpcomingCard(),
          const SizedBox(height: 12),
          _buildCompletedCard(),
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
                onTap: _handleLogout,
                child: const Center(
                  child: Text(
                    'Keluar dari akun',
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
      ),
    );
  }

  Widget _buildUpcomingCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  _StatusDot(color: _upcomingDot),
                  SizedBox(width: 6),
                  Text(
                    'BERIKUTNYA',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: _mutedText,
                    ),
                  ),
                ],
              ),
              const Text(
                'Hari ini, 10.30',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _primaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Bima Arya',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: _primaryText,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Premium Gentleman Cut',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: _mutedText,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: _rule),
          const SizedBox(height: 12),
          const _LocationRow(address: 'Jl. Kemang Raya No. 18, Bangka'),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: Material(
                    color: _button,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _handleOpenRoute,
                      child: const Center(
                        child: Text(
                          'Buka rute tujuan',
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
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: Material(
                    color: _surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: _cardBorder, width: 1.3),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _handleChatCustomer,
                      child: const Center(
                        child: Text(
                          'Chat Pelanggan',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  _StatusDot(color: _completedDot),
                  SizedBox(width: 6),
                  Text(
                    'SELESAI',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: _mutedText,
                    ),
                  ),
                ],
              ),
              const Text(
                'Sabtu, 26 September 2026',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _primaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Farhan Akbar',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: _primaryText,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Skin Fade + Beard Trim',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: _mutedText,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: _rule),
          const SizedBox(height: 12),
          const _LocationRow(address: 'Jl. Cipete Dalam No. 7, Cipete'),
        ],
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({required this.address});

  final String address;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.location_on_outlined,
          size: 15,
          color: Color(0xFF78716C),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            address,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: Color(0xFF78716C),
            ),
          ),
        ),
      ],
    );
  }
}

class _AddPortfolioSheet extends StatefulWidget {
  const _AddPortfolioSheet();

  @override
  State<_AddPortfolioSheet> createState() => _AddPortfolioSheetState();
}

class _AddPortfolioSheetState extends State<_AddPortfolioSheet> {
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _primaryText = Color(0xFF1C1917);
  static const Color _mutedText = Color(0xFF78716C);
  static const Color _border = Color(0xFFE0D9CE);
  static const Color _fieldFill = Color(0xFFFAFAF7);
  static const Color _button = Color(0xFF6B6B6B);

  static const List<Color> _previewTones = [
    Color(0xFFF5F2ED),
    Color(0xFFEDE4D8),
    Color(0xFFE3D8C8),
    Color(0xFFD8CBB8),
  ];

  static const List<String> _styleOptions = [
    'Fade',
    'Classic',
    'Dreadlocks',
    'Perm',
  ];

  late final TextEditingController _titleController;
  String _selectedStyle = 'Fade';
  int _toneIndex = 0;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _handleSave() {
    final messenger = ScaffoldMessenger.of(context);
    final title = _titleController.text.trim();
    AppState.instance.addPortfolioItem(
      PortfolioItem(
        id: 'portfolio-${DateTime.now().microsecondsSinceEpoch}',
        title: title.isEmpty ? 'Gaya Rambut Baru' : title,
        styleTag: _selectedStyle,
        tintColor: _previewTones[_toneIndex],
      ),
    );
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Portofolio berhasil ditambahkan')),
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
                  'Tambah Portofolio',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    color: _primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tampilkan hasil potongan terbaik Anda.',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: _mutedText,
                  ),
                ),
                const SizedBox(height: 18),
                GestureDetector(
                  onTap: () {
                    // TODO: Integrate image_picker and upload to database
                    setState(() {
                      _toneIndex = (_toneIndex + 1) % _previewTones.length;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: double.infinity,
                    height: 120,
                    decoration: BoxDecoration(
                      color: _previewTones[_toneIndex],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _border, width: 1.3),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.add_photo_alternate_outlined,
                          size: 32,
                          color: _mutedText,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Ketuk untuk pilih foto',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _mutedText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pratinjau warna ${_toneIndex + 1}/4',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFFA1988E),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Judul Portofolio',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _titleController,
                  style: const TextStyle(fontSize: 13, color: _primaryText),
                  decoration: InputDecoration(
                    hintText: 'Contoh: Low Taper Fade',
                    hintStyle: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFFA1988E),
                    ),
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
                      borderSide: const BorderSide(
                        color: _primaryText,
                        width: 1.2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Kategori Gaya',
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
                  children: _styleOptions
                      .map((style) => _buildStyleChip(style))
                      .toList(),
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
                          'Simpan Portofolio',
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

  Widget _buildStyleChip(String style) {
    final isSelected = _selectedStyle == style;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedStyle = style;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? _primaryText : _fieldFill,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: isSelected ? _primaryText : _border,
            width: 1.2,
          ),
        ),
        child: Text(
          style,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? Colors.white : _mutedText,
          ),
        ),
      ),
    );
  }
}

class _PortfolioTile extends StatelessWidget {
  const _PortfolioTile({required this.item, required this.onTap});

  final PortfolioItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: item.tintColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0D9CE), width: 1),
        ),
        child: Stack(
          children: [
            const Positioned.fill(
              child: Center(
                child: Icon(
                  Icons.content_cut,
                  size: 26,
                  color: Color(0x661C1917),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(7, 10, 7, 6),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0x991C1917)],
                  ),
                ),
                child: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9,
                    height: 1.2,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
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
