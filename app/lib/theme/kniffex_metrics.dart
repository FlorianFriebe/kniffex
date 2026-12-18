import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// 3. Geometrie-, Raster- & Lesbarkeits-Tokens (inkl. „Große Zahlen“, §4.7 & §7).
@immutable
class KniffexMetrics extends ThemeExtension<KniffexMetrics> {
  const KniffexMetrics({
    this.pixel = 1.0,
    this.borderWidth = 3.0,
    this.cardExtrusion = 7.0,
    this.controlExtrusion = 5.0,
    this.primaryExtrusion = 7.0,
    this.highlightExtrusion = 6.0,
    this.badgeExtrusion = 3.0,
    this.ditherTile = 4.0,
    this.spaceXs = 4.0,
    this.spaceSm = 8.0,
    this.spaceMd = 12.0,
    this.spaceLg = 16.0,
    this.spaceXl = 20.0,
    this.space2xl = 24.0,
    this.space3xl = 32.0,
    this.target = 44.0,
    this.button = 52.0,
    this.action = 58.0,
    this.die = 48.0,
    this.blockRowHeight = 25.0,
    this.scoreCellFontSize = 19.0,
    this.scoreTotalFontSize = 22.0,
    this.cellLabelFontSize = 12.0,
    this.sectionLabelFontSize = 11.0,
    this.bodyFontSize = 14.0,
    this.headingCardFontSize = 24.0,
    this.titleScreenFontSize = 34.0,
    this.ctaPrimaryFontSize = 28.0,
    this.displayBannerFontSize = 54.0,
    this.displayLogoFontSize = 74.0,
    this.largeNumbers = false,
    this.leftHanded = false,
  });

  final double pixel;
  final double borderWidth;
  final double cardExtrusion;
  final double controlExtrusion;
  final double primaryExtrusion;
  final double highlightExtrusion;
  final double badgeExtrusion;
  final double ditherTile;
  final double spaceXs;
  final double spaceSm;
  final double spaceMd;
  final double spaceLg;
  final double spaceXl;
  final double space2xl;
  final double space3xl;
  final double target;
  final double button;
  final double action;
  final double die;
  final double blockRowHeight;
  final double scoreCellFontSize;
  final double scoreTotalFontSize;
  final double cellLabelFontSize;
  final double sectionLabelFontSize;
  final double bodyFontSize;
  final double headingCardFontSize;
  final double titleScreenFontSize;
  final double ctaPrimaryFontSize;
  final double displayBannerFontSize;
  final double displayLogoFontSize;
  final bool largeNumbers;
  final bool leftHanded;

  factory KniffexMetrics.standard({
    bool largeNumbers = false,
    bool leftHanded = false,
  }) => KniffexMetrics(
    blockRowHeight: largeNumbers ? 32.0 : 25.0,
    scoreCellFontSize: largeNumbers ? 24.0 : 19.0,
    scoreTotalFontSize: largeNumbers ? 26.0 : 22.0,
    cellLabelFontSize: largeNumbers ? 14.0 : 12.0,
    sectionLabelFontSize: largeNumbers ? 12.0 : 11.0,
    bodyFontSize: largeNumbers ? 15.0 : 14.0,
    largeNumbers: largeNumbers,
    leftHanded: leftHanded,
  );

  @override
  KniffexMetrics copyWith({
    double? pixel,
    double? borderWidth,
    double? cardExtrusion,
    double? controlExtrusion,
    double? primaryExtrusion,
    double? highlightExtrusion,
    double? badgeExtrusion,
    double? ditherTile,
    double? blockRowHeight,
    double? scoreCellFontSize,
    double? scoreTotalFontSize,
    double? cellLabelFontSize,
    double? sectionLabelFontSize,
    double? bodyFontSize,
    bool? largeNumbers,
    bool? leftHanded,
  }) => KniffexMetrics(
    pixel: pixel ?? this.pixel,
    borderWidth: borderWidth ?? this.borderWidth,
    cardExtrusion: cardExtrusion ?? this.cardExtrusion,
    controlExtrusion: controlExtrusion ?? this.controlExtrusion,
    primaryExtrusion: primaryExtrusion ?? this.primaryExtrusion,
    highlightExtrusion: highlightExtrusion ?? this.highlightExtrusion,
    badgeExtrusion: badgeExtrusion ?? this.badgeExtrusion,
    ditherTile: ditherTile ?? this.ditherTile,
    blockRowHeight: blockRowHeight ?? this.blockRowHeight,
    scoreCellFontSize: scoreCellFontSize ?? this.scoreCellFontSize,
    scoreTotalFontSize: scoreTotalFontSize ?? this.scoreTotalFontSize,
    cellLabelFontSize: cellLabelFontSize ?? this.cellLabelFontSize,
    sectionLabelFontSize: sectionLabelFontSize ?? this.sectionLabelFontSize,
    bodyFontSize: bodyFontSize ?? this.bodyFontSize,
    largeNumbers: largeNumbers ?? this.largeNumbers,
    leftHanded: leftHanded ?? this.leftHanded,
  );

  @override
  KniffexMetrics lerp(ThemeExtension<KniffexMetrics>? other, double t) {
    if (other is! KniffexMetrics) return this;
    return KniffexMetrics(
      pixel: ui.lerpDouble(pixel, other.pixel, t)!,
      borderWidth: ui.lerpDouble(borderWidth, other.borderWidth, t)!,
      cardExtrusion: ui.lerpDouble(cardExtrusion, other.cardExtrusion, t)!,
      controlExtrusion: ui.lerpDouble(
        controlExtrusion,
        other.controlExtrusion,
        t,
      )!,
      primaryExtrusion: ui.lerpDouble(
        primaryExtrusion,
        other.primaryExtrusion,
        t,
      )!,
      highlightExtrusion: ui.lerpDouble(
        highlightExtrusion,
        other.highlightExtrusion,
        t,
      )!,
      badgeExtrusion: ui.lerpDouble(badgeExtrusion, other.badgeExtrusion, t)!,
      ditherTile: ui.lerpDouble(ditherTile, other.ditherTile, t)!,
      blockRowHeight: ui.lerpDouble(blockRowHeight, other.blockRowHeight, t)!,
      scoreCellFontSize: ui.lerpDouble(
        scoreCellFontSize,
        other.scoreCellFontSize,
        t,
      )!,
      scoreTotalFontSize: ui.lerpDouble(
        scoreTotalFontSize,
        other.scoreTotalFontSize,
        t,
      )!,
      cellLabelFontSize: ui.lerpDouble(
        cellLabelFontSize,
        other.cellLabelFontSize,
        t,
      )!,
      sectionLabelFontSize: ui.lerpDouble(
        sectionLabelFontSize,
        other.sectionLabelFontSize,
        t,
      )!,
      bodyFontSize: ui.lerpDouble(bodyFontSize, other.bodyFontSize, t)!,
      largeNumbers: t < 0.5 ? largeNumbers : other.largeNumbers,
      leftHanded: t < 0.5 ? leftHanded : other.leftHanded,
    );
  }
}
