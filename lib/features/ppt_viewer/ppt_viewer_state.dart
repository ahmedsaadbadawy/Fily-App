part of 'ppt_viewer_cubit.dart';

/// Presentation state: immutable [PptData] plus the document name.
class PptViewerState extends Equatable {
  const PptViewerState({
    this.pptData,
    this.docName = '',
    this.currentSlide = 0,
  });

  final PptData? pptData;
  final String docName;
  final int currentSlide;

  @override
  List<Object?> get props => [pptData, docName, currentSlide];

  PptViewerState copyWith({
    PptData? pptData,
    String? docName,
    int? currentSlide,
  }) =>
      PptViewerState(
        pptData: pptData ?? this.pptData,
        docName: docName ?? this.docName,
        currentSlide: currentSlide ?? this.currentSlide,
      );
}
