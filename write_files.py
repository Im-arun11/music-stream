import os

def w(path, content):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(content)
    print("OK:", path)

# duration_utils.dart
w(r"c:\Users\arun2\measure\lib\utils\duration_utils.dart", """\
/// Shared utilities for formatting playback durations.
String formatDuration(Duration d) {
  final minutes = d.inMinutes.remainder(60).toString().padLeft(2, "0");
  final seconds = d.inSeconds.remainder(60).toString().padLeft(2, "0");
  return "$" + "minutes:$" + "seconds";
}
""")
