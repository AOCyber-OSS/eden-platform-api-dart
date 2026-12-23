# eden_platform_api_dart

Generated Dart protobuf models and Connect clients for Eden platform services.

## Rules

- Edit the protobuf files in `eden-platform-go/proto/platform/v1`, not the generated Dart files.
- This repo is the only copy. Clone it next to `eden-platform-go` and regenerate from there:
  `buf generate --path proto/platform/v1`.
- Bump `version:` in `pubspec.yaml` with every regeneration, then tag `v<version>`.
- Handwritten helpers belong in `lib/src`, generated files belong in `lib/src/gen`.
