import 'package:flutter/material.dart';
import '../services/upload_manager_service.dart';

/// Media Upload Progress Widget (Loop 19)
/// Renders visual progress bar, transfer rate, ETA, pause/resume, and status.
class MediaUploadProgressWidget extends StatelessWidget {
  const MediaUploadProgressWidget({
    required this.fileName,
    required this.progress,
    required this.onPause,
    required this.onResume,
    required this.onCancel,
    super.key,
  });

  final String fileName;
  final UploadProgress progress;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onCancel;

  String _formatBytes(int bytes) {
    if (bytes >= 1073741824) {
      return '${(bytes / 1073741824).toStringAsFixed(2)} GB';
    } else if (bytes >= 1048576) {
      return '${(bytes / 1048576).toStringAsFixed(1)} MB';
    } else if (bytes >= 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} KB';
    } else {
      return '$bytes B';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = (progress.progressPercentage * 100).toStringAsFixed(1);
    final transferred = '${_formatBytes(progress.sentBytes)} / ${_formatBytes(progress.totalBytes)}';

    return Card(
      elevation: 2,
      margin: const EdgeInsets.all(12.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.cloud_upload_rounded, color: Colors.blueAccent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fileName,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        transferred,
                        style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Text(
                  '$pct%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: progress.status == UploadStatus.completed ? Colors.green : Colors.blueAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress.progressPercentage,
              backgroundColor: Colors.grey[200],
              color: progress.status == UploadStatus.paused
                  ? Colors.orange
                  : progress.status == UploadStatus.completed
                      ? Colors.green
                      : Colors.blueAccent,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (progress.status == UploadStatus.uploading)
                  Text(
                    'Speed: ${(progress.speedKbps / 1024).toStringAsFixed(1)} MB/s • ETA: ${progress.etaSeconds}s',
                    style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                  )
                else if (progress.status == UploadStatus.paused)
                  const Text('Upload Paused', style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold))
                else if (progress.status == UploadStatus.completed)
                  const Text('Upload Completed & Verified!', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold))
                else
                  const SizedBox.shrink(),
                Row(
                  children: [
                    if (progress.status == UploadStatus.uploading)
                      IconButton(
                        icon: const Icon(Icons.pause_circle_outline_rounded, color: Colors.orange),
                        onPressed: onPause,
                        tooltip: 'Pause Upload',
                      )
                    else if (progress.status == UploadStatus.paused)
                      IconButton(
                        icon: const Icon(Icons.play_circle_outline_rounded, color: Colors.green),
                        onPressed: onResume,
                        tooltip: 'Resume Upload',
                      ),
                    if (progress.status != UploadStatus.completed)
                      IconButton(
                        icon: const Icon(Icons.cancel_outlined, color: Colors.redAccent),
                        onPressed: onCancel,
                        tooltip: 'Cancel Upload',
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
