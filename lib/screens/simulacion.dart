import 'package:flutter/material.dart';
import '../models/tcparams.dart';
import '../widgets/tcp_segment_arrow.dart';
import '../models/segment_arrow.dart';

class ArrowResult {
  final List<SegmentArrow> arrows;
  final int totalSegments;

  ArrowResult(this.arrows, this.totalSegments);
}

class SimulationScreen extends StatefulWidget {
  final TcpParams params;

  const SimulationScreen({super.key, required this.params});

  @override
  State<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends State<SimulationScreen> {
  late ArrowResult result;

  @override
  void initState() {
    super.initState();
    result = _generateArrows(widget.params);
  }

  @override
  Widget build(BuildContext context) {
    final arrows = result.arrows;
    final totalSegments = result.totalSegments;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulación TCP'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showInfo(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                children: [
                  Text(
                    'Archivo: ${widget.params.fileSize} bytes, MSS: ${widget.params.MssSize} bytes, Ventana: ${widget.params.windowSize} bytes',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Total de segmentos: $totalSegments',
                    style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Intercambio de segmentos (toca las flechas para ver detalles):',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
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

            // ========================================
            // CAMBIO: ListView con espaciadores
            // ========================================
            Expanded(
              child: ListView.builder(
                itemCount: _calculateItemCount(arrows),
                itemBuilder: (context, index) {
                  // Si es espaciador
                  if (_isSpacer(index, arrows)) {
                    return _buildStageSeparator();
                  }

                  // Si es flecha normal
                  final arrow = _getArrowAtAdjustedIndex(index, arrows);
                  return Row(
                    mainAxisAlignment: arrow.direction == 'clientToServer'
                        ? MainAxisAlignment.start
                        : MainAxisAlignment.end,
                    children: [
                      TcpSegmentArrow(
                        direction: arrow.direction,
                        segmentNumber: arrow.segmentNumber,
                        isAck: arrow.isAck,
                        label: arrow.label,
                        seqNumber: arrow.seqNumber,
                        ackNumber: arrow.ackNumber,
                        windowSize: arrow.windowSize,
                        dataLength: arrow.dataLength,
                        pushFlag: arrow.pushFlag,
                        stage: arrow.stage,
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

  // ========================================
  // NUEVAS FUNCIONES PARA ESPACIADORES
  // ========================================

  int _calculateItemCount(List<SegmentArrow> arrows) {
    int spacers = 0;
    String? lastStage;

    for (var arrow in arrows) {
      if (lastStage != null && lastStage != arrow.stage) {
        spacers++;
      }
      lastStage = arrow.stage;
    }

    return arrows.length + spacers;
  }

  bool _isSpacer(int displayIndex, List<SegmentArrow> arrows) {
    int currentDisplayIndex = 0;
    String? lastStage;

    for (var arrow in arrows) {
      if (lastStage != null && lastStage != arrow.stage) {
        if (currentDisplayIndex == displayIndex) {
          return true;
        }
        currentDisplayIndex++;
      }

      if (currentDisplayIndex == displayIndex) {
        return false;
      }

      lastStage = arrow.stage;
      currentDisplayIndex++;
    }

    return false;
  }

  SegmentArrow _getArrowAtAdjustedIndex(int displayIndex, List<SegmentArrow> arrows) {
    int currentDisplayIndex = 0;
    String? lastStage;

    for (var arrow in arrows) {
      if (lastStage != null && lastStage != arrow.stage) {
        currentDisplayIndex++;
      }

      if (currentDisplayIndex == displayIndex) {
        return arrow;
      }

      lastStage = arrow.stage;
      currentDisplayIndex++;
    }

    return arrows.last;
  }

  Widget _buildStageSeparator() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Divider(
              color: Colors.grey[400],
              thickness: 1,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Icon(
              Icons.more_horiz,
              color: Colors.grey[400],
              size: 20,
            ),
          ),
          Expanded(
            child: Divider(
              color: Colors.grey[400],
              thickness: 1,
            ),
          ),
        ],
      ),
    );
  }

  // ========================================
  // ========================================

  void _showInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Información'),
        content: const Text(
          'Toca cualquier flecha para ver los detalles del encabezado TCP.\n\n'
              'Colores:\n'
              '🔴 Rojo: Establecimiento de conexión\n'
              '🔵 Azul: Transferencia de datos\n'
              '🟢 Verde: Cierre de conexión\n\n'
              'Opacidad:\n'
              '• Claro: Cliente → Servidor\n'
              '• Oscuro: Servidor → Cliente',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  // ========================================
  // SOLO AGREGAMOS stage: A CADA SegmentArrow
  // ========================================

  ArrowResult _generateArrows(TcpParams params) {
    int fileSize = params.fileSize > 0 ? params.fileSize : 1;
    int mss = params.MssSize > 0 ? params.MssSize : 1;
    int windowSize = params.windowSize > 0 ? params.windowSize : 1;

    List<SegmentArrow> arrows = [];
    int seqNum = 0;
    int ackNum = 0;

    // Three-way handshake
    arrows.add(SegmentArrow(
      direction: 'clientToServer',
      segmentNumber: 0,
      isAck: false,
      label: 'SYN',
      seqNumber: seqNum,
      ackNumber: 0,
      windowSize: windowSize,
      dataLength: 0,
      stage: 'handshake', // ← AGREGADO
    ));
    seqNum++;

    arrows.add(SegmentArrow(
      direction: 'serverToClient',
      segmentNumber: 0,
      isAck: true,
      label: 'SYN-ACK',
      seqNumber: ackNum,
      ackNumber: seqNum,
      windowSize: windowSize,
      dataLength: 0,
      stage: 'handshake', // ← AGREGADO
    ));
    ackNum++;

    arrows.add(SegmentArrow(
      direction: 'clientToServer',
      segmentNumber: 0,
      isAck: true,
      label: 'ACK',
      seqNumber: seqNum,
      ackNumber: ackNum,
      windowSize: windowSize,
      dataLength: 0,
      stage: 'handshake', // ← AGREGADO
    ));

    // HTTP GET con datos
    const int httpGetSize = 55;
    arrows.add(SegmentArrow(
      direction: 'clientToServer',
      segmentNumber: 0,
      isAck: true,
      label: 'HTTPGET',
      seqNumber: seqNum,
      ackNumber: ackNum,
      windowSize: windowSize,
      dataLength: httpGetSize,
      pushFlag: true,
      stage: 'data', // ← AGREGADO
    ));
    seqNum += httpGetSize;

    arrows.add(SegmentArrow(
      direction: 'serverToClient',
      segmentNumber: 0,
      isAck: true,
      label: 'ACK-HTTPGET',
      seqNumber: ackNum,
      ackNumber: seqNum,
      windowSize: windowSize,
      dataLength: 0,
      stage: 'data', // ← AGREGADO
    ));

    // Transferencia de datos
    int currentFilePosition = 0;
    int currentSegmentNumber = 1;

    while (currentFilePosition < fileSize) {
      int bytesRemaining = fileSize - currentFilePosition;
      int bytesToSendInBurst = bytesRemaining < windowSize ? bytesRemaining : windowSize;

      int bytesSentInBurst = 0;
      int segmentEndNumber = 0;

      while (bytesSentInBurst < bytesToSendInBurst) {
        int segmentSize = (mss < (bytesToSendInBurst - bytesSentInBurst))
            ? mss
            : (bytesToSendInBurst - bytesSentInBurst);

        bool isPush = (currentFilePosition + segmentSize == fileSize);

        arrows.add(SegmentArrow(
          direction: 'serverToClient',
          segmentNumber: currentSegmentNumber,
          isAck: true,
          label: 'Segmento-HTTP $currentSegmentNumber',
          seqNumber: ackNum,
          ackNumber: seqNum,
          windowSize: windowSize,
          dataLength: segmentSize,
          pushFlag: isPush,
          stage: 'data', // ← AGREGADO
        ));

        ackNum += segmentSize;
        currentFilePosition += segmentSize;
        bytesSentInBurst += segmentSize;
        segmentEndNumber = currentSegmentNumber;
        currentSegmentNumber++;
      }

      if (segmentEndNumber > 0) {
        arrows.add(SegmentArrow(
          direction: 'clientToServer',
          segmentNumber: segmentEndNumber,
          isAck: true,
          label: 'ACK-Segmento $segmentEndNumber',
          seqNumber: seqNum,
          ackNumber: ackNum,
          windowSize: windowSize,
          dataLength: 0,
          pushFlag: false,
          stage: 'data',
        ));
      }
    }

    // Four-way close
    arrows.add(SegmentArrow(
      direction: 'clientToServer',
      segmentNumber: 0,
      isAck: false,
      label: 'FIN',
      seqNumber: seqNum,
      ackNumber: ackNum,
      windowSize: windowSize,
      dataLength: 0,
      stage: 'closing',
    ));
    seqNum++;

    arrows.add(SegmentArrow(
      direction: 'serverToClient',
      segmentNumber: 0,
      isAck: true,
      label: 'FIN-ACK',
      seqNumber: ackNum,
      ackNumber: seqNum,
      windowSize: windowSize,
      dataLength: 0,
      stage: 'closing',
    ));
    ackNum++;

    arrows.add(SegmentArrow(
      direction: 'clientToServer',
      segmentNumber: 0,
      isAck: true,
      label: 'ACK',
      seqNumber: seqNum,
      ackNumber: ackNum,
      windowSize: windowSize,
      dataLength: 0,
      stage: 'closing',
    ));

    final totalSegments = currentSegmentNumber - 1;

    return ArrowResult(arrows, totalSegments);
  }
}