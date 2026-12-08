import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../utils/app_routes.dart';
import '../widgets/app_image.dart';
import 'barber_list_screen.dart';

class HairstyleDetailScreen extends StatelessWidget {
  const HairstyleDetailScreen({
    super.key,
    this.title = 'Premium Gentleman Haircut',
    this.priceLabel = 'Rp 90.000 - 110.000',
    this.basePrice,
    this.rating = '4.9',
    this.bookingCount = '110 booking',
    this.duration = '60\u201375 menit',
    this.description =
        'Layanan potong rambut premium untuk tampilan rapi dan profesional. '
        'Barber akan berkonsultasi terlebih dahulu untuk memahami gaya yang '
        'Anda inginkan, menyesuaikannya dengan bentuk wajah, lalu '
        'menyelesaikan potongan dengan detail dan styling yang tahan '
        'sepanjang hari.',
    this.imageUrl = '',
  });

  final String title;
  final String priceLabel;
  final int? basePrice;
  final String rating;
  final String bookingCount;
  final String duration;
  final String description;
  final String imageUrl;

  static const Color _background = Color(0xFFFAFAF7);
  static const Color _primaryText = Color(0xFF1C1917);
  static const Color _bodyText = Color(0xFF78716C);
  static const Color _checkText = Color(0xFF6E665E);
  static const Color _eyebrow = Color(0xFFA1988E);
  static const Color _pillBg = Color(0xFFF0ECE5);
  static const Color _noteBg = Color(0xFFF5F2ED);
  static const Color _rule = Color(0xFFE8E2D9);
  static const Color _divider = Color(0xFFE0D9CE);
  static const Color _star = Color(0xFFFFDE09);
  static const Color _button = Color(0xFF6B6B6B);
  static const Color _backPill = Color(0xFFB2B2B2);

  void _handleBack(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  int _parsePrice(String label) {
    final match = RegExp(r'Rp\s*([\d.]+)').firstMatch(label);
    if (match != null) {
      final value = int.tryParse(match.group(1)!.replaceAll('.', ''));
      if (value != null) {
        return value;
      }
    }
    return 90000;
  }

  void _handleBooking(BuildContext context) {
    final HairstyleService service = HairstyleService(
      id: title.toLowerCase().replaceAll(' ', '-'),
      name: title,
      priceLabel: priceLabel,
      basePrice: basePrice ?? _parsePrice(priceLabel),
      rating: rating,
      duration: duration,
      description: description,
      imageUrl: imageUrl,
    );
    Navigator.of(
      context,
    ).push(AppRoutes.pushSmooth(BarberListScreen(preselectedService: service)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 140),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHero(context),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSummary(),
                  const SizedBox(height: 24),
                  _buildMetadata(),
                  const SizedBox(height: 24),
                  _buildInclusions(),
                  const SizedBox(height: 24),
                  _buildTransportNote(),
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
    return SizedBox(
      height: 288,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            color: const Color(0xFFD6D6D6),
            child: AppImage(
              source: imageUrl,
              fit: BoxFit.cover,
              placeholder: const Center(
                child: Icon(
                  Icons.content_cut,
                  size: 72,
                  color: Color(0xFF8A8A8A),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 96,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 16, right: 16),
                child: SizedBox(
                  height: 36,
                  child: Material(
                    color: _backPill,
                    borderRadius: BorderRadius.circular(50),
                    child: InkWell(
                      onTap: () => _handleBack(context),
                      borderRadius: BorderRadius.circular(50),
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
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'SIGNATURE SERVICE',
          style: TextStyle(
            fontSize: 12,
            height: 16 / 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.68,
            color: _eyebrow,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'serif',
            fontSize: 30,
            height: 1.25,
            fontWeight: FontWeight.w400,
            color: _primaryText,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              priceLabel,
              style: const TextStyle(
                fontSize: 20,
                height: 28 / 20,
                fontWeight: FontWeight.w600,
                color: _primaryText,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _pillBg,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, size: 14, color: _star),
                  const SizedBox(width: 4),
                  Text(
                    '$rating \u00B7 $bookingCount',
                    style: const TextStyle(
                      fontSize: 12,
                      height: 16 / 12,
                      fontWeight: FontWeight.w600,
                      color: _primaryText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          description,
          style: const TextStyle(
            fontSize: 14,
            height: 22.75 / 14,
            fontWeight: FontWeight.w400,
            color: _bodyText,
          ),
        ),
      ],
    );
  }

  Widget _buildMetadata() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: _rule, width: 1.3),
          bottom: BorderSide(color: _rule, width: 1.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: _MetadataItem(
              icon: Icons.access_time_outlined,
              label: 'DURASI',
              value: duration,
            ),
          ),
          Container(
            width: 1,
            height: 40,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            color: _divider,
          ),
          Expanded(
            child: _MetadataItem(
              icon: Icons.shopping_bag_outlined,
              label: 'LOKASI',
              value: 'Home service',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInclusions() {
    const items = [
      'Konsultasi gaya rambut sesuai bentuk wajah',
      'Premium haircut dengan teknik presisi',
      'Hair wash, hot towel, dan finishing styling',
      'Peralatan steril untuk setiap pelanggan',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'TERMASUK DALAM LAYANAN',
          style: TextStyle(
            fontSize: 12,
            height: 16 / 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.68,
            color: _eyebrow,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Satu sesi, lengkap dan personal',
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 24,
            height: 32 / 24,
            fontWeight: FontWeight.w400,
            color: _primaryText,
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < items.length; i++) ...[
          _ChecklistRow(text: items[i]),
          if (i != items.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildTransportNote() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _noteBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.info_outline, size: 18, color: _checkText),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Harga sudah termasuk transportasi barber untuk area layanan hingga 5 km.',
              style: TextStyle(
                fontSize: 12,
                height: 19.5 / 12,
                fontWeight: FontWeight.w400,
                color: _bodyText,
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
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.95),
          border: const Border(top: BorderSide(color: _divider, width: 1.3)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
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
                    onTap: () => _handleBooking(context),
                    borderRadius: BorderRadius.circular(16),
                    child: const Center(
                      child: Text(
                        'Booking Sekarang',
                        style: TextStyle(
                          fontSize: 14,
                          height: 20 / 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pilih barber dan jadwal pada langkah berikutnya',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                height: 15 / 10,
                fontWeight: FontWeight.w400,
                color: _eyebrow,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetadataItem extends StatelessWidget {
  const _MetadataItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFF0ECE5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 18, color: const Color(0xFF1C1917)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  height: 15 / 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                  color: Color(0xFFA1988E),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  height: 20 / 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1C1917),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            color: Color(0xFF1C1917),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, size: 14, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              height: 22.75 / 14,
              fontWeight: FontWeight.w400,
              color: Color(0xFF6E665E),
            ),
          ),
        ),
      ],
    );
  }
}
