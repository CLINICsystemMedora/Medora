class GetDoctorResponse {
  String? id;
  String? name;
  String? about;
  String? email;
  String? phone;
  String? categoryName;
  bool?isFav;

  GetDoctorResponse({
    this.id,
    this.name,
    this.about,
    this.email,
    this.phone,
    this.categoryName,
    this.isFav,
  });

  GetDoctorResponse.fromJson(Map<String, dynamic> json) {
    id=json['id'];
    name = json['name'];
    about = json['about'];
    email = json['email'];
    phone = json['phone'];
    categoryName = json['categoryName'];
    isFav=json['isFav'];
  }
}
