import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/navigation.dart';
import '../../shared/app_screen.dart';
import 'document_preview.dart';
import 'identity_controller.dart';
import 'identity_flow.dart';
import 'liveness_screen.dart';
import 'submitted_screen.dart';

/// Screen 6: check both photos, agree, submit.
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  void _retakeDocument(BuildContext context, IdentityController flow) {
    flow.clearDocument();
    context.backTo(IdentityFlow.route);
  }

  Future<void> _submit(BuildContext context, IdentityController flow) async {
    await flow.submit();
    if (context.mounted) context.replace(const SubmittedScreen());
  }

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<IdentityController>();
    return AppScreen(
          title: 'Check your photos',
          onBack: flow.submitting ? null : () => context.backTo(IdentityFlow.route),
          actions: [WmButton('Submit', loading: flow.submitting, onPressed: flow.canSubmit ? () => _submit(context, flow) : null)],
          children: [
            const WmStepIndicator(step: 3, label: 'Review'),
            const Gap(WmSpace.md),
            _PhotoRow(
              photo: flow.docId == null
                  ? const SizedBox()
                  : flow.docIsPdf
                      ? const Icon(Icons.picture_as_pdf_outlined)
                      : SecureImage(flow.docId!, label: 'Document'),
              title: flow.type.pageName,
              subtitle: flow.docIsPdf ? 'File uploaded' : 'Clear and readable',
              onRetake: () => _retakeDocument(context, flow),
            ),
            const Gap(WmSpace.sm),
            _PhotoRow(
              photo: flow.selfieId == null ? const SizedBox() : ClipOval(child: SecureImage(flow.selfieId!, label: 'Selfie')),
              title: 'Selfie check',
              subtitle: 'Liveness passed',
              onRetake: () => context.replace(withFlow(flow, const LivenessScreen())),
            ),
            const Gap(WmSpace.md),
            CheckboxListTile(
              value: flow.consent,
              onChanged: flow.submitting ? null : (v) => flow.setConsent(v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: Text('I confirm these photos are of me and agree to Wiremit checking them to verify my identity.',
                  style: context.text.body),
            ),
            WmListRow(
              leading: Icon(Icons.lock_outline, color: context.colors.textSecondary),
              title: 'Your photos are encrypted on this phone and deleted once submitted.',
            ),
          ],
        );
  }
}

class _PhotoRow extends StatelessWidget {
  const _PhotoRow({required this.photo, required this.title, required this.subtitle, required this.onRetake});
  final Widget photo;
  final String title, subtitle;
  final VoidCallback onRetake;

  @override
  Widget build(BuildContext context) => WmSurface(
        muted: true,
        padding: WmSpace.sm,
        child: WmListRow(
          leading: ClipRRect(borderRadius: WmRadius.input, child: SizedBox(width: 64, height: 48, child: photo)),
          title: title,
          subtitle: subtitle,
          trailing: WmButton.text('Retake', onPressed: onRetake),
        ),
      );
}
