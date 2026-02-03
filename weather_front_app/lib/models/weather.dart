class Weather {
  final double temperature;
  final double windspeed;
  final int weathercode;
  final String time;

  Weather({
    required this.temperature,
    required this.windspeed,
    required this.weathercode,
    required this.time,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final cw = json["current_weather"];
    return Weather(
      temperature: cw["temperature"].toDouble(),
      windspeed: cw["windspeed"].toDouble(),
      weathercode: cw["weathercode"],
      time: cw["time"],
    );
  }
}
