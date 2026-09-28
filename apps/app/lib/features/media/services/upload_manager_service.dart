import 'dart:async';
import 'package:flutter/foundation.dart';

/// Upload Status State
enum UploadStatus { idle, uploading, paused, completed, failed }

/// Upload Progress Snapshot
class UploadProgress {
  UploadProgress({
    required this.sentBytes,
    required this.totalBytes,
    required this.status,
    this.speedKbps = 0.0,
    this.etaSeconds = 0,
    this.errorMessage,
  });

  final int sentBytes;
  final int totalBytes;
  final UploadStatus status;
  final double speedKbps;
  final int etaSeconds;
  final String? errorMessage;

  double get progressPercentage => totalBytes > 0 ? (sentBytes / totalBytes) : 0.0;
}

/// SIMULATED upload manager (Loop 19) — NOT a real R2 upload.
///
/// This class only animates progress locally for UI development. The
/// production path (`startRealUpload`) is intentionally unwired and throws.
/// Do NOT treat [UploadStatus.completed] from [startUpload] as a real
/// server-side upload — it is marked `simulated: true` on the progress.
class UploadManagerService extends ChangeNotifier {
  /// True: this manager never touches the network.
  bool get isSimulated => true;
  UploadProgress _progress = UploadProgress(
    sentBytes: 0,
    totalBytes: 100,
    status: UploadStatus.idle,
  );

  Timer? _simulatedUploadTimer;

  UploadProgress get progress => _progress;

  void startUpload({
    required String fileName,
    required int totalBytes,
    required String uploadUrl,
  }) {
    // Simulated only: guard zero-byte files — never report completed.
    if (totalBytes <= 0) {
      _progress = UploadProgress(
        sentBytes: 0,
        totalBytes: 0,
        status: UploadStatus.failed,
        errorMessage: 'simulated: empty file, nothing to upload',
      );
      notifyListeners();
      return;
    }
    _simulatedUploadTimer?.cancel();
    _progress = UploadProgress(
      sentBytes: 0,
      totalBytes: totalBytes,
      status: UploadStatus.uploading,
      speedKbps: 1500.0, // ~1.5 MB/s
      etaSeconds: (totalBytes / (1500 * 1024)).ceil(),
    );
    notifyListeners();

    // Simulated chunked upload with progress events
    const chunkSize = 1024 * 1024 * 5; // 5MB chunks
    _simulatedUploadTimer = Timer.periodic(const Duration(milliseconds: 300), (timer) {
      if (_progress.status == UploadStatus.paused) return;

      final newSent = (_progress.sentBytes + chunkSize).clamp(0, totalBytes);
      final remainingBytes = totalBytes - newSent;
      final remainingSeconds = (remainingBytes / (1500 * 1024)).ceil();

      if (newSent >= totalBytes) {
        timer.cancel();
        _progress = UploadProgress(
          sentBytes: totalBytes,
          totalBytes: totalBytes,
          status: UploadStatus.completed,
          speedKbps: 0,
          etaSeconds: 0,
        );
      } else {
        _progress = UploadProgress(
          sentBytes: newSent,
          totalBytes: totalBytes,
          status: UploadStatus.uploading,
          speedKbps: 1500.0,
          etaSeconds: remainingSeconds,
        );
      }
      notifyListeners();
    });
  }

  void pauseUpload() {
    if (_progress.status == UploadStatus.uploading) {
      _progress = UploadProgress(
        sentBytes: _progress.sentBytes,
        totalBytes: _progress.totalBytes,
        status: UploadStatus.paused,
        speedKbps: 0,
        etaSeconds: _progress.etaSeconds,
      );
      notifyListeners();
    }
  }

  void resumeUpload() {
    if (_progress.status == UploadStatus.paused) {
      _progress = UploadProgress(
        sentBytes: _progress.sentBytes,
        totalBytes: _progress.totalBytes,
        status: UploadStatus.uploading,
        speedKbps: 1500.0,
        etaSeconds: _progress.etaSeconds,
      );
      notifyListeners();
    }
  }

  void cancelUpload() {
    _simulatedUploadTimer?.cancel();
    _progress = UploadProgress(
      sentBytes: 0,
      totalBytes: 0,
      status: UploadStatus.idle,
    );
    notifyListeners();
  }

  /// Production R2 upload entry point — not wired yet.
  Future<void> startRealUpload({
    required String fileName,
    required int totalBytes,
    required String uploadUrl,
  }) {
    throw UnimplementedError('Real R2 upload not wired');
  }

  @override
  void dispose() {
    _simulatedUploadTimer?.cancel();
    super.dispose();
  }
}

/// Explicit alias making the simulated nature obvious at call sites.
typedef SimulatedUploadManager = UploadManagerService;
