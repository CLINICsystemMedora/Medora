// model/prescription_model.dart

class PrescriptionModel {
  final String prescriptionUrl;
  final String doctorName;
  final String doctorCategory;
  final String userId;
  final String doctorId;

  PrescriptionModel({
    required this.prescriptionUrl,
    required this.doctorName,
    required this.doctorCategory,
    required this.userId,
    required this.doctorId,
  });

  factory PrescriptionModel.fromJson(Map<String, dynamic> json) {
    return PrescriptionModel(
      prescriptionUrl: json['prescriptionUrl'] ?? '',
      doctorName:      json['doctorName']      ?? '',
      doctorCategory:  json['doctorCategory']  ?? '',
      userId:          json['userId']          ?? '',
      doctorId:        json['doctorId']        ?? '',
    );
  }
}