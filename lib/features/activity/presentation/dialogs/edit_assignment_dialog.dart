import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/theme/responsive_layout.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/edit_assignment_form.dart';

/// Shows duty and note editor as a bottom sheet on mobile, or dialog on wide screens.
Future<bool?> showEditAssignmentModal({
  required BuildContext context,
  required FaaliyetPersonelAtamaTableData assignment,
  required String personnelName,
  required bool isAdmin,
}) {
  if (MediaQuery.sizeOf(context).width < AppBreakpoints.mobile) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => EditAssignmentForm(
        assignment: assignment,
        personnelName: personnelName,
        isAdmin: isAdmin,
        asSheet: true,
      ),
    );
  }
  return showDialog<bool>(
    context: context,
    builder: (_) => EditAssignmentDialog(
      assignment: assignment,
      personnelName: personnelName,
      isAdmin: isAdmin,
    ),
  );
}

/// Dialog to edit an individual personnel's duty and note.
class EditAssignmentDialog extends StatelessWidget {
  const EditAssignmentDialog({
    required this.assignment,
    required this.personnelName,
    required this.isAdmin,
    super.key,
  });

  final FaaliyetPersonelAtamaTableData assignment;
  final String personnelName;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) => EditAssignmentForm(
        assignment: assignment,
        personnelName: personnelName,
        isAdmin: isAdmin,
        asSheet: false,
      );
}
