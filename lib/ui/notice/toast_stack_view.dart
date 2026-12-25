import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/notice/toast_stack.dart';

/// The toasts of the app, as [toastProvider] has them.
class ToastStackView extends ConsumerWidget {
  /// Creates the stack, which fills the window.
  const ToastStackView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ToastStack(toasts: ref.watch(toastProvider));
  }
}
