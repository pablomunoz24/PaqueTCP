import 'package:flutter/material.dart';
import '../models/tcparams.dart';

class SimulationScreen extends StatelessWidget {
  final TcpParams params;

  const SimulationScreen({super.key, required this.params});

  @override
  Widget build(BuildContext context) {
    final arrows = _generateArrows(params);

    return Scaffold(
      appBar: AppBar(title: const Text('Simulación TCP')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Archivo: ${params.fileSize} bytes, MSS: ${params.MssSize} bytes, Ventana: ${params.windowSize} bytes',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 16),
            const Text(
              'Intercambio de segmentos:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween, // cliente a la izquierda, servidor a la derecha
              children: [
                // Cliente
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      "assets/images/cliente.png",
                      width: 64,
                      height: 64,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Cliente",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                // Servidor
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      "assets/images/servidor.png",
                      width: 64,
                      height: 64,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Servidor",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: arrows.length,
                itemBuilder: (context, index) {
                  final arrow = arrows[index];
                  return Row(
                    mainAxisAlignment: arrow.direction == 'clientToServer'
                        ? MainAxisAlignment.start
                        : MainAxisAlignment.end,
                    children: [
                      Stack(
                        alignment: Alignment.center, // centra los elementos
                        children: [
                          Transform.rotate(
                            angle: arrow.direction == 'clientToServer' ? 0 : 3.1416,
                            child: Image.asset(
                              arrow.direction == 'clientToServer'
                                  ? "assets/images/flecha azul.png"  // flecha para ACK
                                  : "assets/images/flecha verde.png", // flecha normal
                              width: 350,
                              height: 64,
                            ),
                          ),
                          Positioned(
                            top: 4, // distancia desde arriba de la imagen
                            child: Text(
                              arrow.label != null
                                  ? arrow.label!
                                  : arrow.isAck
                                  ? 'ACK'
                                  : 'SEG ${arrow.segmentNumber}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.black, // cámbialo según contraste con la flecha
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<_SegmentArrow> _generateArrows(TcpParams params) {
    int fileSize = params.fileSize > 0 ? params.fileSize : 1;
    int mss = params.MssSize > 0 ? params.MssSize : 1;
    int windowSize = params.windowSize > 0 ? params.windowSize : 1;

    int totalSegments = (fileSize / mss).ceil();
    int segmentsPerWindow = (windowSize / mss).floor();
    segmentsPerWindow = segmentsPerWindow > 0 ? segmentsPerWindow : 1;

    List<_SegmentArrow> arrows = [];
    int segmentCounter = 1;
    //
    arrows.add(_SegmentArrow(
      direction: 'clientToServer',
      segmentNumber: 0,
      isAck: false,
      label: 'SYN',
    ));

    arrows.add(_SegmentArrow(
      direction: 'serverToClient',
      segmentNumber: 0,
      isAck: true,
      label: 'SYN-ACK',
    ));

    arrows.add(_SegmentArrow(
      direction: 'clientToServer',
      segmentNumber: 0,
      isAck: true,
      label: 'ACK',
    ));
    arrows.add(_SegmentArrow(
        direction: 'clientToServer',
        segmentNumber: 0,
        isAck: true,
        label: 'ACK-HTTPGET',
    )
    );
    //Mantenimiento
    while (segmentCounter <= totalSegments) {
      int windowEnd =
      (segmentCounter + segmentsPerWindow - 1).clamp(1, totalSegments);

      // Flechas del cliente al servidor (segmentos)
      for (int i = segmentCounter; i <= windowEnd; i++) {
        arrows.add(_SegmentArrow(
          direction: 'serverToClient',
          segmentNumber: i,
          isAck: false,
        ));
      }

      // Flecha de ACK del servidor al cliente
      arrows.add(_SegmentArrow(
        direction: 'clientToServer',
        segmentNumber: windowEnd,
        isAck: true,
      ));

      segmentCounter = windowEnd + 1;
    }
    arrows.add(_SegmentArrow(
      direction: 'clientToServer',
      segmentNumber: 0,
      isAck: false,
      label: 'FIN',
    ));

    arrows.add(_SegmentArrow(
      direction: 'serverToClient',
      segmentNumber: 0,
      isAck: true,
      label: 'FIN-ACK',
    ));

    arrows.add(_SegmentArrow(
      direction: 'clientToServer',
      segmentNumber: 0,
      isAck: true,
      label: 'ACK',
    ));

    return arrows;
  }
}

class _SegmentArrow {
  final String direction;
  final int segmentNumber;
  final bool isAck;
  final String? label;

  _SegmentArrow({
    required this.direction,
    required this.segmentNumber,
    required this.isAck,
    this.label,
  });
}

