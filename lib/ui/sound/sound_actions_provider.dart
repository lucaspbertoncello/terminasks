import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/ui/sound/sound_actions.dart';

/// What the person may do to the sound of the app.
final Provider<SoundActions> soundActionsProvider = Provider(SoundActions.new);
