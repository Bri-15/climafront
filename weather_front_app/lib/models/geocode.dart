class GeoCode {
  final String city;
  final double lat;
  final double lon;
  final String? country;

  GeoCode({
    required this.city,
    required this.lat,
    required this.lon,
    this.country,
  });

  factory GeoCode.fromJson(Map<String, dynamic> json) {
    return GeoCode(
      city: json["city"],
      lat: (json["lat"] as num).toDouble(),
      lon: (json["lon"] as num).toDouble(),
      country: json["country"],
    );
  }
}
