import 'package:flutter/material.dart';
import 'splash_screen_dark.dart';

/// Calculator Screen - Entry point that hides the social media app
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({Key? key}) : super(key: key);

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _display = '0';
  double _result = 0;
  String _operation = '';
  double _operand1 = 0;
  bool _shouldResetDisplay = false;
  int _tapCount = 0;
  DateTime? _lastTapTime;

  void _onButtonPressed(String value) {
    setState(() {
      if (_shouldResetDisplay) {
        _display = '0';
        _shouldResetDisplay = false;
      }

      if (value == 'C') {
        _display = '0';
        _result = 0;
        _operation = '';
        _operand1 = 0;
      } else if (value == '=') {
        _calculate();
      } else if (['+', '-', '×', '÷'].contains(value)) {
        if (_operation.isNotEmpty && !_shouldResetDisplay) {
          _calculate();
        }
        _operand1 = double.tryParse(_display) ?? 0;
        _operation = value;
        _shouldResetDisplay = true;
      } else if (value == '.') {
        if (!_display.contains('.')) {
          _display += '.';
        }
      } else {
        if (_display == '0') {
          _display = value;
        } else {
          _display += value;
        }
      }
    });
  }

  void _calculate() {
    double operand2 = double.tryParse(_display) ?? 0;
    
    switch (_operation) {
      case '+':
        _result = _operand1 + operand2;
        break;
      case '-':
        _result = _operand1 - operand2;
        break;
      case '×':
        _result = _operand1 * operand2;
        break;
      case '÷':
        if (operand2 != 0) {
          _result = _operand1 / operand2;
        } else {
          _display = 'Error';
          _shouldResetDisplay = true;
          return;
        }
        break;
      default:
        _result = operand2;
    }

    _display = _result % 1 == 0 
        ? _result.toInt().toString() 
        : _result.toString();
    _operation = '';
    _shouldResetDisplay = true;
  }

  void _handleTap() {
    final now = DateTime.now();
    
    // Reset tap count if more than 2 seconds passed since last tap
    if (_lastTapTime != null && now.difference(_lastTapTime!).inSeconds > 2) {
      _tapCount = 0;
    }
    
    _tapCount++;
    _lastTapTime = now;
    
    // If 5 taps detected, navigate to social media app
    if (_tapCount >= 5) {
      _tapCount = 0;
      _navigateToSocialApp();
    }
  }

  void _navigateToSocialApp() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const SplashScreenDark(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: Scaffold(
        backgroundColor: const Color(0xFF1A1A1A),
        body: SafeArea(
          child: Column(
            children: [
              // Display
              Expanded(
                flex: 2,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  alignment: Alignment.bottomRight,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Text(
                      _display,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 64,
                        fontWeight: FontWeight.w300,
                        fontFamily: 'Roboto',
                      ),
                    ),
                  ),
                ),
              ),
              
              // Buttons
              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      // Row 1: C, ÷, ×
                      Expanded(
                        child: Row(
                          children: [
                            _buildButton('C', Colors.grey[850]!, Colors.white),
                            _buildButton('÷', Colors.orange, Colors.white),
                            _buildButton('×', Colors.orange, Colors.white),
                          ],
                        ),
                      ),
                      // Row 2: 7, 8, 9, -
                      Expanded(
                        child: Row(
                          children: [
                            _buildButton('7', Colors.grey[900]!, Colors.white),
                            _buildButton('8', Colors.grey[900]!, Colors.white),
                            _buildButton('9', Colors.grey[900]!, Colors.white),
                            _buildButton('-', Colors.orange, Colors.white),
                          ],
                        ),
                      ),
                      // Row 3: 4, 5, 6, +
                      Expanded(
                        child: Row(
                          children: [
                            _buildButton('4', Colors.grey[900]!, Colors.white),
                            _buildButton('5', Colors.grey[900]!, Colors.white),
                            _buildButton('6', Colors.grey[900]!, Colors.white),
                            _buildButton('+', Colors.orange, Colors.white),
                          ],
                        ),
                      ),
                      // Row 4: 1, 2, 3, =
                      Expanded(
                        child: Row(
                          children: [
                            _buildButton('1', Colors.grey[900]!, Colors.white),
                            _buildButton('2', Colors.grey[900]!, Colors.white),
                            _buildButton('3', Colors.grey[900]!, Colors.white),
                            _buildButton('=', Colors.orange, Colors.white, flex: 1),
                          ],
                        ),
                      ),
                      // Row 5: 0, .
                      Expanded(
                        child: Row(
                          children: [
                            _buildButton('0', Colors.grey[900]!, Colors.white, flex: 2),
                            _buildButton('.', Colors.grey[900]!, Colors.white),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButton(String text, Color bgColor, Color textColor, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Container(
        margin: const EdgeInsets.all(4),
        child: Material(
          color: bgColor,
          borderRadius: BorderRadius.circular(40),
          child: InkWell(
            onTap: () => _onButtonPressed(text),
            borderRadius: BorderRadius.circular(40),
            child: Container(
              alignment: Alignment.center,
              child: Text(
                text,
                style: TextStyle(
                  color: textColor,
                  fontSize: 32,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

