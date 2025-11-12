import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';


class ThemeToggleButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Tooltip(
      message: 'Switch theme (${themeProvider.themeModeString})',
      child: IconButton(
        icon: AnimatedSwitcher(
          duration: Duration(milliseconds: 300),
          child: Icon(
            themeProvider.themeIcon,
            key: ValueKey(themeProvider.themeMode),
            color: Colors.white,
          ),
        ),
        onPressed: () {
          themeProvider.cycleTheme();

          // Show theme change snackbar
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Theme changed to ${themeProvider.themeModeString.toLowerCase()} mode',
                textAlign: TextAlign.center,
              ),
              duration: Duration(seconds: 1),
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.all(20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        },
      ),
    );
  }
}