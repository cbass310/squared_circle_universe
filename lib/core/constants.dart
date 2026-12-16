// Shared UI & Layout Constants for Squared Circle Tycoon (v1.1)

/// Compile-time flag for the 4-week browser demo (`--dart-define=DEMO_MODE=true`).
const bool kDemoMode = bool.fromEnvironment('DEMO_MODE', defaultValue: false);

/// Maximum playable weeks in browser demo mode (inclusive of the Week 4 PPV).
const int kDemoMaxWeeks = 4;

/// Storefront links shown in the browser demo banner and Demo Complete modal.
const String kSteamStoreUrl =
    'https://store.steampowered.com/search/?term=Squared+Circle+Tycoon';
const String kItchStoreUrl =
    'https://terminal-software.itch.io/squared-circle-tycoon';
const String kAppStoreUrl =
    'https://apps.apple.com/search?term=Squared+Circle+Tycoon';

/// Standardized responsive breakpoint between Desktop/Tablet split view
/// and Mobile stacked layout.
const double kDesktopBreakpoint = 768.0;

/// Compact desktop height threshold (e.g. 1280x720 Windows default).
const double kCompactDesktopHeight = 760.0;
