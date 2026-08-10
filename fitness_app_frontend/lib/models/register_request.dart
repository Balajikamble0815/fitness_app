class RegisterRequest {
  String fullName;
  String email;
  String password;
  String gender;
  DateTime dateOfBirth;
  double height;
  double weight;

  RegisterRequest({
    required this.fullName,
    required this.email,
    required this.password,
    required this.gender,
    required this.dateOfBirth,
    required this.height,
    required this.weight,
  });

  Map<String, dynamic> toJson() {
    return {
      "fullName": fullName,
      "email": email,
      "password": password,
      "gender": gender,
      "dateOfBirth": dateOfBirth.toIso8601String(),
      "height": height,
      "weight": weight,
    };
  }
}