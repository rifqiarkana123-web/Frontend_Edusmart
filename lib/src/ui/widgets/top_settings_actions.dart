import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';

class TopSettingsActions extends StatelessWidget {
  const TopSettingsActions({super.key, this.compact = false});
  final bool compact;

  String _variantLabel(ThemeVariant v) {
    switch (v) {
      case ThemeVariant.playful:
        return 'Playful';
      case ThemeVariant.corporate:
        return 'Corporate';
      case ThemeVariant.futuristic:
        return 'Futuristic';
      case ThemeVariant.modern:
      default:
        return 'Modern';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DropdownButtonHideUnderline(
          child: DropdownButton<ThemeVariant>(
            value: state.themeVariant,
            borderRadius: BorderRadius.circular(14),
            items: ThemeVariant.values
                .map(
                  (v) => DropdownMenuItem(
                    value: v,
                    child: Text(_variantLabel(v)),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) state.setThemeVariant(v);
            },
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          tooltip: state.isDarkMode ? 'Light mode' : 'Dark mode',
          onPressed: () => state.setDarkMode(!state.isDarkMode),
          icon: Icon(state.isDarkMode ? Icons.light_mode_rounded : Icons.nightlight_round),
        ),
      ],
    );
  }
}
