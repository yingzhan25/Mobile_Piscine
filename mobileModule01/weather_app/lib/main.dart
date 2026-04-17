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

class WeatherHomePage extends StatelessWidget {
  const WeatherHomePage({super.key});

  @override
  Widget build(BuildContext context) {
	return DefaultTabController(
		length: 3,
		child: Scaffold(
			appBar: _buildAppBar(context),
			body: const TabBarView(
				children: [
					Center(child: Text('Currently', style: TextStyle(fontSize: 24))),
					Center(child: Text('Today', style: TextStyle(fontSize: 24))),
					Center(child: Text('Weekly', style: TextStyle(fontSize: 24))),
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
					onPressed: () {
						debugPrint('Geolocation');
					},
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