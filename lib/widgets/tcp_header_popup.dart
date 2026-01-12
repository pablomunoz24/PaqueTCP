import 'package:flutter/material.dart';

class TcpHeaderPopup extends StatelessWidget {
  final String direction;
  final int segmentNumber;
  final bool isAck;
  final String? label;
  final int seqNumber;
  final int ackNumber;
  final int windowSize;
  final int dataLength;
  final bool pushFlag;

  const TcpHeaderPopup({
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
  });

  @override
  Widget build(BuildContext context) {
    final flags = _getTcpFlags();

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Encabezado TCP',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 12),

            // Tipo de segmento
            _buildHeaderRow(
              'Tipo',
              label ?? (isAck ? 'ACK' : 'Datos'),
              Icons.label,
              Colors.blue,
            ),

            // Dirección
            _buildHeaderRow(
              'Dirección',
              direction == 'clientToServer' ? 'Cliente → Servidor' : 'Servidor → Cliente',
              Icons.arrow_forward,
              Colors.green,
            ),

            // Flags TCP
            const SizedBox(height: 8),
            const Text(
              'Flags TCP:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 2,
              runSpacing: 8,
              children: flags.map((flag) => _buildFlagChip(flag)).toList(),
            ),

            const SizedBox(height: 16),
            const Text(
              'Campos del Encabezado:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),

            // Número de secuencia
            _buildDetailRow('SEQ Number', seqNumber.toString()),

            // Número de ACK
            _buildDetailRow('ACK Number', ackNumber.toString()),

            // Tamaño de ventana
            _buildDetailRow('Window Size', '$windowSize bytes'),

            // Longitud de datos (mostrar siempre que haya datos)
            if (dataLength > 0)
              _buildDetailRow('Data Length', '$dataLength bytes'),



            const SizedBox(height: 16),

            // Botón de cerrar
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Cerrar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderRow(String title, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Text(
            '$title: ',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlagChip(String flag) {
    final isActive = _isFlagActive(flag);
    return Chip(
      label: Text(
        flag,
        style: TextStyle(
          fontSize: 9.3,
          color: isActive ? Colors.white : Colors.grey,
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      backgroundColor: isActive ? Colors.green : Colors.grey[200],
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  List<String> _getTcpFlags() {
    return ['SYN', 'ACK', 'FIN', 'PSH', 'RST', 'URG'];
  }

  bool _isFlagActive(String flag) {
    switch (flag) {
      case 'SYN':
        return label == 'SYN' || label == 'SYN-ACK';
      case 'ACK':
        return isAck || label == 'SYN-ACK' || label == 'FIN-ACK' ||
            label == 'ACK' || label == 'ACK-HTTPGET';
      case 'FIN':
        return label == 'FIN' || label == 'FIN-ACK';
      case 'PSH':
        return pushFlag;
      default:
        return false;
    }
  }
}