# Graph Report - subagent-Graphify-Code-Map-Updater-worktree-fixer-522ab671  (2026-12-10)

## Corpus Check
- 216 files · ~147,409 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 42 file(s) not represented in the graph (top: .xml 11, (none) 9, .plist 4)

## Summary
- 3012 nodes · 4808 edges · 171 communities (151 shown, 20 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 25 edges (avg confidence: 0.83)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `c720b0fe`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- backend.dart
- ledger.dart
- _
- app_theme.dart
- access.dart
- online_accounts_screen.dart
- cache_warmer.dart
- auth_service.dart
- backup_service.dart
- _
- Plan — Anytime meals (ADR 0009)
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
- ledger_test.dart
- ops.dart
- recipes_screen.dart
- member_service.dart
- menu_screen.dart
- palette.dart
- settings_config_screen.dart
- settings.dart
- nb_button.dart
- scanner_screen.dart
- error_handling_test.dart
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
- shared_project.dart
- admin_dashboard.dart
- topup_screen.dart
- menu.dart
- errors.dart
- backendProvider
- meal_window.dart
- backup_test.dart
- main.dart
- login_screen.dart
- ConsumerWidget
- report_service.dart
- appearance_providers.dart
- bill_view.dart
- _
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
- package:flutter_riverpod/flutter_riverpod.dart
- StatelessWidget
- auth_frame.dart
- theme_preview.dart
- members_screen.dart
- nb_group.dart
- ../../l10n/app_localizations.dart
- search_sort_list.dart
- theme/motion.dart
- notice_screen.dart
- devices_screen_test.dart
- locale_store.dart
- bool get
- Decision
- ../../app/providers.dart
- typography.dart
- package:flutter/material.dart
- static const
- build
- qr_card.dart
- _
- dart:typed_data
- DEVELOPER_GUIDE.md
- error_report.dart
- canteens.dart
- ingredients_screen.dart
- MainActivity.kt
- meal_type.dart
- menu_service.dart
- Tiffin at a glance
- canteen_book.dart
- ConsumerState
- provider_buttons.dart
- theme_catalog.dart
- ADR 0001 Runtime theming and data portability
- ADR 0005 Firebase offline-first, LAN host retired
- sentinels.dart
- Developer guide
- .tiffin backup (zip + data.json) and LegacyImport
- member_entity (student/staff one data type)
- Top-ups and PDF billing (cash/UPI)
- expenses_screen.dart
- qr_print_screen.dart
- qr_print_settings_form.dart
- iOS launch screen assets note
- clay.dart
- clean.dart
- xlsx_writer.dart
- firestore.rules security boundary
- Theme Spec
- refund_dialog.dart
- setup_screens_test.dart
- ADR 0006 — Many canteens in one shared Firebase project
- frost.dart
- Store
- ADR 0007 — Plain-language, traceable, leak-free errors
- Logging — reading what the app did
- Diagrams
- Errors — for developers and for whoever troubleshoots
- build
- app_shell.dart
- register_android_keys.sh
- AppText
- package:cloud_firestore/cloud_firestore.dart
- anytime_meals_section.dart
- package:flutter_test/flutter_test.dart
- pull_logs.sh
- Access
- refunds_screen.dart
- qr_print_preview_screen.dart
- package:tiffin/core/errors.dart
- shape.dart
- accessServiceProvider
- qr_sheet_pdf.dart
- anytime_scan_test.dart
- category_palette.dart
- settings_service_test.dart
- ../../l10n/labels.dart
- List
- @immutable
- meal_mode_bar.dart
- meal_mode_bar_test.dart
- ../../core/logging.dart
- FirebaseApp
- qr_card_test.dart
- frosted_panel.dart
- theme_contrast_test.dart
- menu_category_color_test.dart
- _KitchenSetupScreenState
- _ChargeTabState
- CustomPainter
- TiffinTokensContext
- PrintSettings
- untitled.md

## God Nodes (most connected - your core abstractions)
1. `_` - 76 edges
2. `backendProvider` - 53 edges
3. `_` - 48 edges
4. `_` - 35 edges
5. `Store` - 20 edges
6. `sessionProvider` - 17 edges
7. `anytimeMealsProvider` - 16 edges
8. `Plan — Anytime meals (ADR 0009)` - 16 edges
9. `accessServiceProvider` - 15 edges
10. `canteenBookProvider` - 13 edges

## Surprising Connections (you probably didn't know these)
- `Order and lanes` --references--> `main()`  [INFERRED]
  docs/plans/anytime-meals.md → tool/use_firebase.py
- `Dependabot weekly pub and actions updates` --conceptually_related_to--> `pubspec.yaml dependencies (firebase, riverpod, mobile_scanner)`  [INFERRED]
  .github/dependabot.yml → pubspec.yaml
- `Tiffin canteen coupon system (v3)` --references--> `PRD §15 Firebase offline-first (v3)`  [EXTRACTED]
  README.md → docs/PRD.md
- `Tiffin canteen coupon system (v3)` --references--> `ADR 0005 Firebase offline-first, LAN host retired`  [EXTRACTED]
  README.md → docs/adr/0005-firebase-offline-first.md
- `firestore.rules emulator tests` --references--> `ADR 0005 Firebase offline-first, LAN host retired`  [EXTRACTED]
  tool/rules-test/README.md → docs/adr/0005-firebase-offline-first.md

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Schema evolution v6-v8** — docs_adr_0002_kitchen_setup_and_numeric_recipe_quantities_schema_v6, docs_adr_0003_member_category_and_per_category_menu_entries_schema_v7, docs_adr_0004_ingredient_inventory_and_alerts_schema_v8 [EXTRACTED 0.95]
- **Offline-first Firestore design** — docs_adr_0005_firebase_offline_first_write_batches, docs_adr_0005_firebase_offline_first_cache_warmer, docs_adr_0005_firebase_offline_first_duplicate_scan_id, firestore_rules [EXTRACTED 1.00]
- **CI quality gates** — github_workflows_ci_pipeline, analysis_options_lints, dart_test_tool_tag, tool_rules_test_readme_rules_tests, l10n_yaml_config [INFERRED 0.85]

## Communities (171 total, 20 thin omitted)

### Community 0 - "backend.dart"
Cohesion: 0.02
Nodes (87): addExpense, addManualPurchaseItem, addMenuEntry, adjustIngredientStock, adoptOnline, auth, backups, billing (+79 more)

### Community 1 - "ledger.dart"
Cohesion: 0.04
Nodes (50): amount, anytimeUnits, anytimeUnitsFromJson, balancesAfter, breakfastUnits, brunchUnits, code, createdAt (+42 more)

### Community 2 - "_"
Cohesion: 0.08
Nodes (19): _, borderWidth, color, copyWith, full, lerp, _lerpPalette, lg (+11 more)

### Community 3 - "app_theme.dart"
Cohesion: 0.07
Nodes (23): _accented, compareNames, every, foldForSearch, haystack, indexed, matchesQuery, out (+15 more)

### Community 4 - "access.dart"
Cohesion: 0.05
Nodes (38): account, _app, approve, _auth, code, createOnlineAccount, delivered, devices (+30 more)

### Community 5 - "online_accounts_screen.dart"
Cohesion: 0.07
Nodes (24): Device, OnlineAccount, _categoriesProvider, _form, delivered, device, email, onlineRefused (+16 more)

### Community 6 - "cache_warmer.dart"
Cohesion: 0.10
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

### Community 10 - "Plan — Anytime meals (ADR 0009)"
Cohesion: 0.06
Nodes (24): Order and lanes, Plan — Anytime meals (ADR 0009), Risks, S10 — Menu planning, S11 — Report columns, S12 — Refunds with anytime units (after the ledger agent), S13 — Docs and code map, S1 — Rules: a scanner phone lowers only the one balance it names (+16 more)

### Community 11 - "device_setup_screen.dart"
Cohesion: 0.15
Nodes (11): _busy, createState, dispose, _email, _error, _name, _online, _password (+3 more)

### Community 12 - "store.dart"
Cohesion: 0.05
Nodes (38): batch, cached, cachedDoc, canteenDoc, canteenId, Col, commit, data (+30 more)

### Community 14 - "settings_service.dart"
Cohesion: 0.05
Nodes (35): anytimeMeals, appearanceMode, appearanceMotion, appearanceTheme, appName, availableTimezones, changedFields, _checkAnytimeMeals (+27 more)

### Community 15 - "inventory.dart"
Cohesion: 0.06
Nodes (29): createdAt, date, dishName, formatQuantity, fromJson, id, ingredientId, ingredientName (+21 more)

### Community 16 - "member_picker.dart"
Cohesion: 0.06
Nodes (30): _all, build, categories, category, className, contains, _createNew, createState (+22 more)

### Community 17 - "Scan decision order (unknown, inactive, window, duplicate, balance)"
Cohesion: 0.20
Nodes (10): CacheWarmer and Store.cached, Scan doc id {member}_{day}_{meal} create-only, Writes as WriteBatch (Store.commit), FieldValue.increment, Grace allowance (via_grace), Menu planning, recipes, purchase schedule, inventory, Server-enforced one scan per member per meal per day, Scan reversal within window, Scan decision order (unknown, inactive, window, duplicate, balance) (+2 more)

### Community 18 - "../../core/errors.dart"
Cohesion: 0.06
Nodes (29): adjustStock, _col, create, delete, _get, IngredientService, list, _log (+21 more)

### Community 19 - "credential_store.dart"
Cohesion: 0.05
Nodes (33): baseUrl, CredentialStore, forgetEverything, forgetHost, forgetLogin, fromJson, hostId, invalidateToken (+25 more)

### Community 20 - "member.dart"
Cohesion: 0.06
Nodes (31): anytime, balances, breakfast, brunch, byMeal, category, className, createdAt (+23 more)

### Community 21 - "topup_service.dart"
Cohesion: 0.11
Nodes (15): BillingService, upiPaymentUri, _billing, _col, confirmPayment, create, getById, list (+7 more)

### Community 22 - "notification_service.dart"
Cohesion: 0.07
Nodes (21): Json, collections, _convert, LegacyData, LegacyImport, read, settings, _col (+13 more)

### Community 23 - "providers.dart"
Cohesion: 0.09
Nodes (29): AppGate, build, _SignedInGate, activeCanteenProvider, accessProvider, accounts, app, backend (+21 more)

### Community 24 - "ledger_test.dart"
Cohesion: 0.10
Nodes (14): Backend, b, main, student, main, b, main, b (+6 more)

### Community 25 - "ops.dart"
Cohesion: 0.07
Nodes (27): amount, AppNotification, AuthSession, category, createdAt, createdBy, date, description (+19 more)

### Community 26 - "recipes_screen.dart"
Cohesion: 0.16
Nodes (13): Recipe, allIngredients, build, dish, ingredients, _Line, lines, ok (+5 more)

### Community 27 - "member_service.dart"
Cohesion: 0.08
Nodes (25): balanceDelta, BulkFailure, BulkResult, _cleanCategory, _col, create, createBulk, created (+17 more)

### Community 28 - "menu_screen.dart"
Cohesion: 0.08
Nodes (25): build, catalogue, _categoriesProvider, _cell, _dateOnly, day, end, entries (+17 more)

### Community 29 - "palette.dart"
Cohesion: 0.08
Nodes (24): accent, accept, border, brightness, ink, inkMuted, isDark, on (+16 more)

### Community 30 - "settings_config_screen.dart"
Cohesion: 0.08
Nodes (24): _appName, _breakfastPrice, _brunchPrice, build, _busy, _ConfigForm, _ConfigFormState, createState (+16 more)

### Community 31 - "settings.dart"
Cohesion: 0.05
Nodes (39): active, activeAnytimeMeals, anytimeMeals, appearanceMode, appearanceMotion, appearanceTheme, appName, _blankToNull (+31 more)

### Community 32 - "nb_button.dart"
Cohesion: 0.09
Nodes (20): background, build, busy, foreground, icon, intensity, label, NbButton (+12 more)

### Community 33 - "scanner_screen.dart"
Cohesion: 0.07
Nodes (24): ScanResult, _busy, _CameraProblem, _CameraProblemState, catalogue, _clear, color, _controller (+16 more)

### Community 34 - "error_handling_test.dart"
Cohesion: 0.07
Nodes (15): didChangeAppLifecycleState, LifecycleLogger, _log, main, records, sub, text, dir (+7 more)

### Community 35 - "shared_widgets/motion.dart"
Cohesion: 0.08
Nodes (22): _animation, build, child, _controller, createState, curve, delay, dispose (+14 more)

### Community 36 - "backup_screen.dart"
Cohesion: 0.09
Nodes (20): BackupManifest, backups, build, _busy, bytes, _confirm, count, createState (+12 more)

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
Cohesion: 0.09
Nodes (15): ADR-0005, firebase, @firebase/rules-unit-testing, firebase-tools, description, devDependencies, firebase, @firebase/rules-unit-testing (+7 more)

### Community 41 - "oklch.dart"
Cohesion: 0.10
Nodes (20): best, bestRatio, c, channel, contrastRatio, darken, darker, _encode (+12 more)

### Community 42 - "AppDelegate"
Cohesion: 0.11
Nodes (6): Flutter, AppDelegate, SceneDelegate, RunnerTests, UIKit, XCTest

### Community 43 - "logging.dart"
Cohesion: 0.06
Nodes (23): _append, AppLogger, _bytesWritten, configure, _configured, defaultLevel, flush, formatRecord (+15 more)

### Community 44 - "settings_screen.dart"
Cohesion: 0.10
Nodes (11): sessionMemoryProvider, initState, _submit, _confirmReset, _confirmSignOut, createState, dispose, _field (+3 more)

### Community 45 - "shared_project.dart"
Cohesion: 0.22
Nodes (6): _android, demo, _ios, options, projectId, SharedProject

### Community 46 - "admin_dashboard.dart"
Cohesion: 0.10
Nodes (5): icon, label, onTap, _PrimaryTile, build

### Community 47 - "topup_screen.dart"
Cohesion: 0.09
Nodes (19): PaymentMethod, SettingsSnapshot, _amount, _anytime, _busy, _canSubmit, createState, label (+11 more)

### Community 48 - "menu.dart"
Cohesion: 0.10
Nodes (18): category, color, createdAt, createdBy, date, description, fromJson, headcount (+10 more)

### Community 49 - "errors.dart"
Cohesion: 0.16
Nodes (12): AppException, args, AuthException, code, ConflictException, ErrorCode, ForbiddenException, InternalException (+4 more)

### Community 50 - "backendProvider"
Cohesion: 0.14
Nodes (17): backendProvider, login, resumeWithToken, build, ingredientsProvider, IngredientsTab, _addManual, openRecipeForm (+9 more)

### Community 51 - "meal_window.dart"
Cohesion: 0.11
Nodes (17): _asMinutes, contains, currentMealType, dayBounds, end, HhMm, hour, isAfter (+9 more)

### Community 52 - "backup_test.dart"
Cohesion: 0.15
Nodes (10): b, db, dir, file, _legacyBackup, main, manifest, member (+2 more)

### Community 53 - "main.dart"
Cohesion: 0.11
Nodes (9): crashText, details, _FriendlyErrorWidget, main, prefs, priorOnError, ref, _StartupFailed (+1 more)

### Community 54 - "login_screen.dart"
Cohesion: 0.12
Nodes (17): savedLoginsForHostProvider, build, _busy, _confirm, createState, dispose, _error, initialUsername (+9 more)

### Community 55 - "ConsumerWidget"
Cohesion: 0.11
Nodes (27): devicesProvider, notificationsProvider, pendingJoinsProvider, sessionProvider, syncStateProvider, writeRejectionsProvider, AdminDashboard, build (+19 more)

### Community 56 - "report_service.dart"
Cohesion: 0.07
Nodes (21): _col, create, list, _log, RefundService, _rejectOverRefund, _settings, _store (+13 more)

### Community 57 - "appearance_providers.dart"
Cohesion: 0.14
Nodes (14): AppearanceController, appearancePolicyProvider, appearanceStoreProvider, build, device, _save, setMode, setMotion (+6 more)

### Community 58 - "bill_view.dart"
Cohesion: 0.13
Nodes (13): Member, appName, billPdfFrom, BillView, build, catalogue, doc, image (+5 more)

### Community 59 - "_"
Cohesion: 0.05
Nodes (37): _, card, cardHeight, cardsPerPage, cardWidth, cellOrigin, columns, copyWith (+29 more)

### Community 60 - "app_gate.dart"
Cohesion: 0.10
Nodes (4): error, _Failed, onRetry, stack

### Community 61 - "scan_service.dart"
Cohesion: 0.12
Nodes (14): _freshOrNull, lockId, _log, _notifications, _platesCost, processScan, recentScans, reverseScan (+6 more)

### Community 62 - "unit_field.dart"
Cohesion: 0.14
Nodes (13): build, createState, _custom, _customSentinel, dispose, _emit, initial, initState (+5 more)

### Community 63 - "host_setup_screen.dart"
Cohesion: 0.13
Nodes (13): build, _busy, _confirm, createState, dispose, _error, HostSetupScreen, _HostSetupScreenState (+5 more)

### Community 64 - "welcome_screen.dart"
Cohesion: 0.12
Nodes (16): _busy, canteens, _code, _create, createState, dispose, _email, _error (+8 more)

### Community 65 - "messages.dart"
Cohesion: 0.12
Nodes (12): _appError, _authError, confirmWordMatches, describeError, errorText, _expected, _firestoreError, _knownText (+4 more)

### Community 66 - "session_memory.dart"
Cohesion: 0.11
Nodes (13): credentialStoreProvider, forgetEverything, forgetLogin, greeting, _log, _ref, remember, savedHostsProvider (+5 more)

### Community 67 - "user_service.dart"
Cohesion: 0.12
Nodes (12): AuthService, _auth, create, delete, list, _log, _requireFreeUsername, _store (+4 more)

### Community 68 - "labels.dart"
Cohesion: 0.11
Nodes (16): categoryColorName, mealLabel, mealName, memberTypeLabel, money, number, paymentMethodLabel, paymentStatusLabel (+8 more)

### Community 69 - "State"
Cohesion: 0.14
Nodes (18): QrPrintPreviewScreen, _QrPrintPreviewScreenState, _MmField, _MmFieldState, _MealDialog, _MealDialogState, _RestoreConfirmDialog, _RestoreConfirmDialogState (+10 more)

### Community 70 - "appearance_screen.dart"
Cohesion: 0.12
Nodes (12): appearance, _apply, _busy, createState, enabled, _EnforceCard, _EnforceCardState, enforced (+4 more)

### Community 71 - "nb_text_field.dart"
Cohesion: 0.13
Nodes (12): autofocus, build, controller, errorText, formatters, hint, keyboardType, label (+4 more)

### Community 72 - "package:flutter_riverpod/flutter_riverpod.dart"
Cohesion: 0.09
Nodes (14): bootstrap, configure, getInstance, build, LocaleController, localeStoreProvider, build, _busy (+6 more)

### Community 73 - "StatelessWidget"
Cohesion: 0.15
Nodes (12): _DayPanel, _MonthGrid, TopUpScreen, _MessageOverlay, _ResultOverlay, _ReticleOverlay, NbMemberField, AsyncView (+4 more)

### Community 74 - "auth_frame.dart"
Cohesion: 0.12
Nodes (15): action, AuthFrame, body, build, _CanteenBar, canteenName, error, _ErrorLine (+7 more)

### Community 75 - "theme_preview.dart"
Cohesion: 0.15
Nodes (9): brightness, build, enabled, id, _Miniature, onTap, selected, ThemePreviewCard (+1 more)

### Community 76 - "members_screen.dart"
Cohesion: 0.08
Nodes (22): _busy, _category, _className, createState, existing, _grace, _isEdit, member (+14 more)

### Community 77 - "nb_group.dart"
Cohesion: 0.12
Nodes (15): build, child, children, danger, icon, NbGroup, NbListRow, NbRow (+7 more)

### Community 78 - "../../l10n/app_localizations.dart"
Cohesion: 0.10
Nodes (13): PurchaseScheduleItem, build, createState, dispose, _onTab, _tabs, _dateRow, _explainEmptyGenerate (+5 more)

### Community 79 - "search_sort_list.dart"
Cohesion: 0.15
Nodes (11): build, compare, createState, dispose, items, label, _query, searchLabel (+3 more)

### Community 80 - "theme/motion.dart"
Cohesion: 0.17
Nodes (9): curve, entrance, fast, isStill, normal, page, pressScale, staggerStep (+1 more)

### Community 81 - "notice_screen.dart"
Cohesion: 0.17
Nodes (7): actions, body, build, error, icon, NoticeScreen, title

### Community 82 - "devices_screen_test.dart"
Cohesion: 0.09
Nodes (15): Role, main, main, person, phone, db, main, phone (+7 more)

### Community 83 - "locale_store.dart"
Cohesion: 0.17
Nodes (10): AppLocaleId, code, fromCode, _key, locale, LocaleStore, nativeName, _prefs (+2 more)

### Community 84 - "bool get"
Cohesion: 0.20
Nodes (7): canBill, canScan, canUsePurchaseSchedule, fromWire, isAdmin, scanner, wire

### Community 85 - "Decision"
Cohesion: 0.14
Nodes (13): 1. A meal is identified by a string id. The three built-ins keep theirs., 2. The catalogue lives in the settings document, 3. Balances: the member map just gains keys, 4. Top-ups and refunds: built-ins stay flat, anytime units go in one map, 5. The scan: the operator picks an anytime meal on the scanner, and it stays picked, 6. Rules: a scanner phone may lower exactly one balance, the one it names, 7. Planning and categorising, 8. Reports and exports (+5 more)

### Community 86 - "../../app/providers.dart"
Cohesion: 0.10
Nodes (18): ScanRecord, Topup, AppUser, _key, _log, save, backend, _confirmReverse (+10 more)

### Community 87 - "typography.dart"
Cohesion: 0.22
Nodes (7): body, display, family, heading, label, onColor, scale

### Community 88 - "package:flutter/material.dart"
Cohesion: 0.07
Nodes (15): main, render, size, fieldFor, main, app, main, app (+7 more)

### Community 90 - "build"
Cohesion: 0.39
Nodes (9): appearanceIsEnforcedProvider, deviceAppearanceProvider, effectiveAppearanceProvider, hostGreetingProvider, deviceLocaleProvider, build, TiffinApp, AppearanceScreen (+1 more)

### Community 91 - "qr_card.dart"
Cohesion: 0.07
Nodes (26): aspectRatio, build, canteenName, card, categoryName, color, hashCode, image (+18 more)

### Community 92 - "_"
Cohesion: 0.22
Nodes (6): _, AppConfig, appVersion, logFileBackupCount, logFileMaxBytes, notificationPollInterval

### Community 93 - "dart:typed_data"
Cohesion: 0.29
Nodes (4): generateCodeId, QrService, _random, renderPng

### Community 94 - "DEVELOPER_GUIDE.md"
Cohesion: 0.30
Nodes (6): 0008 — Feature-grouped folders; tests mirror lib/, PRD — Tiffin unit-based canteen coupon system, PRD §14 Neobrutalism visual theme, Documentation, Tiffin User Guide (v3), Tiffin canteen coupon system (v3)

### Community 95 - "error_report.dart"
Cohesion: 0.11
Nodes (14): _alphabet, chunk, _log, message, newReferenceCode, _random, ref, reportedRefs (+6 more)

### Community 96 - "canteens.dart"
Cohesion: 0.10
Nodes (16): addSignInMethod, _alphabet, _auth, CanteenService, codeLength, _db, _log, nameOf (+8 more)

### Community 97 - "ingredients_screen.dart"
Cohesion: 0.08
Nodes (20): Ingredient, _adjustStock, lowAt, name, _num, ok, openIngredientForm, saved (+12 more)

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
Cohesion: 0.08
Nodes (21): activate, active, activeCode, build, CanteenBook, CanteenBookState, canteens, code (+13 more)

### Community 103 - "ConsumerState"
Cohesion: 0.12
Nodes (15): startFromBackupProvider, ReportsScreen, _ReportsScreenState, BackupScreen, _BackupScreenState, build, child, createState (+7 more)

### Community 104 - "provider_buttons.dart"
Cohesion: 0.16
Nodes (11): canteenServiceProvider, _appleEnabled, build, _busy, createState, _error, _go, _microsoftEnabled (+3 more)

### Community 105 - "theme_catalog.dart"
Cohesion: 0.20
Nodes (5): defaultTheme, fromWire, TiffinThemeId, tokens, wire

### Community 107 - "ADR 0005 Firebase offline-first, LAN host retired"
Cohesion: 0.53
Nodes (5): ADR 0005 Firebase offline-first, LAN host retired, PRD §13 LAN host architecture (superseded), PRD §15 Firebase offline-first (v3), Dependabot weekly pub and actions updates, pubspec.yaml dependencies (firebase, riverpod, mobile_scanner)

### Community 109 - "Developer guide"
Cohesion: 0.25
Nodes (8): Developer guide, Docs map, Layers (`lib/`), Rules to know before your first change, Run it, Shape of the system, Typical changes, Verify before you say done

### Community 113 - "expenses_screen.dart"
Cohesion: 0.25
Nodes (8): Expense, ProfitSummary, build, _expensesProvider, ExpensesScreen, _form, _stat, _summaryProvider

### Community 118 - "qr_print_screen.dart"
Cohesion: 0.10
Nodes (21): backend, build, categories, _category, createState, dispose, _filters, _layoutTab (+13 more)

### Community 119 - "qr_print_settings_form.dart"
Cohesion: 0.09
Nodes (21): CardPreset, PaperPreset, SheetPlan, build, cardCount, _cardLabel, _controller, createState (+13 more)

### Community 122 - "clay.dart"
Cohesion: 0.13
Nodes (12): buildClay, dark, ground, ink, _light, palette, buildNeobrutal, dark (+4 more)

### Community 123 - "clean.dart"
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

### Community 127 - "refund_dialog.dart"
Cohesion: 0.11
Nodes (18): _anytime, _breakfast, _brunch, build, catalogue, categories, createState, dispose (+10 more)

### Community 128 - "setup_screens_test.dart"
Cohesion: 0.11
Nodes (11): _controller, device, dispose, failFast, _initial, main, pumpScreen, rejectLate (+3 more)

### Community 129 - "ADR 0006 — Many canteens in one shared Firebase project"
Cohesion: 0.33
Nodes (5): ADR 0006 — Many canteens in one shared Firebase project, Consequences, Context, Decision, Rejected

### Community 130 - "frost.dart"
Cohesion: 0.29
Nodes (6): buildFrost, dark, ground, ink, _light, palette

### Community 131 - "Store"
Cohesion: 0.17
Nodes (10): Store, addManual, _col, deleteItem, generate, list, PurchaseScheduleService, _roundUp2 (+2 more)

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

### Community 137 - "app_shell.dart"
Cohesion: 0.11
Nodes (13): sharedPreferencesProvider, build, ScannerMode, actions, child, NbAppBar, _open, preferredSize (+5 more)

### Community 138 - "register_android_keys.sh"
Cohesion: 0.83
Nodes (3): fingerprints(), prop(), register_android_keys.sh script

### Community 140 - "package:cloud_firestore/cloud_firestore.dart"
Cohesion: 0.20
Nodes (5): commit, main, noSuchMethod, _offlineStore, _RefusedBatch

### Community 141 - "anytime_meals_section.dart"
Cohesion: 0.11
Nodes (16): AnytimeMeal, _active, AnytimeMealsSection, build, _busy, createState, _edit, _error (+8 more)

### Community 142 - "package:flutter_test/flutter_test.dart"
Cohesion: 0.10
Nodes (10): main, main, plan, main, open, read, writer, card (+2 more)

### Community 144 - "Access"
Cohesion: 0.25
Nodes (8): Access, ApprovedDevice, NotJoined, OnlineAccess, OnlineRefused, PendingApproval, Removed, SignedOut

### Community 145 - "refunds_screen.dart"
Cohesion: 0.19
Nodes (15): anytimeMealsProvider, menuCategoriesProvider, Refund, RefundDraft, build, _CategoryField, _MemberTile, _activeMembersProvider (+7 more)

### Community 146 - "qr_print_preview_screen.dart"
Cohesion: 0.13
Nodes (9): build, _buildPdf, cards, createState, dispose, _done, _pdf, _pixelsPerMm (+1 more)

### Community 147 - "package:tiffin/core/errors.dart"
Cohesion: 0.15
Nodes (8): ValidationException, main, main, refused, b, draft, main, tea

### Community 148 - "shape.dart"
Cohesion: 0.14
Nodes (11): borderBase, borderBold, borderHair, chromeBlur, chromeOpacity, innerHighlight, isTranslucent, opaque (+3 more)

### Community 149 - "accessServiceProvider"
Cohesion: 0.27
Nodes (14): canteenBookProvider, accessServiceProvider, identityChangesProvider, identityProvider, setupErrorProvider, build, _DeviceSetupScreenState, _join (+6 more)

### Community 150 - "qr_sheet_pdf.dart"
Cohesion: 0.15
Nodes (9): buildQrSheetPdf, compress, doc, _drawCutMarks, format, length, mm, perPage (+1 more)

### Community 151 - "anytime_scan_test.dart"
Cohesion: 0.17
Nodes (8): at, main, windows, asha, b, db, main, tea

### Community 152 - "category_palette.dart"
Cohesion: 0.17
Nodes (8): argb, cardColorFor, CategoryColor, color, fromArgb, kNeutralCardColor, _oklch, Oklch

### Community 153 - "settings_service_test.dart"
Cohesion: 0.17
Nodes (8): main, b, code, copyWithId, juice, main, save, tea

### Community 154 - "../../l10n/labels.dart"
Cohesion: 0.18
Nodes (9): build, CategoryColorPicker, chosen, fill, name, onChanged, onTap, selected (+1 more)

### Community 155 - "List"
Cohesion: 0.18
Nodes (8): field, juice, main, pump, save, saved, tea, text

### Community 156 - "@immutable"
Cohesion: 0.22
Nodes (7): SyncState, QrCardData, MotionTokens, TiffinPalette, TiffinShape, TiffinTokens, TiffinTypography

### Community 157 - "meal_mode_bar.dart"
Cohesion: 0.22
Nodes (7): build, catalogue, _key, liveMode, MealModeBar, onSelect, selected

### Community 158 - "meal_mode_bar_test.dart"
Cohesion: 0.25
Nodes (5): juice, main, pump, retired, tea

### Community 159 - "../../core/logging.dart"
Cohesion: 0.25
Nodes (4): box, path, shareLogFile, text

### Community 160 - "FirebaseApp"
Cohesion: 0.36
Nodes (6): AccessService, _App, _FakeAccessService, _FakeFirebaseApp, _App, _App

### Community 161 - "qr_card_test.dart"
Cohesion: 0.29
Nodes (4): card, main, pixelAt, teal

### Community 162 - "frosted_panel.dart"
Cohesion: 0.29
Nodes (5): build, child, FrostedPanel, sheetBackground, t

### Community 163 - "theme_contrast_test.dart"
Cohesion: 0.29
Nodes (4): bodyMin, expectContrast, main, uiMin

### Community 164 - "menu_category_color_test.dart"
Cohesion: 0.33
Nodes (3): json, main, now

### Community 165 - "_KitchenSetupScreenState"
Cohesion: 0.40
Nodes (4): KitchenSetupScreen, _KitchenSetupScreenState, _DelayedBuilder, _DelayedBuilderState

### Community 166 - "_ChargeTabState"
Cohesion: 0.50
Nodes (3): _ChargeTab, _ChargeTabState, SettingsConfigScreen

## Knowledge Gaps
- **1902 isolated node(s):** `XCTest`, `error`, `stack`, `onRetry`, `appearancePolicyProvider` (+1897 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 2170 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **20 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `_` connect `_` to `PrintSettings`, `inventory.dart`, `bool get`, `qr_print_settings_form.dart`, `category_palette.dart`, `static const`, `error_report.dart`?**
  _High betweenness centrality (0.041) - this node is a cross-community bridge._
- **What connects `XCTest`, `error`, `stack` to the rest of the system?**
  _1902 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `backend.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.0196078431372549 - nodes in this community are weakly interconnected._
- **Why does `_` connect `_` to `app_shell.dart`, `../../core/errors.dart`, `member.dart`, `category_palette.dart`, `List`, `../../core/logging.dart`, `nb_button.dart`, `frosted_panel.dart`, `app_gate.dart`, `State`, `package:flutter_riverpod/flutter_riverpod.dart`, `StatelessWidget`, `theme_preview.dart`, `../../l10n/app_localizations.dart`, `theme/motion.dart`, `notice_screen.dart`, `package:flutter/material.dart`, `error_report.dart`, `ingredients_screen.dart`, `canteen_book.dart`, `provider_buttons.dart`?**
  _High betweenness centrality (0.035) - this node is a cross-community bridge._
- **Should `ledger.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.037037037037037035 - nodes in this community are weakly interconnected._
- **Why does `_` connect `_` to `nb_button.dart`, `package:flutter/material.dart`, `@immutable`, `TiffinTokensContext`?**
  _High betweenness centrality (0.017) - this node is a cross-community bridge._
- **Should `_` be split into smaller, more focused modules?**
  _Cohesion score 0.08 - nodes in this community are weakly interconnected._