import 'package:flutter/material.dart';
import 'rust_bindings.dart';

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Build Hooks Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _controller = TextEditingController(text: '20');
  var _fibResult = 0;
  var _fibTime = 0;

  @override
  void initState() {
    super.initState();
    _calculateFibonacci();
  }

  void _calculateFibonacci() {
    final n = int.tryParse(_controller.text) ?? 0;
    if (n < 0 || n > 93) return;

    final sw = Stopwatch()..start();
    final result = fibonacci(n);
    sw.stop();

    setState(() {
      _fibResult = result;
      _fibTime = sw.elapsedMicroseconds;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Build Hooks + Rust FFI'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSection(
              'Basic Operations',
              [
                _buildResult('add(42, 58)', add(42, 58)),
                _buildResult('multiply(12, 34)', multiply(12, 34)),
                _buildResult('power(2, 16)', power(2, 16)),
              ],
            ),
            const SizedBox(height: 32),
            _buildSection(
              'Interactive Fibonacci',
              [
                TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    labelText: 'Enter n (0-93)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  onSubmitted: (_) => _calculateFibonacci(),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _calculateFibonacci,
                  child: const Text('Calculate'),
                ),
                const SizedBox(height: 16),
                _buildResult('Result', _fibResult),
                Text(
                  'Computed in $_fibTime μs',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 32),
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '✨ Build Hooks Magic',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'This app uses Flutter 3.38 build hooks to automatically:\n'
                      '• Compile Rust code during build\n'
                      '• Cross-compile for all platforms\n'
                      '• Link native code seamlessly\n'
                      '• No manual platform configuration!',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }

  Widget _buildResult(String label, int value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            value.toString(),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
