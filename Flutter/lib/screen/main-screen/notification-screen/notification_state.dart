import 'package:flutter/foundation.dart';
import '../../../model/notification_response.dart';

abstract class NotificationState {}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

// ✅ مش بيورث من Equatable خالص
// ✅ كل emit() بيعمل rebuild للـ UI أوتوماتيك
class NotificationSuccess extends NotificationState {
  final List<NotificationResponse> notifications;

  NotificationSuccess(this.notifications);
}

class NotificationError extends NotificationState {
  final String message;

  NotificationError(this.message);
}