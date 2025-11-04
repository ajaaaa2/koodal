class EventModel {
  final String id;
  final String title;
  final String description;
  final DateTime dateTime;
  final String location;
  final String? imageUrl;
  final String organizer;
  final List<String> categories;
  final int attendeesCount;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.dateTime,
    required this.location,
    this.imageUrl,
    required this.organizer,
    this.categories = const [],
    this.attendeesCount = 0,
  });
  factory EventModel.fromJson(Map<String, dynamic> json) {
    final user = json['User'] ?? {};
    final participants = json['participants'] as List? ?? [];
    final categoriesList =
        (json['categories'] as List?)
            ?.map((item) => item.toString())
            .toList() ??
        [];

    return EventModel(
      id: json['id'].toString(),
      title: json['title'],
      description: json['description'] ?? 'No description provided.',
      dateTime: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(), // Backend uses 'date'
      location: json['location'] ?? 'Not specified',
      imageUrl: json['mediaUrl'], // Backend uses 'mediaUrl'
      organizer: user['name'] ?? 'Unknown Organizer',
      categories: categoriesList,
      attendeesCount: participants.length,
    );
  }
}
