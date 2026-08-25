// ignore_for_file: dangling_library_doc_comments

/// Shared utilities for formatting playback durations.
library;

/// Formats a [Duration] as a mm:ss string.
///
/// Examples:
///   Duration(seconds: 65) -> '01:05'
///   Duration.zero         -> '00:00'
String formatDuration(Duration d) {
  final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}