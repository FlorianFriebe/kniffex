import 'package:flutter/material.dart';
import 'package:kniffex_engine/kniffex_engine.dart';

import 'design.dart';
import 'dice.dart';
import 'session.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen(this.session, {super.key});
  final SessionController session;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) {
      final c = context.kxColors;
      final m = context.kxMetrics;
      final motion = context.kxMotion;
      final prefs = session.preferences;
      final platformBrightness = MediaQuery.platformBrightnessOf(context);
      final activeTheme = prefs.resolveTableTheme(platformBrightness);
      final activeSkin =
          prefs.diceSkin ?? KniffexDiceTheme.defaultSkinFor(activeTheme);

      final themeLabel = prefs.followSystemTheme
          ? '${activeTheme.label} (System)'
          : activeTheme.label;
      final skinLabel = prefs.diceSkin == null
          ? 'Passend (${activeSkin.label})'
          : prefs.diceSkin!.label;

      return TableSurface(
        child: Column(
          children: [
            const ScreenHeader('Einstellungen'),
            SizedBox(height: m.spaceSm),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(vertical: m.spaceSm),
                children: [
                  Section(
                    'TISCH-THEME · $themeLabel',
                    Column(
                      children: [
                        Row(
                          children: [
                            for (
                              var i = 0;
                              i < KniffexTableTheme.values.length;
                              i++
                            ) ...[
                              if (i > 0) SizedBox(width: m.spaceSm),
                              Expanded(
                                child: _ThemePreviewCard(
                                  theme: KniffexTableTheme.values[i],
                                  selected:
                                      activeTheme ==
                                      KniffexTableTheme.values[i],
                                  allowLift: motion.allowMotion,
                                  onTap: () {
                                    session.hapticSelection();
                                    session.updatePreferences(
                                      prefs.copyWith(
                                        tableTheme: KniffexTableTheme.values[i],
                                        followSystemTheme: false,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
                        SizedBox(height: m.spaceMd),
                        Kerbe(
                          variant: KerbeVariant.card,
                          child: _PreferenceSwitch(
                            key: const ValueKey('setting-follow-system'),
                            label: 'Mit System koppeln',
                            subtitle: 'Hell: Papier · Dunkel: Filz-Grün',
                            value: prefs.followSystemTheme,
                            topBorder: false,
                            onChanged: (value) {
                              session.hapticSelection();
                              session.updatePreferences(
                                prefs.copyWith(followSystemTheme: value),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: m.spaceXl),
                  Section(
                    'WÜRFEL-SKIN · $skinLabel',
                    Kerbe(
                      variant: KerbeVariant.card,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: m.spaceSm,
                          vertical: m.spaceMd,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _DiceSkinOption(
                                key: const ValueKey('skin-auto'),
                                label: 'Passend',
                                skin: KniffexDiceTheme.fromSkin(
                                  KniffexDiceTheme.defaultSkinFor(activeTheme),
                                ),
                                face: 1,
                                selected: prefs.diceSkin == null,
                                onTap: () {
                                  session.hapticSelection();
                                  session.updatePreferences(
                                    prefs.copyWith(diceSkin: null),
                                  );
                                },
                              ),
                            ),
                            for (final skin in KniffexDiceSkin.values)
                              Expanded(
                                child: _DiceSkinOption(
                                  key: ValueKey('skin-${skin.name}'),
                                  label: skin.label,
                                  skin: KniffexDiceTheme.fromSkin(skin),
                                  face: 5,
                                  selected: prefs.diceSkin == skin,
                                  onTap: () {
                                    session.hapticSelection();
                                    session.updatePreferences(
                                      prefs.copyWith(diceSkin: skin),
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: m.spaceXl),
                  Section(
                    'SPIELGEFÜHL',
                    Kerbe(
                      variant: KerbeVariant.card,
                      child: Column(
                        children: [
                          _SegmentedPreferenceRow(
                            label: 'Juice & Effekte',
                            topBorder: false,
                            labels: [
                              for (final level in KniffexJuiceLevel.values)
                                level.label,
                            ],
                            selected: prefs.juiceLevel.index,
                            onSelect: (index) {
                              session.hapticSelection();
                              session.updatePreferences(
                                prefs.copyWith(
                                  juiceLevel: KniffexJuiceLevel.values[index],
                                ),
                              );
                            },
                          ),
                          _SegmentedPreferenceRow(
                            label: 'Sound',
                            labels: [
                              for (final pack in KniffexSoundPack.values)
                                pack.label,
                            ],
                            selected: prefs.soundPack.index,
                            onSelect: (index) {
                              session.hapticSelection();
                              session.updatePreferences(
                                prefs.copyWith(
                                  soundPack: KniffexSoundPack.values[index],
                                ),
                              );
                            },
                          ),
                          _PreferenceSwitch(
                            key: const ValueKey('setting-haptics'),
                            label: 'Vibration',
                            subtitle: 'Haptik bei Würfen und Einträgen',
                            value: prefs.haptics,
                            onChanged: (value) => session.updatePreferences(
                              prefs.copyWith(haptics: value),
                            ),
                          ),
                          _PreferenceSwitch(
                            key: const ValueKey('setting-reduce-motion'),
                            label: 'Bewegung reduzieren',
                            subtitle: 'Keine Wackler, Würfe ohne 3D',
                            value: prefs.reduceMotion,
                            onChanged: (value) {
                              session.hapticSelection();
                              session.updatePreferences(
                                prefs.copyWith(reduceMotion: value),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: m.spaceXl),
                  Section(
                    'KOMFORT & BLOCK',
                    Kerbe(
                      variant: KerbeVariant.card,
                      child: Column(
                        children: [
                          _PreferenceSwitch(
                            key: const ValueKey('setting-preview'),
                            label: 'Punkte-Vorschau',
                            subtitle: 'Mögliche Punkte nach dem Wurf im Block',
                            value: prefs.showPreview,
                            topBorder: false,
                            onChanged: (value) {
                              session.hapticSelection();
                              session.updatePreferences(
                                prefs.copyWith(showPreview: value),
                              );
                            },
                          ),
                          _PreferenceSwitch(
                            key: const ValueKey('setting-large-numbers'),
                            label: 'Große Zahlen',
                            subtitle: 'Größere Ziffern, Block scrollt',
                            value: prefs.largeNumbers,
                            onChanged: (value) {
                              session.hapticSelection();
                              session.updatePreferences(
                                prefs.copyWith(largeNumbers: value),
                              );
                            },
                          ),
                          _PreferenceSwitch(
                            key: const ValueKey('setting-left-handed'),
                            label: 'Linkshänder-Layout',
                            subtitle: 'Rückgängig rechts, Pfeile links',
                            value: prefs.leftHanded,
                            onChanged: (value) {
                              session.hapticSelection();
                              session.updatePreferences(
                                prefs.copyWith(leftHanded: value),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: m.spaceXl),
                  Section(
                    'SPIEL',
                    Kerbe(
                      variant: KerbeVariant.card,
                      child: Column(
                        children: [
                          _PreferenceSwitch(
                            key: const ValueKey('setting-auto-advance'),
                            label: 'Automatisch nächster Spieler',
                            value: prefs.autoAdvance,
                            topBorder: false,
                            onChanged: (value) {
                              session.hapticSelection();
                              session.updatePreferences(
                                prefs.copyWith(autoAdvance: value),
                              );
                            },
                          ),
                          _PreferenceSwitch(
                            key: const ValueKey('setting-keep-awake'),
                            label: 'Bildschirm anlassen',
                            value: prefs.keepAwake,
                            onChanged: (value) {
                              session.hapticSelection();
                              session.updatePreferences(
                                prefs.copyWith(keepAwake: value),
                              );
                            },
                          ),
                          Container(
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(color: c.border, width: 1),
                              ),
                            ),
                            padding: EdgeInsets.all(m.spaceSm),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Standard-Regeln',
                                style: context.kxCardLabel,
                              ),
                            ),
                          ),
                          SegmentRow(
                            labels: const ['Offiziell', 'Meisterschaft'],
                            selected: prefs.defaultRules == RulePreset.official
                                ? 0
                                : 1,
                            onSelect: (index) {
                              session.hapticSelection();
                              session.updatePreferences(
                                prefs.copyWith(
                                  defaultRules: RulePreset.values[index],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: m.spaceXl),
                  Text(
                    'Kniffex 0.2 · Jersey und Inter (OFL)',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: m.sectionLabelFontSize,
                      fontWeight: FontWeight.w700,
                      color: c.mutedOnBackground,
                    ),
                  ),
                  SizedBox(height: m.spaceSm),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Mini-Vorschaukarte für ein Tisch-Theme (Tisch + Block + Akzent-Punkt).
class _ThemePreviewCard extends StatelessWidget {
  const _ThemePreviewCard({
    required this.theme,
    required this.selected,
    required this.allowLift,
    required this.onTap,
  });

  final KniffexTableTheme theme;
  final bool selected;
  final bool allowLift;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeColors = context.kxColors;
    final preview = KniffexColors.fromPreset(theme);

    return Pressable(
      key: ValueKey('theme-${theme.name}'),
      label: theme.label,
      selected: selected,
      onTap: onTap,
      child: Transform.translate(
        offset: Offset(0, selected && allowLift ? -3.0 : 0.0),
        child: Container(
          height: 82,
          decoration: BoxDecoration(
            color: preview.background,
            border: Border.all(
              color: selected ? activeColors.held : activeColors.border,
              width: selected ? 3 : 2,
            ),
            boxShadow: [
              BoxShadow(color: activeColors.shadow, offset: const Offset(0, 4)),
            ],
          ),
          alignment: Alignment.center,
          child: Container(
            width: 34,
            height: 48,
            decoration: BoxDecoration(
              color: preview.surface,
              border: Border.all(color: preview.border, width: 2),
            ),
            padding: const EdgeInsets.all(5),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: 3,
                      color: preview.ink.withValues(alpha: 0.75),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 3,
                      color: preview.ink.withValues(alpha: 0.55),
                    ),
                  ],
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(width: 8, height: 8, color: preview.held),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DiceSkinOption extends StatelessWidget {
  const _DiceSkinOption({
    super.key,
    required this.label,
    required this.skin,
    required this.face,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final KniffexDiceTheme skin;
  final int face;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.kxColors;
    return Pressable(
      label: 'Würfel-Skin $label',
      selected: selected,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: selected ? c.held : Colors.transparent,
                    width: 3,
                  ),
                ),
                child: DieFace(face, size: 32, skinOverride: skin),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: selected ? c.ink : c.muted,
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

class _SegmentedPreferenceRow extends StatelessWidget {
  const _SegmentedPreferenceRow({
    required this.label,
    required this.labels,
    required this.selected,
    required this.onSelect,
    this.topBorder = true,
  });

  final String label;
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;
  final bool topBorder;

  @override
  Widget build(BuildContext context) {
    final c = context.kxColors;
    final m = context.kxMetrics;
    return Container(
      constraints: BoxConstraints(minHeight: m.button),
      padding: EdgeInsets.symmetric(horizontal: m.spaceMd, vertical: m.spaceSm),
      decoration: BoxDecoration(
        border: topBorder
            ? Border(top: BorderSide(color: c.border, width: 1))
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: m.bodyFontSize,
                fontWeight: FontWeight.w500,
                color: c.ink,
              ),
            ),
          ),
          SizedBox(width: m.spaceSm),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: c.border, width: 2),
            ),
            child: SegmentRow(
              compact: true,
              labels: labels,
              selected: selected,
              onSelect: onSelect,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreferenceSwitch extends StatelessWidget {
  const _PreferenceSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.topBorder = true,
  });

  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool topBorder;

  @override
  Widget build(BuildContext context) {
    final c = context.kxColors;
    final m = context.kxMetrics;
    return Pressable(
      toggled: value,
      label: label,
      onTap: () => onChanged(!value),
      child: Container(
        constraints: BoxConstraints(minHeight: m.button),
        padding: EdgeInsets.symmetric(
          horizontal: m.spaceMd,
          vertical: m.spaceSm,
        ),
        decoration: BoxDecoration(
          border: topBorder
              ? Border(top: BorderSide(color: c.border, width: 1))
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: m.bodyFontSize,
                      fontWeight: FontWeight.w500,
                      color: c.ink,
                    ),
                  ),
                  if (subtitle case final sub?) ...[
                    const SizedBox(height: 2),
                    Text(
                      sub,
                      style: TextStyle(
                        fontSize: m.sectionLabelFontSize,
                        color: c.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: m.spaceSm),
            Container(
              width: 48,
              height: 26,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: value ? c.accentPrimary : c.surfaceAlt,
                border: Border.all(color: c.border, width: 2),
              ),
              child: SizedBox.square(
                dimension: 18,
                child: ColoredBox(color: value ? c.onAccentPrimary : c.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
