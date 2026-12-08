import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../utils/app_routes.dart';
import '../widgets/app_image.dart';
import 'barber_list_screen.dart';
import 'barber_profile_screen.dart';
import 'catalog_screen.dart';
import 'customer_profile_screen.dart';
import 'live_tracking_screen.dart';

const Color _background = Color(0xFFE9E9E9);
const Color _surface = Color(0xFFFFFFFF);
const Color _border = Color(0xFFD6D6D6);
const Color _primaryText = Color(0xFF1C1917);
const Color _mutedText = Color(0xFF78716C);
const Color _promoBackground = Color(0xFF1A1A1A);
const Color _promoAccent = Color(0xFFC4A882);
const Color _gold = Color(0xFFF59E0B);
const Color _selectedNav = Color(0xFFCFCFCF);
const Color _unselectedNav = Color(0xFF3D3D3D);
const Color _photoPlaceholder = Color(0xFF2E2E2E);
const Color _cardPlaceholder = Color(0xFFD6D6D6);

const List<_NavItem> _navItems = [
  _NavItem(label: 'Beranda', icon: Icons.home_outlined),
  _NavItem(label: 'Jelajah', icon: Icons.explore_outlined),
  _NavItem(label: 'Booking Barber', icon: Icons.calendar_today_outlined),
  _NavItem(label: 'Profil', icon: Icons.person_outline),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;

  void _openCatalog(CatalogTab tab) {
    Navigator.of(
      context,
    ).push(AppRoutes.pushSmooth(CatalogScreen(initialTab: tab)));
  }

  void _openActiveOrder(ActiveOrder order) {
    Navigator.of(context).push(
      AppRoutes.pushSmooth(
        LiveTrackingScreen(
          barberName: order.barberName ?? 'Kurir Reguler',
          items: order.items,
        ),
      ),
    );
  }

  void _handleNavTap(int index) {
    if (index == 1) {
      Navigator.of(context).push(
        AppRoutes.slideUp(
          const CatalogScreen(initialTab: CatalogTab.jasaSalon),
        ),
      );
      return;
    }
    if (index == 2) {
      Navigator.of(
        context,
      ).push(AppRoutes.pushSmooth(const BarberListScreen()));
      return;
    }
    if (index == 3) {
      Navigator.of(
        context,
      ).push(AppRoutes.pushSmooth(const CustomerProfileScreen()));
      return;
    }
    setState(() => _selectedTab = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            const _Header(),
            AnimatedBuilder(
              animation: AppState.instance,
              builder: (context, _) {
                final ActiveOrder? order = AppState.instance.activeOrder;
                if (order == null) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: _ActiveOrderBanner(
                    order: order,
                    onTrack: () => _openActiveOrder(order),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            _PromoCard(onTap: () => _openCatalog(CatalogTab.jasaSalon)),
            const SizedBox(height: 20),
            _LayananSection(
              onJasaTap: () => _openCatalog(CatalogTab.jasaSalon),
              onProdukTap: () => _openCatalog(CatalogTab.tokoProduk),
            ),
            const SizedBox(height: 28),
            _BarberTerbaikSection(
              onSeeAllTap: () {
                Navigator.of(
                  context,
                ).push(AppRoutes.pushSmooth(const BarberListScreen()));
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 62,
          decoration: const BoxDecoration(
            color: _surface,
            border: Border(top: BorderSide(color: _border, width: 1)),
          ),
          child: Row(
            children: [
              for (var i = 0; i < _navItems.length; i++)
                Expanded(
                  child: _BottomNavItem(
                    item: _navItems[i],
                    selected: i == _selectedTab,
                    onTap: () => _handleNavTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final name = AppState.instance.customerName;
        final greeting = name.isNotEmpty ? 'Halo, ${name.split(' ').first}!' : 'Halo!';
        return Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _surface,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black, width: 1),
              ),
              child: const Center(
                child: Icon(Icons.person, size: 24, color: _mutedText),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selamat datang',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: _mutedText),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    greeting,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _primaryText,
                    ),
                  ),
                ],
              ),
            ),
            const _PointsPill(),
          ],
        );
      },
    );
  }
}

