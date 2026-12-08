
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

class PreviewDokumenScreen extends StatefulWidget {
  final String title;
  final Uint8List bytes;
  final String contentType;

  const PreviewDokumenScreen({
    super.key,
    required this.title,
    required this.bytes,
    required this.contentType,
  });

  @override
  State<PreviewDokumenScreen> createState() =>
      _PreviewDokumenScreenState();
}

class _PreviewDokumenScreenState
    extends State<PreviewDokumenScreen> {
  PdfControllerPinch? _pdfController;

  // Mencari urutan signature di dalam data file.
  int _findSequence(Uint8List source, List<int> pattern) {
    if (pattern.isEmpty || source.length < pattern.length) {
      return -1;
    }

    for (int i = 0; i <= source.length - pattern.length; i++) {
      bool found = true;

      for (int j = 0; j < pattern.length; j++) {
        if (source[i + j] != pattern[j]) {
          found = false;
          break;
        }
      }

      if (found) {
        return i;
      }
    }

    return -1;
  }

  // Mendeteksi format file berdasarkan signature aslinya.
  String get _formatFile {
    final bytes = widget.bytes;

    if (_findSequence(bytes, [
      0x25, 0x50, 0x44, 0x46, 0x2D,
    ]) >= 0) {
      return 'pdf';
    }

    if (_findSequence(bytes, [
      0xFF, 0xD8, 0xFF,
    ]) >= 0) {
      return 'jpg';
    }

    if (_findSequence(bytes, [
      0x89, 0x50, 0x4E, 0x47,
      0x0D, 0x0A, 0x1A, 0x0A,
    ]) >= 0) {
      return 'png';
    }

    return 'unknown';
  }

  // Mengambil data mulai dari signature asli file.
  Uint8List get _normalizedBytes {
    final bytes = widget.bytes;
    int startIndex = -1;

    if (_formatFile == 'pdf') {
      startIndex = _findSequence(bytes, [
        0x25, 0x50, 0x44, 0x46, 0x2D,
      ]);
    } else if (_formatFile == 'jpg') {
      startIndex = _findSequence(bytes, [
        0xFF, 0xD8, 0xFF,
      ]);
    } else if (_formatFile == 'png') {
      startIndex = _findSequence(bytes, [
        0x89, 0x50, 0x4E, 0x47,
        0x0D, 0x0A, 0x1A, 0x0A,
      ]);
    }

    if (startIndex < 0) {
      return bytes;
    }

    return Uint8List.fromList(
      bytes.sublist(startIndex),
    );
  }

  bool get _isPdf => _formatFile == 'pdf';

  bool get _isImage =>
      _formatFile == 'jpg' || _formatFile == 'png';

  @override
  void initState() {
    super.initState();

    if (_isPdf) {
      _pdfController = PdfControllerPinch(
        document: PdfDocument.openData(_normalizedBytes),
      );
    }
  }

  @override
  void dispose() {
    _pdfController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF8B5E3C),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _buildPreview(),
    );
  }

  Widget _buildPreview() {
    if (widget.bytes.isEmpty) {
      return _buildError('File dokumen kosong.');
    }

    if (_isPdf) {
      return _buildPdfPreview();
    }

    if (_isImage) {
      return _buildImagePreview();
    }

    return _buildError(
      'Format dokumen tidak dikenali.\n\n'
      'Content-Type: ${widget.contentType}\n'
      'Ukuran file: ${widget.bytes.length} bytes',
    );
  }

  Widget _buildPdfPreview() {
    if (_pdfController == null) {
      return _buildError('PDF tidak dapat dibuka.');
    }

    return Container(
      color: const Color(0xFFE8E8E8),
      child: PdfViewPinch(
        controller: _pdfController!,
        builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
          options: const DefaultBuilderOptions(),
          documentLoaderBuilder: (_) => const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF8B5E3C),
            ),
          ),
          pageLoaderBuilder: (_) => const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF8B5E3C),
            ),
          ),
          errorBuilder: (_, error) {
            debugPrint('ERROR PDF: $error');

            return _buildError(
              'Gagal menampilkan PDF:\n$error',
            );
          },
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    final imageBytes = _normalizedBytes;

    return Container(
      width: double.infinity,
      height: double.infinity,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(12),
      child: InteractiveViewer(
        minScale: 0.5,
        maxScale: 5,
        child: Image.memory(
          imageBytes,
          fit: BoxFit.contain,
          gaplessPlayback: true,
          errorBuilder: (context, error, stackTrace) {
            debugPrint('ERROR DECODE GAMBAR: $error');

            return _buildError(
              'Gagal membaca gambar.\n$error\n\n'
              'Format: ${_formatFile.toUpperCase()}\n'
              'Ukuran: ${imageBytes.length} bytes',
            );
          },
        ),
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.insert_drive_file_outlined,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Kembali'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B5E3C),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
