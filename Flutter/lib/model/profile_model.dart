class ProfileModel {
  final String? name;
  final String? nickname;
  final String? dateOfBirth;
  final String? gender;
  final String? photoUrl;
  final String? email;
  final String? phoneNumber;
  final String? userName;

  ProfileModel({
    this.name,
    this.nickname,
    this.dateOfBirth,
    this.gender,
    this.photoUrl,
    this.email,
    this.phoneNumber,
    this.userName,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      name: json['name'],
      nickname: json['nickname'],
      dateOfBirth: json['dateOfBirth'],
      gender: json['gender'],
      photoUrl: json['photoUrl'],
      email: json['email'],
      phoneNumber: json['phoneNumber'],
      userName: json['userName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "nickname": nickname,
      "dateOfBirth": dateOfBirth,
      "gender": gender,
      "photoUrl": photoUrl,
      "email": email,
      "phoneNumber": phoneNumber,
      "userName": userName,
    };
  }
}