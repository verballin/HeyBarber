import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../utils/app_routes.dart';
import 'chat_screen.dart';

class LiveTrackingScreen extends StatefulWidget {
  const LiveTrackingScreen({
    super.key,
    this.barberName = 'Barber Rizky',
    this.specialty = 'Fade Specialist',
    this.rating = '4.9',
    this.plateNumber = 'B 4521 ZXY',
    this.destinationLabel = 'Rumah Anda',
    this.isBarberView = false,
    this.items = const [
      (name: '1x Premium Gentleman Cut', price: 'Rp 90.000'),
      (name: '1x Clay Pomade Matte', price: 'Rp 85.000'),
    ],
  });

  final String barberName;
  final String specialty;
  final String rating;
  final String plateNumber;
  final String destinationLabel;
  final bool isBarberView;
  final List<({String name, String price})> items;

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> {
  static const Color _primaryText = Color(0xFF1C1917);
  static const Color _mutedText = Color(0xFF78716C);
  static const Color _metaText = Color(0xFF6E665E);
  static const Color _eyebrow = Color(0xFFA1988E);
  static const Color _border = Color(0xFFD6D6D6);
  static const Color _cardFill = Color(0xFFF3F3F1);
  static const Color _backPill = Color(0xFFB2B2B2);
  static const Color _star = Color(0xFFF59E0B);

  bool _isCancelling = false;

  void _handleBack(BuildContext context) {
    if (widget.isBarberView) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _handleCall() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Menghubungi ${widget.barberName}...')),
    );
  }

  void _handleChat() {
    final String peerName = widget.isBarberView
        ? 'Bima Arya'
        : widget.barberName;
    Navigator.of(context).push(
      AppRoutes.pushSmooth(
        ChatScreen(
          currentUserRole: widget.isBarberView ? 'barber' : 'customer',
          peerName: peerName,
        ),
      ),
    );
  }

