import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/doc/document_mutations.dart';
import '../../core/doc/document_text.dart';
import '../../core/doc/word_io.dart';
import '../../core/models/fily_document.dart';
import '../../core/models/word_models.dart';
import '../../core/storage/workspace_store.dart';

part 'word_editor_state.dart';

/// Word editor state machine: immutable [WordData] updates persisted to the
/// shared [WorkspaceStore] document. All section mutations flow through
/// `document_mutations.dart` / `fileConverter` ports in `core/doc`.
class WordEditorCubit extends Cubit<WordEditorState> {
  WordEditorCubit({
    required this.workspace,
    required this.docId,
  }) : super(const WordEditorState()) {
    _load();
  }

  final WorkspaceStore workspace;
  final String docId;
  int _idCounter = 0;

  FilyDocument? get _findDoc {
    for (final d in workspace.documents) {
      if (d.id == docId) return d;
    }
    return null;
  }

  WordData? get wordData => state.wordData;

  void _load() {
    final d = _findDoc;
    final data = d?.wordData;
    if (d == null || data == null) return;
    final normalized = _normalized(data);
    emit(WordEditorState(wordData: normalized, docName: d.name));
  }

  WordData _normalized(WordData data) {
    final sections = data.sections.isEmpty
        ? [
            WordSection(
              id: _newId('sec'),
              heading: data.title.isNotEmpty ? data.title : 'Section 1',
              body: '',
            ),
          ]
        : List<WordSection>.from(data.sections);
    final next = data.copyWith(
      sections: sections,
      sourceFormat: data.sourceFormat ?? WordSourceFormat.docx,
    );
    return next.copyWith(wordCount: countWordDataWords(next));
  }

  String _newId(String prefix) {
    _idCounter += 1;
    return '$prefix-${DateTime.now().millisecondsSinceEpoch}-$_idCounter';
  }

  void _save(WordData data) {
    final d = _findDoc;
    final next = data.copyWith(wordCount: countWordDataWords(data));
    emit(WordEditorState(wordData: next, docName: state.docName));
    if (d == null) return;
    workspace.updateDocument(d.copyWith(wordData: next));
  }

  WordData? _update(WordData Function(WordData data) change) {
    final data = state.wordData;
    if (data == null) return null;
    final next = change(data);
    _save(next);
    return next;
  }

  /* --------------------------- Document meta --------------------------- */

  void setTitle(String title) => _update((d) => d.copyWith(title: title));

  void setSubtitle(String subtitle) =>
      _update((d) => d.copyWith(subtitle: subtitle));

  void setFooter(String? footer) =>
      _update((d) => d.copyWith(footerText: footer));

  void setFontSize(WordFontSize size) =>
      _update((d) => d.copyWith(fontSize: size));

  void setFontFamily(WordFontFamily family) =>
      _update((d) => d.copyWith(fontFamily: family));

  void setTextAlign(WordTextAlign align) =>
      _update((d) => d.copyWith(textAlign: align));

  /* ----------------------------- Sections ----------------------------- */

  void updateSectionHeading(String sectionId, String heading) =>
      _update((d) => d.copyWith(sections: [
            for (final s in d.sections)
              s.id == sectionId ? s.copyWith(heading: heading) : s,
          ]));

  void updateSectionBody(String sectionId, String body) =>
      _update((d) => d.copyWith(sections: [
            for (final s in d.sections)
              s.id == sectionId ? s.copyWith(body: body) : s,
          ]));

  /// Appends a new blank section after the last one.
  void addSection({String heading = '', String body = ''}) {
    _update((d) {
      final sections = List<WordSection>.from(d.sections)
        ..add(WordSection(
          id: _newId('sec'),
          heading: heading.isEmpty ? 'Section ${d.sections.length + 1}' : heading,
          body: body,
        ));
      return d.copyWith(sections: sections);
    });
  }

  void moveSection(String sectionId, int direction) {
    _update((d) => d.copyWith(
          sections: moveWordSection(d.sections, sectionId, direction),
        ));
  }

  void duplicateSection(String sectionId) {
    _update((d) {
      final next = duplicateWordSection(
        d.sections,
        sectionId,
        _newId('sec'),
        '(Copy)',
      );
      // Re-home duplicated image attachments onto the cloned section.
      final idx = d.sections.indexWhere((s) => s.id == sectionId);
      final clone = next.length > idx + 1 && idx >= 0 ? next[idx + 1] : null;
      final images = d.images;
      if (clone == null || images == null || images.isEmpty) {
        return d.copyWith(sections: next);
      }
      final clones = [
        for (final img in images)
          if (img.sectionId == sectionId)
            img.copyWith(id: _newId('img'), sectionId: clone.id),
      ];
      return d.copyWith(
        sections: next,
        images: clones.isEmpty ? images : [...images, ...clones],
      );
    });
  }

