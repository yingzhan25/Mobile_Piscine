import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const WeatherHomePage(),
    );
  }
}

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class LocationSuggestion {
	final int id;
	final String name;
	final String country;
	final String region;
	final double latitude;
	final double longitude;

	LocationSuggestion({
		required this.id,
		required this.name,
		required this.country,
		required this.region,
		required this.latitude,
		required this.longitude,
	});

	factory LocationSuggestion.fromJson(Map<String, dynamic> json) {
		return LocationSuggestion(
			id: json['id'],
			name: json['name'],
			country: json['country'] ?? '',
			region: json['admin1'] ?? '',
			latitude: json['latitude'],
			longitude: json['longitude'],
		);
	}
}

class LocationInfo {
	final String name;
	final String region;
	final String country;
	final double latitude;
	final double longitude;

	LocationInfo({required this.name, required this.region, required this.country, required this.latitude, required this.longitude});
}

class UnitsInfo {
	final String temperatureUnit;
	final String windSpeedUnit;

	UnitsInfo({required this.temperatureUnit, required this.windSpeedUnit});
}

class CurrentWeather {
	final double temperature;
	final int weatherCode;
	final double windSpeed;
	final DateTime time;

	CurrentWeather({
		required this.temperature,
		required this.weatherCode,
		required this.windSpeed,
		required this.time,
	});

	factory CurrentWeather.fromJson(Map<String, dynamic> json) {
		final current = json['current_weather'];
		return CurrentWeather(
			temperature: (current['temperature'] as num).toDouble(),
			weatherCode: current['weathercode'] as int,
			windSpeed: (current['windspeed'] as num).toDouble(),
			time: DateTime.parse(current['time'] as String),
		);
	}
}

class HourlyWeather {
	final List<DateTime> times;
	final List<double> temperatures;
	final List<int> weatherCodes;
	final List<double> windSpeeds;

	HourlyWeather({
		required this.times,
		required this.temperatures,
		required this.weatherCodes,
		required this.windSpeeds,
	});

	factory HourlyWeather.fromJson(Map<String, dynamic> json) {
		final hourly = json['hourly'];
		return HourlyWeather(
			times: (hourly['time'] as List).map((t) => DateTime.parse(t)).toList(),
			temperatures: (hourly['temperature_2m'] as List).map((t) => (t as num).toDouble()).toList(),
			weatherCodes: (hourly['weathercode'] as List).map((c) => c as int).toList(),
			windSpeeds: (hourly['windspeed_10m'] as List).map((w) => (w as num).toDouble()).toList(),
		);
	}
}

class DailyWeather {
	final List<DateTime> times;
	final List<int> weatherCodes;
	final List<double> maxTemperatures;
	final List<double> minTemperatures;

	DailyWeather({
		required this.times,
		required this.weatherCodes,
		required this.maxTemperatures,
		required this.minTemperatures,
	});

	factory DailyWeather.fromJson(Map<String, dynamic> json) {
		final daily = json['daily'];
		return DailyWeather(
			times: (daily['time'] as List).map((t) => DateTime.parse(t)).toList(),
			weatherCodes: (daily['weathercode'] as List).map((c) => c as int).toList(),
			maxTemperatures: (daily['temperature_2m_max'] as List).map((t) => (t as num).toDouble()).toList(),
			minTemperatures: (daily['temperature_2m_min'] as List).map((t) => (t as num).toDouble()).toList(),
		);
	}
}

class WeatherData {
	final LocationInfo location;
	final CurrentWeather current;
	final HourlyWeather hourly;
	final DailyWeather daily;
	final UnitsInfo units;

	WeatherData({
		required this.location,
		required this.current,
		required this.hourly,
		required this.daily,
		required this.units,
	});
}

class WeatherCodeMapper {
  static String getDescription(int code) {
    switch (code) {
      case 0: return 'Clear';
      case 1: return 'Mostly clear';
      case 2: return 'Partly cloudy';
      case 3: return 'Cloudy';
      case 45: case 48: return 'Fog';
      case 51: case 53: case 55: return 'Drizzle';
      case 61: case 63: case 65: return 'Rain';
      case 71: case 73: case 75: return 'Snow';
      case 80: case 81: case 82: return 'Showers';
      case 95: case 96: case 99: return 'Thunderstorm';
      default: return 'Unknown';
    }
  }