  Future<void> _handleCancelOrder() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFAFAF7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: _border, width: 1.3),
          ),
          title: const Text(
            'Batalkan Pesanan?',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 18,
              fontWeight: FontWeight.w400,
              color: _primaryText,
            ),
          ),
          content: const Text(
            'Pesanan yang sedang berlangsung akan dibatalkan dan barber '
            'tidak akan melanjutkan perjalanan.',
            style: TextStyle(fontSize: 13, height: 1.5, color: _mutedText),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Tidak', style: TextStyle(color: _mutedText)),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(
                'Ya, Batalkan',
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

    if (confirmed != true || !mounted) {
      return;
    }
    setState(() {
      _isCancelling = true;
    });
    try {
      await AppState.instance.cancelActiveOrder();
      if (!mounted) {
        return;
      }
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e, st) {
      debugPrint('Cancel order failed: $e');
      debugPrint('$st');
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membatalkan pesanan. Coba lagi.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCancelling = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6F977A),
      body: Column(
        children: [
          Expanded(flex: 53, child: _buildMap(context)),
          Expanded(flex: 47, child: _buildSheet()),
        ],
      ),
    );
  }

  Widget _buildMap(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double w = constraints.maxWidth;
        final double h = constraints.maxHeight;
        final double startX = w * 0.30;
        final double startY = h * 0.26;
        final double endX = w * 0.74;
        final double endY = h * 0.86;

        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned.fill(
              child: CustomPaint(painter: const _DummyMapPainter()),
            ),
            Positioned(
              top: 14,
              right: 16,
              child: SafeArea(bottom: false, child: _buildBackPill(context)),
            ),
            Positioned(
              left: startX - 85,
              top: startY - 60,
              child: SizedBox(
                width: 170,
                child: _BarberMapPin(barberName: widget.barberName),
              ),
            ),
            Positioned(
              left: endX - 85,
              top: endY - 44,
              child: SizedBox(
                width: 170,
                child: _CustomerMapPin(
                  destinationLabel: widget.destinationLabel,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBackPill(BuildContext context) {
    return SizedBox(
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
                  widget.isBarberView
                      ? 'Kembali ke Profil'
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
    );
  }

  Widget _buildSheet() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFEBEBEB),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.08),
            blurRadius: 12,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCCCCCC),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: _metaText,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Barber sedang di jalan',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: _metaText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildEtaCard(),
              const SizedBox(height: 16),
              _buildBarberRow(),
              const SizedBox(height: 16),
              _buildOrderCard(),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: _isCancelling ? null : _handleCancelOrder,
                  style: TextButton.styleFrom(
                    foregroundColor: _mutedText,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  child: _isCancelling
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _mutedText,
                          ),
                        )
                      : const Text(
                          'Batalkan Pesanan',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.underline,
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

  Widget _buildEtaCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Estimasi Tiba',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: _mutedText,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: const [
                  Text(
                    '12',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: _primaryText,
                    ),
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Menit',
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: _mutedText,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: const [
                SizedBox(
                  width: 48,
                  height: 48,
                  child: CircularProgressIndicator(
                    value: 0.30,
                    strokeWidth: 3.5,
                    backgroundColor: Color(0xFFD6D6D6),
                    valueColor: AlwaysStoppedAnimation(Color(0xFF1C1917)),
                  ),
                ),
                Text(
                  '30%',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _primaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarberRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: _border,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.person, size: 28, color: Color(0xFFA8A099)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.barberName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _primaryText,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  const Icon(Icons.star_rounded, size: 14, color: _star),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${widget.rating} \u00B7 ${widget.specialty}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: _mutedText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                widget.plateNumber,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: _eyebrow,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _contactButton(icon: Icons.phone_outlined, onTap: _handleCall),
        const SizedBox(width: 8),
        _contactButton(icon: Icons.chat_bubble_outline, onTap: _handleChat),
      ],
    );
  }

  Widget _contactButton({required IconData icon, required VoidCallback onTap}) {
    return SizedBox(
      width: 40,
      height: 40,
      child: Material(
        color: _cardFill,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _border, width: 1),
            ),
            child: Icon(icon, size: 18, color: _primaryText),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PESANAN ANDA',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: _eyebrow,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < widget.items.length; i++) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.items[i].name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: _metaText,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  widget.items[i].price,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _primaryText,
                  ),
                ),
              ],
            ),
            if (i != widget.items.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _BarberMapPin extends StatelessWidget {
  const _BarberMapPin({required this.barberName});

  final String barberName;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(50),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.12),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.content_cut, size: 12, color: Color(0xFF1C1917)),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  barberName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1C1917),
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(width: 1.5, height: 10, color: const Color(0xFF3F5245)),
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: Color(0x26000000),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: Color(0xFF1C1917),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.two_wheeler_rounded,
                size: 18,
                color: Color(0xFFF59E0B),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CustomerMapPin extends StatelessWidget {
  const _CustomerMapPin({required this.destinationLabel});

  final String destinationLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFF1C1917),
            borderRadius: BorderRadius.circular(50),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.18),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.home_rounded, size: 12, color: Colors.white),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  destinationLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(width: 1.5, height: 8, color: const Color(0xFF1C1917)),
        Container(
          width: 10,
          height: 10,
          decoration: const BoxDecoration(
            color: Color(0xFF1C1917),
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}

class _DummyMapPainter extends CustomPainter {
  const _DummyMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Paint base = Paint()..color = const Color(0xFF6F977A);
    canvas.drawRect(Offset.zero & size, base);

    final Paint blockPaint = Paint()..color = const Color(0xFF8BA893);
    void drawBlock(double left, double top, double width, double height) {
      final RRect rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(w * left, h * top, w * width, h * height),
        const Radius.circular(10),
      );
      canvas.drawRRect(rect, blockPaint);
    }

    drawBlock(0.04, 0.34, 0.18, 0.12);
    drawBlock(0.58, 0.06, 0.24, 0.14);
    drawBlock(0.34, 0.62, 0.20, 0.14);

    final Paint road = Paint()
      ..color = const Color(0xFFB8C4BA)
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round;
    for (final double f in const [0.16, 0.48, 0.82]) {
      canvas.drawLine(Offset(w * f, 0), Offset(w * f, h), road);
    }
    for (final double f in const [0.22, 0.52, 0.80]) {
      canvas.drawLine(Offset(0, h * f), Offset(w, h * f), road);
    }

    final Path route = Path()
      ..moveTo(w * 0.30, h * 0.26)
      ..cubicTo(w * 0.30, h * 0.40, w * 0.40, h * 0.46, w * 0.52, h * 0.50)
      ..cubicTo(w * 0.66, h * 0.56, w * 0.64, h * 0.68, w * 0.70, h * 0.76)
      ..cubicTo(w * 0.75, h * 0.81, w * 0.74, h * 0.83, w * 0.74, h * 0.86);
    final Paint routePaint = Paint()
      ..color = const Color(0xFF3F5245)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    const double dash = 8;
    const double gap = 6;
    for (final metric in route.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double end = distance + dash < metric.length
            ? distance + dash
            : metric.length;
        canvas.drawPath(metric.extractPath(distance, end), routePaint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DummyMapPainter oldDelegate) => false;
}
