import 'package:flutter/material.dart';

import 'session.dart';

bool motionEnabled(BuildContext context, SessionController session) =>
    session.preferences.effects &&
    !session.preferences.reduceMotion &&
    !MediaQuery.disableAnimationsOf(context);

Route<void> screenRoute(
  BuildContext context,
  SessionController session,
  Widget screen,
) {
  if (motionEnabled(context, session)) {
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
