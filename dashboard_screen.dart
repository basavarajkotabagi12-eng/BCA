import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../shared/widgets/premium_widgets.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/language_provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../search/search_screen.dart';
import '../search/passenger_search_screen.dart';
import '../driver/driver_screen.dart';
import '../pnr/pnr_screen.dart';
import '../bookings/my_bookings_screen.dart';
import '../../core/models/ksrtc_models.dart';
import '../../core/services/booking_service.dart';
import '../../core/services/search_history_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const _HomeTab(),
    const MyBookingsScreen(),
    const _HistoryTab(),
    const _AlertsTab(),
    const _SettingsTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedGradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(context),
              Expanded(child: _pages[_currentIndex]),
              _buildBottomNav(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName ?? 'Traveller';

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Welcome, $name 👋",
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const Text(
                "SARIGE INSIGHT",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: () => _showProfileSheet(context, user),
            child: CircleAvatar(
              backgroundColor: AppTheme.ksrtcRed.withValues(alpha: 0.2),
              child: const Icon(Icons.person_outline, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showProfileSheet(BuildContext context, User? user) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.slateBack,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: AppTheme.ksrtcRed.withValues(alpha: 0.2),
              child: const Icon(Icons.person, color: Colors.white, size: 40),
            ),
            const SizedBox(height: 16),
            Text(
              user?.displayName ?? 'Traveller',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              user?.email ?? '',
              style: const TextStyle(color: Colors.white54, fontSize: 13),
            ),
            const SizedBox(height: 28),
            const Divider(color: Colors.white10),
            const SizedBox(height: 12),
            _buildProfileOption(
              icon: Icons.person_outline,
              label: 'My Profile',
              onTap: () => Navigator.pop(context),
            ),
            _buildProfileOption(
              icon: Icons.bookmark_border,
              label: 'My Bookings',
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 1);
              },
            ),
            _buildProfileOption(
              icon: Icons.history_rounded,
              label: 'History',
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 2);
              },
            ),
            _buildProfileOption(
              icon: Icons.settings_outlined,
              label: 'Settings',
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 4);
              },
            ),
            const SizedBox(height: 8),
            const Divider(color: Colors.white10),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  if (context.mounted) Navigator.pop(context);
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text("LOGOUT",
                    style: TextStyle(
                        fontWeight: FontWeight.bold, letterSpacing: 1)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.ksrtcRed,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: Colors.white70),
      title: Text(label,
          style: const TextStyle(color: Colors.white, fontSize: 15)),
      trailing: const Icon(Icons.arrow_forward_ios,
          color: Colors.white24, size: 14),
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildBottomNav() {
    final items = [
      {'icon': Icons.home_filled, 'label': 'Home'},
      {'icon': Icons.bookmark_border, 'label': 'Bookings'},
      {'icon': Icons.history_rounded, 'label': 'History'},
      {'icon': Icons.notifications_none_rounded, 'label': 'Alerts'},
      {'icon': Icons.settings_outlined, 'label': 'Settings'},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      color: Colors.black.withValues(alpha: 0.2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(items.length, (index) {
          final isActive = _currentIndex == index;
          return GestureDetector(
            onTap: () => setState(() => _currentIndex = index),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  items[index]['icon'] as IconData,
                  color: isActive ? AppTheme.ksrtcRed : Colors.white54,
                  size: 22,
                ),
                const SizedBox(height: 4),
                Text(
                  items[index]['label'] as String,
                  style: TextStyle(
                    color: isActive ? AppTheme.ksrtcRed : Colors.white54,
                    fontSize: 10,
                    fontWeight:
                        isActive ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

// ─── HOME TAB ───────────────────────────────────────────────
class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final services = [
      {'icon': Icons.directions_bus_rounded, 'label': 'Plan Journey', 'screen': const SearchScreen()},
      {'icon': Icons.confirmation_num_rounded, 'label': 'My Bookings', 'screen': const MyBookingsScreen()},
      {'icon': Icons.search_rounded, 'label': 'PNR Search', 'screen': const PnrScreen()},
      {'icon': Icons.radar_rounded, 'label': 'Live Status', 'screen': const PassengerSearchScreen()},
      {'icon': Icons.location_searching_rounded, 'label': 'Track Trip', 'screen': const PassengerSearchScreen()},
      {'icon': Icons.drive_eta_rounded, 'label': 'Driver Mode', 'screen': const DriverScreen()},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.ksrtcRed,
                    AppTheme.ksrtcRed.withValues(alpha: 0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.ksrtcRed.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Book Your Bus",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold)),
                        SizedBox(height: 6),
                        Text("Search KSRTC buses across Karnataka",
                            style: TextStyle(
                                color: Colors.white70, fontSize: 13)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.search_rounded,
                        color: Colors.white, size: 28),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          const Text("Quick Services",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: services.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              final s = services[index];
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => s['screen'] as Widget),
                ),
                child: GlassCard(
                  opacity: 0.1,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(s['icon'] as IconData,
                          color: AppTheme.ksrtcRed, size: 28),
                      const SizedBox(height: 8),
                      Text(s['label'] as String,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w500),
                          textAlign: TextAlign.center),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ─── HISTORY TAB ────────────────────────────────────────────
class _HistoryTab extends StatefulWidget {
  const _HistoryTab();

  @override
  State<_HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<_HistoryTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  static const _red = Color(0xFFE53935);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("History",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text("Your search & travel records",
                  style: TextStyle(color: Colors.white54, fontSize: 13)),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: _red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white54,
                  labelStyle: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13),
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: '🔍  Search History'),
                    Tab(text: '🎫  Booking History'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _SearchHistoryList(),
              _BookingHistoryList(),
            ],
          ),
        ),
      ],
    );
  }
}

class _SearchHistoryList extends StatelessWidget {
  static const _red = Color(0xFFE53935);

  @override
  Widget build(BuildContext context) {
    final service = SearchHistoryService();
    return StreamBuilder<List<SearchHistory>>(
      stream: service.getSearchHistoryStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _red));
        }
        final searches = snapshot.data ?? [];
        if (searches.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.search_off_rounded, size: 64, color: Colors.white24),
                SizedBox(height: 16),
                Text('No search history yet',
                    style: TextStyle(color: Colors.white54, fontSize: 16, fontWeight: FontWeight.w500)),
                SizedBox(height: 8),
                Text('Your bus searches will appear here',
                    style: TextStyle(color: Colors.white38, fontSize: 13)),
              ],
            ),
          );
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${searches.length} searches',
                      style: const TextStyle(color: Colors.white54, fontSize: 13)),
                  GestureDetector(
                    onTap: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          backgroundColor: const Color(0xFF252B3B),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          title: const Text('Clear History?', style: TextStyle(color: Colors.white)),
                          content: const Text('All search history will be deleted.', style: TextStyle(color: Colors.white60)),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel', style: TextStyle(color: Colors.white54))),
                            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear', style: TextStyle(color: _red))),
                          ],
                        ),
                      );
                      if (confirm == true) await service.clearSearchHistory();
                    },
                    child: const Text('Clear All', style: TextStyle(color: _red, fontSize: 13)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: searches.length,
                itemBuilder: (context, index) {
                  final s = searches[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF252B3B),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _red.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.search, color: _red, size: 18),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${s.fromPlace}  →  ${s.toPlace}',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                              const SizedBox(height: 4),
                              Text('Travel: ${s.travelDate}  •  Searched: ${s.searchDate}',
                                  style: const TextStyle(color: Colors.white38, fontSize: 11)),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 13),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BookingHistoryList extends StatelessWidget {
  static const _red = Color(0xFFE53935);

  @override
  Widget build(BuildContext context) {
    final service = BookingService();
    return StreamBuilder<List<SavedBooking>>(
      stream: service.getBookingsStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _red));
        }
        final bookings = snapshot.data ?? [];
        if (bookings.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.confirmation_number_outlined, size: 64, color: Colors.white24),
                SizedBox(height: 16),
                Text('No booking history yet',
                    style: TextStyle(color: Colors.white54, fontSize: 16, fontWeight: FontWeight.w500)),
                SizedBox(height: 8),
                Text('Your booked tickets will appear here',
                    style: TextStyle(color: Colors.white38, fontSize: 13)),
              ],
            ),
          );
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text('${bookings.length} ticket${bookings.length == 1 ? '' : 's'}',
                      style: const TextStyle(color: Colors.white54, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: bookings.length,
                itemBuilder: (context, index) {
                  final b = bookings[index];
                  final isConfirmed = b.status == 'Confirmed';
                  final statusColor = isConfirmed ? Colors.greenAccent : Colors.redAccent;
                  final borderColor = isConfirmed ? Colors.green.withOpacity(0.25) : Colors.red.withOpacity(0.25);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF252B3B),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(b.ticketNumber,
                                style: const TextStyle(color: _red, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(b.status, style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(Icons.circle, size: 9, color: _red),
                            const SizedBox(width: 8),
                            Text(b.fromPlace, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, size: 13, color: Colors.white38),
                            const SizedBox(width: 8),
                            Expanded(child: Text(b.toPlace, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14))),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Divider(color: Colors.white10),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            _chip(Icons.person_outline, b.passengerName),
                            _chip(Icons.directions_bus, b.busNumber),
                            _chip(Icons.event_seat_outlined, 'Seat ${b.seatNumber}'),
                            _chip(Icons.access_time, b.dateTime),
                            _chip(Icons.currency_rupee, '₹${b.fare}'),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _chip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: Colors.white38),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
      ],
    );
  }
}

