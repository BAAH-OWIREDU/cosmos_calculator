import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CosmosCalculatorApp());
}

class CosmosCalculatorApp extends StatelessWidget {
  const CosmosCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cosmos Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: const Color(0xFFF3F4F6),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF2563EB),
          surface: Colors.white,
        ),
      ),
      home: const CosmosCalculatorScreen(),
    );
  }
}

class CosmosCalculatorScreen extends StatefulWidget {
  const CosmosCalculatorScreen({super.key});

  @override
  State<CosmosCalculatorScreen> createState() => _CosmosCalculatorScreenState();
}

class _CosmosCalculatorScreenState extends State<CosmosCalculatorScreen> {
  String _expression = '';
  String _result = '0';
  String _lastAnswer = '0';
  bool _isDeg = true;
  int _activeTab = 0; // 0: main, 1: abc, 2: func, 3: graph

  final List<Map<String, String>> _history = [];
  final Map<String, double> _variables = {
    'A': 0.0,
    'B': 0.0,
    'C': 0.0,
  };

  void _onKeyTap(String key) {
    setState(() {
      if (key == 'clear all') {
        _expression = '';
        _result = '0';
      } else if (key == 'backspace') {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
        }
      } else if (key == '=') {
        _evaluateExpression();
      } else if (key == 'RAD') {
        _isDeg = false;
      } else if (key == 'DEG') {
        _isDeg = true;
      } else if (key == 'ans') {
        _expression += _lastAnswer;
      } else if (key == 'a²') {
        _expression += '^2';
      } else if (key == 'aᵇ') {
        _expression += '^';
      } else if (key == '√(') {
        _expression += 'sqrt(';
      } else {
        _expression += key;
      }
    });
  }

  void _evaluateExpression() {
    if (_expression.isEmpty) return;
    try {
      String parsedExpr = _formatExpressionForEvaluation(_expression);

      Parser p = Parser();
      Expression exp = p.parse(parsedExpr);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);

      String evalStr = eval.toString();
      if (evalStr.endsWith('.0')) {
        evalStr = evalStr.substring(0, evalStr.length - 2);
      }

      setState(() {
        _result = evalStr;
        _lastAnswer = evalStr;

        _history.insert(0, {
          'expr': _expression,
          'res': evalStr,
        });
      });
    } catch (e) {
      setState(() {
        _result = 'Syntax Error';
      });
    }
  }

  String _formatExpressionForEvaluation(String rawExpr) {
    String parsed = rawExpr
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('π', '3.14159265359')
        .replaceAll('e', '2.71828182846');

    _variables.forEach((varName, varVal) {
      parsed = parsed.replaceAll(varName, varVal.toString());
    });

    if (_isDeg) {
      parsed = parsed.replaceAllMapped(
        RegExp(r'(sin|cos|tan)\(([^)]+)\)'),
        (match) {
          String func = match.group(1)!;
          String arg = match.group(2)!;
          return '$func(($arg) * 3.14159265359 / 180)';
        },
      );
    }
    return parsed;
  }

  void _assignVariable(String varName) {
    double currentVal = double.tryParse(_result) ?? 0.0;
    setState(() {
      _variables[varName] = currentVal;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Variable $varName set to $currentVal'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Cosmos Calculator',
          style: TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.history_outlined, color: Colors.black87),
              tooltip: 'Workspace & History',
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),

      endDrawer: Drawer(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.only(top: 50, left: 16, right: 16, bottom: 16),
              color: const Color(0xFF2563EB),
              width: double.infinity,
              child: const Text(
                'Workspace & Memory',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Assign Current Result to Variable:',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: _variables.keys.map((varName) {
                      return ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDBEAFE),
                          foregroundColor: const Color(0xFF1E40AF),
                          elevation: 0,
                        ),
                        onPressed: () => _assignVariable(varName),
                        child: Text('$varName = ${_variables[varName]}'),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Calculation History',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
              ),
            ),
            Expanded(
              child: _history.isEmpty
                  ? const Center(
                      child: Text('No calculations saved yet.', style: TextStyle(color: Colors.black45)),
                    )
                  : ListView.builder(
                      itemCount: _history.length,
                      itemBuilder: (context, index) {
                        final item = _history[index];
                        return ListTile(
                          title: Text(item['expr']!, style: const TextStyle(fontSize: 14)),
                          subtitle: Text('= ${item['res']}',
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2563EB))),
                          onTap: () {
                            setState(() {
                              _expression += item['res']!;
                            });
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
            ),
            if (_history.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextButton.icon(
                  icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                  label: const Text('Clear History', style: TextStyle(color: Colors.red)),
                  onPressed: () {
                    setState(() {
                      _history.clear();
                    });
                  },
                ),
              ),
          ],
        ),
      ),

      body: Center(
        child: Container(
          width: 800,
          margin: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 120,
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Text(
                        _expression.isEmpty ? ' ' : _expression,
                        style: const TextStyle(fontSize: 22, color: Colors.black54),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _result,
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              Container(
                color: const Color(0xFFF8FAFC),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  children: [
                    _buildTabBtn('main', 0),
                    _buildTabBtn('abc', 1),
                    _buildTabBtn('func', 2),
                    _buildTabBtn('graph', 3),
                    const SizedBox(width: 16),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        children: [
                          _buildUnitToggle('RAD', !_isDeg),
                          _buildUnitToggle('DEG', _isDeg),
                        ],
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _onKeyTap('clear all'),
                      child: const Text('clear all', style: TextStyle(color: Colors.black54)),
                    ),
                  ],
                ),
              ),

              Container(
                color: const Color(0xFFE5E7EB),
                padding: const EdgeInsets.all(8),
                child: _activeTab == 3
                    ? _buildGraphCanvas()
                    : Column(
                        children: [
                          if (_activeTab == 0) ...[
                            _buildKeyRow(['a²', 'aᵇ', 'sin(', '7', '8', '9', '÷']),
                            const SizedBox(height: 4),
                            _buildKeyRow(['√(', 'π', 'cos(', '4', '5', '6', '×']),
                            const SizedBox(height: 4),
                            _buildKeyRow(['(', ')', 'tan(', '1', '2', '3', '-']),
                            const SizedBox(height: 4),
                            _buildKeyRow(['e', ',', 'ans', '0', '.', 'backspace', '+']),
                            const SizedBox(height: 4),
                            _buildKeyRow(['A', 'B', 'C', 'x', '=', '=']),
                          ] else if (_activeTab == 1) ...[
                            _buildKeyRow(['a', 'b', 'c', 'd', 'e', 'f', 'g']),
                            const SizedBox(height: 4),
                            _buildKeyRow(['h', 'i', 'j', 'k', 'l', 'm', 'n']),
                            const SizedBox(height: 4),
                            _buildKeyRow(['o', 'p', 'q', 'r', 's', 't', 'u']),
                            const SizedBox(height: 4),
                            _buildKeyRow(['v', 'w', 'x', 'y', 'z', 'backspace', '=']),
                          ] else ...[
                            _buildKeyRow(['ln(', 'log(', 'abs(', 'ceil(', 'floor(']),
                            const SizedBox(height: 4),
                            _buildKeyRow(['asin(', 'acos(', 'atan(', 'n!', 'mod']),
                            const SizedBox(height: 4),
                            _buildKeyRow(['backspace', '=']),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGraphCanvas() {
    String graphExpr = _expression.isEmpty ? 'x' : _expression;
    String formattedExpr = _formatExpressionForEvaluation(graphExpr);

    return Column(
      children: [
        Container(
          height: 230,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: CustomPaint(
            painter: GraphPainter(
              rawExpression: formattedExpr,
              isDeg: _isDeg,
            ),
          ),
        ),
        const SizedBox(height: 8),
        _buildKeyRow(['x', 'sin(', 'cos(', 'tan(', '^', 'backspace', 'clear all']),
      ],
    );
  }

  Widget _buildTabBtn(String label, int index) {
    bool selected = _activeTab == index;
    return InkWell(
      onTap: () => setState(() => _activeTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? const Color(0xFF2563EB) : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            color: selected ? Colors.black : Colors.black54,
          ),
        ),
      ),
    );
  }

  Widget _buildUnitToggle(String label, bool active) {
    return InkWell(
      onTap: () => _onKeyTap(label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        color: active ? const Color(0xFFDBEAFE) : Colors.transparent,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
            color: active ? const Color(0xFF1E40AF) : Colors.black54,
          ),
        ),
      ),
    );
  }

  Widget _buildKeyRow(List<String> keys) {
    return Row(
      children: keys.map((key) {
        bool isPrimary = key == '=';
        bool isOp = ['÷', '×', '-', '+'].contains(key);
        bool isVar = ['A', 'B', 'C', 'x'].contains(key);
        bool isNum = RegExp(r'^[0-9.]+$').hasMatch(key);

        Color bgColor = isPrimary
            ? const Color(0xFF2563EB)
            : (isVar
                ? const Color(0xFFFEF3C7)
                : (isOp
                    ? const Color(0xFFE2E8F0)
                    : (isNum ? Colors.white : const Color(0xFFF1F5F9))));

        Color textColor = isPrimary
            ? Colors.white
            : (isVar ? const Color(0xFF92400E) : Colors.black87);

        return Expanded(
          child: Container(
            height: 44,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: bgColor,
                foregroundColor: textColor,
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              onPressed: () => _onKeyTap(key),
              child: Text(
                key,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isPrimary || isOp || isVar ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class GraphPainter extends CustomPainter {
  final String rawExpression;
  final bool isDeg;

  GraphPainter({required this.rawExpression, required this.isDeg});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const double scale = 25.0;

    final axisPaint = Paint()
      ..color = Colors.black45
      ..strokeWidth = 1.5;

    final gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1.0;

    final linePaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    for (double x = 0; x < size.width; x += scale) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += scale) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    canvas.drawLine(Offset(0, center.dy), Offset(size.width, center.dy), axisPaint);
    canvas.drawLine(Offset(center.dx, 0), Offset(center.dx, size.height), axisPaint);

    try {
      Parser p = Parser();
      Expression exp = p.parse(rawExpression);

      Path path = Path();
      bool isFirstPoint = true;

      for (double pixelX = 0; pixelX <= size.width; pixelX += 2) {
        double realX = (pixelX - center.dx) / scale;

        ContextModel cm = ContextModel()..bindVariable(Variable('x'), Number(realX));
        double realY = exp.evaluate(EvaluationType.REAL, cm);

        double pixelY = center.dy - (realY * scale);

        if (pixelY.isNaN || pixelY.isInfinite) {
          isFirstPoint = true;
          continue;
        }

        if (isFirstPoint) {
          path.moveTo(pixelX, pixelY);
          isFirstPoint = false;
        } else {
          path.lineTo(pixelX, pixelY);
        }
      }

      canvas.drawPath(path, linePaint);
    } catch (_) {
      const textStyle = TextStyle(color: Colors.red, fontSize: 12);
      const textSpan = TextSpan(text: 'Invalid function f(x)', style: textStyle);
      final textPainter = TextPainter(text: textSpan, textDirection: TextDirection.ltr);
      textPainter.layout();
      textPainter.paint(canvas, const Offset(10, 10));
    }
  }

  @override
  bool shouldRepaint(covariant GraphPainter oldDelegate) {
    return oldDelegate.rawExpression != rawExpression || oldDelegate.isDeg != isDeg;
  }
}