# Qalaim — Design System

## Status and sources

This document records decisions made with the project owner. The owner's
answers define the direction. Eight screenshots of Figma Qalaim variables
from 2026-12-01 (23:49:07–23:49:32) provide the source values below.
Color primitives, semantic colors, dimension constants, and the nine text
styles are implemented in Dart. Component-specific styling remains subject
to the open questions below. The screenshots show only the semantic collection's `Light` mode.
The dark palette was proposed at the owner's request and subsequently
approved; it was not extracted from Figma. A text style screenshot provided
on 2026-12-02 defines font sizes and line heights.

The source variables name the neutral group `Netural`. This spelling is
preserved below for exact mapping to Figma. Renaming it to `Neutral` requires
separate agreement.

## Product and direction

Qalaim is a Personal Shopping Hub for iOS and Android: saving products from
different stores, personal and shared collections, comparison, price tracking,
and purchase planning.

- Follow an iOS-like interface; complete screen references will be provided later.
- Use a monochrome foundation. Primary actions and surfaces are neutral.
- Use color for statuses and price changes according to the semantics below.
- Support light and dark themes, system mode, and manual selection.
- Support only Russian, English, and Kazakh; default to Russian.

Current screens use Material components with the approved monochrome themes.
Final component styling and the choice of Cupertino, customized Material, or
a combination remain open pending screen references. Keep product photos and store logos in full color in both themes;
do not apply a monochrome filter to them.

## Color primitives

### Netural

| Token | HEX |
| --- | --- |
| Netural/0 | #FFFFFF |
| Netural/50 | #FAFAFA |
| Netural/100 | #F5F5F5 |
| Netural/200 | #E5E5E5 |
| Netural/300 | #D4D4D4 |
| Netural/400 | #A3A3A3 |
| Netural/500 | #737373 |
| Netural/600 | #525252 |
| Netural/700 | #404040 |
| Netural/800 | #262626 |
| Netural/850 | #1C1C1C |
| Netural/900 | #171717 |
| Netural/925 | #121212 |
| Netural/950 | #0A0A0A |
| Netural/1000 | #000000 |

### Semantics

| Group | 100 | 300 | Main shade | 950 |
| --- | --- | --- | --- | --- |
| Semantics/Green | #DCFCE7 | #86EFAC | 700: #15803D | #052E16 |
| Semantics/Red | #FEE2E2 | #FCA5A5 | 600: #DC2626 | #450A0A |
| Semantics/Amber | #FEF3C7 | #FCD34D | 700: #B45309 | #451A03 |
| Semantics/Blue | #DBEAFE | #93C5FD | 600: #2563EB | #172554 |

## Semantic colors — Light

Components must reference colors by purpose. Primitives define the palette;
semantic tokens define each color's role in the interface.

| Token | Primitive reference | HEX |
| --- | --- | --- |
| Background/Primary | Netural/50 | #FAFAFA |
| Background/Secondary | Netural/100 | #F5F5F5 |
| Surface/Primary | Netural/0 | #FFFFFF |
| Surface/Secondary | Netural/100 | #F5F5F5 |
| Text/Primary | Netural/900 | #171717 |
| Text/Secondary | Netural/600 | #525252 |
| Text/Teritary | Netural/500 | #737373 |
| Text/Inverse | Netural/0 | #FFFFFF |
| Border/Default | Netural/200 | #E5E5E5 |
| Border/Strong | Netural/500 | #737373 |
| Action/Primary | Netural/900 | #171717 |
| Action/OnPrimary | Netural/0 | #FFFFFF |
| Action/Secondary | Netural/100 | #F5F5F5 |
| Action/Disabled | Netural/200 | #E5E5E5 |
| Status/Success | Semantics/Green/700 | #15803D |
| Status/SuccessSurface | Semantics/Green/100 | #DCFCE7 |
| Status/Error | Semantics/Red/600 | #DC2626 |
| Status/ErrorSurface | Semantics/Red/100 | #FEE2E2 |
| Status/Warning | Semantics/Amber/700 | #B45309 |
| Status/WarningSurface | Semantics/Amber/100 | #FEF3C7 |
| Status/Info | Semantics/Blue/600 | #2563EB |
| Commerce/PriceDecrease | Semantics/Green/700 | #15803D |
| Commerce/PriceIncrease | Semantics/Red/600 | #DC2626 |
| Commerce/Discount | Netural/900 | #171717 |
| Commerce/OutOfStock | Netural/600 | #525252 |

