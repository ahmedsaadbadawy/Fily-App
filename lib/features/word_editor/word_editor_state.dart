part of 'word_editor_cubit.dart';

/// Editor state: the current immutable [WordData] plus the document's name.
class WordEditorState extends Equatable {
  const WordEditorState({this.wordData, this.docName = ''});

  final WordData? wordData;
  final String docName;

  @override
  List<Object?> get props => [wordData, docName];

  WordEditorState copyWith({WordData? wordData, String? docName}) =>
      WordEditorState(
        wordData: wordData ?? this.wordData,
        docName: docName ?? this.docName,
      );
}
