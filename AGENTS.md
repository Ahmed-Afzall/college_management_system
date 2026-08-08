# College Management System — Development Guide

## 1. Project Overview

This repository contains a production-quality Flutter Android application for college administration. The app will support role-appropriate academic and operational workflows while prioritising clear navigation, secure data access, responsive layouts, and maintainable code.

## 2. Architecture (MVVM)

Use Clean Architecture with MVVM:

- **Views** render UI and forward user intent only; they must not contain business, persistence, or Firebase logic.
- **ViewModels** own presentation state, validation, commands, loading/error states, and notify listeners.
- **Models** describe typed domain/data entities and provide explicit serialization where needed.
- **Services** encapsulate Firebase, network, local storage, and other external data operations behind focused APIs.
- **Widgets** are reusable presentational building blocks and should receive data/callbacks rather than access services directly.
- **Config** holds application-wide configuration such as routes, themes, constants, and environment-safe setup.
- **Utils** contains small, stateless helpers, extensions, formatters, validators, and shared result/error types.

Dependencies flow inward: `views/widgets → viewmodels → services → external SDKs`. Do not reverse this direction or access Firebase directly from a view/widget.

## 3. Folder Structure

Preserve and use the established source structure. Do not recreate folders that already exist.

```text
lib/
  config/       # Routing, theme, constants, app-level configuration
  models/       # Typed data/domain models
  services/     # Firebase and other data/infrastructure services
  viewmodels/   # Provider ChangeNotifiers and screen state
  views/        # Screens and feature UI composition
  widgets/      # Reusable, presentation-only UI components
  utils/        # Stateless helpers, validators, formatters, error utilities
```

Add focused files to the appropriate existing folder. Create a directory only when a genuinely new, approved concern cannot be represented by the current structure.

## 4. Coding Standards

- Use null-safe, idiomatic Dart and Flutter APIs.
- Keep methods small and single-purpose; prefer early returns over deep nesting.
- Use `const` constructors/widgets wherever possible.
- Avoid dynamic types, magic numbers/strings, duplicated logic, and dead code.
- Keep imports ordered: Dart, Flutter, packages, then project imports.
- Format with `dart format` and resolve analyzer warnings before handoff.
- Document non-obvious decisions and public APIs; do not add comments that merely restate code.

## 5. Naming Conventions

- Files/directories: `snake_case`.
- Classes, enums, typedefs: `PascalCase`.
- Variables, methods, parameters: `camelCase`.
- Private symbols: leading underscore.
- Views: `SomethingScreen`; ViewModels: `SomethingViewModel`; services: `SomethingService`.
- Reusable widgets should use clear noun-based names such as `StudentSummaryCard`.
- Boolean names should communicate a condition, e.g. `isLoading`, `hasError`, `canSubmit`.

## 6. State Management (Provider)

- Use `provider` with `ChangeNotifier` for presentation state unless a future requirement explicitly approves another approach.
- Provide ViewModels at the narrowest practical scope; use `MultiProvider` only for app-level composition.
- Views should use `watch`, `select`, or `Consumer` only for the state they render; use `read` for event handlers.
- Expose immutable/read-only state where practical and keep mutation inside ViewModel methods.
- Every asynchronous ViewModel action must model loading, success, and failure predictably.
- Dispose controllers, subscriptions, and other owned resources.

## 7. Firebase Usage Guidelines

- Firebase initialization belongs in app bootstrap/configuration, not in UI code.
- Wrap Firebase Auth, Firestore, Storage, Messaging, and related SDK calls in services.
- Use typed models and explicit `fromMap`/`toMap` (or equivalent) serialization; validate remote data defensively.
- Never commit secrets, service-account credentials, private keys, or production-only configuration.
- Respect Firestore security rules; client-side checks improve UX but are never authorization.
- Design queries with pagination, indexes, and cost awareness; avoid unbounded reads/listeners.
- Convert platform/SDK failures into application-level exceptions or result states that ViewModels can present safely.

## 8. Material 3 UI Guidelines

- Use Material 3 components, `ThemeData`, `ColorScheme`, typography, spacing, and shape tokens consistently.
- Use semantic theme colors rather than hard-coded colors in screens/widgets.
- Support light/dark themes when the project theme permits it.
- Build accessible UI: readable contrast, labelled controls, sensible tap targets, and scalable text.
- Prefer responsive layouts that tolerate narrow Android phones and larger screens.
- Keep screen-specific composition in `views` and reusable visual patterns in `widgets`.

## 9. Reusable Widget Guidelines

- Extract a widget only when it has a coherent responsibility or is reused/likely to be reused.
- Widgets must be configurable through typed inputs and callbacks, not hidden dependencies on screen state.
- Keep widgets presentation-focused; emit user events to the owning view/ViewModel.
- Make loading, empty, error, and disabled states explicit where relevant.
- Prefer composition over large, highly configurable "god widgets".

## 10. Error Handling Standards

- Catch errors at service boundaries and preserve useful technical context for logging.
- Present human-readable, actionable messages; never expose credentials, stack traces, or raw Firebase errors to users.
- Model UI failures in ViewModels and render recoverable states with retry when appropriate.
- Validate user input before remote calls and centralize reusable validation in `utils`.
- Do not silently swallow exceptions.

## 11. Testing Standards

- Add unit tests for models, utilities, services (using fakes/mocks), and ViewModels.
- Add widget tests for reusable widgets and meaningful screen states/interactions.
- Add integration tests for critical user journeys when features are connected end-to-end.
- Tests must be deterministic: no real Firebase/network calls, time dependence, or shared mutable state.
- Run relevant tests, `flutter analyze`, and formatting checks before considering work complete.

## 12. Git Commit Standards

- Keep commits small, focused, and buildable.
- Use Conventional Commit-style messages: `feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:`.
- Write imperative summaries, e.g. `feat: add student attendance view model`.
- Do not combine unrelated formatting, dependency upgrades, or generated-file changes with feature work.

## 13. Feature Development Workflow

1. Inspect the existing architecture, conventions, related code, and dependency constraints.
2. Define the feature boundary, data contracts, loading/empty/error states, and acceptance criteria.
3. Add or adapt models and service APIs first.
4. Implement ViewModel state and actions using Provider.
5. Compose the view from Material 3 reusable widgets.
6. Add/update tests at the appropriate layers.
7. Format, analyze, test, and report the exact verification performed.

## 14. Rules the AI Must Follow When Modifying Files

- Read relevant existing files before changing them and preserve the project's established conventions.
- Make the smallest change that fully satisfies the requested task.
- Use existing folders and reusable components before introducing new structure or dependencies.
- Do not modify `pubspec.yaml` unless a dependency is necessary, compatible, and explicitly justified in the handoff.
- Do not edit generated files unless the task specifically requires it.
- Do not overwrite, revert, delete, or reformat unrelated user changes.
- Update tests alongside behavioral changes and verify proportionately to risk.
- Report changed files and validation results honestly; do not claim unrun checks passed.

## 15. Rules to Never Break the Existing Project

- Preserve null safety, existing public APIs, route contracts, model serialization, and Firebase data compatibility unless migration is explicitly approved.
- Do not remove or rename existing files, folders, assets, identifiers, or dependencies without clear authorization and impact analysis.
- Do not introduce direct UI-to-Firebase access, circular dependencies, or business logic in widgets.
- Do not hard-code secrets, production endpoints, role permissions, or user-specific data.
- Do not change UI, dependencies, project settings, or generated platform configuration when the task does not require it.
- Keep the project compiling and avoid unrelated analyzer errors; halt and report if existing issues prevent safe verification.
