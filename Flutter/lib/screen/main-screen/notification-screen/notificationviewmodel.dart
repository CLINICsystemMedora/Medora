import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/main-repo/main-repo/main-repo.dart';
import '../../../data/notification_service/notification_service.dart';
import 'notification_state.dart';

class NotificationViewModel extends Cubit<NotificationState>  {
  final DoctorRepo repo;
  StreamSubscription? _fcmSubscription;

  NotificationViewModel(this.repo) : super(NotificationInitial());

  Future<void> loadNotificationsFirstTime() async {
    emit(NotificationLoading());
    await _fetchAndEmit();
    _listenToFcm();
  }

  Future<void> loadNotifications() async {
    await _fetchAndEmit();
  }

  Future<void> _fetchAndEmit() async {
    try {
      final data = await repo.getNotifications();
      emit(NotificationSuccess(data));
      debugPrint('✅ Notifications loaded: ${data.length}');
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await repo.markNotification(id);
      await _fetchAndEmit();
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  void _listenToFcm() {
    // ✅ استخدم .instance مش () عشان نضمن نفس الـ Singleton
    _fcmSubscription = NotificationService.instance.onNewMessage.listen((_) {
      debugPrint('✅ ViewModel got FCM signal → reloading...');
      loadNotifications();
    });
    debugPrint('✅ ViewModel listening to FCM stream');
  }

  @override
  Future<void> close() {
    _fcmSubscription?.cancel();
    return super.close();
  }
}