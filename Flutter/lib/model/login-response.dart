class LoginResponse {
  String? userName;
  String? token;
  String? photoUrl;
  String? email;

  LoginResponse({this.userName, this.token, this.photoUrl, this.email});

  LoginResponse.fromJson(Map<String, dynamic> json) {
    userName = json['userName'];
    token = json['token'];
    photoUrl = json['photoUrl'];
    email = json['email'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['userName'] = this.userName;
    data['token'] = this.token;
    data['photoUrl'] = this.photoUrl;
    data['email'] = this.email;
    return data;
  }
}