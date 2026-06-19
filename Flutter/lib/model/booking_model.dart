class BookingModel {
  final String doctorId;
  final String id;
  final String date;
  final String hour;
  final String doctorName;
  final String photoUrl;
  final String categoryName;

  BookingModel({
    required this.id,
    required this.date,
    required this.hour,
    required this.doctorName,
    required this.photoUrl,
    required this.categoryName,
    required this.doctorId
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      doctorId: json['doctorId']??'',
      id: json['id'] ?? '',
      date: json['date'] ?? '',
      hour: json['hour'] ?? '',
      doctorName: json['doctorName'] ?? '',
      photoUrl: json['photoUrl'] ?? 'default.jpg',
      categoryName: json['categoryName'] ?? '',
    );
  }
}