The spelling `Text/Teritary` is preserved from the screenshot.
`Action/Secondary` shows 100% opacity. Other states, including pressed,
focused, and disabled text, are not defined in the provided screenshots.
Status colors do not define primary button colors; use `Action` tokens.

## Themes

Provide three modes: system, light, and dark. System mode follows the device
settings; manual selection sets a specific theme. Use system mode on first
launch. Persist the user's selection between launches. In system mode,
respond to device theme changes; in manual mode, keep the selected theme
regardless of device settings.

Both themes are connected to MaterialApp through ThemeCubit. Theme mode is
restored before the first frame and persisted with shared_preferences.

## Semantic colors — Dark

The owner approved this palette after it was proposed using existing
primitives: an almost black background, lighter surfaces, a light primary
action, and softer status colors. These assignments are approved for the
application; the Figma variables were not updated as part of this task.

| Token | Primitive reference | HEX |
| --- | --- | --- |
| Background/Primary | Netural/950 | #0A0A0A |
| Background/Secondary | Netural/925 | #121212 |
| Surface/Primary | Netural/900 | #171717 |
| Surface/Secondary | Netural/800 | #262626 |
| Text/Primary | Netural/50 | #FAFAFA |
| Text/Secondary | Netural/300 | #D4D4D4 |
| Text/Teritary | Netural/400 | #A3A3A3 |
| Text/Inverse | Netural/900 | #171717 |
| Border/Default | Netural/700 | #404040 |
| Border/Strong | Netural/500 | #737373 |
| Action/Primary | Netural/100 | #F5F5F5 |
| Action/OnPrimary | Netural/900 | #171717 |
| Action/Secondary | Netural/800 | #262626 |
| Action/Disabled | Netural/800 | #262626 |
| Status/Success | Semantics/Green/300 | #86EFAC |
| Status/SuccessSurface | Semantics/Green/950 | #052E16 |
| Status/Error | Semantics/Red/300 | #FCA5A5 |
| Status/ErrorSurface | Semantics/Red/950 | #450A0A |
| Status/Warning | Semantics/Amber/300 | #FCD34D |
| Status/WarningSurface | Semantics/Amber/950 | #451A03 |
| Status/Info | Semantics/Blue/300 | #93C5FD |
| Commerce/PriceDecrease | Semantics/Green/300 | #86EFAC |
| Commerce/PriceIncrease | Semantics/Red/300 | #FCA5A5 |
| Commerce/Discount | Netural/100 | #F5F5F5 |
| Commerce/OutOfStock | Netural/400 | #A3A3A3 |

Define focused, pressed, and disabled text states when designing components.
Check text and important boundary contrast against the actual surface;
a color's presence in the palette does not guarantee sufficient contrast.

## Dimension tokens

Treat numbers as logical pixels when implementing them in Flutter. Values
below come from the screenshots, with spacing corrections confirmed by the
owner. Do not multiply values by the screenshot scale.

### Radius

| Token | Value |
| --- | --- |
| Radius/0 | 0 |
| Radius/4 | 4 |
| Radius/8 | 8 |
| Radius/12 | 12 |
| Radius/16 | 16 |
| Radius/20 | 20 |
| Radius/24 | 24 |
| Radius/Full | 999 |

### Size and Layout

| Token | Value |
| --- | --- |
| Size/TouchTarget | 48 |
| Size/TouchTarget/Icon/Small | 16 |
| Size/TouchTarget/Icon/Medium | 20 |
| Size/TouchTarget/Icon/Large | 24 |
| Size/TouchTarget/Control/Small | 32 |
| Size/TouchTarget/Control/Medium | 40 |
| Size/TouchTarget/Control/Large | 48 |
| Layout/ScreenPadding | 16 |
| Layout/GridGap | 12 |

An icon's graphic size or a control's visible size is not its touch target.
Keep interaction areas at least 48 × 48 even when the visible element is
smaller. Confirm the intended dimension grouping in Figma: Icon and Control
are currently nested under TouchTarget.

### Spacing

The owner confirmed that each token's name defines its numeric value.

| Token | Value |
| --- | --- |
| Spacing/2 | 2 |
| Spacing/4 | 4 |
| Spacing/8 | 8 |
| Spacing/12 | 12 |
| Spacing/16 | 16 |
| Spacing/20 | 20 |
| Spacing/24 | 24 |
| Spacing/32 | 32 |
| Spacing/40 | 40 |
| Spacing/48 | 48 |
| Spacing/64 | 64 |

