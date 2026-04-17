import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key});

  void _onButtonPressed(String text) {
    debugPrint('Button pressed: $text');
  }

  Widget _buildButton(String text, BuildContext context, {Color? color}) {
    double screenWidth = MediaQuery.of(context).size.width;

    return ElevatedButton(
      onPressed: () => _onButtonPressed(text),
      style: ElevatedButton.styleFrom(
		backgroundColor: Colors.grey,
		foregroundColor: color ?? Colors.black,
		shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
	  ),
	  child: Text(
		text,
        style: TextStyle(fontSize: 24),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      // Top bar
      appBar: AppBar(
        title: const Text('Calculator'),
		centerTitle: true,
		backgroundColor: Colors.grey,
      ),

      body: Column(
        children: [
          // Expression field
          SizedBox(
            width: screenWidth,
            height: screenHeight * 0.1,
            child: TextField(
              readOnly: true,
              decoration: InputDecoration(labelText: 'Expression'),
              controller: TextEditingController(text: '0'),
              textAlign: TextAlign.right,
            ),
          ),

          // Result field
          SizedBox(
            width: screenWidth,
            height: screenHeight * 0.1,
            child: TextField(
              readOnly: true,
              decoration: InputDecoration(labelText: 'Result'),
              controller: TextEditingController(text: '0'),
              textAlign: TextAlign.right,
            ),
          ),

          // Buttons
          Expanded(
            child: Column(
              children: [
                // Row 1
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _buildButton('7', context)),
                      Expanded(child: _buildButton('8', context)),
                      Expanded(child: _buildButton('9', context)),
                      Expanded(child: _buildButton('C', context, color: Colors.red)),
					  Expanded(child: _buildButton('AC', context, color: Colors.red)),
                    ],
                  ),
                ),
                // Row 2
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _buildButton('4', context)),
                      Expanded(child: _buildButton('5', context)),
                      Expanded(child: _buildButton('6', context)),
                      Expanded(child: _buildButton('+', context, color: Colors.white)),
                      Expanded(child: _buildButton('-', context, color: Colors.white)),
                    ],
                  ),
                ),
                // Row 3
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _buildButton('1', context)),
                      Expanded(child: _buildButton('2', context)),
                      Expanded(child: _buildButton('3', context)),
                      Expanded(child: _buildButton('*', context, color: Colors.white)),
                      Expanded(child: _buildButton('/', context, color: Colors.white)),
                    ],
                  ),
                ),
                // Row 4
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _buildButton('0', context)),
                      Expanded(child: _buildButton('.', context)),
                      Expanded(child: _buildButton('00', context)),
					  Expanded(
						flex: 2,
						child: _buildButton('=', context, color: Colors.white)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}