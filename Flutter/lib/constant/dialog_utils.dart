import 'package:flutter/material.dart';
import 'package:cool_alert/cool_alert.dart';

void showLoading(BuildContext context) {
  CoolAlert.show(
    context: context,
    type: CoolAlertType.loading,
    text: "Loading...",
    barrierDismissible: false,
  );
}

void hideLoading(BuildContext context) {
  Navigator.pop(context);
}

void showErrorDialog(BuildContext context, String errorMessage) {
  CoolAlert.show(
    context: context,
    type: CoolAlertType.error,
    title: "Error",
    text: errorMessage,
  );
}

void showSuccessDialog(BuildContext context, String message) {
  CoolAlert.show(
    context: context,
    type: CoolAlertType.success,
    title: "Success",
    text: message,
  );
}