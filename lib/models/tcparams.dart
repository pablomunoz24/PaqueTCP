class TcpParams {
  final int fileSize;
  final int windowSize;
  final int MssSize ;
  int? totalSegments;


  TcpParams({
    required this.fileSize,
    required this.windowSize,
    required this.MssSize,

  });

  int get cantidadFlechas => (fileSize / MssSize).ceil();
}
