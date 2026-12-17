$dir = 'D:\flutter_projects\fily\lib\core\models'
$enc = [System.Text.UTF8Encoding]::new($false)
Get-ChildItem $dir -Filter '*.dart' |
  Where-Object { $_.Name -notlike '*.freezed.dart' -and $_.Name -notlike '*.g.dart' } |
  ForEach-Object {
    $c = [System.IO.File]::ReadAllText($_.FullName, [System.Text.Encoding]::UTF8)
    $orig = $c
    # 1. Fix broken redirect targets:  = NAME;  ->  = _NAME;
    $c = $c -replace '(?m)^\s*\}) = (ExcelSheet|ExcelData|WordComment|WordSection|WordImageAttachment|WordData|PdfPoint|PdfAnnotationNote|PdfStroke|PdfTextBox|PdfStamp|PdfShapeOverlay|PdfImageOverlay|PdfLinkAnnotation|PdfSignaturePlacement|PdfPhraseHighlight|PdfPageSection|PdfTextItem|PdfRedactionBox|PdfPageContent|PdfSecurityReport|PdfData|SlideMetric|SlideOverlayElement|PresentationSlide|InkStroke|PptData|SessionActivityEntry|SavedSignature|FilyUser|ConnectedDrive|PriorityAction|FilyDocument);\s*$', {
      param($m)
      $name = $m.Groups[1].Value
      "  }) = _$name;"
    }
    # 2. Ensure the freezed top-level class is abstract
    $c = $c -replace '(?m)^class (ExcelSheet|ExcelData|WordComment|WordSection|WordImageAttachment|WordData|PdfPoint|PdfAnnotationNote|PdfStroke|PdfTextBox|PdfStamp|PdfShapeOverlay|PdfImageOverlay|PdfLinkAnnotation|PdfSignaturePlacement|PdfPhraseHighlight|PdfPageSection|PdfTextItem|PdfRedactionBox|PdfPageContent|PdfSecurityReport|PdfData|SlideMetric|SlideOverlayElement|PresentationSlide|InkStroke|PptData|SessionActivityEntry|SavedSignature|FilyUser|ConnectedDrive|PriorityAction|FilyDocument) with', 'abstract class $1 with'
    # 3. Repair mojibake em-dash (written by earlier ANSI-mode read)
    $c = $c -replace [regex]::Escape([char]0xE2 + [string][char]0x20AC + [char]0x201C), [char]0x2014
    if ($c -ne $orig) {
      [System.IO.File]::WriteAllText($_.FullName, $c, $enc)
      Write-Host "fixed $($_.Name)"
    }
  }
