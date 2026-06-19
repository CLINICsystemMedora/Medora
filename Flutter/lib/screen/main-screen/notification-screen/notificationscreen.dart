import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../di.dart';
import '../../../model/notification_response.dart';
import 'notification_state.dart';
import 'notificationviewmodel.dart';

// ── Design tokens ─────────────────────────────────────────────
class _N {
  static const primary = Color(0xFF0A6E6E);
  static const primaryLight = Color(0xFFE6F4F4);
  static const accent = Color(0xFF00C2B2);
  static const surface = Color(0xFFF7FAFA);
  static const textDark = Color(0xFF0D1F22);
  static const textMid = Color(0xFF4A6572);
  static const textLight = Color(0xFF8FA9B2);
  static const divider = Color(0xFFE3ECEE);
  static const shadow = Color(0x14006060);
}

class _TypeConfig {
  final Color bgColor, iconBgColor, iconColor, borderColor, badgeColor;
  final IconData icon;
  final String badge;

  const _TypeConfig(
      {required this.bgColor,
      required this.iconBgColor,
      required this.iconColor,
      required this.borderColor,
      required this.badgeColor,
      required this.icon,
      required this.badge});
}

_TypeConfig _typeOf(String title) {
  final t = title.toLowerCase();
  if (t.contains('success') ||
      t.contains('confirmed') ||
      t.contains('booked')) {
    return const _TypeConfig(
        bgColor: Color(0xFFF0FFF4),
        iconBgColor: Color(0xFFD1FAE5),
        iconColor: Color(0xFF059669),
        borderColor: Color(0xFF6EE7B7),
        badgeColor: Color(0xFF059669),
        icon: Icons.check_circle_rounded,
        badge: 'Success');
  }
  if (t.contains('cancel')) {
    return const _TypeConfig(
        bgColor: Color(0xFFFFF1F2),
        iconBgColor: Color(0xFFFFE4E6),
        iconColor: Color(0xFFE11D48),
        borderColor: Color(0xFFFDA4AF),
        badgeColor: Color(0xFFE11D48),
        icon: Icons.cancel_rounded,
        badge: 'Cancelled');
  }
  if (t.contains('change') ||
      t.contains('changed') ||
      t.contains('reschedule')) {
    return const _TypeConfig(
        bgColor: Color(0xFFFFFBEB),
        iconBgColor: Color(0xFFFEF3C7),
        iconColor: Color(0xFFD97706),
        borderColor: Color(0xFFFCD34D),
        badgeColor: Color(0xFFD97706),
        icon: Icons.edit_calendar_rounded,
        badge: 'Changed');
  }
  if (t.contains('remind')) {
    return const _TypeConfig(
        bgColor: Color(0xFFF0F9FF),
        iconBgColor: Color(0xFFE0F2FE),
        iconColor: Color(0xFF0284C7),
        borderColor: Color(0xFF7DD3FC),
        badgeColor: Color(0xFF0284C7),
        icon: Icons.alarm_rounded,
        badge: 'Reminder');
  }
  return const _TypeConfig(
      bgColor: Color(0xFFF0FDFA),
      iconBgColor: Color(0xFFCCFBF1),
      iconColor: Color(0xFF0A6E6E),
      borderColor: Color(0xFF99F6E4),
      badgeColor: Color(0xFF0A6E6E),
      icon: Icons.notifications_rounded,
      badge: 'Info');
}

// ═══════════════════════════════════════════════════════════════
class NotificationScreen extends StatefulWidget {
  static const String routeName = "notification";

  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late final NotificationViewModel _vm;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _vm = NotificationViewModel(getIt());

    // ✅ جيب الـ Notifications أول مرة
    _vm.loadNotificationsFirstTime();

