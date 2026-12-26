const String _on = 'on';
const String _off = 'off';

/// Whether the sound is on, from what was [saved] of it, if anything was. It is
/// off only for who turned it off.
bool soundFromSaved(String? saved) => saved != _off;

/// What to save of the sound, which is on or not as [isOn] says.
String savedSound({required bool isOn}) => isOn ? _on : _off;
