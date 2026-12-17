import '../models/doc_format.dart';
import '../models/drive_source.dart';
import '../models/excel_models.dart';
import '../models/fily_document.dart';
import '../models/pdf_models.dart';
import '../models/ppt_models.dart';
import '../models/word_models.dart';
import '../models/workspace_models.dart';

/// Seed data, ported 1:1 from
/// `Fily-web/src/data/initialDocuments.ts`.
abstract final class InitialDocuments {
  static const List<SavedSignature> signatures = [
    SavedSignature(
      id: 'sig-alexander',
      name: 'Alexander Wright',
      createdAt: 'Nov 15, 2026',
      style: SignatureStyle.typed,
      typedText: 'Alexander Wright',
    ),
  ];

  static const List<ConnectedDrive> drives = [
    ConnectedDrive(
      id: DriveSource.googleDrive,
      name: 'Google Drive',
      statusText: 'Sync active',
      connected: true,
    ),
    ConnectedDrive(
      id: DriveSource.onedrive,
      name: 'OneDrive',
      statusText: '42 docs',
      connected: true,
    ),
    ConnectedDrive(
      id: DriveSource.local,
      name: 'Device Storage',
      statusText: 'Local workspace',
      connected: true,
    ),
  ];

  static const List<FilyDocument> documents = [
    FilyDocument(
      id: 'doc-lease-pdf',
      name: 'Lease_Agreement_2026.pdf',
      format: DocFormat.pdf,
      sizeLabel: '3.2 MB',
      editedLabel: 'Edited 18 mins ago',
      metaExtra: '6 pages',
      pinned: true,
      drive: DriveSource.local,
      pdfData: PdfData(
        totalPages: 6,
        currentPage: 3,
        signed: true,
        needsCounterSign: true,
        pages: [
          PdfPageContent(
            pageNumber: 1,
            headerLeft: 'STANDARD LEASE CONTRACT',
            headerRight: 'SEC-2026-B8',
            sections: [
              PdfPageSection(
                heading: 'SECTION 1. PARTIES & PREMISES',
                body:
                    'This Residential & Commercial Studio Lease Agreement is entered into between Horizon Properties LLC ("Landlord") and Alexander Wright ("Tenant") for Suite 402, 180 Mercer Corridor.',
                highlightedPhrase: 'Suite 402, 180 Mercer Corridor',
              ),
              PdfPageSection(
                heading: 'SECTION 2. PERMITTED USE',
                body:
                    'The Premises shall be used solely for executive studio operations and client consultations during standard building hours.',
              ),
            ],
          ),
          PdfPageContent(
            pageNumber: 2,
            headerLeft: 'STANDARD LEASE CONTRACT',
            headerRight: 'SEC-2026-B8',
            sections: [
              PdfPageSection(
                heading: 'SECTION 3. UTILITIES & MAINTENANCE',
                body:
                    'Landlord shall provide structural maintenance, HVAC servicing, and high-speed fiber conduit access. Tenant maintains interior fixtures in clean operating condition.',
                highlightedPhrase: 'high-speed fiber conduit access',
              ),
            ],
          ),
          PdfPageContent(
            pageNumber: 3,
            headerLeft: 'STANDARD LEASE CONTRACT',
            headerRight: 'SEC-2026-B8',
            sections: [
              PdfPageSection(
                heading: 'SECTION 4. PAYMENT & SECURITY DEPOSIT',
                body:
                    'The Tenant agrees to pay the Landlord monthly rent in the amount of \$2,450.00 USD payable on or before the first calendar day of each month.',
                highlightedPhrase: '\$2,450.00 USD',
              ),
              PdfPageSection(
                heading: 'SECTION 5. TERM AND RENEWAL OPTION',
                body:
                    'This Agreement shall commence on December 1, 2026, and continue for a period of twelve (12) consecutive months. Either party may terminate with 14 days written notice. Notice period amended to sixty (60) days per tenant addendum.',
                strikethroughPhrase:
                    'Either party may terminate with 14 days written notice.',
                replacementPhrase:
                    'Notice period amended to sixty (60) days per tenant addendum.',
              ),
            ],
          ),
          PdfPageContent(
            pageNumber: 4,
            headerLeft: 'STANDARD LEASE CONTRACT',
            headerRight: 'SEC-2026-B8',
            sections: [
              PdfPageSection(
                heading: 'SECTION 6. INSURANCE & INDEMNITY',
                body:
                    'Tenant agrees to maintain commercial general liability coverage with a minimum limit of \$1,000,000 per occurrence throughout the lease duration.',
              ),
            ],
          ),
          PdfPageContent(
            pageNumber: 5,
            headerLeft: 'STANDARD LEASE CONTRACT',
            headerRight: 'SEC-2026-B8',
            sections: [
              PdfPageSection(
                heading: 'SECTION 7. ALTERATIONS & SIGNAGE',
                body:
                    'No structural alterations shall be made without prior written approval from Landlord. Standard suite directory signage is included at no extra cost.',
              ),
            ],
          ),
          PdfPageContent(
            pageNumber: 6,
            headerLeft: 'STANDARD LEASE CONTRACT',
            headerRight: 'SEC-2026-B8',
            sections: [
              PdfPageSection(
                heading: 'SECTION 8. EXECUTION & BINDING EFFECT',
                body:
                    'Electronic signatures executed through Fily carry full legal force equivalent to original ink signatures under applicable e-sign statutes.',
              ),
            ],
          ),
        ],
        notes: [
          PdfAnnotationNote(
            id: 'note-1',
            page: 3,
            author: 'Sarah M.',
            timestamp: '10 mins ago',
            text:
                'Confirm if utilities are included in the \$2,450 figure or billed separately.',
            color: NoteColor.amber,
          ),
        ],
        signatures: [
          PdfSignaturePlacement(
            id: 'placed-sig-1',
            signerName: 'Alexander Wright',
            role: 'TENANT SIGNATURE & VERIFICATION',
            signedAt: '2026-11-15',
            valid: true,
            page: 3,
          ),
        ],
      ),
    ),
    FilyDocument(
      id: 'doc-nda-pdf',
      name: 'Client_NDA_v2.pdf',
      format: DocFormat.pdf,
      sizeLabel: '1.1 MB',
      editedLabel: 'Edited 1 hr ago',
      metaExtra: '3 pages',
      pinned: true,
      drive: DriveSource.googleDrive,
      priorityAction: PriorityAction(
        title: 'Sign Document',
        subtitle: 'Client_NDA_v2.pdf',
        ctaLabel: 'Add e-sign',
      ),
      pdfData: PdfData(
        totalPages: 3,
        currentPage: 1,
        signed: false,
        needsCounterSign: true,
        pages: [
          PdfPageContent(
            pageNumber: 1,
            headerLeft: 'MUTUAL NON-DISCLOSURE AGREEMENT',
            headerRight: 'NDA-2026-V2',
            sections: [
              PdfPageSection(
                heading: 'SECTION 1. CONFIDENTIAL INFORMATION',
                body:
                    'Each party agrees to protect proprietary product roadmaps, financial models, and customer lists disclosed during partnership evaluation for a term of three (3) years.',
                highlightedPhrase: 'term of three (3) years',
              ),
              PdfPageSection(
                heading: 'SECTION 2. EXCLUSIONS',
                body:
                    'Confidential obligations do not apply to information that becomes publicly available without breach of this Agreement.',
              ),
            ],
          ),
          PdfPageContent(
            pageNumber: 2,
            headerLeft: 'MUTUAL NON-DISCLOSURE AGREEMENT',
            headerRight: 'NDA-2026-V2',
            sections: [
              PdfPageSection(
                heading: 'SECTION 3. RETURN OF MATERIALS',
                body:
                    'Upon written request, receiving party will return or certify destruction of all confidential digital records within ten (10) business days.',
              ),
            ],
          ),
          PdfPageContent(
            pageNumber: 3,
            headerLeft: 'MUTUAL NON-DISCLOSURE AGREEMENT',
            headerRight: 'NDA-2026-V2',
            sections: [
              PdfPageSection(
                heading: 'SECTION 4. AUTHORIZED SIGNATURES',
                body:
                    'By signing below, both representatives affirm authority to bind their respective organizations.',
              ),
            ],
          ),
        ],
      ),
    ),
    FilyDocument(
      id: 'doc-prd-word',
      name: 'Product_Requirements_Fily_v1.docx',
      format: DocFormat.word,
      sizeLabel: '1.4 MB',
      editedLabel: 'Modified Today 9:15 AM',
      metaExtra: '8 sections',
      drive: DriveSource.googleDrive,
      wordData: WordData(
        title: 'Product Requirements: Fily Office Hub v1',
        subtitle: 'Owner: Alexander Wright · Target Release: Q4 2026',
        sections: [
          WordSection(
            id: 'sec-1',
            heading: '1. Executive Summary',
            body:
                'Fily unifies PDF markup and e-signatures, Word document review, Excel spreadsheet formulas, and presentation slide decks into one streamlined workspace without switching apps.',
          ),
          WordSection(
            id: 'sec-2',
            heading: '2. Core User Workflows',
            body:
                'Teams need single-tap access from search and format filters directly into annotation, cell updates, or speaker-ready presentation mode with automatic local and drive sync.',
          ),
          WordSection(
            id: 'sec-3',
            heading: '3. Security & Auditability',
            body:
                'Every placed e-signature records signer identity, verification date, and document state so legal and finance reviews remain consistent across devices.',
          ),
        ],
        comments: [
          WordComment(
            id: 'wc-1',
            author: 'Maya Lin',
            timestamp: 'Today 8:40 AM',
            text:
                'Let us prioritize formula recalculation and PDF stamp placement for the December milestone.',
            resolved: false,
          ),
        ],
      ),
    ),
    FilyDocument(
      id: 'doc-revenue-excel',
      name: 'Q3_Revenue_Forecast_Master.xlsx',
      format: DocFormat.excel,
      sizeLabel: '890 KB',
      editedLabel: 'Yesterday',
      metaExtra: 'Sheet 1 Active',
      pinned: true,
      drive: DriveSource.onedrive,
      excelData: ExcelData(
        activeSheet: 'Revenue Forecast',
        columns: ['Region', 'Q2 Actual', 'Q3 Target', 'Q3 Actual', 'Growth %'],
        rows: [
          ['North America', '142000', '165000', '178500', '=ROUND((D1-B1)/B1*100,1)'],
          ['Europe West', '98500', '115000', '124200', '=ROUND((D2-B2)/B2*100,1)'],
          ['Asia Pacific', '64000', '82000', '91400', '=ROUND((D3-B3)/B3*100,1)'],
          ['Latin America', '31200', '38000', '42800', '=ROUND((D4-B4)/B4*100,1)'],
          ['Total', '=SUM(B1:B4)', '=SUM(C1:C4)', '=SUM(D1:D4)', '=AVERAGE(E1:E4)'],
        ],
      ),
    ),
    FilyDocument(
      id: 'doc-expenses-excel',
      name: 'Q4_Expenses.xlsx',
      format: DocFormat.excel,
      sizeLabel: '420 KB',
      editedLabel: 'Edited 3 hrs ago',
      metaExtra: 'Budget Tracker',
      drive: DriveSource.local,
      priorityAction: PriorityAction(
        title: 'Edit Cells',
        subtitle: 'Q4_Expenses.xlsx',
        ctaLabel: 'Quick formula',
      ),
      excelData: ExcelData(
        activeSheet: 'Q4 Operating Budget',
        columns: ['Category', 'Oct', 'Nov', 'Dec', 'Q4 Total'],
        rows: [
          ['Cloud Infrastructure', '4200', '4450', '4800', '=SUM(B1:D1)'],
          ['Design & Research', '3100', '2900', '3400', '=SUM(B2:D2)'],
          ['Legal & Compliance', '1850', '2200', '1600', '=SUM(B3:D3)'],
          ['Team Travel', '2400', '3650', '1950', '=SUM(B4:D4)'],
          ['Total Spend', '=SUM(B1:B4)', '=SUM(C1:C4)', '=SUM(D1:D4)', '=SUM(E1:E4)'],
        ],
      ),
    ),
    FilyDocument(
      id: 'doc-pitch-ppt',
      name: 'Investor_Pitch_Deck_Nov2026.pptx',
      format: DocFormat.ppt,
      sizeLabel: '18.5 MB',
      editedLabel: '2 days ago',
      metaExtra: '24 slides',
      pinned: true,
      drive: DriveSource.googleDrive,
      pptData: PptData(
        themeName: 'Modern Pitch',
        aspectRatio: '16:9 HD',
        currentSlide: 4,
        slides: [
          PresentationSlide(
            id: 'slide-1',
            slideNumber: 1,
            kicker: 'FILY CORP · SERIES A',
            title: 'Unified Mobile & Desktop Document Intelligence',
            subtitle:
                'One workspace to sign PDFs, edit Word specs, run Excel formulas, and present slides.',
            footerLeft: 'Investor Overview · November 2026',
            footerRight: 'Confidential',
            speakerNotes:
                'Open with the core problem: knowledge workers switch across 4 separate apps to sign a contract, tweak a budget sheet, and review a deck.',
            themeVariant: SlideThemeVariant.indigo,
          ),
          PresentationSlide(
            id: 'slide-2',
            slideNumber: 2,
            kicker: 'FILY CORP · SERIES A',
            title: 'Problem: Fragmented Office Workflows',
            bullets: [
              '74% of mobile document reviews stall because signing requires desktop export.',
              'Spreadsheets lose formula fidelity in read-only mobile viewers.',
              'Teams waste 4.2 hours weekly hunting files across local storage, Drive, and OneDrive.',
            ],
            footerLeft: 'Source: Workplace Productivity Study 2026',
            footerRight: 'Confidential',
            speakerNotes:
                'Emphasize friction in mobile-to-desktop handoff and how Fily eliminates app switching.',
            themeVariant: SlideThemeVariant.slate,
          ),
          PresentationSlide(
            id: 'slide-3',
            slideNumber: 3,
            kicker: 'FILY CORP · SERIES A',
            title: 'The Fily Unified Workspace Solution',
            bullets: [
              'Instant PDF markup, sticky notes, stamps, and verified e-signatures.',
              'Live Excel formula evaluation with interactive chart previews.',
              'Offline-ready local workspace with Google Drive and OneDrive indexing.',
            ],
            footerLeft: 'Product Architecture Overview',
            footerRight: 'Confidential',
            speakerNotes:
                'Walk through the four document pillars—PDF, Word, Excel, and Presentations—sharing one consistent keyboard and touch UI.',
            themeVariant: SlideThemeVariant.crimson,
          ),
          PresentationSlide(
            id: 'slide-4',
            slideNumber: 4,
            kicker: 'FILY CORP · SERIES A',
            title: '142% MoM Document Processing Acceleration',
            metrics: [
              SlideMetric(
                label: 'Active Users',
                value: '850K+',
                delta: '+34% vs Q2',
              ),
              SlideMetric(
                label: 'Docs Signed / Mo',
                value: '2.4M',
                delta: '+68% growth',
              ),
              SlideMetric(
                label: 'Sync Reliability',
                value: '99.9%',
                delta: 'Sub-second save',
                accent: true,
              ),
            ],
            footerLeft: 'Source: Internal Product Analytics',
            footerRight: 'Confidential',
            speakerNotes:
                'Highlight to investors that user retention increased after shipping instant PDF signing and Excel quick formula edit. Emphasize reliable workspace syncing and row-level security.',
            themeVariant: SlideThemeVariant.indigo,
          ),
          PresentationSlide(
            id: 'slide-5',
            slideNumber: 5,
            kicker: 'FILY CORP · SERIES A',
            title: 'Business Model & Enterprise Tiers',
            metrics: [
              SlideMetric(
                label: 'Pro Seat',
                value: '\$14/mo',
                delta: 'Unlimited e-signs',
              ),
              SlideMetric(
                label: 'Team Workspace',
                value: '\$29/mo',
                delta: 'Shared drives + audit',
              ),
              SlideMetric(
                label: 'Net Retention',
                value: '128%',
                delta: 'Annual cohort',
                accent: true,
              ),
            ],
            footerLeft: 'Commercial Pricing Model',
            footerRight: 'Confidential',
            speakerNotes:
                'Explain how self-serve Pro seats convert into Team workspaces once 3+ collaborators co-sign contracts.',
            themeVariant: SlideThemeVariant.emerald,
          ),
          PresentationSlide(
            id: 'slide-6',
            slideNumber: 6,
            kicker: 'FILY CORP · SERIES A',
            title: '2027 Roadmap & Smart Workflows',
            bullets: [
              'Q1 2027: Automated clause redlining and multi-party signing order.',
              'Q2 2027: Cross-sheet Excel pivot summaries and live co-presenting.',
              'Q3 2027: Enterprise compliance vault and custom SSO policies.',
            ],
            footerLeft: 'Product Roadmap · 2027',
            footerRight: 'Confidential',
            speakerNotes:
                'Close on expansion milestones and invite Q&A from the investment committee.',
            themeVariant: SlideThemeVariant.slate,
          ),
        ],
      ),
    ),
    FilyDocument(
      id: 'doc-handbook-word',
      name: 'Employee_Onboarding_Playbook.docx',
      format: DocFormat.word,
      sizeLabel: '960 KB',
      editedLabel: '3 days ago',
      metaExtra: '5 sections',
      drive: DriveSource.onedrive,
      wordData: WordData(
        title: 'Employee Onboarding Playbook',
        subtitle: 'People Operations · Updated Nov 2026',
        sections: [
          WordSection(
            id: 'hb-1',
            heading: 'Week 1 Checklist',
            body:
                'Complete security orientation, sign the mutual confidentiality addendum in Fily PDF Editor, and verify access to shared team folders.',
          ),
          WordSection(
            id: 'hb-2',
            heading: 'Tools & Document Standards',
            body:
                'All external proposals are exported to PDF prior to client distribution. Financial models remain in master Excel workbooks with explicit formula cells.',
          ),
        ],
      ),
    ),
  ];
}