The source screenshot shows `Spacing/2 = 0`, while the remaining Spacing
variables have type Color and value #FFFFFF. This is a source inconsistency;
use the confirmed numbers in the table for implementation. Figma variables
were not corrected as part of this task.

## Typography

The approved font family is **Inter**. The variable font is bundled locally
at `assets/fonts/inter/InterVariable.ttf`, with weights 400, 500, 600, and 700
registered in `pubspec.yaml`. Russian and Kazakh glyph coverage has been
verified. The SIL Open Font License is included next to the font file.

The screenshot defines font size / line height pairs. The owner separately
confirmed the font weights:

| Style | Font size | Line height | Font weight | Flutter height |
| --- | --- | --- | --- | --- |
| Display/Large | 36 | 44 | 700 | 44 / 36 |
| Heading/H1 | 28 | 36 | 700 | 36 / 28 |
| Heading/H2 | 24 | 32 | 600 | 32 / 24 |
| Heading/H3 | 20 | 28 | 600 | 28 / 20 |
| Body/Large | 16 | 24 | 400 | 24 / 16 |
| Body/Medium | 14 | 20 | 400 | 20 / 14 |
| Label/Large | 14 | 20 | 500 | 20 / 14 |
| Label/Small | 12 | 16 | 500 | 16 / 12 |
| Caption/Default | 12 | 16 | 400 | 16 / 12 |

Set `TextStyle.height` to the ratio of line height to font size. Respect
system text scaling; do not force text into fixed-height containers that
clip enlarged text. Letter spacing has not been approved; do not infer it
from the appearance of a sample.

## Icons

Use **HeroIcons**, as selected by the owner. Use Outline by default and
Solid for selected elements. The Flutter integration method must be chosen
separately. Adding a package requires approval; selecting the icon set does
not authorize installing a particular dependency.

## Components and navigation

Define inputs, buttons, product and collection cards, navigation, sheets,
and dialogs using future screen references. Also define loading, error,
empty, and unavailable states.

Move components into `shared/` when they are reused across features. Keep
components used by one feature in that feature's `widgets/` directory.
The application theme lives in `lib/app/theme/`.

## Localization

Supported languages: `ru`, `en`, `kk`. Use Russian on first launch. Provide
manual language selection in settings and persist the choice between
launches. The device language must not replace Russian on first launch or
override the user's saved selection.

Missing-translation fallback rules and price, currency, and date formats
have not been defined yet. Write project documentation and code comments
in English; communicate with the owner in Russian.

## Open questions

- The intended Size grouping and synchronization of corrected Spacing with Figma.
- Letter spacing.
- Complete screen references and component styling.
- Translation fallback, currency formats, and date formats.
- Motion, responsive layouts, and detailed accessibility requirements.

## Flutter implementation

- `lib/core/theme/app_colors.dart`: AppColorPrimitives and the AppColors
  ThemeExtension, with light/dark semantic palettes and interpolation.
- `lib/core/constants/app_constants.dart`: application metadata, locale
  constants, AppSpacing, AppRadius, and AppSizes. Locale constants describe
  supported product languages; localization delegates are not implemented yet.
- `lib/app/theme/app_theme.dart`: ThemeData and typography mappings.
- `lib/app/theme/theme_cubit.dart`: system/light/dark selection with serialized
  preference writes. A failed save keeps the current mode and propagates an
  error to the caller; the UI must handle it when a settings control is added.
- `lib/core/storage/`: the theme storage contract and shared_preferences adapter.

Use `Theme.of(context).extension<AppColors>()!` to access semantic colors.
Read standard typography through `Theme.of(context).textTheme`:

| Design style | Flutter TextTheme property |
| --- | --- |
| Display/Large | displayLarge |
| Heading/H1 | headlineLarge |
| Heading/H2 | headlineMedium |
| Heading/H3 | headlineSmall |
| Body/Large | bodyLarge |
| Body/Medium | bodyMedium |
| Label/Large | labelLarge |
| Label/Small | labelSmall |
| Caption/Default | bodySmall |

App-level controls can call `context.read<ThemeCubit>().setThemeMode(mode)`.
Feature widgets must receive a callback from the app composition layer
instead of importing `app/`. No theme settings screen has been added yet.