  static IconData getIcon(int code) {
    switch (code) {
      case 0: return Icons.wb_sunny;
      case 1: case 2: return Icons.wb_cloudy;
      case 3: return Icons.cloud;
      case 45: case 48: return Icons.blur_on;
      case 51: case 53: case 55: case 61: case 63: case 65: case 80: case 81: case 82: return Icons.grain;
      case 71: case 73: case 75: return Icons.ac_unit;
      case 95: case 96: case 99: return Icons.flash_on;
      default: return Icons.help_outline;
    }
  }
}

class GeocodingService {
	static const String _baseUrl = 'https://geocoding-api.open-meteo.com/v1/search';
	static Future<List<LocationSuggestion>> fetchSuggestions(String query) async {
		if (query.length < 2) {
			return [];
		}
		final uri = Uri.parse(_baseUrl).replace(queryParameters: {
			'name': query,
			'count': '10',
			'language': 'en',
		});
		final response = await http.get(uri);
		if (response.statusCode == 200) {
			final Map<String, dynamic> data = json.decode(response.body);
			final List<dynamic> results = data['results'] ?? [];
			return results.map((json) => LocationSuggestion.fromJson(json)).toList();
		} else {
			throw Exception('Failed to load suggestions');
		}
	}
}

class WeatherService {
	static const String _baseUrl = 'https://api.open-meteo.com/v1/forecast';
	static Future<WeatherData>  fetchWeather ( {
		required double latitude,
		required double longitude,
		required LocationInfo locationInfo,
	}) async {
		final originalUri = Uri.parse(_baseUrl).replace(queryParameters: {
		'latitude': latitude.toString(),
		'longitude': longitude.toString(),
		'current_weather': 'true',
		'hourly': 'temperature_2m,weathercode,windspeed_10m',
		'daily': 'weathercode,temperature_2m_max,temperature_2m_min',
		'timezone': 'auto',
		'temperature_unit': 'celsius',
		'windspeed_unit': 'kmh',
		});

		final proxyUrl = 'https://corsproxy.io/?${Uri.encodeComponent(originalUri.toString())}';
		final response = await http.get(Uri.parse(proxyUrl));
		if (response.statusCode == 200) {
			final Map<String, dynamic> json = jsonDecode(response.body);
			return WeatherData (
				location: locationInfo,
				current: CurrentWeather.fromJson(json),
				hourly: HourlyWeather.fromJson(json),
				daily: DailyWeather.fromJson(json),
				units: UnitsInfo(
					temperatureUnit: json['hourly_units']['temperature_2m'] ?? '°C',
					windSpeedUnit: json['hourly_units']['windspeed_10m'] ?? 'km/h',
				),
			);
		} else {
			throw Exception('Failed to load suggestions');
		}
	}
}

class _WeatherHomePageState extends State<WeatherHomePage> {
	final SearchController _searchController = SearchController();
	String _searchText = '';
	bool _isFromLocation = false;
	String? _errorMessage;
	LocationInfo? _currentLocationInfo;
	WeatherData? _weatherData;

	@override
	void dispose() {
		_searchController.dispose();
		super.dispose();
	}

	void _onSuggestionSelected(LocationSuggestion suggestion) {
		_searchController.value = TextEditingValue(
			text: suggestion.name,
		);
		_currentLocationInfo = LocationInfo(
    		name: suggestion.name,
    		region: suggestion.region,
    		country: suggestion.country,
    		latitude: suggestion.latitude,
    		longitude: suggestion.longitude,
  		);

		_fetchWeather(suggestion.latitude, suggestion.longitude);
		setState(() {
			_searchText = suggestion.name;
			_isFromLocation = false;
		});
		_searchController.closeView(suggestion.name);
	}

	void _onLocationPressed() async {
  		String locationResult = await _determinePosition();

  		if (!mounted) return;

  		if (!locationResult.startsWith('Cannot')) {
			try {
				Position position = await Geolocator.getCurrentPosition(
					desiredAccuracy: LocationAccuracy.high,
				);

				final locationInfo = await _reverseGeocode(
					position.latitude,
					position.longitude,
				);

				if (locationInfo != null) {
					_currentLocationInfo = locationInfo;
					await _fetchWeather(position.latitude, position.longitude);
				} else {
					setState(() {
						_searchText = locationResult;
						_isFromLocation = true;
					});
					_searchController.value = const TextEditingValue();
					return;
				}
			} catch (e) {
				setState(() {
					_searchText = 'Cannot get location: $e';
					_isFromLocation = true;
				});
				_searchController.value = const TextEditingValue();
				return;
			}
  		} else {
    		setState(() {
      			_searchText = locationResult;
      			_isFromLocation = true;
    		});
    		_searchController.value = const TextEditingValue();
  		}
	}

