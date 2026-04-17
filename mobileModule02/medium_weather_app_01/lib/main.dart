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

class _WeatherHomePageState extends State<WeatherHomePage> {
	final SearchController _searchController = SearchController();
	String _searchText = '';
	bool _isFromLocation = false;
	String? _errorMessage;

	@override
	void dispose() {
		_searchController.dispose();
		super.dispose();
	}

	void _onSuggestionSelected(LocationSuggestion suggestion) {
		_searchController.value = TextEditingValue(
			text: suggestion.name,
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

		setState(() {
			_searchText = locationResult;
			_isFromLocation = true;
		});
		_searchController.value = const TextEditingValue();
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

	void _fetchWeather(double latitude, double longitude) {
		debugPrint('This is weather for $latitude, $longitude');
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
			return Center(
				child: Column(
					mainAxisSize: MainAxisSize.min,
					children: [
						Text(tabName, style: const TextStyle(fontSize: 28)),
						const SizedBox(height: 12),
						Text(subText, style: const TextStyle(fontSize: 28)),
					],
				),
			);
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