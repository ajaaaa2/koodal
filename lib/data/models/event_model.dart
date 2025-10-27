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
}