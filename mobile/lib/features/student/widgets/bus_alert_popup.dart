import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/dashboard_models.dart';
import '../../../providers/student_providers.dart';

/// Pops up the bus alert on whichever Student page is open. A browser gets no
/// push message, so without this the alert only sat in the Alerts list.
class BusAlertPopup extends ConsumerStatefulWidget {
  final Widget child;
  final VoidCallback onOpenAlerts;

  /// Injectable clock for tests.
  final DateTime Function() clock;

  /// An alert that arrived this recently still pops up when the portal opens.
  static const recent = Duration(minutes: 2);

  const BusAlertPopup({super.key, required this.child, required this.onOpenAlerts, this.clock = DateTime.now});

  @override
  ConsumerState<BusAlertPopup> createState() => _BusAlertPopupState();
}

class _BusAlertPopupState extends ConsumerState<BusAlertPopup> {
  /// Notification ids already handled; null until the first list has loaded.
  Set<String>? _seen;

  @override
  void initState() {
    super.initState();
    ref.listenManual(studentNotificationsProvider, (_, next) {
      final items = next.valueOrNull;
      if (items != null && !next.isLoading) _handle(items);
    }, fireImmediately: true);
  }

  void _handle(List<AppNotification> items) {
    final first = _seen == null;
    final seen = _seen ??= <String>{};
    final now = widget.clock();
    AppNotification? alert;
    for (final n in items) {
      final isNew = seen.add(n.id);
      if (!isNew || n.isRead || !n.type.startsWith('BUS_')) continue;
      // The list is empty for a moment before the user is known, so the age
      // check applies to everything, not only to the very first list.
      final age = n.createdAt == null ? Duration.zero : now.difference(n.createdAt!);
      if (age > BusAlertPopup.recent) continue;
      alert ??= n; // the list is newest first
    }
    final show = alert;
    if (show == null) return;
    if (first) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _popUp(show));
      WidgetsBinding.instance.scheduleFrame();
    } else {
      _popUp(show);
    }
  }

  void _popUp(AppNotification n) {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        icon: const Icon(Icons.directions_bus_filled, color: AppColors.primaryBlue, size: 40),
        title: Text(n.title),
        content: Text(n.message, textAlign: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialog).pop();
              widget.onOpenAlerts();
            },
            child: const Text('View alerts'),
          ),
          FilledButton(onPressed: () => Navigator.of(dialog).pop(), child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
