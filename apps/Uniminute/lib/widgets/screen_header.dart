import 'package:flutter/material.dart';

import '../theme.dart';

/// ScreenHeader — web `navigation.ScreenHeader` (`components/ui/ui.templ`
/// + `screen-header.templ`): the back button, the centred 17px bold
/// title (the page's h1), and a 46px balance slot. Shared by every
/// non-tab screen (Stores, Orders, Settings, ...).
///
/// The back button pops when there is a route to pop (web: back in
/// history, else home — in this app every header screen is pushed on
/// top of Home, so a pop always applies).
/// The back disc shared by ScreenHeader and the Store screen —
/// web `TactileButton` ("arrow-left", 44px, surface ground, tactile
/// shadow, strong icon). Pops when there is a route to pop (web:
/// back in history, else home — in this app every header screen is
/// pushed on top of Home, so a pop always applies).
class BackDisc extends StatelessWidget {
  const BackDisc({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Back',
      button: true,
      child: InkWell(
        onTap: () => Navigator.of(context).maybePop(),
        customBorder: const CircleBorder(),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
            boxShadow: AppShadows.tactile,
          ),
          child: const Icon(
            Icons.arrow_back,
            size: 20,
            // Web TactileButton renders the icon in strong.
            color: AppColors.strong,
          ),
        ),
      ),
    );
  }
}

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Row(
        children: [
          const BackDisc(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                title,
                key: const ValueKey('screen-header-title'),
                style: const TextStyle(
                  fontFamily: AppText.uiFont,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          // Balance slot, same width as the back button + its shadow
          // gap — keeps the title centred (web: 46px).
          const SizedBox(width: 46),
        ],
      ),
    );
  }
}
