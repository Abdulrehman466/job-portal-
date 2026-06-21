import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/fcm_service.dart';
import '../../data/notification_model.dart';

final fcmServiceProvider = Provider<FcmService>((ref) => FcmService());

/// Live stream of the signed-in user's notifications, newest first.
final notificationsProvider = StreamProvider<List<NotificationModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const Stream.empty();
  final firestore = ref.watch(firestoreProvider);
  return firestore
      .collection(AppConstants.usersCollection)
      .doc(user.id)
      .collection(AppConstants.notificationsCollection)
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((snap) => snap.docs.map((d) => NotificationModel.fromJson(d.data(), d.id)).toList());
});

final unreadNotificationCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsProvider).value ?? [];
  return notifications.where((n) => !n.isRead).length;
});

class NotificationController {
  final Ref ref;
  NotificationController(this.ref);

  Future<void> markAsRead(String notificationId) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    await ref
        .read(firestoreProvider)
        .collection(AppConstants.usersCollection)
        .doc(user.id)
        .collection(AppConstants.notificationsCollection)
        .doc(notificationId)
        .update({'isRead': true});
  }

  Future<void> markAllAsRead() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    final col = ref
        .read(firestoreProvider)
        .collection(AppConstants.usersCollection)
        .doc(user.id)
        .collection(AppConstants.notificationsCollection);
    final unread = await col.where('isRead', isEqualTo: false).get();
    final batch = ref.read(firestoreProvider).batch();
    for (final doc in unread.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }
}

final notificationControllerProvider = Provider((ref) => NotificationController(ref));
