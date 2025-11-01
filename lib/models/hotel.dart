// TODO Implement this library.
class Hotel {
  final int id;
  final String name;
  final String city;
  final String state;
  final String country;

  Hotel({
    required this.id,
    required this.name,
    required this.city,
    required this.state,
    required this.country,
  });

  factory Hotel.fromJson(Map<String, dynamic> json) {
    return Hotel(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown',
      city: json['city'] ?? 'Unknown',
      state: json['state'] ?? 'Unknown',
      country: json['country'] ?? 'Unknown',
    );
  }
}