// ─── ALERTS TAB ─────────────────────────────────────────────
class _AlertsTab extends StatelessWidget {
  const _AlertsTab();

  @override
  Widget build(BuildContext context) {
    final alerts = [
      {'icon': Icons.info_outline, 'title': 'Bus Delay Alert', 'msg': 'Your Bengaluru→Mysuru bus is delayed by 15 mins.', 'time': '2 hrs ago', 'color': Colors.orange},
      {'icon': Icons.check_circle_outline, 'title': 'Booking Confirmed', 'msg': 'Your ticket for Airavat Club Class is confirmed.', 'time': '1 day ago', 'color': AppTheme.successGreen},
      {'icon': Icons.campaign_outlined, 'title': 'New Route Added', 'msg': 'KSRTC adds new Hubballi→Goa express service.', 'time': '3 days ago', 'color': AppTheme.ksrtcRed},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Alerts & Notifications",
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text("Stay updated with latest info",
              style: TextStyle(color: Colors.white54, fontSize: 13)),
          const SizedBox(height: 20),
          ...alerts.map((a) => _buildAlertCard(a)),
        ],
      ),
    );
  }

  Widget _buildAlertCard(Map<String, dynamic> a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        opacity: 0.1,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(a['icon'] as IconData, color: a['color'] as Color, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a['title'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(a['msg'] as String, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 6),
                    Text(a['time'] as String, style: const TextStyle(color: Colors.white38, fontSize: 11)),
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

// ─── SETTINGS TAB ───────────────────────────────────────────
class _SettingsTab extends ConsumerStatefulWidget {
  const _SettingsTab();

  @override
  ConsumerState<_SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends ConsumerState<_SettingsTab> {
  bool _notifications = true;
  bool _locationAccess = true;
  bool _delayAlerts = true;

  @override
  Widget build(BuildContext context) {
    // ✅ Watch dark mode from Riverpod
    final themeNotifier = ref.read(themeModeProvider.notifier);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Settings",
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text("Customize your experience",
              style: TextStyle(color: Colors.white54, fontSize: 13)),
          const SizedBox(height: 24),
          _buildSectionTitle("Preferences"),
          GlassCard(
            opacity: 0.1,
            child: Column(
              children: [
                _buildToggle("Push Notifications", Icons.notifications_outlined,
                    _notifications, (v) => setState(() => _notifications = v)),
                _buildDivider(),
                // ✅ Dark Mode — actually works now!
                _buildToggle(
                  "Dark Mode",
                  isDark ? Icons.dark_mode : Icons.light_mode_outlined,
                  isDark,
                  (v) => themeNotifier.toggle(),
                ),
                _buildDivider(),
                // ✅ Language Switcher
                _buildLanguageTile(context, ref),
                _buildDivider(),
                _buildToggle("Location Access", Icons.location_on_outlined,
                    _locationAccess, (v) => setState(() => _locationAccess = v)),
                _buildDivider(),
                _buildToggle("Delay Alerts", Icons.alarm_outlined,
                    _delayAlerts, (v) => setState(() => _delayAlerts = v)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionTitle("About"),
          GlassCard(
            opacity: 0.1,
            child: Column(
              children: [
                _buildInfoTile("App Version", "1.0.0"),
                _buildDivider(),
                _buildInfoTile("Developer", "Basavaraj Kotabagi"),
                _buildDivider(),
                _buildInfoTile("Powered by", "KSRTC + Firebase + Flutter"),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text("LOGOUT",
                  style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.ksrtcRed,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildLanguageTile(BuildContext context, WidgetRef ref) {
    final langNotifier = ref.read(languageProvider.notifier);
    final currentCode = ref.watch(languageProvider).languageCode;

    final languages = [
      {'code': 'en', 'label': 'English', 'flag': '🇬🇧'},
      {'code': 'kn', 'label': 'ಕನ್ನಡ', 'flag': '🇮🇳'},
      {'code': 'hi', 'label': 'हिन्दी', 'flag': '🇮🇳'},
    ];

    final currentLang = languages.firstWhere(
      (l) => l['code'] == currentCode,
      orElse: () => languages[0],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.language_outlined, color: Colors.white54, size: 20),
          const SizedBox(width: 14),
          const Expanded(
            child: Text('Language', style: TextStyle(color: Colors.white, fontSize: 14)),
          ),
          GestureDetector(
            onTap: () {
              showModalBottomSheet(
                context: context,
                backgroundColor: const Color(0xFF1E293B),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                builder: (_) => Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Select Language',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      ...languages.map((lang) {
                        final isSelected = lang['code'] == currentCode;
                        return GestureDetector(
                          onTap: () {
                            langNotifier.setLanguage(lang['code']!);
                            Navigator.pop(context);
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.ksrtcRed.withValues(alpha: 0.15)
                                  : Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected ? AppTheme.ksrtcRed : Colors.white10,
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(lang['flag']!, style: const TextStyle(fontSize: 22)),
                                const SizedBox(width: 14),
                                Text(lang['label']!,
                                    style: TextStyle(
                                      color: isSelected ? AppTheme.ksrtcRed : Colors.white,
                                      fontSize: 16,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    )),
                                const Spacer(),
                                if (isSelected)
                                  const Icon(Icons.check_circle, color: AppTheme.ksrtcRed, size: 20),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.ksrtcRed.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.ksrtcRed.withValues(alpha: 0.3)),
              ),
              child: Text(
                '${currentLang['flag']} ${currentLang['label']}',
                style: const TextStyle(color: AppTheme.ksrtcRed, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(title,
          style: const TextStyle(
              color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
    );
  }

  Widget _buildToggle(String label, IconData icon, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: Colors.white54, size: 20),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 14))),
          Switch(value: value, onChanged: onChanged, activeColor: AppTheme.ksrtcRed),
        ],
      ),
    );
  }

  Widget _buildInfoTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildDivider() =>
      const Divider(color: Colors.white10, height: 1, indent: 18, endIndent: 18);
}
