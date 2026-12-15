# Wings Browser — Brave-inspired Ivory UI
Status: design specification and icon assets; native implementation pending.
Base: wings/v0.1. Preserve Chromium sandbox, origin indicators, permissions and incognito isolation.

## Design tokens
Light canvas #FFFFFF, chrome #F5F5F5, border #E5E5E5, secondary text #737373, primary #171717.
Dark canvas #171717, chrome #202020, border #383838, primary #F5F5F5, secondary #B5B5B5.
Use Android system sans-serif, 4dp spacing grid, 8dp corners, 44–48dp touch targets (48dp preferred), 32–36dp visual controls with larger hit areas where possible. No backdrop blur, continuous animation or web-rendered native chrome. Respect system animation and accessibility settings.

## Product direction
Brave desktop-inspired native navigation, not a Brave engine fork. Monochrome Ivory, horizontal or vertical tabs, optional sidebar, no rewards, wallet, sponsored content or bundled paid services. Preserve Titanium extension support.

## Zoom and density
- Page zoom: target 50–200%, default 100%; native Chromium page zoom, per-origin persistence and global default. Menu minus/plus/reset, Ctrl+Plus, Ctrl+Minus, Ctrl+0, and optional Ctrl+mouse wheel. Keep pinch gestures distinct and do not fake page zoom by changing user agent.
- Interface zoom: target 75–125%, default 100%; scale native toolbar, tab strip, side panel, menus and icons independently of page content. Preserve accessibility font scale, safe areas, and minimum accessible hit targets; constrain scaling if controls would clip. No global Android display density changes.
- Text zoom: target 75–200%, default 100%; use native accessibility/text scaling where supported. Document limitations for fixed-layout pages and interactions with page zoom.
- Expose all three under Settings > Appearance > Zoom & density; page zoom also in overflow menu. Reset independently. Persist normal profile preferences, avoid leaking private site preferences from incognito. Validate extension popups and genuine security UI at every scale.

## Navigation
Default horizontal tabs on tablet. Optional persistent vertical sidebar; collapsible to icons, resizable, keyboard accessible. Both views share the same native tab model, including groups, pinned tabs, incognito separation and session restoration. Never duplicate web contents merely to change tab layout.
Toolbar: back, forward, reload/stop, address bar with genuine security indicator, bookmark, pinned extensions, extensions menu, downloads, overflow. Keep permission prompts and security indicators intact.
Bookmark bar optional in landscape; adaptive layout for narrow windows. Do not force desktop UA globally without user control.
New tab: monochrome Wings mark, search/address entry, editable local shortcuts; no promotional feeds by default.
Appearance: light, dark, system; tab position horizontal or vertical; compact mode; bookmark bar toggle. Persist settings per applicable native profile.
Extensions: retain Titanium installation and permission flows, native popups, pin controls, chrome://extensions.
Keyboard: Ctrl+T/W/L/F/D/J/H, Ctrl+Tab, Ctrl+Shift+T, F5; implement only missing shortcuts, avoid conflicts with websites and Android.

## Implementation sequence
1. Branding assets (SVG and Android themed vector).
2. Locate version-matched Chromium resources and product strings after source sync. Apply targeted native patches, not broad global replacements.
3. Implement native appearance tokens and adaptive toolbar; verify contrast and incognito distinction.
4. Implement vertical tab UI backed by existing native model; persist mode. Test tab groups and accessibility.
5. Add optional compact mode and bookmark toolbar; measure responsiveness.
6. Verify extension popups, file picker, developer tools, shortcuts and downloads.
7. Build ARM64 and test on tablet before release.

## Acceptance tests
- Page zoom changes page layout without scaling toolbar; interface zoom changes browser chrome without altering page zoom. Text zoom independently affects supported text. Test per-site persistence, reset, keyboard shortcuts, rotation, incognito isolation, extension popup sizes and accessibility at range limits.
- Horizontal/vertical mode switches preserve all open tabs, active tab and navigation state.
- Rotation and split-screen do not lose tabs or clip address/security controls.
- Light/dark/system colors maintain readable contrast and focus indicators.
- Extension install, pin, popup, permissions and incognito opt-in work.
- Keyboard/mouse and touch operate without duplicate actions.
- Compare startup, RAM and scroll jank against baseline on same tablet with same websites.
- No claims of working native UI before compiled APK and device validation.

## Personal daily driver milestone
Private personal testing first; no public release or promotional launch without owner approval. Existing fork is public; do not publish APK releases. Use short-lived CI artifacts for development only; public repository artifacts are not confidential. Keep credentials out of source and logs. Before any later public distribution, review upstream GPL obligations, third-party notices, security updates and signing.

## Wings Shield
Target built-in, locally evaluated ad and tracker filtering with EasyList/EasyPrivacy-compatible lists, validated updates, per-site exceptions, standard/aggressive/off modes, popup and cookie-banner filtering where compatible. Prefer native integration or a vetted bundled open-source extension, with licensing review. Minimize anti-adblock false positives using maintained compatibility filters; do not promise invisibility or bypass subscription/access controls. Test login, checkout, banking, video and extension interactions. No browsing telemetry required.

## Media and streaming
Preserve Android MediaDrm/Widevine and Chromium EME support where legitimately available, hardware decode, licensed codecs, MSE, fullscreen and audio/video synchronization. Verify on physical tablet with authorized accounts: YouTube, Netflix, Disney+, Prime Video, Spotify, Max, Vidio and Viu. Record browser support, actual resolution, DRM errors and playback stability. No DRM circumvention, unauthorized CDM redistribution, device identity spoofing or guaranteed service support. Provide a per-site shield exception and official app fallback if browser playback is unsupported. 

## Owner's personal preset
Page zoom 85%, interface zoom 80%, text zoom 80%, horizontal tabs, Ivory light. Treat these as user-selected starting preferences; preserve accessibility constraints and independent resets.
