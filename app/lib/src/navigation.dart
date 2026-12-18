import 'package:flutter/material.dart';

import '../theme/kniffex_theme_enums.dart';
import 'session.dart';

bool motionEnabled(BuildContext context, SessionController session) =>
    !session.preferences.reduceMotion &&
    !MediaQuery.disableAnimationsOf(context) &&
    session.preferences.juiceLevel != KniffexJuiceLevel.aus;

Route<void> screenRoute(
  BuildContext context,
  SessionController session,
  Widget screen,
) {
  if (!session.preferences.reduceMotion &&
      !MediaQuery.disableAnimationsOf(context)) {
    return MaterialPageRoute<void>(builder: (_) => screen);
  }
  return PageRouteBuilder<void>(
    pageBuilder: (_, _, _) => screen,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
  );
}

void openScreen(
  BuildContext context,
  SessionController session,
  Widget screen,
) {
  Navigator.push(context, screenRoute(context, session, screen));
}
