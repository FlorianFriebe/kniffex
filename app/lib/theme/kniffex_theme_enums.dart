/// Wählbare Tisch-Themes (Design-System V2 §3).
enum KniffexTableTheme {
  papier('Papier'),
  filzGruen('Filz-Grün'),
  nachtNeon('Nacht-Neon'),
  wirtshausHolz('Wirtshaus-Holz'),
  schieferKontrast('Schiefer-Kontrast');

  const KniffexTableTheme(this.label);

  /// Deutscher Anzeigename für die UI.
  final String label;
}

/// Wählbare Würfel-Skins (Design-System V2 §4.3).
enum KniffexDiceSkin {
  elfenbein('Elfenbein'),
  messing('Messing'),
  phosphor('Phosphor'),
  eiche('Eiche');

  const KniffexDiceSkin(this.label);

  /// Deutscher Anzeigename für die UI.
  final String label;
}

/// Stärke von Partikeln, Shake und Feier-Animationen (Design-System V2 §5.1).
enum KniffexJuiceLevel {
  aus('Aus'),
  dezent('Dezent'),
  voll('Voll');

  const KniffexJuiceLevel(this.label);

  /// Deutscher Anzeigename für die UI.
  final String label;
}

/// Sound-Pack-Einstellung (Design-System V2 §6).
enum KniffexSoundPack {
  aus('Aus'),
  holz('Holz'),
  arcade8Bit('8-Bit');

  const KniffexSoundPack(this.label);

  /// Deutscher Anzeigename für die UI.
  final String label;
}
