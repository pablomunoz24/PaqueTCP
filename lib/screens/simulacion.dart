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
                      Transform.rotate(
                        angle: arrow.direction == 'clientToServer' ? 0 : 3.1416,
                        child: Icon(
                          Icons.arrow_right_alt,
                          color: arrow.isAck ? Colors.blue : Colors.green,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        arrow.label != null
                            ? arrow.label!
                            : arrow.isAck
                            ? 'ACK ${arrow.segmentNumber}'
                            : 'SEG ${arrow.segmentNumber}',
                        style: const TextStyle(fontSize: 16),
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