	Future<LocationInfo?> _reverseGeocode(double lat, double lon) async {
		try {
			final originalUrl = Uri.parse('https://nominatim.openstreetmap.org/reverse')
				.replace(queryParameters: {
			'format': 'json',
			'lat': lat.toString(),
			'lon': lon.toString(),
			'addressdetails': '1',
			'accept-language': 'en',
			});

			final proxyUrl = 'https://corsproxy.io/?${Uri.encodeComponent(originalUrl.toString())}';
			final response = await http.get(Uri.parse(proxyUrl), headers: {
			'User-Agent': 'WeatherApp/1.0',
			});
			if (response.statusCode == 200) {
      			final data = jsonDecode(response.body);
      			final address = data['address'] ?? {};
      			return LocationInfo(
        			name: address['city'] ?? address['town'] ?? address['village'] ?? 'Unknown',
        			region: address['state'] ?? '',
        			country: address['country'] ?? '',
        			latitude: lat,
        			longitude: lon,
      			);
    		}
		} catch (e) {
			debugPrint('Reverse geocoding error: $e');
		}
		return null;
	}

	Future<String> _determinePosition() async {
		bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
		if (!serviceEnabled) {
			return 'Cannot retrieve position: location service not open';
		}
		LocationPermission permission = await Geolocator.checkPermission();
		if (permission == LocationPermission.denied) {
			permission = await Geolocator.requestPermission();
			if (permission == LocationPermission.denied) {
			return 'Cannot retrieve position: permission denied';
			}
		}
		if (permission == LocationPermission.deniedForever) {
			return 'Cannot retrieve position: permission denied permanently';
		}
		try {
			Position position = await Geolocator.getCurrentPosition(
				desiredAccuracy: LocationAccuracy.high,
			);
			return '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
		} catch (e) {
			return 'Cannot retrieve position: $e';
		}
	}

	Future<void> _geocodeAndFetch(String query) async {
		setState(() => _errorMessage = null);

		try {
			final suggestions = await GeocodingService.fetchSuggestions(query);
			if (suggestions.isNotEmpty) {
				final firstResult = suggestions.first;
				  _currentLocationInfo = LocationInfo(
    				name: firstResult.name,
					region: firstResult.region,
					country: firstResult.country,
					latitude: firstResult.latitude,
					longitude: firstResult.longitude,
  				);

				_fetchWeather(firstResult.latitude, firstResult.longitude);
				setState(() {
					_searchText = query;
					_isFromLocation = false;
				});
			} else {
				setState(() => _errorMessage = 'Cannot find city, please enter again');
			}
		} catch (e) {
			setState(() => _errorMessage = 'Fail to search: $e');
		}
	}

	Future<void> _fetchWeather(double latitude, double longitude) async {
		try {
			final weatherData = await WeatherService.fetchWeather(
				latitude: latitude,
				longitude: longitude,
				locationInfo: _currentLocationInfo?? LocationInfo(
					name: 'Unknown',
					region: '',
					country: '',
					latitude: latitude,
					longitude: longitude,
				),
			);
			setState((){
				_weatherData = weatherData;
				 _searchText = '${weatherData.location.name}, ${weatherData.location.country}';
			});
		} catch (e) {
			setState((){
				_errorMessage = 'Failed to fetch weather: $e';
			});
		}
	}

	Widget _buildTabContent(int tabIndex) {
		const tabNames = ['Currently', 'Today', 'Weekly'];
		final tabName = tabNames[tabIndex];
		String subText = '';
		if (_searchText.isNotEmpty) {
			subText = _searchText;
		}

		bool isError = _searchText.startsWith('Cannot');
		if (!isError) {
			switch (tabIndex) {
				case 0: return _buildCurrentWeatherTab();
				case 1: return _buildTodayWeatherTab();
				case 2: return _buildWeeklyWeatherTab();
				default: return const SizedBox();
			}
		} else {
			return Center(
				child: Text(
					subText,
					style: const TextStyle(fontSize: 20, color: Colors.red),
					textAlign: TextAlign.center,
				),
			);
		}
	}

