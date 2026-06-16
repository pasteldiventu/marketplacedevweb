import 'package:flutter/material.dart';

class AppBreakpoints {
  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 600;
}
