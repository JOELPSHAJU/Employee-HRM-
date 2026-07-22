import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';

enum DocumentCategory {
  contract,
  payslip,
  id,
  certificate,
  review,
  offer,
  tax,
  other
}

class DocumentModel {
  final String id;
  final String name;
  final String employeeId;
  final DocumentCategory category;
  final String fileType;
  final double fileSizeMb;
  final DateTime uploadedAt;
  final String uploadedBy;
  final bool isPrivate;

  const DocumentModel({
    required this.id,
    required this.name,
    required this.employeeId,
    required this.category,
    required this.fileType,
    required this.fileSizeMb,
    required this.uploadedAt,
    required this.uploadedBy,
    this.isPrivate = false,
  });

  String get categoryLabel {
    switch (category) {
      case DocumentCategory.contract:
        return 'Employment Contract';
      case DocumentCategory.payslip:
        return 'Payslip';
      case DocumentCategory.id:
        return 'ID Documents';
      case DocumentCategory.certificate:
        return 'Certificates';
      case DocumentCategory.review:
        return 'Performance Review';
      case DocumentCategory.offer:
        return 'Offer Letter';
      case DocumentCategory.tax:
        return 'Tax Documents';
      case DocumentCategory.other:
        return 'Other';
    }
  }

  Color get categoryColor {
    switch (category) {
      case DocumentCategory.contract:
        return AppColors.primary;
      case DocumentCategory.payslip:
        return AppColors.success;
      case DocumentCategory.id:
        return AppColors.warning;
      case DocumentCategory.certificate:
        return AppColors.accent;
      case DocumentCategory.review:
        return AppColors.info;
      case DocumentCategory.offer:
        return AppColors.design;
      case DocumentCategory.tax:
        return AppColors.marketing;
      case DocumentCategory.other:
        return AppColors.textMuted;
    }
  }

  IconData get icon {
    switch (fileType.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf_rounded;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image_rounded;
      case 'doc':
      case 'docx':
        return Icons.description_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  String get fileSizeStr {
    if (fileSizeMb < 1) return '${(fileSizeMb * 1024).toStringAsFixed(0)} KB';
    return '${fileSizeMb.toStringAsFixed(1)} MB';
  }
}

final mockDocuments = [
  DocumentModel(
    id: 'doc_001',
    name: 'Employment_Contract_2022.pdf',
    employeeId: 'emp_003',
    category: DocumentCategory.contract,
    fileType: 'pdf',
    fileSizeMb: 2.4,
    uploadedAt: DateTime(2022, 6, 10),
    uploadedBy: 'Sarah Chen',
    isPrivate: true,
  ),
  DocumentModel(
    id: 'doc_002',
    name: 'Payslip_June_2024.pdf',
    employeeId: 'emp_003',
    category: DocumentCategory.payslip,
    fileType: 'pdf',
    fileSizeMb: 0.8,
    uploadedAt: DateTime(2024, 6, 30),
    uploadedBy: 'System',
  ),
  DocumentModel(
    id: 'doc_003',
    name: 'Payslip_May_2024.pdf',
    employeeId: 'emp_003',
    category: DocumentCategory.payslip,
    fileType: 'pdf',
    fileSizeMb: 0.8,
    uploadedAt: DateTime(2024, 5, 31),
    uploadedBy: 'System',
  ),
  DocumentModel(
    id: 'doc_004',
    name: 'Flutter_Certification.pdf',
    employeeId: 'emp_003',
    category: DocumentCategory.certificate,
    fileType: 'pdf',
    fileSizeMb: 1.2,
    uploadedAt: DateTime(2023, 3, 15),
    uploadedBy: 'Marcus Johnson',
  ),
  DocumentModel(
    id: 'doc_005',
    name: 'Passport_Copy.jpg',
    employeeId: 'emp_003',
    category: DocumentCategory.id,
    fileType: 'jpg',
    fileSizeMb: 3.1,
    uploadedAt: DateTime(2022, 6, 10),
    uploadedBy: 'Marcus Johnson',
    isPrivate: true,
  ),
  DocumentModel(
    id: 'doc_006',
    name: 'Performance_Review_Q2_2024.pdf',
    employeeId: 'emp_003',
    category: DocumentCategory.review,
    fileType: 'pdf',
    fileSizeMb: 1.8,
    uploadedAt: DateTime(2024, 7, 1),
    uploadedBy: 'James Wilson',
  ),
  DocumentModel(
    id: 'doc_007',
    name: 'Offer_Letter_2022.pdf',
    employeeId: 'emp_003',
    category: DocumentCategory.offer,
    fileType: 'pdf',
    fileSizeMb: 0.5,
    uploadedAt: DateTime(2022, 5, 20),
    uploadedBy: 'Sarah Chen',
    isPrivate: true,
  ),
];

class DocumentNotifier extends StateNotifier<List<DocumentModel>> {
  DocumentNotifier(String employeeId) : super([]) {
    _load(employeeId);
  }

  Future<void> _load(String employeeId) async {
    await Future.delayed(const Duration(milliseconds: 600));
    state = mockDocuments.where((d) => d.employeeId == employeeId).toList();
  }

  void addDocument(DocumentModel doc) {
    state = [...state, doc];
  }

  void removeDocument(String id) {
    state = state.where((d) => d.id != id).toList();
  }
}

