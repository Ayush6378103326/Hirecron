class Applicant {
  final String name;
  final String email;
  final String experience;
  final DateTime availability;
  final String jobId;
  final String jobTitle;
  final DateTime appliedAt;

  Applicant({
    required this.name,
    required this.email,
    required this.experience,
    required this.availability,
    required this.jobId,
    required this.jobTitle,
    required this.appliedAt,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'experience': experience,
    'availability': availability.toIso8601String(),
    'jobId': jobId,
    'jobTitle': jobTitle,
    'appliedAt': appliedAt.toIso8601String(),
  };

  factory Applicant.fromJson(Map<String, dynamic> json) {
    try {
      return Applicant(
        name: json['name']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        experience: json['experience']?.toString() ?? '',
        availability: json['availability'] != null
            ? DateTime.parse(json['availability'].toString())
            : DateTime.now(),
        jobId: json['jobId']?.toString() ?? '',
        jobTitle: json['jobTitle']?.toString() ?? '',
        appliedAt: json['appliedAt'] != null
            ? DateTime.parse(json['appliedAt'].toString())
            : DateTime.now(),
      );
    } catch (e) {
      print('Error parsing Applicant from JSON: $e');
      rethrow;
    }
  }
}
