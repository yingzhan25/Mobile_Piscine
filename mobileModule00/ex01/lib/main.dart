import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ex00',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.yellow),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
	final String _initialText = 'A simple text';
	bool _isToggled = false;
	void _toggleText() {
		setState(() {
			_isToggled = !_isToggled;
		});
	}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
			Container(
				color: Colors.green,
				padding: EdgeInsets.all(10),
				margin: EdgeInsets.all(10),
				child: Text(
					_isToggled? 'Hello World!' : _initialText,
              		style: TextStyle(
                		fontSize: 24,
						color: Colors.white,
                		fontWeight: FontWeight.bold,
              		),
            	),
			),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _toggleText,
              child: const Text('Click me'),
            ),
          ],
        ),
      ),
    );
  }
}