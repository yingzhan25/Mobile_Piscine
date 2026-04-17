import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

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

class _WeatherHomePageState extends State<WeatherHomePage> {
	final TextEditingController _searchController = TextEditingController();
	String _searchText = '';
	bool _isFromLocation = false;

	@override
	void dispose() {
		_searchController.dispose();
		super.dispose();
	}

	void _onSearchChanged(String value) {
		setState(() {
			_searchText = value;
			_isFromLocation = false;
		});
	}
	void _onLocationPressed() async {
		String locationResult = await _determinePosition();

		if (!mounted) return;

		setState(() {
			_searchText = locationResult;
			_isFromLocation = true;
		});
		_searchController.clear();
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
			body: TabBarView(
				children: [
					_buildTabContent(0),
					_buildTabContent(1),
					_buildTabContent(2),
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
					child: TextField(
						controller: _searchController,
						onChanged: _onSearchChanged,
						decoration: InputDecoration(
							filled: true,
							fillColor: Colors.white,
							contentPadding: const EdgeInsets.symmetric(vertical: 11),
							hintText: 'Search location...',
							prefixIcon: const Icon(Icons.search, color: Colors.grey),
							border: OutlineInputBorder(
								borderRadius: BorderRadius.circular(30),
								borderSide: BorderSide.none,
							)
						),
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