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
  double MssSize = 1460;

  // Controladores para cajas de texto
  late TextEditingController fileCtrl;
  late TextEditingController windowCtrl;

  @override
  void initState() {
    super.initState();
    fileCtrl = TextEditingController(text: fileSize.toInt().toString());
    windowCtrl = TextEditingController(text: windowSize.toInt().toString());
  }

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

  // ---------- Normalización para no permitir 0 ni valores negativos ----------
  double _normalizeInput(double num) {
    if (num <= 0) return 1; // No se permite 0 ni negativos
    return num;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(title: const Text('Parámetros de Entrada')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SizedBox(
              width: 200,
              height: 200,
              child: Image.asset('assets/images/logopaqTCP.png'),
            ),

            // ---------------------------------------------
            // Campo + slider: Tamaño de archivo
            // ---------------------------------------------
            _buildFieldWithSlider(
              label: "Tamaño de archivo (Bytes)",
              controller: fileCtrl,
              value: fileSize,
              min: 1,
              max: 10240,
              onChangedSlider: (v) {
                setState(() {
                  fileSize = _normalizeInput(v);
                  fileCtrl.text = fileSize.toInt().toString();
                });
              },
              onChangedText: (txt) {
                double? num = double.tryParse(txt);
                if (num == null) return;
                setState(() {
                  fileSize = _normalizeInput(num);
                });
              },
            ),

            // ---------------------------------------------
            // Campo + slider: Tamaño de ventana
            // ---------------------------------------------
            _buildFieldWithSlider(
              label: "Tamaño de Window (Bytes)",
              controller: windowCtrl,
              value: windowSize,
              min: 1,
              max: 65535,
              onChangedSlider: (v) {
                setState(() {
                  windowSize = _normalizeInput(v);
                  windowCtrl.text = windowSize.toInt().toString();
                });
              },
              onChangedText: (txt) {
                double? num = double.tryParse(txt);
                if (num == null) return;
                setState(() {
                  windowSize = _normalizeInput(num);
                });
              },
            ),
            const SizedBox(height: 30),
            // ---------------------------------------------
            // Dropdown MSS/MTU
            // ---------------------------------------------
            TextFormField(
              initialValue: MssSize?.toString(),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Ingrese el MSS (Bytes)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (value) {
                setState(() {
                  MssSize = double.tryParse(value) ?? 0.0;
                });
              },
            ),


            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: _goToSimulation,
              child: const Text('Siguiente'),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------------------
  // Widget: TextField + Slider sincronizados
  // --------------------------------------------------------------------
  Widget _buildFieldWithSlider({
    required String label,
    required TextEditingController controller,
    required double value,
    required double min,
    required double max,
    required Function(double) onChangedSlider,
    required Function(String) onChangedText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),

        Row(
          children: [
            Expanded(
              flex: 2,
              child: Slider(
                value: value,
                min: min,
                max: max,
                divisions: (max - min).toInt(),
                label: value.toInt().toString(),
                onChanged: onChangedSlider,
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 90,
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: onChangedText,
                onSubmitted: (txt) {
                  double? num = double.tryParse(txt);
                  if (num == null) return;
                  setState(() {
                    double normalized = _normalizeInput(num);
                    controller.text = normalized.toInt().toString();
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
