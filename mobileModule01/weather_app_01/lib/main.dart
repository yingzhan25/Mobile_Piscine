import 'package:flutter/material.dart';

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
	void _onLocationPressed() {
		setState(() {
			_searchText = '';
			_isFromLocation = true;
		});
		_searchController.clear();
	}
	Widget _buildTabContent(int tabIndex) {
		const tabNames = ['Currently', 'Today', 'Weekly'];
		final tabName = tabNames[tabIndex];
		String subText = '';
		if (_isFromLocation) {
			subText = 'Geolocation';
		} else if (_searchText.isNotEmpty) {
			subText = _searchText;
		}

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