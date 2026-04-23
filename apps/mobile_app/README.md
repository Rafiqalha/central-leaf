# Mobile App (Flutter) - Scaffolding Notes

Run the following command (from the repository root) to initialize the Flutter app:

```bash
cd apps && flutter create --org com.centralmelon mobile_app
```

Note: `flutter create` expects the target folder (`apps/mobile_app`) to not already contain a Flutter project. If this folder already exists (for example, from this README placeholder), remove/clean it before running the command.

## Feature-first structure to create next

After Flutter initialization, create these feature folders under `lib/features/` (no Dart logic yet):

- `lib/features/auth/`
- `lib/features/dashboard/`
- `lib/features/scanner/`

And keep reusable UI under:

- `lib/shared/`

