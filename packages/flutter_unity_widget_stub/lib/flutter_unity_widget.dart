// Stub implementation of flutter_unity_widget used when the Unity library export
// is not present (android/unityLibrary is gitignored). Replace with the real
// flutter_unity_widget package once the Unity export is available.
library flutter_unity_widget;

import 'package:flutter/material.dart';

typedef UnityCreatedCallback = void Function(UnityWidgetController controller);
typedef UnityMessageCallback = void Function(String message);

class UnityWidgetController {
  Future<void> postMessage(
    String gameObjectName,
    String methodName,
    String message,
  ) async {}

  Future<bool?> isLoaded() async => false;
  Future<bool?> isReady() async => false;
  Future<void> quit() async {}
  Future<void> pause() async {}
  Future<void> resume() async {}
}

class UnityWidget extends StatelessWidget {
  final UnityCreatedCallback? onUnityCreated;
  final UnityMessageCallback? onUnityMessage;
  final bool? fullscreen;
  final bool? hideStatus;
  final bool? useAndroidViewSurface;

  const UnityWidget({
    super.key,
    this.onUnityCreated,
    this.onUnityMessage,
    this.fullscreen,
    this.hideStatus,
    this.useAndroidViewSurface,
  });

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'AR Garden requires Unity library.\nPlease export from Unity IDE.',
        textAlign: TextAlign.center,
      ),
    );
  }
}
