class JobPosting {
  final String id;
  final String title;
  final String location;
  final String description;

  JobPosting({
    required this.id,
    required this.title,
    required this.location,
    required this.description,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'location': location,
    'description': description,
  };

  factory JobPosting.fromJson(Map<String, dynamic> json) => JobPosting(
    id: json['id'],
    title: json['title'],
    location: json['location'],
    description: json['description'],
  );
}