class _PointsPill extends StatelessWidget {
  const _PointsPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: _border, width: 1),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 16, color: _gold),
          SizedBox(width: 6),
          Text(
            '1.500 Pts',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _primaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 205,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _promoBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.10),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 58,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PROMO AKTIF',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.0,
                      color: _promoAccent,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Diskon 20%\ndicukur oleh\nBarber Spesialis',
                      style: TextStyle(
                        fontSize: 22,
                        height: 1.2,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Berlaku s.d. 30 Sep 2026',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0x80FFFFFF),
                      ),
                    ),
                  ),
                  const Spacer(),
                  _PromoButton(onTap: onTap),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 42,
            child: ColoredBox(
              color: _photoPlaceholder,
              child: Image.asset(
                'assets/images/promo_carousel.jpg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(
                      Icons.content_cut,
                      size: 56,
                      color: Color(0xFF6B6B6B),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PromoButton extends StatelessWidget {
  const _PromoButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          child: const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Pesan Sekarang',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _primaryText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LayananSection extends StatelessWidget {
  const _LayananSection({required this.onJasaTap, required this.onProdukTap});

  final VoidCallback onJasaTap;
  final VoidCallback onProdukTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'LAYANAN',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.8,
            color: _mutedText,
          ),
        ),
        const SizedBox(height: 12),
        AnimatedBuilder(
          animation: AppState.instance,
          builder: (context, _) {
            final appState = AppState.instance;
            return Row(
              children: [
                Expanded(
                  child: _ServiceCard(
                    icon: Icons.content_cut_rounded,
                    title: 'Jasa Pangkas',
                    subtitle: '${appState.barbers.length} Barber aktif',
                    onTap: onJasaTap,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ServiceCard(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Toko Produk',
                    subtitle: '${appState.products.length} produk',
                    onTap: onProdukTap,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 133,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _border, width: 1),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.08),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 28, color: _primaryText),
              const Spacer(),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _primaryText,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: _mutedText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarberTerbaikSection extends StatelessWidget {
  const _BarberTerbaikSection({required this.onSeeAllTap});

  final VoidCallback onSeeAllTap;

  @override
  Widget build(BuildContext context) {
    final List<BarberItem> barbers = AppState.instance.barbers;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Flexible(
              child: Text(
                'Barber Terbaik',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _primaryText,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: GestureDetector(
                onTap: onSeeAllTap,
                behavior: HitTestBehavior.opaque,
                child: const Text(
                  'Lihat semua',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(fontSize: 14, color: _mutedText),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 215,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: barbers.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final barber = barbers[index];
              return _BarberCard(
                barber: barber,
                onTap: () {
                  Navigator.of(context).push(
                    AppRoutes.pushSmooth(
                      BarberProfileScreen(
                        barberId: barber.id,
                        barberName: barber.name,
                        specialty: barber.specialty,
                        rating: barber.ratingLabel,
                        reviewCount: barber.reviewsLabel,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BarberCard extends StatelessWidget {
  const _BarberCard({required this.barber, required this.onTap});

  final BarberItem barber;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 144,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border, width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.08),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 128,
              width: double.infinity,
              color: _cardPlaceholder,
              child: AppImage(
                source: barber.avatarUrl,
                placeholder: const Center(
                  child: Icon(Icons.person, size: 52, color: Color(0xFFB5B5B5)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    barber.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _primaryText,
                    ),
                  ),
                  Text(
                    barber.specialty,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: _mutedText),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 14, color: _gold),
                      const SizedBox(width: 4),
                      Text(
                        barber.ratingLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _primaryText,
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
    );
  }
}

class _ActiveOrderBanner extends StatelessWidget {
  const _ActiveOrderBanner({required this.order, required this.onTrack});

  final ActiveOrder order;
  final VoidCallback onTrack;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _promoBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.10),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0x1FC4A882),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.two_wheeler_rounded,
              size: 20,
              color: _promoAccent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pesanan Sedang Berlangsung',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    color: _promoAccent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  order.serviceName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  order.barberName ?? 'Kurir Reguler',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFFD6D6D6),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 34,
            child: Material(
              color: _surface,
              borderRadius: BorderRadius.circular(50),
              child: InkWell(
                borderRadius: BorderRadius.circular(50),
                onTap: onTrack,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: Center(
                    child: Text(
                      'Lacak',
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
        color: selected ? _selectedNav : _surface,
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
                  color: selected ? Colors.black : _unselectedNav,
                ),
                const SizedBox(height: 4),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    color: selected ? Colors.black : _unselectedNav,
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
