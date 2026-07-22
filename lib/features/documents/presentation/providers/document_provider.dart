import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/document_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

final documentProvider =
    StateNotifierProvider<DocumentNotifier, List<DocumentModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  return DocumentNotifier(user?.id ?? 'emp_003');
});
