import 'package:flutter/material.dart';
import 'tcp_header_popup.dart';

class TcpSegmentArrow extends StatelessWidget {
  final String direction;
  final int segmentNumber;
  final bool isAck;
  final String? label;
  final int seqNumber;
  final int ackNumber;
  final int windowSize;
  final int dataLength;
  final bool pushFlag;
  final String stage; // ← NUEVO

  const TcpSegmentArrow({
    super.key,
    required this.direction,
    required this.segmentNumber,
    required this.isAck,
    this.label,
    required this.seqNumber,
    required this.ackNumber,
    required this.windowSize,
    required this.dataLength,
    this.pushFlag = false,
    required this.stage, // ← NUEVO
  });

  @override
  Widget build(BuildContext context) {
    final bool isClientToServer = direction == 'clientToServer';

    return GestureDetector(
      onTap: () => _showHeaderDetails(context),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Flecha con color según etapa
            Transform.rotate(
              angle: isClientToServer ? 0 : 3.1416,
              child: Image.asset(
                _getArrowImage(isClientToServer),
                width: 350,
                height: 64,
              ),
            ),

            // Etiqueta principal
            Positioned(
              top: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _getMainLabel(),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

            // Ícono de información
            Positioned(
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.info_outline,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Retorna la imagen de la flecha según la etapa y dirección
  String _getArrowImage(bool isClientToServer) {
    String color;

    switch (stage) {
      case 'handshake':
        color = 'red'; // Rojo para establecimiento
        break;
      case 'closing':
        color = 'green'; // Verde para finalización
        break;
      case 'data':
      default:
        color = 'blue'; // Azul para mantenimiento/datos
        break;
    }

    // Cliente→Servidor: opaco, Servidor→Cliente: normal
    String opacity = isClientToServer ? '_light' : '';

    return 'assets/images/arrow_${color}${opacity}.png';
  }

  String _getMainLabel() {
    if (label != null) return label!;
    if (isAck) return 'ACK';
    return 'SEG $segmentNumber';
  }

  void _showHeaderDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => TcpHeaderPopup(
        direction: direction,
        segmentNumber: segmentNumber,
        isAck: isAck,
        label: label,
        seqNumber: seqNumber,
        ackNumber: ackNumber,
        windowSize: windowSize,
        dataLength: dataLength,
        pushFlag: pushFlag,
      ),
    );
  }
}