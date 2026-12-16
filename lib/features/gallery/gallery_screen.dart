import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/navigation.dart';
import '../../shared/app_screen.dart';
import 'gallery_sections.dart';

/// Every wm_ui component in its states, once on a light and once on a dark
/// panel.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScreen(
        title: 'Component gallery',
        onBack: () => context.back(),
        children: [
          for (final (title, build) in gallerySections) ...[
            Text(title, style: context.text.heading),
            const Gap(WmSpace.xs),
            for (final colors in const [WmColors.light, WmColors.dark])
              Padding(
                padding: const EdgeInsets.only(bottom: WmSpace.xs),
                child: WmTheme(
                  colors: colors,
                  child: Container(
                    padding: const EdgeInsets.all(WmSpace.md),
                    decoration: BoxDecoration(color: colors.background, borderRadius: WmRadius.card),
                    child: Builder(builder: build),
                  ),
                ),
              ),
            const Gap(WmSpace.md),
          ],
        ],
      );
}
