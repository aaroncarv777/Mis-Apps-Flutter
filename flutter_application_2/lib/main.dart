import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: DownloadDemo()));

enum DownloadStatus { notDownloaded, downloading, downloaded }

class DownloadDemo extends StatefulWidget {
  const DownloadDemo({super.key});

  @override
  State<DownloadDemo> createState() => _DownloadDemoState();
}

class _DownloadDemoState extends State<DownloadDemo> {
  DownloadStatus _status = DownloadStatus.notDownloaded;
  double _progress = 0.0;
  bool _isDownloading = false;

  Future<void> _startDownload() async {
    _isDownloading = true;
    setState(() {
      _status = DownloadStatus.downloading;
      _progress = 0.0;
    });

    for (final stop in [0.0, 0.25, 0.5, 0.75, 1.0]) {
      await Future.delayed(const Duration(seconds: 1));
      if (!_isDownloading) return;
      setState(() => _progress = stop);
    }

    setState(() {
      _status = DownloadStatus.downloaded;
      _isDownloading = false;
    });
  }

  void _stopDownload() {
    setState(() {
      _isDownloading = false;
      _status = DownloadStatus.notDownloaded;
      _progress = 0.0;
    });
  }

  void _openDownload() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening App')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Download Button Demo')),
      body: Center(
        child: ListTile(
          leading: const Icon(Icons.apps, size: 40, color: Colors.blue),
          title: const Text('My App'),
          subtitle: const Text('Lorem ipsum dolor'),
          trailing: SizedBox(
            width: 80,
            child: DownloadButton(
              status: _status,
              progress: _progress,
              onDownload: _startDownload,
              onCancel: _stopDownload,
              onOpen: _openDownload,
            ),
          ),
        ),
      ),
    );
  }
}

class DownloadButton extends StatelessWidget {
  const DownloadButton({
    super.key,
    required this.status,
    required this.progress,
    required this.onDownload,
    required this.onCancel,
    required this.onOpen,
  });

  final DownloadStatus status;
  final double progress;
  final VoidCallback onDownload;
  final VoidCallback onCancel;
  final VoidCallback onOpen;

  bool get _isDownloading => status == DownloadStatus.downloading;
  bool get _isDownloaded => status == DownloadStatus.downloaded;

  void _onPressed() {
    switch (status) {
      case DownloadStatus.notDownloaded:
        onDownload();
      case DownloadStatus.downloading:
        onCancel();
      case DownloadStatus.downloaded:
        onOpen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onPressed,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Botón con forma que cambia según el estado
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            width: double.infinity,
            decoration: ShapeDecoration(
              shape: _isDownloading ? const CircleBorder() : const StadiumBorder(),
              color: _isDownloading ? Colors.transparent : Colors.grey.shade200,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 500),
                opacity: _isDownloading ? 0.0 : 1.0,
                child: Text(
                  _isDownloaded ? 'OPEN' : 'GET',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          // Indicador de progreso visible solo al descargar
          if (_isDownloading)
            AspectRatio(
              aspectRatio: 1,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 2,
                color: Colors.blue,
                backgroundColor: Colors.grey.shade300,
              ),
            ),
          if (_isDownloading)
            const Icon(Icons.stop, size: 14, color: Colors.blue),
        ],
      ),
    );
  }
}