// lib/data/models/doctor_details_response.dart

class DoctorDetailsResponse {
  final String?       doctorName;
  final String?       doctorCategoryName;
  final String?       photoUrl;
  final String?       aboutMe;
  final int?          patientsCount;
  final int?          yearsOfExperience;
  final double?       rating;
  final int?          reviewsCount;
  final List<WorkingTime>? workingTimes;
  final bool?         isFave;
  final double?       fees;   // ← NEW: consultation fee from API

  DoctorDetailsResponse({
    this.doctorName,
    this.doctorCategoryName,
    this.photoUrl,
    this.aboutMe,
    this.patientsCount,
    this.yearsOfExperience,
    this.rating,
    this.reviewsCount,
    this.workingTimes,
    this.isFave,
    this.fees,
  });

  factory DoctorDetailsResponse.fromJson(Map<String, dynamic> json) {
    return DoctorDetailsResponse(
      doctorName:         json['doctorName'],
      doctorCategoryName: json['doctorCategoryName'],
      photoUrl:           json['photoUrl'],
      aboutMe:            json['aboutMe'],
      patientsCount:      json['patientsCount'],
      isFave:             json['isFave'],
      yearsOfExperience:  json['yearsOfExperience'],
      rating:             json['rating']?.toDouble(),
      reviewsCount:       json['reviewsCount'],
      // Try common API field names for the fee
      fees: (json['fees']         ??
          json['price']        ??
          json['consultationFee'] ??
          json['fee'])
          ?.toDouble(),
      workingTimes: json['workingTimes'] != null
          ? (json['workingTimes'] as List)
          .map((e) => WorkingTime.fromJson(e))
          .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'doctorName':         doctorName,
      'doctorCategoryName': doctorCategoryName,
      'photoUrl':           photoUrl,
      'aboutMe':            aboutMe,
      'patientsCount':      patientsCount,
      'yearsOfExperience':  yearsOfExperience,
      'rating':             rating,
      'isFave':             isFave,
      'reviewsCount':       reviewsCount,
      'fees':               fees,
      'workingTimes':       workingTimes?.map((e) => e.toJson()).toList(),
    };
  }
}

class WorkingTime {
  final String? day;
  final String? from;
  final String? to;

  WorkingTime({this.day, this.from, this.to});

  factory WorkingTime.fromJson(Map<String, dynamic> json) {
    return WorkingTime(
      day:  json['day'],
      from: json['from'],
      to:   json['to'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'day': day, 'from': from, 'to': to};
  }
}