  Widget _buildCurrentWeatherTab() {
    if (_weatherData == null) {
    	return const Center(child: CircularProgressIndicator());
  	}
	final weather = _weatherData!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${weather.location.name}, ${weather.location.region}',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text(weather.location.country,
            style: const TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 20),
          Icon(WeatherCodeMapper.getIcon(weather.current.weatherCode),
            size: 64, color: Colors.blue),
          Text('${weather.current.temperature.toStringAsFixed(1)}°C',
            style: const TextStyle(fontSize: 48)),
          Text(WeatherCodeMapper.getDescription(weather.current.weatherCode),
            style: const TextStyle(fontSize: 18)),
          Text('${weather.current.windSpeed.toStringAsFixed(1)} km/h',
            style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildTodayWeatherTab() {
    if (_weatherData == null) {
    	return const Center(child: CircularProgressIndicator());
  	}
    final weather = _weatherData!;
    final today = DateTime.now();
    final hourlyIndices = weather.hourly.times.asMap().entries
        .where((e) => e.value.year == today.year &&
                       e.value.month == today.month &&
                       e.value.day == today.day)
        .map((e) => e.key)
        .toList();

    return ListView.builder(
      itemCount: hourlyIndices.length,
      itemBuilder: (context, index) {
        final i = hourlyIndices[index];
        return ListTile(
          leading: Text('${weather.hourly.times[i].hour}:00'),
          title: Text('${weather.hourly.temperatures[i].toStringAsFixed(1)}°C'),
          subtitle: Text(WeatherCodeMapper.getDescription(weather.hourly.weatherCodes[i])),
          trailing: Text('${weather.hourly.windSpeeds[i].toStringAsFixed(1)} km/h'),
        );
      },
    );
  }

  Widget _buildWeeklyWeatherTab() {
    if (_weatherData == null) {
    	return const Center(child: CircularProgressIndicator());
  	}
    final weather = _weatherData!;
    return ListView.builder(
      itemCount: weather.daily.times.length,
      itemBuilder: (context, index) {
        return ListTile(
          leading: Text('${weather.daily.times[index].month}/${weather.daily.times[index].day}'),
          title: Text('${weather.daily.maxTemperatures[index].toStringAsFixed(1)}° / ${weather.daily.minTemperatures[index].toStringAsFixed(1)}°'),
          subtitle: Text(WeatherCodeMapper.getDescription(weather.daily.weatherCodes[index])),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
	return DefaultTabController(
		length: 3,
		child: Scaffold(
			appBar: _buildAppBar(context),
			body: Column(
				children: [
					if (_errorMessage != null)
						Center(
							child: Text(
							_errorMessage ?? '',
							style: const TextStyle(fontSize: 20, color: Colors.red),
							textAlign: TextAlign.center,
							),
						),
					Expanded(
						child: TabBarView(
							children: [
							_buildTabContent(0),
							_buildTabContent(1),
							_buildTabContent(2),
							],
						),
					)
				],
			),
			bottomNavigationBar: _buildBottomBar(),
		),
	);
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
	return AppBar(
		title: Row(
			children: [
				Expanded(
					child: SearchAnchor(
						searchController: _searchController,
						builder: (BuildContext context, SearchController controller) {
							return SearchBar(
								controller: controller,
								padding: const WidgetStatePropertyAll<EdgeInsets>(
									EdgeInsets.symmetric(horizontal: 16.0),
								),
								onTap: () {
									controller.openView();
								},
								onChanged: (value) {
									controller.openView();
								},
								onSubmitted: (String value) {
									_geocodeAndFetch(value);
									controller.closeView(value);
								},
								leading: const Icon(Icons.search, color: Colors.grey),
								hintText: 'Search location...',
							);
						},
						suggestionsBuilder: (BuildContext context, SearchController controller) async {
							final suggestions = await GeocodingService.fetchSuggestions(controller.text);
							return _buildSuggestionList(suggestions);
						},
					),
				),
				const SizedBox(width: 8),
				IconButton(
					icon: const Icon(Icons.my_location),
					onPressed: _onLocationPressed,
				),
			],
		),
		backgroundColor: Colors.blue,
		foregroundColor: Colors.white,
	);
  }

  List<Widget> _buildSuggestionList(List<LocationSuggestion> suggestions) {
	return suggestions.map((suggestion) {
		return ListTile(
			title: Text(suggestion.name),
			subtitle: Text('${suggestion.region}, ${suggestion.country}'),
			onTap: () {
				_onSuggestionSelected(suggestion);
			},
		);
	}).toList();
  }

  Widget _buildBottomBar() {
	return BottomAppBar(
		height: 72,
		child: const TabBar(
			labelStyle: TextStyle(fontSize: 12),
			unselectedLabelStyle: TextStyle(fontSize: 12),
			tabs: [
				Tab(icon: Icon(Icons.wb_sunny), text: 'Currently'),
				Tab(icon: Icon(Icons.today), text: 'Today'),
				Tab(icon: Icon(Icons.calendar_view_week), text: 'Weekly'),
			],
			indicatorColor: Colors.blue,
			unselectedLabelColor: Colors.grey,
			labelColor: Colors.blue,
		),
	);
  }
}