    // ✅ كل 10 ثواني اعمل Refresh أوتوماتيك
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      _vm.loadNotifications();
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // ✅ وقف الـ Timer لما تخرج من الـ Screen
    _vm.close();
    super.dispose();
  }

  bool _isToday(DateTime d) {
    final n = DateTime.now();
    return d.year == n.year && d.month == n.month && d.day == n.day;
  }

  bool _isYesterday(DateTime d) {
    final y = DateTime.now().subtract(const Duration(days: 1));
    return d.year == y.year && d.month == y.month && d.day == y.day;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _vm,
      child: Scaffold(
        backgroundColor: _N.surface,
        body: Column(children: [
          _buildHeader(context),
          Expanded(child: _buildBody()),
        ]),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      color: _N.primary,
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 12, 20, 20),
      child: Row(children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white, size: 18)),
        ),
        const SizedBox(width: 14),
        const Expanded(
            child: Text("Notifications",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3))),
        GestureDetector(
          onTap: () => _showLegend(context),
          child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.info_outline_rounded,
                  color: Colors.white, size: 20)),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () {
            final state = _vm.state;
            if (state is NotificationSuccess) {
              for (final n in state.notifications) {
                if (!n.isRead) _vm.markAsRead(n.id);
              }
            }
          },
          child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.done_all_rounded,
                  color: Colors.white, size: 20)),
        ),
      ]),
    );
  }

  Widget _buildBody() {
    return BlocBuilder<NotificationViewModel, NotificationState>(
      bloc: _vm,
      builder: (context, state) {
        if (state is NotificationLoading) {
          return const Center(
              child: CircularProgressIndicator(color: _N.primary));
        }
        if (state is NotificationError) {
          return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.error_outline, color: _N.textLight, size: 48),
            const SizedBox(height: 12),
            Text(state.message, style: const TextStyle(color: _N.textMid)),
          ]));
        }
        if (state is NotificationSuccess) {
          final all = state.notifications;
          if (all.isEmpty) return _emptyState();
          final today = all.where((e) => _isToday(e.date)).toList();
          final yesterday = all.where((e) => _isYesterday(e.date)).toList();
          final older = all
              .where((e) => !_isToday(e.date) && !_isYesterday(e.date))
              .toList();
          final unread = all.where((e) => !e.isRead).length;

          return RefreshIndicator(
            color: _N.primary,
            onRefresh: () async => _vm.loadNotifications(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (unread > 0) ...[
                  _unreadBanner(unread),
                  const SizedBox(height: 16)
                ],
                if (today.isNotEmpty) ...[
                  _groupLabel("Today"),
                  const SizedBox(height: 10),
                  ...today.map((e) =>
                      _NotifCard(n: e, onTap: () => _vm.markAsRead(e.id))),
                  const SizedBox(height: 20),
                ],
                if (yesterday.isNotEmpty) ...[
                  _groupLabel("Yesterday"),
                  const SizedBox(height: 10),
                  ...yesterday.map((e) =>
                      _NotifCard(n: e, onTap: () => _vm.markAsRead(e.id))),
                  const SizedBox(height: 20),
                ],
                if (older.isNotEmpty) ...[
                  _groupLabel("Earlier"),
                  const SizedBox(height: 10),
                  ...older.map((e) =>
                      _NotifCard(n: e, onTap: () => _vm.markAsRead(e.id))),
                ],
              ],
            ),
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _emptyState() {
    return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
          width: 80,
          height: 80,
          decoration: const BoxDecoration(
              color: _N.primaryLight, shape: BoxShape.circle),
          child: const Icon(Icons.notifications_off_outlined,
              color: _N.primary, size: 36)),
      const SizedBox(height: 16),
      const Text("No Notifications Yet",
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w700, color: _N.textDark)),
      const SizedBox(height: 6),
      const Text("We'll notify you when something arrives",
          style: TextStyle(fontSize: 13.5, color: _N.textMid)),
    ]));
  }

  Widget _unreadBanner(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
          color: _N.primaryLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _N.primary.withOpacity(0.25))),
      child: Row(children: [
        Container(
            width: 28,
            height: 28,
            decoration:
                const BoxDecoration(color: _N.primary, shape: BoxShape.circle),
            child: Center(
                child: Text('$count',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800)))),
        const SizedBox(width: 10),
        Text('$count unread notification${count > 1 ? 's' : ''}',
            style: const TextStyle(
                fontSize: 13.5,
                color: _N.primary,
                fontWeight: FontWeight.w600)),
      ]),
    );
  }

  Widget _groupLabel(String label) {
    return Row(children: [
      Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
              color: _N.accent, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 8),
      Text(label,
          style: const TextStyle(
              fontSize: 13.5, fontWeight: FontWeight.w700, color: _N.textDark)),
    ]);
  }

  void _showLegend(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: _N.divider, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          const Text("Notification Colors",
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: _N.textDark)),
          const SizedBox(height: 20),
          _legendRow(
              Icons.check_circle_rounded,
              const Color(0xFF059669),
              const Color(0xFFD1FAE5),
              "Success / Confirmed",
              "Booking confirmed successfully"),
          _legendRow(
              Icons.cancel_rounded,
              const Color(0xFFE11D48),
              const Color(0xFFFFE4E6),
              "Cancelled",
              "Appointment was cancelled"),
          _legendRow(
              Icons.edit_calendar_rounded,
              const Color(0xFFD97706),
              const Color(0xFFFEF3C7),
              "Changed / Rescheduled",
              "Appointment time or date changed"),
          _legendRow(
              Icons.alarm_rounded,
              const Color(0xFF0284C7),
              const Color(0xFFE0F2FE),
              "Reminder",
              "Upcoming appointment reminder"),
          _legendRow(Icons.notifications_rounded, const Color(0xFF0A6E6E),
              const Color(0xFFCCFBF1), "General Info", "Other notifications"),
        ]),
      ),
    );
  }

  Widget _legendRow(
      IconData icon, Color color, Color bg, String label, String sub) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(children: [
        Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: bg, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 22)),
        const SizedBox(width: 14),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _N.textDark)),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(fontSize: 12.5, color: _N.textMid)),
        ])),
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
class _NotifCard extends StatelessWidget {
  final NotificationResponse n;
  final VoidCallback onTap;

