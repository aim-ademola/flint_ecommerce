import 'package:flint_dart/flint_ui.dart';

final appRootDesign = RootDesign(
  name: 'flint-commerce-starter',
  theme: const FlintTheme(
    colors: {
      'pageBackground': Color('#f6f7f9'),
      'pageText': Color('#111827'),
      'mutedText': Color('#4b5563'),
      'brand': Color('#0f766e'),
      'accent': Color('#be123c'),
      'surface': Color('#ffffff'),
    },
    radii: {
      'sm': SizeValue.rem(0.55),
      'md': SizeValue.rem(0.9),
      'lg': SizeValue.rem(1),
    },
    shadows: {
      'panel': '0 24px 80px rgba(16, 24, 40, 0.2)',
    },
    fonts: {
      'sans':
          'Inter, ui-sans-serif, system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif',
      'mono':
          '"Cascadia Code", "SFMono-Regular", Consolas, "Liberation Mono", monospace',
    },
  ),
  root: DartStyle(
    fontFamily: ThemeToken.font('sans'),
    background: ThemeToken.color('pageBackground'),
    color: ThemeToken.color('pageText'),
  ),
  all: const DartStyle(boxSizing: BoxSizing.borderBox),
  body: DartStyle(
    margin: const EdgeInsets.all(0),
    minWidth: 320,
    background: Color('#f6f7f9'),
  ),
  links: const DartStyle(
    color: Color('inherit'),
    textDecoration: TextDecorationStyle.none,
  ),
  selectors: const {
    '[data-flint-page]': DartStyle(minHeight: '100vh'),
    'img, picture, video, canvas, svg': DartStyle(maxWidth: '100%'),
    'button, input, textarea, select': DartStyle(fontFamily: Color('inherit')),
  },
  keyframes: [
    StyleKeyframes.spin(),
    StyleKeyframes.fadeIn(),
  ],
);
