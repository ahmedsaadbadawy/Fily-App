/// Document format (web `DocFormat`: 'pdf' | 'word' | 'excel' | 'ppt').
enum DocFormat {
  pdf,
  word,
  excel,
  ppt;

  /// Web `doc.pdf` / hub format badges use the short label.
  String get badge => switch (this) {
        DocFormat.pdf => 'PDF',
        DocFormat.word => 'Word',
        DocFormat.excel => 'Excel',
        DocFormat.ppt => 'PPT',
      };
}
