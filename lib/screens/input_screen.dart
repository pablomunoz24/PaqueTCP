import 'package:flutter/material.dart';
import '../models/tcparams.dart';
import '../screens/simulacion.dart';

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  double fileSize = 20;
  double windowSize = 20;
  double MssSize = 1650;
  List<double> SizeMTU = [576, 1000, 1460, 1500];
  double NtMant= 0;

  void _goToSimulation() {
    final params = TcpParams(
      fileSize: fileSize.toInt(),
      windowSize: windowSize.toInt(),
      MssSize: MssSize.toInt(),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SimulationScreen(params: params),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Parámetros de Entrada')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SizedBox(
              width: 200,
              height: 200,
              child: Image.asset('assets/images/logopaqTCP.png'),
            ),
            _buildSlider(
              label: 'Tamaño de archivo (Bytes)',
              value: fileSize,
              min: 20,
              max: 10240,
              onChanged: (v) => setState(() => fileSize = v),
            ),
            _buildSlider(
              label: 'Tamaño de Window (Bytes)',
              value: windowSize,
              min: 0,
              max: 65535,
              onChanged: (v) => setState(() => windowSize = v),
            ),
            DropdownButtonFormField<double>(
              value: 1460,
              icon: const Icon(Icons.keyboard_arrow_down),
              decoration: InputDecoration(
                labelText: 'Seleccione un tamaño MTU (Bytes)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
                items: SizeMTU.map((double item) {
                  return DropdownMenuItem<double>(
                    value: item,
                    child: Text(item.toString()),
                  );
                }).toList().cast<DropdownMenuItem<double>>(),
              onChanged: (double? newValue) {
                setState(() {
                  MssSize = newValue!;
                });
              },
            ),

            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _goToSimulation,
                  child: const Text('Siguiente'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text('$label: ${value.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold)),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: (max - min).toInt(),
          label: value.toInt().toString(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