  void deleteSection(String sectionId) {
    final data = state.wordData;
    if (data == null || data.sections.length <= 1) return;
    _update((d) {
      final sections =
          d.sections.where((s) => s.id != sectionId).toList(growable: false);
      final images = d.images
          ?.where((img) => img.sectionId != sectionId)
          .toList(growable: false);
      return d.copyWith(
        sections: sections,
        images: images == null ? null : (images.isEmpty ? null : images),
      );
    });
  }

  void applyTransform(String sectionId, WordTextTransform mode) {
    _update((d) => d.copyWith(sections: [
          for (final s in d.sections)
            s.id == sectionId
                ? s.copyWith(body: transformWordText(s.body, mode))
                : s,
        ]));
  }

  void applyTransformToAll(WordTextTransform mode) {
    _update((d) => d.copyWith(
          title: transformWordText(d.title, mode),
          sections: [
            for (final s in d.sections)
              s.copyWith(body: transformWordText(s.body, mode)),
          ],
        ));
  }

  /* ------------------------------ Images ------------------------------ */

  void addImage(String sectionId, String dataUrl, {String? caption}) {
    _update((d) {
      final images = List<WordImageAttachment>.from(d.images ?? const [])
        ..add(WordImageAttachment(
          id: _newId('img'),
          sectionId: sectionId,
          dataUrl: dataUrl,
          caption: caption ?? '',
          widthPct: 80,
        ));
      return d.copyWith(images: images);
    });
  }

  void updateImageCaption(String imageId, String caption) {
    _update((d) {
      final images = d.images;
      if (images == null) return d;
      return d.copyWith(
        images: [
          for (final img in images)
            img.id == imageId ? img.copyWith(caption: caption) : img,
        ],
      );
    });
  }

  void updateImageWidth(String imageId, double widthPct) {
    _update((d) {
      final images = d.images;
      if (images == null) return d;
      return d.copyWith(
        images: [
          for (final img in images)
            img.id == imageId
                ? img.copyWith(widthPct: widthPct.clamp(20, 100))
                : img,
        ],
      );
    });
  }

  void removeImage(String imageId) {
    _update((d) {
      final images = d.images;
      if (images == null) return d;
      final remaining =
          images.where((img) => img.id != imageId).toList(growable: false);
      return d.copyWith(images: remaining.isEmpty ? null : remaining);
    });
  }

  /* ----------------------------- Comments ----------------------------- */

  void addComment(String text, {String author = 'Guest'}) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _update((d) {
      final comments = List<WordComment>.from(d.comments)
        ..add(WordComment(
          id: _newId('cmt'),
          author: author,
          timestamp: DateTime.now().toIso8601String(),
          text: trimmed,
          resolved: false,
        ));
      return d.copyWith(comments: comments);
    });
  }

  void toggleComment(String commentId) {
    _update((d) => d.copyWith(
          comments: [
            for (final c in d.comments)
              c.id == commentId ? c.copyWith(resolved: !c.resolved) : c,
          ],
        ));
  }

  void deleteComment(String commentId) {
    _update((d) => d.copyWith(
          comments:
              d.comments.where((c) => c.id != commentId).toList(growable: false),
        ));
  }

  /* -------------------------- Find / Replace -------------------------- */

  int countMatches(String query, {bool caseSensitive = false}) {
    final data = state.wordData;
    if (data == null || query.isEmpty) return 0;
    return countWordMatches(data, query, caseSensitive: caseSensitive);
  }

  /// Replaces all case-insensitive occurrences across title, subtitle, footer
  /// and every section heading/body. Returns the number of replacements.
  int replaceAll(String query, String replacement,
      {bool caseSensitive = false}) {
    final data = state.wordData;
    if (data == null || query.isEmpty) return 0;
    final result = replaceInWordData(
      data,
      query,
      replacement,
      caseSensitive: caseSensitive,
    );
    if (result.count > 0) _save(result.data);
    return result.count;
  }

  /* ------------------------- Import / Export -------------------------- */

  void importFile(String fileName, List<int> bytes) {
    final imported = WordIo.importBytes(fileName, bytes);
    _save(_normalized(imported));
  }

  List<int> exportBytes(String ext) {
    final data = state.wordData;
    if (data == null) return const [];
    return WordIo.exportBytes(data, ext);
  }

  int get wordCount =>
      state.wordData == null ? 0 : countWordDataWords(state.wordData!);
}
