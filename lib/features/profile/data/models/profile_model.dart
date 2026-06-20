class ProfileModel {
  final String id;
  final String email;
  final String fullName;

  ProfileModel({
    required this.id,
    required this.email,
    required this.fullName,
  });

  factory ProfileModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return ProfileModel(
      id: json['id'],
      email: json['email'],
      fullName: json['full_name'],
    );
  }
}