  const _NotifCard({required this.n, required this.onTap});

  String _fmt(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final h = d.hour;
    final min = d.minute.toString().padLeft(2, '0');
    final ampm = h >= 12 ? 'PM' : 'AM';
    final hr = h % 12 == 0 ? 12 : h % 12;
    return '${months[d.month - 1]} ${d.day}  ·  $hr:$min $ampm';
  }

  @override
  Widget build(BuildContext context) {
    final bool isRead = n.isRead;
    final config = _typeOf(n.title);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isRead ? Colors.white : config.bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isRead ? _N.divider : config.borderColor,
              width: isRead ? 1 : 1.5),
          boxShadow: [
            BoxShadow(
                color: isRead ? _N.shadow : config.iconColor.withOpacity(0.10),
                blurRadius: isRead ? 6 : 14,
                offset: const Offset(0, 3))
          ],
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: isRead ? _N.surface : config.iconBgColor,
                  borderRadius: BorderRadius.circular(13)),
              child: Icon(config.icon,
                  color: isRead ? _N.textLight : config.iconColor, size: 22)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Row(children: [
                  Expanded(
                      child: Text(n.title,
                          style: TextStyle(
                              fontWeight:
                                  isRead ? FontWeight.w600 : FontWeight.w700,
                              fontSize: 14,
                              color: isRead ? _N.textDark : config.iconColor))),
                  if (!isRead)
                    Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                            color: config.badgeColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8)),
                        child: Text(config.badge,
                            style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: config.badgeColor))),
                ]),
                const SizedBox(height: 4),
                Text(n.message,
                    style: TextStyle(
                        fontSize: 13,
                        color: isRead ? _N.textLight : _N.textMid,
                        height: 1.4)),
                const SizedBox(height: 6),
                Row(children: [
                  Icon(Icons.access_time_rounded,
                      size: 12,
                      color: isRead ? _N.textLight : config.iconColor),
                  const SizedBox(width: 4),
                  Text(_fmt(n.date),
                      style: TextStyle(
                          fontSize: 11.5,
                          color: isRead ? _N.textLight : config.iconColor,
                          fontWeight: FontWeight.w500)),
                  const Spacer(),
                  if (!isRead)
                    Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                            color: config.badgeColor, shape: BoxShape.circle)),
                ]),
              ])),
        ]),
      ),
    );
  }
}
