import 'package:flutter/material.dart';
import 'package:kniffex_engine/kniffex_engine.dart';

import 'design.dart';
import 'session.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen(this.session, {super.key});
  final SessionController session;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) {
      final design = context.design;
      final m = design.metrics;
      final preferences = session.preferences;

      return Paper(
        child: Column(
          children: [
            const ScreenHeader('Einstellungen'),
            SizedBox(height: m.gap),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(vertical: m.gap),
                children: [
                  Section(
                    'DARSTELLUNG',
                    Kerbe(
                      child: Column(
                        children: [
                          SegmentRow(
                            labels: const ['Hell', 'Dunkel', 'System'],
                            selected: switch (preferences.theme) {
                              ThemeMode.light => 0,
                              ThemeMode.dark => 1,
                              ThemeMode.system => 2,
                            },
                            onSelect: (index) => session.updatePreferences(
                              preferences.copyWith(
                                theme: [
                                  ThemeMode.light,
                                  ThemeMode.dark,
                                  ThemeMode.system,
                                ][index],
                              ),
                            ),
                          ),
                          _PreferenceSwitch(
                            'Animationen & Partikel',
                            preferences.effects,
                            (value) => session.updatePreferences(
                              preferences.copyWith(effects: value),
                            ),
                          ),
                          _PreferenceSwitch(
                            'Bewegung reduzieren',
                            preferences.reduceMotion,
                            (value) => session.updatePreferences(
                              preferences.copyWith(reduceMotion: value),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: m.section),
                  Section(
                    'FEEDBACK',
                    Kerbe(
                      child: Column(
                        children: [
                          _PreferenceSwitch(
                            'Vibration',
                            preferences.haptics,
                            (value) => session.updatePreferences(
                              preferences.copyWith(haptics: value),
                            ),
                          ),
                          _PreferenceSwitch(
                            'Sound',
                            preferences.sound,
                            (value) => session.updatePreferences(
                              preferences.copyWith(sound: value),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: m.section),
                  Section(
                    'SPIEL',
                    Kerbe(
                      child: Column(
                        children: [
                          _PreferenceSwitch(
                            'Automatisch nächster Spieler',
                            preferences.autoAdvance,
                            (value) => session.updatePreferences(
                              preferences.copyWith(autoAdvance: value),
                            ),
                          ),
                          _PreferenceSwitch(
                            'Bildschirm anlassen',
                            preferences.keepAwake,
                            (value) => session.updatePreferences(
                              preferences.copyWith(keepAwake: value),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(m.gap),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Standard-Regeln',
                                style: design.label,
                              ),
                            ),
                          ),
                          SegmentRow(
                            labels: const ['Offiziell', 'Meisterschaft'],
                            selected:
                                preferences.defaultRules == RulePreset.official
                                ? 0
                                : 1,
                            onSelect: (index) => session.updatePreferences(
                              preferences.copyWith(
                                defaultRules: RulePreset.values[index],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: m.section),
                  Text(
                    'Kniffex 0.1 · Jersey und Inter (OFL)',
                    textAlign: TextAlign.center,
                    style: design.label,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _PreferenceSwitch extends StatelessWidget {
  const _PreferenceSwitch(this.label, this.value, this.onChanged);
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final m = design.metrics;
    final colors = design.colors;
    return Semantics(
      toggled: value,
      label: label,
      onTap: () => onChanged(!value),
      excludeSemantics: true,
      child: Pressable(
        onTap: () => onChanged(!value),
        child: Container(
          constraints: BoxConstraints(minHeight: m.target),
          padding: EdgeInsets.symmetric(horizontal: m.inset, vertical: m.small),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: colors.bevelDark, width: m.pixel),
            ),
          ),
          child: Row(
            children: [
              Expanded(child: Text(label)),
              SizedBox(width: m.gap),
              Container(
                width: m.die,
                height: m.large,
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                padding: EdgeInsets.all(m.border),
                decoration: BoxDecoration(
                  color: value ? colors.navy : colors.fill,
                  border: Border.all(color: colors.ink, width: m.pixel * 2),
                ),
                child: SizedBox.square(
                  dimension: m.section,
                  child: ColoredBox(
                    color: value ? colors.yellow : colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
