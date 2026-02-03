import 'package:flutter/material.dart';
import '../api/backend_api.dart';
import '../models/weather.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final _api = BackendApi();

  final _cityCtrl = TextEditingController(text: "Cuenca");
  final _latCtrl = TextEditingController(text: "-2.9001"); // Cuenca
  final _lonCtrl = TextEditingController(text: "-79.0059");

  Weather? _weather;
  String? _error;
  bool _loading = false;

  Future<void> _fetchWeather() async {
    setState(() {
      _loading = true;
      _error = null;
      _weather = null;
    });

    final lat = double.tryParse(_latCtrl.text.trim());
    final lon = double.tryParse(_lonCtrl.text.trim());

    if (lat == null || lon == null) {
      setState(() {
        _loading = false;
        _error = "Ingresa coordenadas válidas.";
      });
      return;
    }

    try {
      final result = await _api.getWeather(lat, lon);
      setState(() {
        _weather = result;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst("ApiException: ", "");
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _fetchByCity() async {
    setState(() {
      _loading = true;
      _error = null;
      _weather = null;
    });

    final city = _cityCtrl.text.trim();
    if (city.isEmpty) {
      setState(() {
        _loading = false;
        _error = "Escribe una ciudad.";
      });
      return;
    }

    try {
      final geo = await _api.getGeoCode(city);

      // rellenar coords para que se vea en UI
      _latCtrl.text = geo.lat.toString();
      _lonCtrl.text = geo.lon.toString();

      final result = await _api.getWeather(geo.lat, geo.lon);
      setState(() {
        _weather = result;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst("ApiException: ", "");
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  void _clear() {
    setState(() {
      _weather = null;
      _error = null;
    });
  }

  @override
  void dispose() {
    _cityCtrl.dispose();
    _latCtrl.dispose();
    _lonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0EA5E9), // azul cielo
              Color(0xFFEFF6FF), // claro
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _Header(onClear: _clear),
                  const SizedBox(height: 16),

                  // ✅ Buscar por ciudad
                  _CityForm(
                    cityCtrl: _cityCtrl,
                    onPressed: _loading ? null : _fetchByCity,
                  ),

                  const SizedBox(height: 12),

                  // ✅ Consultar por coords
                  _CoordForm(
                    latCtrl: _latCtrl,
                    lonCtrl: _lonCtrl,
                    onPressed: _loading ? null : _fetchWeather,
                  ),

                  const SizedBox(height: 12),

                  if (_loading) const _LoadingBox(),
                  if (_error != null) _ErrorBox(message: _error!),
                  if (_weather != null) WeatherCard(weather: _weather!),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/* ===================== WIDGETS ===================== */

class _Header extends StatelessWidget {
  final VoidCallback onClear;
  const _Header({required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.cloud, color: Colors.white, size: 34),
        const SizedBox(width: 10),
        const Expanded(
          child: Text(
            "Weather App",
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        IconButton(
          onPressed: onClear,
          icon: const Icon(Icons.refresh, color: Colors.white),
          tooltip: "Limpiar",
        ),
      ],
    );
  }
}

class _CityForm extends StatelessWidget {
  final TextEditingController cityCtrl;
  final VoidCallback? onPressed;

  const _CityForm({required this.cityCtrl, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Buscar por ciudad",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: cityCtrl,
              decoration: const InputDecoration(
                labelText: "Ciudad (Cuenca, Quito, Guayaquil...)",
                prefixIcon: Icon(Icons.location_city),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.search),
              label: const Text("Buscar ciudad y consultar"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoordForm extends StatelessWidget {
  final TextEditingController latCtrl;
  final TextEditingController lonCtrl;
  final VoidCallback? onPressed;

  const _CoordForm({
    required this.latCtrl,
    required this.lonCtrl,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Consultar por coordenadas",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: latCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: "Latitud",
                      prefixIcon: Icon(Icons.my_location),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: lonCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: "Longitud",
                      prefixIcon: Icon(Icons.location_on),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.cloud),
              label: const Text("Consultar por coordenadas"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingBox extends StatelessWidget {
  const _LoadingBox();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 12),
            Text(
              "Consultando clima...",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final String message;
  const _ErrorBox({required this.message});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: const Color(0xFFFFE4E6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFBE123C)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Color(0xFF9F1239),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ===================== WEATHER CARD ===================== */

class WeatherCard extends StatelessWidget {
  final Weather weather;
  const WeatherCard({super.key, required this.weather});

  String _weatherDescription(int code) {
    if (code == 0) return "Despejado";
    if (code <= 3) return "Parcialmente nublado";
    if (code <= 48) return "Neblina";
    if (code <= 67) return "Lluvia";
    if (code <= 77) return "Nieve";
    if (code <= 99) return "Tormenta";
    return "Clima desconocido";
  }

  IconData _weatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny;
    if (code <= 3) return Icons.cloud;
    if (code <= 67) return Icons.umbrella;
    if (code <= 77) return Icons.ac_unit;
    return Icons.thunderstorm;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_weatherIcon(weather.weathercode), size: 40),
                const SizedBox(width: 12),
                Text(
                  _weatherDescription(weather.weathercode),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.thermostat),
                const SizedBox(width: 8),
                Text(
                  "${weather.temperature} °C",
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.air),
                const SizedBox(width: 8),
                Text("Viento: ${weather.windspeed} km/h"),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.schedule),
                const SizedBox(width: 8),
                Text("Hora: ${weather.time}"),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
