import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/widgets/turkish_flag_watermark_background.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_header_banner.dart';
import 'package:personelapp2/features/activity/presentation/dialogs/bulk_import/bulk_import_stepper.dart';

class BulkImportDialogShell extends StatelessWidget {
  const BulkImportDialogShell({
    super.key,
    required this.isSaving,
    required this.currentStep,
    required this.isImageImport,
    required this.hasBlocks,
    required this.canProceedToSave,
    required this.onStepBack,
    required this.onOpenMemory,
    required this.onClose,
    required this.onStepTapped,
    required this.inputBuilder,
    required this.previewBuilder,
    required this.confirmBuilder,
  });

  final bool isSaving;
  final int currentStep;
  final bool isImageImport;
  final bool hasBlocks;
  final bool canProceedToSave;
  final VoidCallback onStepBack;
  final VoidCallback onOpenMemory;
  final VoidCallback onClose;
  final ValueChanged<int> onStepTapped;
  final Widget Function({
    required bool isMobile,
    required bool isKeyboardVisible,
  }) inputBuilder;
  final Widget Function({required bool isMobile}) previewBuilder;
  final Widget Function({required bool isMobile}) confirmBuilder;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isKeyboardVisible = mediaQuery.viewInsets.bottom > 0;

    return PopScope(
      canPop: !isSaving && currentStep == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !isSaving && currentStep > 0) {
          onStepBack();
        }
      },
      child: AbsorbPointer(
        absorbing: isSaving,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 600;
            final borderRadius = isMobile ? 0.0 : 20.0;
            return Dialog(
              insetPadding: isMobile
                  ? EdgeInsets.zero
                  : EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: isKeyboardVisible ? 8 : 32,
                    ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(borderRadius),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isMobile ? mediaQuery.size.width : 1180,
                    maxHeight: isMobile
                        ? mediaQuery.size.height
                        : mediaQuery.size.height * 0.9,
                  ),
                  child: SizedBox(
                    width: isMobile
                        ? mediaQuery.size.width
                        : constraints.maxWidth * 0.85,
                    height: isMobile ? mediaQuery.size.height : double.infinity,
                    child: SafeArea(
                      top: isMobile,
                      bottom: isMobile,
                      child: ColoredBox(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        child: TurkishFlagWatermarkBackground(
                          child: Column(
                            children: [
                              BulkImportHeaderBanner(
                                isKeyboardVisible: isKeyboardVisible,
                                isImageImport: isImageImport,
                                onOpenMemory: onOpenMemory,
                                onBack: isSaving
                                    ? null
                                    : () {
                                        if (currentStep == 0) {
                                          onClose();
                                        } else {
                                          onStepBack();
                                        }
                                      },
                                onClose: isSaving ? null : onClose,
                              ),
                              BulkImportStepper(
                                currentStep: currentStep,
                                hasBlocks: hasBlocks,
                                canProceedToSave: canProceedToSave,
                                onStepTapped: onStepTapped,
                              ),
                              Expanded(
                                child: isMobile
                                    ? _buildMobileBody(isKeyboardVisible)
                                    : _buildDesktopBody(isKeyboardVisible),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMobileBody(bool isKeyboardVisible) {
    return switch (currentStep) {
      0 => inputBuilder(isMobile: true, isKeyboardVisible: isKeyboardVisible),
      1 => previewBuilder(isMobile: true),
      _ => confirmBuilder(isMobile: true),
    };
  }

  Widget _buildDesktopBody(bool isKeyboardVisible) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (currentStep == 0) ...[
            Expanded(
              flex: 4,
              child: inputBuilder(
                isMobile: false,
                isKeyboardVisible: isKeyboardVisible,
              ),
            ),
            const SizedBox(width: 20),
            const VerticalDivider(width: 1),
            const SizedBox(width: 20),
          ],
          Expanded(
            flex: currentStep == 0 ? 6 : 10,
            child: currentStep == 2
                ? confirmBuilder(isMobile: false)
                : previewBuilder(isMobile: false),
          ),
        ],
      ),
    );
  }
}
