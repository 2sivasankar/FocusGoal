# focus_goal

A new Flutter project.

## Getting Started

### folder structure
i choose BLOC(Business Logic Component)
🔹 Pros:

✅ Very structured and scalable
✅ Reactive (good for real-time sync features)
✅ Perfect for multi-device and Firebase-based projects
✅ Large community and mature libraries

🔹 Cons:

❌ A bit complex to learn initially
❌ More boilerplate than MVVM
lib/
│
├── main.dart                       # App entry point
│
├── config/                         # App-wsivasankar@rguktrkv:~/e4/sem1/MajorProject/FocusGoal/focus_goal$ flutter run
Connected devices:
Linux (desktop) • linux  • linux-x64      • Ubuntu 22.04.5 LTS 6.8.0-87-generic
Chrome (web)    • chrome • web-javascript • Google Chrome 142.0.7444.59
[1]: Linux (linux)
[2]: Chrome (chrome)
Please choose one (or "q" to quit): 1
Launching lib/main.dart on Linux in debug mode...
ERROR: lib/main.dart:17:19: Error: Not a constant expression.
ERROR:       home: const SignupPage(), // This shows our signup screen first
ERROR:                   ^^^^^^^^^^
ERROR: Target kernel_snapshot_program failed: Exception
Building Linux application...                                           
Error: Build process failed
sivasankar@rguktrkv:~/e4/sem1/MajorProject/FocusGoal/focus_goal$ ide configuration
│   ├── app_router.dart             # Navigation routes
│   ├── app_theme.dart              # Light/Dark theme
│   ├── app_constants.dart          # Global constants (app name, version, etc.)
│   └── environment.dart            # Environment setup (dev/prod)
│
├── core/                           # Core utilities shared across all modules
│   ├── services/                   # Reusable services
│   │   ├── firebase_service.dart
│   │   ├── local_storage_service.dart
│   │   ├── notification_service.dart
│   │   ├── analytics_service.dart
│   │   ├── network_service.dart
│   │   └── theme_service.dart
│   │
│   ├── utils/                      # Helper functions
│   │   ├── date_utils.dart
│   │   ├── validators.dart
│   │   ├── formatters.dart
│   │   └── file_utils.dart
│   │
│   ├── constants/                  # Reusable constants
│   │   ├── app_colors.dart
│   │   ├── app_text_styles.dart
│   │   ├── app_icons.dart
│   │   └── app_strings.dart
│   │
│   └── widgets/                    # Global reusable widgets
│       ├── custom_button.dart
│       ├── custom_text_field.dart
│       ├── loading_indicator.dart
│       ├── empty_state.dart
│       └── error_dialog.dart
│
├── data/                           # Data layer (models, sources, repositories)
│   ├── models/                     # Data models
│   │   ├── user_model.dart
│   │   ├── task_model.dart
│   │   ├── report_model.dart
│   │   ├── goal_model.dart
│   │   ├── note_model.dart
│   │   └── exam_model.dart
│   │   
│   ├── data_providers/             # Data source handlers (API, Firebase, local)
│   │   ├── firebase_provider.dart
│   │   ├── local_db_provider.dart
│   │   └── api_provider.dart
│   │
│   └── repositories/               # Business data access layer
│       ├── user_repository.dart
│       ├── task_repository.dart
│       ├── report_repository.dart
│       ├── goal_repository.dart
│       ├── note_repository.dart
│       └── exam_repository.dart
│
├── logic/                          # BLoC (Business Logic) layer
│   ├── auth_bloc/
│   │   ├── auth_bloc.dart
│   │   ├── auth_event.dart
│   │   └── auth_state.dart
│   │
│   ├── task_bloc/
│   │   ├── task_bloc.dart
│   │   ├── task_event.dart
│   │   └── task_state.dart
│   │
│   ├── goal_bloc/
│   │   ├── goal_bloc.dart
│   │   ├── goal_event.dart
│   │   └── goal_state.dart
│   │
│   ├── report_bloc/
│   │   ├── report_bloc.dart
│   │   ├── report_event.dart
│   │   └── report_state.dart
│   │
│   ├── note_bloc/
│   │   ├── note_bloc.dart
│   │   ├── note_event.dart
│   │   └── note_state.dart
│   │
│   ├── health_bloc/
│   │   ├── health_bloc.dart
│   │   ├── health_event.dart
│   │   └── health_state.dart
│   │
│   └── settings_bloc/
│       ├── settings_bloc.dart
│       ├── settings_event.dart
│       └── settings_state.dart
│
├── presentation/                   # UI layer
│   ├── screens/
│   │   ├── auth/                   # Signup, login, forgot password
│   │   │   ├── signup_page.dart
│   │   │   ├── signin_page.dart
│   │   │   ├── forgot_password_page.dart
│   │   │   └── reset_password_page.dart
│   │   │
│   │   ├── dashboard/
│   │   │   ├── dashboard_page.dart
│   │   │   ├── home_tab.dart
│   │   │   ├── report_tab.dart
│   │   │   ├── goal_tab.dart
│   │   │   └── settings_tab.dart
│   │   │
│   │   ├── goals/
│   │   │   ├── goal_list_page.dart
│   │   │   ├── add_goal_page.dart
│   │   │   └── goal_detail_page.dart
│   │   │
│   │   ├── notes/
│   │   │   ├── note_list_page.dart
│   │   │   ├── add_note_page.dart
│   │   │   └── note_detail_page.dart
│   │   │
│   │   ├── reports/
│   │   │   ├── report_page.dart
│   │   │   ├── performance_chart.dart
│   │   │   └── heatmap_view.dart
│   │   │
│   │   ├── tasks/
│   │   │   ├── task_list_page.dart
│   │   │   ├── add_task_page.dart
│   │   │   └── task_detail_page.dart
│   │   │
│   │   └── settings/
│   │       ├── settings_page.dart
│   │       ├── profile_page.dart
│   │       ├── about_page.dart
│   │       └── help_page.dart
│   │
│   ├── widgets/                    # Feature-specific reusable widgets
│   │   ├── goal_card.dart
│   │   ├── task_tile.dart
│   │   ├── progress_chart.dart
│   │   ├── report_card.dart
│   │   └── reminder_card.dart
│   │
│   └── dialogs/                    # All custom dialog boxes
│       ├── add_goal_dialog.dart
│       ├── add_task_dialog.dart
│       ├── reminder_dialog.dart
│       ├── info_dialog.dart
│       └── delete_confirm_dialog.dart
│
├── localization/                   # Multi-language support
│   ├── en.json
│   ├── hi.json
│   └── te.json
│
├── theme/                          # Separate folder for themes (optional)
│   ├── light_theme.dart
│   └── dark_theme.dart
│
└── routes/                         # Centralized routing (if not using config/app_router)
    └── routes.dart

