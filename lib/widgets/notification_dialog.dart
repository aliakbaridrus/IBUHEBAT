import 'package:flutter/material.dart';
import '../models/kia_models.dart';
import '../theme/kia_theme.dart';

/// Layar / Pop-up S04: Panel Notifikasi Pengingat H-1 sesuai Frame `Notifikasi` pada Figma
/// dan penyempurnaan kontras WCAG 2.1 AA M6 (#24665E pada tombol 'Tandai sudah dibaca').
class NotificationDialog extends StatelessWidget {
  final List<KiaNotificationItem> notifications;
  final VoidCallback onMarkAllRead;

  const NotificationDialog({
    super.key,
    required this.notifications,
    required this.onMarkAllRead,
  });

  @override
  Widget build(BuildContext context) {
    final hasUnread = notifications.any((n) => !n.isRead);

    return Dialog(
      backgroundColor: KiaTheme.cardCreamSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(KiaTheme.cardCornerRadius),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Notifikasi',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: KiaTheme.textHighContrast,
                  ),
                ),
                ElevatedButton(
                  key: const Key('mark_notifications_read_button'),
                  onPressed: () {
                    onMarkAllRead();
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KiaTheme.actionHighContrastTeal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size(48, 40),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    hasUnread ? 'Tandai sudah dibaca' : 'Tutup',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20, color: Color(0xFFD0C8BC), thickness: 1.2),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 340),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: notifications.length,
                separatorBuilder: (_, _) => const Divider(
                  height: 18,
                  color: Color(0xFFD8D1C7),
                ),
                itemBuilder: (context, index) {
                  final item = notifications[index];
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.medical_services_rounded,
                          size: 24,
                          color: KiaTheme.actionHighContrastTeal,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: KiaTheme.textHighContrast,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: item.isRead
                                        ? KiaTheme.pillSurfaceNeutral
                                        : KiaTheme.errorHighContrast,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    item.isRead ? 'Dibaca' : 'Baru',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: item.isRead
                                          ? KiaTheme.textHighContrast
                                          : Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.message,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.4,
                                color: KiaTheme.textHighContrast,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(
                                  Icons.alarm_on_rounded,
                                  size: 13,
                                  color: KiaTheme.actionHighContrastTeal,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    '${item.scheduleLabel} • ${item.deliveryChannel}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: KiaTheme.actionHighContrastTeal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
