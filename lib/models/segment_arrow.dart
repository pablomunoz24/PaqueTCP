class SegmentArrow {
  final String direction;
  final int segmentNumber;
  final bool isAck;
  final String? label;
  final int seqNumber;
  final int ackNumber;
  final int windowSize;
  final int dataLength;
  final bool pushFlag;
  final String stage;

  SegmentArrow({
    required this.direction,
    required this.segmentNumber,
    required this.isAck,
    this.label,
    required this.seqNumber,
    required this.ackNumber,
    required this.windowSize,
    required this.dataLength,
    this.pushFlag = false,
    required this.stage,
  });
}