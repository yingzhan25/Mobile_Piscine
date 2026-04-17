import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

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

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
	String _expression = '';
	String _result = '0';

  String _calculate(String expression) {
	if (expression.isEmpty) return '0';
	String cleanExp = expression;
  	while (cleanExp.isNotEmpty && _isOperator(cleanExp[cleanExp.length - 1])) {
    	cleanExp = cleanExp.substring(0, cleanExp.length - 1);
  	}
  	if (cleanExp.isEmpty) return '0';

	try {
		Parser p = Parser();
		Expression exp = p.parse(cleanExp);
		ContextModel cm = ContextModel();
		double eval = exp.evaluate(EvaluationType.REAL, cm);
		if (eval == eval.toInt()) {
			return eval.toInt().toString();
		} else {
			return eval.toString();
		}
	} catch (e) {
		return 'Error';
	}
  }

  bool _isOperator(String char) {
  	return char == '+' || char == '-' || char == '*' || char == '/';
  }

  void _onButtonPressed(String text) {
	setState(() {
		if (text == 'AC') {
			_expression = '';
			_result = '0';
		}
		else if (text == 'C') {
			if (_expression.isNotEmpty) {
				_expression = _expression.substring(0, _expression.length - 1);
			}
			if (_expression.isEmpty) {
				_result = '0';
			} else {
				_result = _calculate(_expression);
			}
		}
		else if (text == '=') {
			_result = _calculate(_expression);
		}
		else {
			_expression += text;
			_result = _calculate(_expression);
		}
	});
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
          Expanded(
			flex: 1,
			child: Container(
				width: double.infinity,
				color: Colors.grey[200],
				padding: const EdgeInsets.all(10),
				alignment: Alignment.centerRight,
				child: Text(
				_expression.isEmpty ? '0' : _expression,
				style: const TextStyle(fontSize: 20),
				),
			),
		),

        // Result field
		Expanded(
			flex: 1,
			child: Container(
				width: double.infinity,
				color: Colors.grey[200],
				padding: const EdgeInsets.all(10),
				alignment: Alignment.centerRight,
				child: Text(
				_result,
				style: const TextStyle(fontSize: 20),
				),
			),
		),
		Expanded(
			flex: 1,
			child: Container(
				width: double.infinity,
				color: Colors.grey[200],
			),
		),

          // Buttons
          Expanded(
			flex: 4,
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