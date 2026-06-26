import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pro Calculator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.light),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _output = "0";
  String _expression = "";
  double _num1 = 0;
  double _num2 = 0;
  String _operand = "";
  final List<String> _history = [];
  bool _isScientific = false;

  void _buttonPressed(String buttonText) {
    HapticFeedback.lightImpact();
    setState(() {
      if (buttonText == "C") {
        _output = "0";
        _expression = "";
        _num1 = 0;
        _num2 = 0;
        _operand = "";
      } else if (buttonText == "DEL") {
        if (_output != "0" && _output != "Error") {
          _output = _output.substring(0, _output.length - 1);
          if (_output.isEmpty || _output == "-") {
            _output = "0";
          }
        }
      } else if (buttonText == "%") {
        double val = double.tryParse(_output) ?? 0;
        _output = (val / 100).toString();
        _formatOutput();
      } else if (buttonText == "+/-") {
        if (_output != "0" && _output != "Error") {
          if (_output.startsWith("-")) {
            _output = _output.substring(1);
          } else {
            _output = "-$_output";
          }
        }
      } else if (buttonText == "√") {
        double val = double.tryParse(_output) ?? 0;
        if (val >= 0) {
          _output = sqrt(val).toString();
          _formatOutput();
        } else {
          _output = "Error";
        }
      } else if (buttonText == "x²") {
        double val = double.tryParse(_output) ?? 0;
        _output = (val * val).toString();
        _formatOutput();
      } else if (buttonText == "1/x") {
        double val = double.tryParse(_output) ?? 0;
        if (val != 0) {
          _output = (1 / val).toString();
          _formatOutput();
        } else {
          _output = "Error";
        }
      } else if (buttonText == "π") {
        _output = pi.toStringAsFixed(8);
      } else if (buttonText == "e") {
        _output = e.toStringAsFixed(8);
      } else if (["sin", "cos", "tan", "log", "ln"].contains(buttonText)) {
        double val = double.tryParse(_output) ?? 0;
        if (buttonText == "sin") _output = sin(val).toString();
        if (buttonText == "cos") _output = cos(val).toString();
        if (buttonText == "tan") _output = tan(val).toString();
        if (buttonText == "log") {
          _output = val > 0 ? (log(val) / ln10).toString() : "Error";
        }
        if (buttonText == "ln") {
          _output = val > 0 ? log(val).toString() : "Error";
        }
        _formatOutput();
      } else if (buttonText == "+" || buttonText == "-" || buttonText == "×" || buttonText == "÷") {
        _num1 = double.tryParse(_output) ?? 0;
        _operand = buttonText;
        _expression = "$_output $buttonText";
        _output = "0";
      } else if (buttonText == ".") {
        if (_output.contains(".")) {
          return;
        } else {
          _output = _output + buttonText;
        }
      } else if (buttonText == "=") {
        if (_operand.isEmpty) return;

        _num2 = double.tryParse(_output) ?? 0;
        String fullExpression = "$_expression $_output =";

        if (_operand == "+") {
          _output = (_num1 + _num2).toString();
        } else if (_operand == "-") {
          _output = (_num1 - _num2).toString();
        } else if (_operand == "×") {
          _output = (_num1 * _num2).toString();
        } else if (_operand == "÷") {
          if (_num2 != 0) {
            _output = (_num1 / _num2).toString();
          } else {
            _output = "Error";
          }
        }

        _formatOutput();
        _history.insert(0, "$fullExpression $_output");
        _expression = fullExpression;
        _operand = "";
        _num1 = 0;
        _num2 = 0;
      } else {
        if (_output == "0" || _output == "Error") {
          _output = buttonText;
        } else {
          _output = _output + buttonText;
        }
      }
    });
  }

  void _formatOutput() {
    if (_output == "Error") return;
    double? val = double.tryParse(_output);
    if (val == null) return;

    if (val == val.toInt()) {
      _output = val.toInt().toString();
    } else {
      _output = val.toString();
      if (_output.length > 12) {
        _output = val.toStringAsPrecision(8);
      }
    }

    // Cleanup trailing zeros after decimal
    if (_output.contains(".")) {
      while (_output.endsWith("0")) {
        _output = _output.substring(0, _output.length - 1);
      }
      if (_output.endsWith(".")) {
        _output = _output.substring(0, _output.length - 1);
      }
    }
  }

  void _showHistory() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, controller) => Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("History", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    TextButton.icon(
                      icon: const Icon(Icons.delete_outline),
                      label: const Text("Clear"),
                      onPressed: () {
                        setState(() => _history.clear());
                        Navigator.pop(context);
                      },
                    )
                  ],
                ),
                const Divider(),
                Expanded(
                  child: _history.isEmpty
                      ? const Center(child: Text("No history yet", style: TextStyle(color: Colors.grey)))
                      : ListView.builder(
                          controller: controller,
                          itemCount: _history.length,
                          itemBuilder: (context, index) {
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(vertical: 8),
                              title: Text(_history[index], textAlign: TextAlign.right, style: const TextStyle(fontSize: 18)),
                              onTap: () {
                                setState(() {
                                  _output = _history[index].split('=').last.trim();
                                });
                                Navigator.pop(context);
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _copyToClipboard() {
    Clipboard.setData(ClipboardData(text: _output));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied "$_output" to clipboard'), duration: const Duration(seconds: 1)),
    );
  }

  Widget buildButton(String buttonText, {Color? color, Color? textColor, int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12),
            backgroundColor: color ?? Theme.of(context).colorScheme.surfaceContainerHighest,
            foregroundColor: textColor ?? Theme.of(context).colorScheme.onSurfaceVariant,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.0),
            ),
            elevation: 0,
          ),
          onPressed: () => _buttonPressed(buttonText),
          child: Text(
            buttonText,
            style: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pro Calculator'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_isScientific ? Icons.functions : Icons.science),
            onPressed: () => setState(() => _isScientific = !_isScientific),
            tooltip: "Scientific Mode",
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: _showHistory,
            tooltip: "History",
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: <Widget>[
              // Display Area
              Expanded(
                child: GestureDetector(
                  onLongPress: _copyToClipboard,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Flexible(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            reverse: true,
                            child: Text(
                              _expression,
                              style: TextStyle(fontSize: 20.0, color: Theme.of(context).colorScheme.outline),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          reverse: true,
                          child: Text(
                            _output,
                            style: TextStyle(
                              fontSize: constraints.maxHeight > 400 ? 60.0 : 40.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
              // Button Area
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      if (_isScientific) ...[
                        Row(
                          children: [
                            buildButton("sin", color: Theme.of(context).colorScheme.tertiaryContainer),
                            buildButton("cos", color: Theme.of(context).colorScheme.tertiaryContainer),
                            buildButton("tan", color: Theme.of(context).colorScheme.tertiaryContainer),
                            buildButton("e", color: Theme.of(context).colorScheme.tertiaryContainer),
                          ],
                        ),
                        Row(
                          children: [
                            buildButton("log", color: Theme.of(context).colorScheme.tertiaryContainer),
                            buildButton("ln", color: Theme.of(context).colorScheme.tertiaryContainer),
                            buildButton("√", color: Theme.of(context).colorScheme.secondaryContainer),
                            buildButton("π", color: Theme.of(context).colorScheme.secondaryContainer),
                          ],
                        ),
                      ] else ...[
                        Row(
                          children: [
                            buildButton("√", color: Theme.of(context).colorScheme.secondaryContainer),
                            buildButton("x²", color: Theme.of(context).colorScheme.secondaryContainer),
                            buildButton("1/x", color: Theme.of(context).colorScheme.secondaryContainer),
                            buildButton("π", color: Theme.of(context).colorScheme.secondaryContainer),
                          ],
                        ),
                      ],
                      Row(
                        children: [
                          buildButton("C", color: Colors.red[400], textColor: Colors.white),
                          buildButton("DEL", color: Colors.orange[400], textColor: Colors.white),
                          buildButton("%", color: Theme.of(context).colorScheme.secondaryContainer),
                          buildButton("÷", color: Theme.of(context).colorScheme.primary, textColor: Colors.white),
                        ],
                      ),
                      Row(
                        children: [
                          buildButton("7"),
                          buildButton("8"),
                          buildButton("9"),
                          buildButton("×", color: Theme.of(context).colorScheme.primary, textColor: Colors.white),
                        ],
                      ),
                      Row(
                        children: [
                          buildButton("4"),
                          buildButton("5"),
                          buildButton("6"),
                          buildButton("-", color: Theme.of(context).colorScheme.primary, textColor: Colors.white),
                        ],
                      ),
                      Row(
                        children: [
                          buildButton("1"),
                          buildButton("2"),
                          buildButton("3"),
                          buildButton("+", color: Theme.of(context).colorScheme.primary, textColor: Colors.white),
                        ],
                      ),
                      Row(
                        children: [
                          buildButton("+/-"),
                          buildButton("0"),
                          buildButton("."),
                          buildButton("=", color: Colors.blue[600], textColor: Colors.white),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
