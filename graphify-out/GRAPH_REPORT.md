# Graph Report - canteen-coupon-system  (2026-12-26)

## Corpus Check
- 233 files · ~126,422 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 41 file(s) not represented in the graph (top: .xml 11, (none) 8, .plist 4)

## Summary
- 3332 nodes · 5302 edges · 181 communities (160 shown, 21 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS · INFERRED: 24 edges (avg confidence: 0.82)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `825b6589`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- backend.dart
- ledger.dart
- _
- app_theme.dart
- access.dart
- package:flutter_riverpod/flutter_riverpod.dart
- cache_warmer.dart
- auth_service.dart
- backup_service.dart
- _
- use_firebase.py
- device_setup_screen.dart
- store.dart
- ADR 0003 Member category and per-category menu entries
- settings_service.dart
- inventory.dart
- member_picker.dart
- Scan decision order (unknown, inactive, window, duplicate, balance)
- ../../core/errors.dart
- credential_store.dart
- member.dart
- topup_service.dart
- notification_service.dart
- providers.dart
- meal_schedule_settings_test.dart
- ops.dart
- package:flutter_riverpod/flutter_riverpod.dart
- member_service.dart
- menu_screen.dart
- palette.dart
- settings_config_screen.dart
- settings.dart
- nb_button.dart
- scanner_screen.dart
- package:flutter_test/flutter_test.dart
- shared_widgets/motion.dart
- backup_screen.dart
- nb_picker.dart
- appearance.dart
- app_logo.dart
- rules.test.js
- oklch.dart
- AppDelegate
- logging.dart
- settings_screen.dart
- static const
- ../theme/tokens.dart
- topup_screen.dart
- menu.dart
- errors.dart
- qrTypeColorsProvider
- meal_window.dart
- backup_test.dart
- main.dart
- login_screen.dart
- ConsumerWidget
- report_service.dart
- appearance_providers.dart
- bill_view.dart
- ingredient_service.dart
- app_gate.dart
- scan_service.dart
- unit_field.dart
- host_setup_screen.dart
- welcome_screen.dart
- messages.dart
- session_memory.dart
- user_service.dart
- labels.dart
- State
- appearance_screen.dart
- nb_text_field.dart
- reports_screen.dart
- StatelessWidget
- auth_frame.dart
- theme_preview.dart
- backendProvider
- nb_group.dart
- ConsumerState
- with
- theme/motion.dart
- List
- fake_backend.dart
- locale_store.dart
- bool get
- refunds_screen.dart
- ../../app/providers.dart
- typography.dart
- setup_screens_test.dart
- l10n_parity_test.dart
- build
- credential_store_test.dart
- _
- pubspec.yaml
- DEVELOPER_GUIDE.md
- package:tiffin/domain/settings.dart
- access_models.dart
- backendProvider
- MainActivity.kt
- meal_type.dart
- menu_service.dart
- Tiffin at a glance
- canteen_book.dart
- @immutable
- link_account_dialog.dart
- theme_catalog.dart
- ADR 0001 Runtime theming and data portability
- dependencies
- sentinels.dart
- Developer guide
- .tiffin backup (zip + data.json) and LegacyImport
- member_entity (student/staff one data type)
- Top-ups and PDF billing (cash/UPI)
- expenses_screen.dart
- Engineering standards
- Mobile-first responsive engineering
- iOS launch screen assets note
- clay.dart
- package:flutter/material.dart
- xlsx_writer.dart
- firestore.rules security boundary
- Theme Spec
- neobrutal.dart
- number_input.dart
- ADR 0006 — Many canteens in one shared Firebase project
- frost.dart
- purchase_schedule_service.dart
- ADR 0007 — Plain-language, traceable, leak-free errors
- Logging — reading what the app did
- Diagrams
- Errors — for developers and for whoever troubleshoots
- build
- _ConfigFormState
- register_android_keys.sh
- AppText
- BillingService
- resetForTest
- TiffinTokensContext
- pull_logs.sh
- multi_method_auth_test.dart
- online_auth_test.dart
- qr_print_preview_screen.dart
- online_auth.dart
- shape.dart
- accessServiceProvider
- qr_sheet_pdf.dart
- anytime_scan_test.dart
- category_palette.dart
- settings_service_test.dart
- category_color_picker.dart
- List
- @immutable
- meal_mode_bar.dart
- sign_in_methods_sheet.dart
- Plan — Anytime meals (ADR 0009)
- Fake
- dart:typed_data
- frosted_panel.dart
- build
- list_search.dart
- ConsumerState
- build
- CustomPainter
- TiffinTokensContext
- qr_print_settings_provider.dart
- untitled.md
- Store
- analyzer
- updates
- Map
- locale_providers.dart
- neobrutal.dart
- _ChargeTabState
- _ScannerScreenState
- tags
- DocumentReference

## God Nodes (most connected - your core abstractions)
1. `_` - 76 edges
2. `backendProvider` - 53 edges
3. `_` - 48 edges
4. `_` - 35 edges
5. `dependencies` - 27 edges
6. `Store` - 20 edges
7. `sessionProvider` - 17 edges
8. `Plan — Anytime meals (ADR 0009)` - 16 edges
9. `accessServiceProvider` - 15 edges
10. `ErrorNotice` - 15 edges

## Surprising Connections (you probably didn't know these)
- `CI workflow (analyze-test, rules-test, build-apk, build-ios)` --references--> `firestore.rules emulator tests`  [INFERRED]
  .github/workflows/ci.yml → tool/rules-test/README.md
- `Words live in the UI, never in the data` --conceptually_related_to--> `l10n.yaml (AppText from app_en.arb)`  [INFERRED]
  docs/adr/0005-firebase-offline-first.md → l10n.yaml
- `Dependabot weekly pub and actions updates` --conceptually_related_to--> `dependencies`  [INFERRED]
  .github/dependabot.yml → pubspec.yaml
- `dependencies` --references--> `ADR 0005 Firebase offline-first, LAN host retired`  [EXTRACTED]
  pubspec.yaml → docs/adr/0005-firebase-offline-first.md
- `dependencies` --references--> `PRD §15 Firebase offline-first (v3)`  [EXTRACTED]
  pubspec.yaml → docs/PRD.md

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Schema evolution v6-v8** — docs_adr_0002_kitchen_setup_and_numeric_recipe_quantities_schema_v6, docs_adr_0003_member_category_and_per_category_menu_entries_schema_v7, docs_adr_0004_ingredient_inventory_and_alerts_schema_v8 [EXTRACTED 0.95]
- **Offline-first Firestore design** — docs_adr_0005_firebase_offline_first_write_batches, docs_adr_0005_firebase_offline_first_cache_warmer, docs_adr_0005_firebase_offline_first_duplicate_scan_id, firestore_rules [EXTRACTED 1.00]
- **CI quality gates** — github_workflows_ci_pipeline, analysis_options_lints, dart_test_tool_tag, tool_rules_test_readme_rules_tests, l10n_yaml_config [INFERRED 0.85]

## Communities (181 total, 21 thin omitted)

### Community 0 - "backend.dart"
Cohesion: 0.02
Nodes (89): addExpense, addManualPurchaseItem, addMenuEntry, adjustIngredientStock, adoptOnline, auth, backups, billing (+81 more)

### Community 1 - "ledger.dart"
Cohesion: 0.04
Nodes (50): amount, anytimeUnits, anytimeUnitsFromJson, balancesAfter, breakfastUnits, brunchUnits, code, createdAt (+42 more)

### Community 2 - "_"
Cohesion: 0.08
Nodes (19): _, borderWidth, color, copyWith, full, lerp, _lerpPalette, lg (+11 more)

### Community 3 - "app_theme.dart"
Cohesion: 0.13
Nodes (12): base, border, buildTiffinTheme, color, copyWith, motion, _NoTransitionBuilder, reduceTransparency (+4 more)

### Community 4 - "access.dart"
Cohesion: 0.06
Nodes (28): _app, approve, _auth, createOnlineAccount, _device, devices, ensureIdentity, _fileRequest (+20 more)

### Community 5 - "package:flutter_riverpod/flutter_riverpod.dart"
Cohesion: 0.06
Nodes (26): Device, OnlineAccount, delivered, device, email, onlineRefused, pending, removed (+18 more)

### Community 6 - "cache_warmer.dart"
Cohesion: 0.11
Nodes (14): CacheWarmer, hashCode, _log, online, operator, pending, _publish, start (+6 more)

### Community 7 - "auth_service.dart"
Cohesion: 0.05
Nodes (38): authenticate, _constantTimeEquals, createInitialAdmin, createSession, deleteSession, expiresAt, fromJson, hashPassword (+30 more)

### Community 8 - "backup_service.dart"
Cohesion: 0.05
Nodes (34): appVersion, BackupContents, BackupService, _batchSize, collections, createdAt, dataEntry, _decrypt (+26 more)

### Community 9 - "_"
Cohesion: 0.04
Nodes (45): _, actionLabel, build, categories, centered, color, context, copyErrorCode (+37 more)

### Community 10 - "use_firebase.py"
Cohesion: 0.10
Nodes (8): route(), Svg, current(), die(), main(), options(), read_android(), read_ios()

### Community 11 - "device_setup_screen.dart"
Cohesion: 0.15
Nodes (11): _busy, createState, dispose, _email, _error, _name, _online, _password (+3 more)

### Community 12 - "store.dart"
Cohesion: 0.05
Nodes (38): batch, cached, cachedDoc, canteenDoc, canteenId, Col, commit, data (+30 more)

### Community 14 - "settings_service.dart"
Cohesion: 0.05
Nodes (37): anytimeMeals, appearanceMode, appearanceMotion, appearanceTheme, appName, availableTimezones, changedFields, _checkAnytimeMeals (+29 more)

### Community 15 - "inventory.dart"
Cohesion: 0.06
Nodes (29): createdAt, date, dishName, formatQuantity, fromJson, id, ingredientId, ingredientName (+21 more)

### Community 16 - "member_picker.dart"
Cohesion: 0.06
Nodes (32): _all, build, categories, category, className, contains, _createNew, createState (+24 more)

### Community 17 - "Scan decision order (unknown, inactive, window, duplicate, balance)"
Cohesion: 0.20
Nodes (10): CacheWarmer and Store.cached, Scan doc id {member}_{day}_{meal} create-only, Writes as WriteBatch (Store.commit), FieldValue.increment, Grace allowance (via_grace), Menu planning, recipes, purchase schedule, inventory, Server-enforced one scan per member per meal per day, Scan reversal within window, Scan decision order (unknown, inactive, window, duplicate, balance) (+2 more)

### Community 18 - "../../core/errors.dart"
Cohesion: 0.15
Nodes (11): adjustStock, _col, create, delete, _get, IngredientService, list, _log (+3 more)

### Community 19 - "credential_store.dart"
Cohesion: 0.07
Nodes (27): baseUrl, forgetEverything, forgetHost, forgetLogin, fromJson, hostId, invalidateToken, _key (+19 more)

### Community 20 - "member.dart"
Cohesion: 0.06
Nodes (31): anytime, balances, breakfast, brunch, byMeal, category, className, createdAt (+23 more)

### Community 21 - "topup_service.dart"
Cohesion: 0.11
Nodes (15): BillingService, upiPaymentUri, _billing, _col, confirmPayment, create, getById, list (+7 more)

### Community 22 - "notification_service.dart"
Cohesion: 0.11
Nodes (15): _col, dismiss, generateDue, _headcountOverrun, listFor, _lowStock, NotificationService, _prepReminders (+7 more)

### Community 23 - "providers.dart"
Cohesion: 0.09
Nodes (19): accounts, app, backend, cacheWarmerProvider, canteen, db, devices, _emulatorHost (+11 more)

### Community 24 - "meal_schedule_settings_test.dart"
Cohesion: 0.08
Nodes (19): Backend, main, b, draft, main, tea, b, main (+11 more)

### Community 25 - "ops.dart"
Cohesion: 0.07
Nodes (26): amount, AppNotification, category, createdAt, createdBy, date, description, ExpenseDraft (+18 more)

### Community 26 - "package:flutter_riverpod/flutter_riverpod.dart"
Cohesion: 0.06
Nodes (29): Ingredient, PurchaseScheduleItem, Recipe, _dateRow, _explainEmptyGenerate, _generate, _togglePurchased, allIngredients (+21 more)

### Community 27 - "member_service.dart"
Cohesion: 0.08
Nodes (25): balanceDelta, BulkFailure, BulkResult, _cleanCategory, _col, create, createBulk, created (+17 more)

### Community 28 - "menu_screen.dart"
Cohesion: 0.07
Nodes (27): catalogue, _categoriesProvider, _cell, _dateOnly, day, end, entries, entryCountByDay (+19 more)

### Community 29 - "palette.dart"
Cohesion: 0.08
Nodes (24): accent, accept, border, brightness, ink, inkMuted, isDark, on (+16 more)

### Community 30 - "settings_config_screen.dart"
Cohesion: 0.08
Nodes (25): SettingsSnapshot, _appName, _breakfastPrice, _brunchPrice, build, _busy, _ConfigForm, _ConfigFormState (+17 more)

### Community 31 - "settings.dart"
Cohesion: 0.04
Nodes (44): active, activeAnytimeMeals, AnytimeMeal, anytimeMeals, appearanceMode, appearanceMotion, appearanceTheme, appName (+36 more)

### Community 32 - "nb_button.dart"
Cohesion: 0.09
Nodes (20): background, build, busy, foreground, icon, intensity, label, NbButton (+12 more)

### Community 33 - "scanner_screen.dart"
Cohesion: 0.07
Nodes (24): ScanResult, _busy, _CameraProblem, _CameraProblemState, catalogue, _clear, color, _controller (+16 more)

### Community 34 - "package:flutter_test/flutter_test.dart"
Cohesion: 0.13
Nodes (7): main, records, sub, text, dir, logFile, main

### Community 35 - "shared_widgets/motion.dart"
Cohesion: 0.08
Nodes (22): _animation, build, child, _controller, createState, curve, delay, dispose (+14 more)

### Community 36 - "backup_screen.dart"
Cohesion: 0.10
Nodes (18): BackupManifest, backups, build, _busy, bytes, _confirm, count, createState (+10 more)

### Community 37 - "nb_picker.dart"
Cohesion: 0.10
Nodes (19): build, child, createState, dispose, emptyHint, _filter, initState, label (+11 more)

### Community 38 - "appearance.dart"
Cohesion: 0.09
Nodes (22): appName, brightness, copyWith, defaults, enforced, fromWire, hostId, isIdentified (+14 more)

### Community 39 - "app_logo.dart"
Cohesion: 0.10
Nodes (18): AppLogo, AppWordmark, border, borderWidth, build, _couponPath, fill, ink (+10 more)

### Community 40 - "rules.test.js"
Cohesion: 0.10
Nodes (15): ADR-0005, firebase, @firebase/rules-unit-testing, firebase-tools, description, devDependencies, firebase@13.0.0, @firebase/rules-unit-testing@6.0.0 (+7 more)

### Community 41 - "oklch.dart"
Cohesion: 0.04
Nodes (39): _alphabet, chunk, ErrorNotice, _log, message, newReferenceCode, _random, ref (+31 more)

### Community 42 - "AppDelegate"
Cohesion: 0.11
Nodes (6): Flutter, AppDelegate, SceneDelegate, RunnerTests, UIKit, XCTest

### Community 43 - "logging.dart"
Cohesion: 0.06
Nodes (23): _append, AppLogger, _bytesWritten, configure, _configured, defaultLevel, flush, formatRecord (+15 more)

### Community 44 - "settings_screen.dart"
Cohesion: 0.10
Nodes (11): sessionMemoryProvider, initState, _submit, _confirmReset, _confirmSignOut, createState, dispose, _field (+3 more)

### Community 45 - "static const"
Cohesion: 0.25
Nodes (6): _android, demo, _ios, options, projectId, SharedProject

### Community 46 - "../theme/tokens.dart"
Cohesion: 0.13
Nodes (4): icon, label, onTap, _PrimaryTile

### Community 47 - "topup_screen.dart"
Cohesion: 0.09
Nodes (18): PaymentMethod, _amount, _anytime, _busy, _canSubmit, createState, label, _log (+10 more)

### Community 48 - "menu.dart"
Cohesion: 0.10
Nodes (17): category, color, createdAt, createdBy, date, description, fromJson, headcount (+9 more)

### Community 49 - "errors.dart"
Cohesion: 0.18
Nodes (13): AppException, args, AuthException, code, ConflictException, ErrorCode, ForbiddenException, InternalException (+5 more)

### Community 50 - "qrTypeColorsProvider"
Cohesion: 0.33
Nodes (7): _MemberTile, _showQr, _layoutTab, _membersTab, _preview, qrPrintSettingsProvider, qrTypeColorsProvider

### Community 51 - "meal_window.dart"
Cohesion: 0.09
Nodes (21): _asMinutes, contains, currentMealType, dayBounds, end, HhMm, hour, isAfter (+13 more)

### Community 52 - "backup_test.dart"
Cohesion: 0.10
Nodes (13): b, db, dir, file, _legacyBackup, main, manifest, member (+5 more)

### Community 53 - "main.dart"
Cohesion: 0.11
Nodes (9): crashText, details, _FriendlyErrorWidget, main, prefs, priorOnError, ref, _StartupFailed (+1 more)

### Community 54 - "login_screen.dart"
Cohesion: 0.11
Nodes (19): savedLoginsForHostProvider, build, _busy, _confirm, createState, dispose, _error, initialUsername (+11 more)

### Community 55 - "ConsumerWidget"
Cohesion: 0.22
Nodes (14): devicesProvider, pendingJoinsProvider, sessionProvider, AdminDashboard, build, build, PurchaseScheduleScreen, _scheduleProvider (+6 more)

### Community 56 - "report_service.dart"
Cohesion: 0.07
Nodes (21): _col, create, list, _log, RefundService, _rejectOverRefund, _settings, _store (+13 more)

### Community 57 - "appearance_providers.dart"
Cohesion: 0.14
Nodes (14): AppearanceController, appearancePolicyProvider, appearanceStoreProvider, build, device, _save, setMode, setMotion (+6 more)

### Community 58 - "bill_view.dart"
Cohesion: 0.13
Nodes (13): Member, appName, billPdfFrom, BillView, build, catalogue, doc, image (+5 more)

### Community 59 - "ingredient_service.dart"
Cohesion: 0.05
Nodes (37): _, card, cardHeight, cardsPerPage, cardWidth, cellOrigin, columns, copyWith (+29 more)

### Community 60 - "app_gate.dart"
Cohesion: 0.10
Nodes (4): error, _Failed, onRetry, stack

### Community 61 - "scan_service.dart"
Cohesion: 0.08
Nodes (19): Json, _freshOrNull, lockId, _log, _notifications, _platesCost, processScan, recentScans (+11 more)

### Community 62 - "unit_field.dart"
Cohesion: 0.15
Nodes (13): build, createState, _custom, _customSentinel, dispose, _emit, initial, initState (+5 more)

### Community 63 - "host_setup_screen.dart"
Cohesion: 0.13
Nodes (13): build, _busy, _confirm, createState, dispose, _error, HostSetupScreen, _HostSetupScreenState (+5 more)

### Community 64 - "welcome_screen.dart"
Cohesion: 0.11
Nodes (16): _busy, canteens, _code, _create, createState, dispose, _email, _error (+8 more)

### Community 65 - "messages.dart"
Cohesion: 0.12
Nodes (12): _appError, _authError, confirmWordMatches, describeError, errorText, _expected, _firestoreError, _knownText (+4 more)

### Community 66 - "session_memory.dart"
Cohesion: 0.12
Nodes (13): credentialStoreProvider, forgetEverything, forgetLogin, greeting, _log, _ref, remember, savedHostsProvider (+5 more)

### Community 67 - "user_service.dart"
Cohesion: 0.10
Nodes (15): bootstrap, configure, getInstance, AuthService, _auth, create, delete, list (+7 more)

### Community 68 - "labels.dart"
Cohesion: 0.11
Nodes (16): categoryColorName, mealLabel, mealName, memberTypeLabel, money, number, paymentMethodLabel, paymentStatusLabel (+8 more)

### Community 69 - "State"
Cohesion: 0.16
Nodes (16): _MmField, _MmFieldState, _MealDialog, _MealDialogState, _RestoreConfirmDialog, _RestoreConfirmDialogState, _AddEmailMethodDialog, _AddEmailMethodDialogState (+8 more)

### Community 70 - "appearance_screen.dart"
Cohesion: 0.12
Nodes (12): appearance, _apply, _busy, createState, enabled, _EnforceCard, _EnforceCardState, enforced (+4 more)

### Community 71 - "nb_text_field.dart"
Cohesion: 0.13
Nodes (12): autofocus, build, controller, errorText, formatters, hint, keyboardType, label (+4 more)

### Community 72 - "reports_screen.dart"
Cohesion: 0.17
Nodes (10): build, _busy, createState, _exportReport, _pickRange, _range, ReportsScreen, _ReportsScreenState (+2 more)

### Community 73 - "StatelessWidget"
Cohesion: 0.15
Nodes (12): _DayPanel, _MonthGrid, TopUpScreen, _MessageOverlay, _ResultOverlay, _ReticleOverlay, NbMemberField, AsyncView (+4 more)

### Community 74 - "auth_frame.dart"
Cohesion: 0.12
Nodes (15): action, AuthFrame, body, build, _CanteenBar, canteenName, error, _ErrorLine (+7 more)

### Community 75 - "theme_preview.dart"
Cohesion: 0.17
Nodes (9): brightness, build, enabled, id, _Miniature, onTap, selected, ThemePreviewCard (+1 more)

### Community 76 - "backendProvider"
Cohesion: 0.09
Nodes (23): menuCategoriesProvider, build, _busy, _category, _CategoryField, _className, createState, existing (+15 more)

### Community 77 - "nb_group.dart"
Cohesion: 0.12
Nodes (15): build, child, children, danger, icon, NbGroup, NbListRow, NbRow (+7 more)

### Community 78 - "ConsumerState"
Cohesion: 0.08
Nodes (19): build, createState, dispose, _onTab, _tabs, BrandSplash, build, message (+11 more)

### Community 79 - "with"
Cohesion: 0.05
Nodes (46): name, runs-on, steps, if, name, needs, runs-on, steps (+38 more)

### Community 80 - "theme/motion.dart"
Cohesion: 0.17
Nodes (9): curve, entrance, fast, isStill, normal, page, pressScale, staggerStep (+1 more)

### Community 81 - "List"
Cohesion: 0.17
Nodes (7): actions, body, build, error, icon, NoticeScreen, title

### Community 82 - "fake_backend.dart"
Cohesion: 0.11
Nodes (12): Role, main, db, main, phone, backend, db, deviceRole (+4 more)

### Community 83 - "locale_store.dart"
Cohesion: 0.18
Nodes (8): code, fromCode, _key, locale, nativeName, _prefs, read, write

### Community 84 - "bool get"
Cohesion: 0.20
Nodes (7): canBill, canScan, canUsePurchaseSchedule, fromWire, isAdmin, scanner, wire

### Community 85 - "refunds_screen.dart"
Cohesion: 0.14
Nodes (13): 1. A meal is identified by a string id. The three built-ins keep theirs., 2. The catalogue lives in the settings document, 3. Balances: the member map just gains keys, 4. Top-ups and refunds: built-ins stay flat, anytime units go in one map, 5. The scan: the operator picks an anytime meal on the scanner, and it stays picked, 6. Rules: a scanner phone may lower exactly one balance, the one it names, 7. Planning and categorising, 8. Reports and exports (+5 more)

### Community 86 - "../../app/providers.dart"
Cohesion: 0.08
Nodes (26): anytimeMealsProvider, Refund, RefundDraft, ScanRecord, Topup, _activeMembersProvider, build, _form (+18 more)

### Community 87 - "typography.dart"
Cohesion: 0.22
Nodes (7): body, display, family, heading, label, onColor, scale

### Community 88 - "setup_screens_test.dart"
Cohesion: 0.05
Nodes (22): main, render, size, main, main, fieldFor, main, app (+14 more)

### Community 90 - "build"
Cohesion: 0.39
Nodes (9): appearanceIsEnforcedProvider, deviceAppearanceProvider, effectiveAppearanceProvider, hostGreetingProvider, deviceLocaleProvider, build, TiffinApp, AppearanceScreen (+1 more)

### Community 91 - "credential_store_test.dart"
Cohesion: 0.07
Nodes (27): aspectRatio, build, canteenName, card, categoryName, color, hashCode, image (+19 more)

### Community 92 - "_"
Cohesion: 0.22
Nodes (6): _, AppConfig, appVersion, logFileBackupCount, logFileMaxBytes, notificationPollInterval

### Community 93 - "pubspec.yaml"
Cohesion: 0.06
Nodes (34): color, image, description, dev_dependencies, fake_cloud_firestore, firebase_auth_mocks, flutter_launcher_icons, flutter_lints (+26 more)

### Community 94 - "DEVELOPER_GUIDE.md"
Cohesion: 0.30
Nodes (6): 0008 — Feature-grouped folders; tests mirror lib/, PRD — Tiffin unit-based canteen coupon system, PRD §14 Neobrutalism visual theme, Documentation, Tiffin User Guide (v3), Tiffin canteen coupon system (v3)

### Community 95 - "package:tiffin/domain/settings.dart"
Cohesion: 0.10
Nodes (13): didChangeAppLifecycleState, LifecycleLogger, _log, main, en, keys, load, main (+5 more)

### Community 96 - "access_models.dart"
Cohesion: 0.05
Nodes (38): Access, account, ApprovedDevice, code, delivered, email, fromJson, isActive (+30 more)

### Community 97 - "backendProvider"
Cohesion: 0.08
Nodes (28): backendProvider, login, resumeWithToken, _adjustStock, build, ingredientsProvider, IngredientsTab, lowAt (+20 more)

### Community 99 - "meal_type.dart"
Cohesion: 0.25
Nodes (5): brunch, fromWire, MealType, tryWire, wire

### Community 100 - "menu_service.dart"
Cohesion: 0.12
Nodes (15): addEntry, _categories, createCategory, deleteCategory, deleteEntry, _entries, entryId, listCategories (+7 more)

### Community 101 - "Tiffin at a glance"
Cohesion: 0.20
Nodes (10): Controls, and what to know, Decisions already made, Glossary, How a day works, How it is built, Tiffin at a glance, What it is, Where it stands (+2 more)

### Community 102 - "canteen_book.dart"
Cohesion: 0.10
Nodes (18): activate, active, activeCode, build, CanteenBook, CanteenBookState, canteens, code (+10 more)

### Community 103 - "@immutable"
Cohesion: 0.18
Nodes (9): startFromBackupProvider, BackupScreen, _BackupScreenState, build, child, createState, initState, OpenBackupOnce (+1 more)

### Community 104 - "link_account_dialog.dart"
Cohesion: 0.06
Nodes (29): build, _confirm, createState, dispose, _email, _error, initialEmail, _password (+21 more)

### Community 105 - "theme_catalog.dart"
Cohesion: 0.20
Nodes (5): defaultTheme, fromWire, TiffinThemeId, tokens, wire

### Community 107 - "dependencies"
Cohesion: 0.07
Nodes (30): ADR 0005 Firebase offline-first, LAN host retired, PRD §13 LAN host architecture (superseded), PRD §15 Firebase offline-first (v3), Dependabot weekly pub and actions updates, dependencies, archive, cloud_firestore, collection (+22 more)

### Community 109 - "Developer guide"
Cohesion: 0.25
Nodes (8): Developer guide, Docs map, Layers (`lib/`), Rules to know before your first change, Run it, Shape of the system, Typical changes, Verify before you say done

### Community 113 - "expenses_screen.dart"
Cohesion: 0.10
Nodes (19): MenuCategory, AppUser, Expense, ProfitSummary, build, _categoriesProvider, _form, MenuCategoriesScreen (+11 more)

### Community 118 - "Engineering standards"
Cohesion: 0.10
Nodes (18): backend, build, categories, _category, createState, dispose, _filters, members (+10 more)

### Community 119 - "Mobile-first responsive engineering"
Cohesion: 0.09
Nodes (21): CardPreset, PaperPreset, SheetPlan, build, cardCount, _cardLabel, _controller, createState (+13 more)

### Community 122 - "clay.dart"
Cohesion: 0.25
Nodes (6): buildClay, dark, ground, ink, _light, palette

### Community 123 - "package:flutter/material.dart"
Cohesion: 0.29
Nodes (6): buildClean, dark, ground, ink, _light, palette

### Community 124 - "xlsx_writer.dart"
Cohesion: 0.12
Nodes (15): add, build, _columnName, _contentTypes, _escape, headers, name, _rootRels (+7 more)

### Community 125 - "firestore.rules security boundary"
Cohesion: 0.20
Nodes (11): analysis_options.yaml strict lints, dart_test.yaml tool tag, Approved phones, offline accounts, optional online accounts, Runtime Firebase config import (FirebaseConfig), Roles: admin, counter, scanner, firestore.rules security boundary, CI workflow (analyze-test, rules-test, build-apk, build-ios), l10n.yaml (AppText from app_en.arb) (+3 more)

### Community 126 - "Theme Spec"
Cohesion: 0.29
Nodes (6): Clay theme, Clean theme, Frost theme, Neobrutal theme, OKLCH palettes, Theme Spec

### Community 127 - "neobrutal.dart"
Cohesion: 0.10
Nodes (18): _anytime, _breakfast, _brunch, build, catalogue, categories, createState, dispose (+10 more)

### Community 128 - "number_input.dart"
Cohesion: 0.11
Nodes (11): _controller, device, dispose, failFast, _initial, main, pumpScreen, rejectLate (+3 more)

### Community 129 - "ADR 0006 — Many canteens in one shared Firebase project"
Cohesion: 0.33
Nodes (5): ADR 0006 — Many canteens in one shared Firebase project, Consequences, Context, Decision, Rejected

### Community 130 - "frost.dart"
Cohesion: 0.25
Nodes (6): buildFrost, dark, ground, ink, _light, palette

### Community 131 - "purchase_schedule_service.dart"
Cohesion: 0.10
Nodes (17): addManual, _col, deleteItem, generate, list, PurchaseScheduleService, _roundUp2, _store (+9 more)

### Community 132 - "ADR 0007 — Plain-language, traceable, leak-free errors"
Cohesion: 0.40
Nodes (5): ADR 0007 — Plain-language, traceable, leak-free errors, Consequences, Context, Decision, Rejected

### Community 133 - "Logging — reading what the app did"
Cohesion: 0.40
Nodes (5): Behaviour, Getting the file, Logging — reading what the app did, Reading it, What gets logged for free

### Community 134 - "Diagrams"
Cohesion: 0.50
Nodes (4): Changing one, Diagrams, Keeping them true, Why generated SVG, not GIF or Mermaid

### Community 135 - "Errors — for developers and for whoever troubleshoots"
Cohesion: 0.50
Nodes (4): Adding an error (developer), Errors — for developers and for whoever troubleshoots, Finding a failure by code (operator / IT), Where a failure surfaces

### Community 136 - "build"
Cohesion: 0.67
Nodes (4): onlineAccountsEnabledProvider, onlineAccountsProvider, build, OnlineAccountsScreen

### Community 137 - "_ConfigFormState"
Cohesion: 0.10
Nodes (18): notificationsProvider, syncStateProvider, writeRejectionsProvider, build, actions, build, child, NbAppBar (+10 more)

### Community 138 - "register_android_keys.sh"
Cohesion: 0.83
Nodes (3): fingerprints(), prop(), register_android_keys.sh script

### Community 140 - "BillingService"
Cohesion: 0.20
Nodes (5): commit, main, noSuchMethod, _offlineStore, _RefusedBatch

### Community 141 - "resetForTest"
Cohesion: 0.12
Nodes (15): _active, AnytimeMealsSection, build, _busy, createState, _edit, _error, _group (+7 more)

### Community 142 - "TiffinTokensContext"
Cohesion: 0.10
Nodes (10): main, main, plan, main, open, read, writer, card (+2 more)

### Community 144 - "multi_method_auth_test.dart"
Cohesion: 0.09
Nodes (19): _FakeUser, _controller, _currentUser, email, existingEmailUser, _FakeUser, getIdToken, isAnonymous (+11 more)

### Community 145 - "online_auth_test.dart"
Cohesion: 0.08
Nodes (23): calls, _controller, createUserWithEmailAndPassword, _currentUser, email, getIdToken, isAnonymous, linkWithCredential (+15 more)

### Community 146 - "qr_print_preview_screen.dart"
Cohesion: 0.12
Nodes (12): PrintSettings, build, _buildPdf, cards, createState, dispose, _done, _pdf (+4 more)

### Community 147 - "online_auth.dart"
Cohesion: 0.09
Nodes (21): address, appleSignInEnabled, completePendingCredentialLink, credential, current, email, enabledSignInProviders, expected (+13 more)

### Community 148 - "shape.dart"
Cohesion: 0.14
Nodes (11): borderBase, borderBold, borderHair, chromeBlur, chromeOpacity, innerHighlight, isTranslucent, opaque (+3 more)

### Community 149 - "accessServiceProvider"
Cohesion: 0.26
Nodes (15): canteenBookProvider, accessServiceProvider, identityChangesProvider, identityProvider, setupErrorProvider, build, _DeviceSetupScreenState, _join (+7 more)

### Community 150 - "qr_sheet_pdf.dart"
Cohesion: 0.14
Nodes (9): buildQrSheetPdf, compress, doc, _drawCutMarks, format, length, mm, perPage (+1 more)

### Community 151 - "anytime_scan_test.dart"
Cohesion: 0.09
Nodes (17): at, main, windows, b, main, student, json, main (+9 more)

### Community 152 - "category_palette.dart"
Cohesion: 0.18
Nodes (7): argb, cardColorFor, color, fromArgb, kNeutralCardColor, _oklch, Oklch

### Community 153 - "settings_service_test.dart"
Cohesion: 0.22
Nodes (7): b, code, copyWithId, juice, main, save, tea

### Community 154 - "category_color_picker.dart"
Cohesion: 0.14
Nodes (11): build, CategoryColorPicker, chosen, fill, label, name, onChanged, onTap (+3 more)

### Community 155 - "List"
Cohesion: 0.18
Nodes (8): field, juice, main, pump, save, saved, tea, text

### Community 156 - "@immutable"
Cohesion: 0.22
Nodes (7): SyncState, QrCardData, MotionTokens, TiffinPalette, TiffinShape, TiffinTokens, TiffinTypography

### Community 157 - "meal_mode_bar.dart"
Cohesion: 0.22
Nodes (7): build, catalogue, _key, liveMode, MealModeBar, onSelect, selected

### Community 158 - "sign_in_methods_sheet.dart"
Cohesion: 0.12
Nodes (18): canteenServiceProvider, _go, _addEmail, _addLabel, _addProvider, _busy, createState, _error (+10 more)

### Community 159 - "Plan — Anytime meals (ADR 0009)"
Cohesion: 0.12
Nodes (16): Order and lanes, Plan — Anytime meals (ADR 0009), Risks, S10 — Menu planning, S11 — Report columns, S12 — Refunds with anytime units (after the ledger agent), S13 — Docs and code map, S1 — Rules: a scanner phone lowers only the one balance it names (+8 more)

### Community 160 - "Fake"
Cohesion: 0.15
Nodes (13): _App, _FakeApp, _FakeAuth, _FakeCredential, _FakeUserCredential, _FakeUserInfo, _FakeAuth, _FakeCredential (+5 more)

### Community 161 - "dart:typed_data"
Cohesion: 0.33
Nodes (4): card, main, pixelAt, teal

### Community 162 - "frosted_panel.dart"
Cohesion: 0.25
Nodes (5): build, child, FrostedPanel, sheetBackground, t

### Community 163 - "build"
Cohesion: 0.24
Nodes (12): AppGate, build, _SignedInGate, accessProvider, backendReadyProvider, build, firebaseAppProvider, grantProvider (+4 more)

### Community 164 - "list_search.dart"
Cohesion: 0.17
Nodes (11): _accented, compareNames, every, foldForSearch, haystack, indexed, matchesQuery, out (+3 more)

### Community 165 - "ConsumerState"
Cohesion: 0.19
Nodes (10): KitchenSetupScreen, _KitchenSetupScreenState, DeviceSetupScreen, _LinkAccountDialog, _LinkAccountDialogState, ProviderButtons, _ProviderButtonsState, WelcomeScreen (+2 more)

### Community 166 - "build"
Cohesion: 0.28
Nodes (7): build, _Calendar, _menuProvider, MenuScreen, _monthProvider, _selectedDayProvider, SettingsConfigScreen

### Community 169 - "qr_print_settings_provider.dart"
Cohesion: 0.26
Nodes (11): sharedPreferencesProvider, activeCanteenProvider, StartFromBackup, SetupError, build, _key, _log, QrPrintSettingsController (+3 more)

### Community 171 - "Store"
Cohesion: 0.17
Nodes (11): Store, _col, create, delete, list, RecipeService, _rejectNonPositiveQuantities, _requireFreeDish (+3 more)

### Community 172 - "analyzer"
Cohesion: 0.18
Nodes (10): analyzer, errors, exclude, language, invalid_annotation_target, include, strict-casts, strict-raw-types (+2 more)

### Community 173 - "updates"
Cohesion: 0.18
Nodes (10): patterns, dart-dependencies, interval, updates, directory, groups, open-pull-requests-limit, package-ecosystem (+2 more)

### Community 174 - "Map"
Cohesion: 0.22
Nodes (6): CredentialStore, backing, channel, main, signIn, store

### Community 175 - "locale_providers.dart"
Cohesion: 0.29
Nodes (5): build, LocaleController, localeStoreProvider, AppLocaleId, LocaleStore

### Community 176 - "neobrutal.dart"
Cohesion: 0.29
Nodes (6): buildNeobrutal, dark, ground, ink, _light, palette

### Community 177 - "_ChargeTabState"
Cohesion: 0.40
Nodes (4): MembersScreen, build, _ChargeTab, _ChargeTabState

### Community 178 - "_ScannerScreenState"
Cohesion: 0.40
Nodes (5): scannerModeProvider, _dropRetiredMode, _onDetect, ScannerScreen, _ScannerScreenState

## Knowledge Gaps
- **1958 isolated node(s):** `XCTest`, `error`, `stack`, `onRetry`, `appearancePolicyProvider` (+1953 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 2399 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **21 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `_` connect `_` to `package:flutter_riverpod/flutter_riverpod.dart`, `../../core/errors.dart`, `member.dart`, `category_palette.dart`, `package:flutter_riverpod/flutter_riverpod.dart`, `List`, `nb_button.dart`, `frosted_panel.dart`, `oklch.dart`, `app_gate.dart`, `State`, `StatelessWidget`, `ConsumerState`, `theme/motion.dart`, `List`, `../../app/providers.dart`, `typography.dart`, `setup_screens_test.dart`, `link_account_dialog.dart`?**
  _High betweenness centrality (0.036) - this node is a cross-community bridge._
- **What connects `XCTest`, `error`, `stack` to the rest of the system?**
  _1958 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `backend.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.01904761904761905 - nodes in this community are weakly interconnected._
- **Why does `_` connect `ingredient_service.dart` to `oklch.dart`, `inventory.dart`, `qr_print_preview_screen.dart`, `bool get`, `Mobile-first responsive engineering`, `category_palette.dart`, `l10n_parity_test.dart`?**
  _High betweenness centrality (0.020) - this node is a cross-community bridge._
- **Should `ledger.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.037037037037037035 - nodes in this community are weakly interconnected._
- **Why does `Store` connect `Store` to `backend.dart`, `purchase_schedule_service.dart`, `access.dart`, `menu_service.dart`, `cache_warmer.dart`, `auth_service.dart`, `user_service.dart`, `backup_service.dart`, `store.dart`, `settings_service.dart`, `../../core/errors.dart`, `topup_service.dart`, `notification_service.dart`, `providers.dart`, `report_service.dart`, `member_service.dart`, `scan_service.dart`?**
  _High betweenness centrality (0.012) - this node is a cross-community bridge._
- **Should `_` be split into smaller, more focused modules?**
  _Cohesion score 0.08 - nodes in this community are weakly interconnected._