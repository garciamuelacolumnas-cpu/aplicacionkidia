// lib/src/features/home/presentation/pages/settings_page.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // global
  bool _soundEnabled = true;

  // tres ajustes separados
  int _successSound = 0;
  int _finalSound = 1;
  int _traceSound = 2;
  int _tracePencil = 3;

  // claves en SharedPreferences
  static const _kEnabledKey = 'soundEnabled';
  static const _kSuccessKey = 'soundSuccessChoice';
  static const _kFinalKey = 'soundFinalChoice';
  static const _kTraceKey = 'soundTraceChoice';
  static const _kTracePencil = 'soundPencilChoice';

  // etiquetas comunes
  static const _options = [
    'Ding clásico',
    'Campana suave',
    'Sonido triunfal',
    'Sonido Biunfal',
    'Sonido Lapiz',
  ];

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _soundEnabled = prefs.getBool(_kEnabledKey) ?? true;
      _successSound = prefs.getInt(_kSuccessKey) ?? 0;
      _finalSound = prefs.getInt(_kFinalKey) ?? 1;
      _traceSound = prefs.getInt(_kTraceKey) ?? 2;
      _tracePencil = prefs.getInt(_kTracePencil) ?? 4;
    });
  }

  Future<void> _setEnabled(bool v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kEnabledKey, v);
    setState(() => _soundEnabled = v);
  }

  Future<void> _setSuccess(int v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kSuccessKey, v);
    setState(() => _successSound = v);
  }

  Future<void> _setFinal(int v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kFinalKey, v);
    setState(() => _finalSound = v);
  }

  Future<void> _setPencil(int v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kTracePencil, v);
    setState(() => _tracePencil = v);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Efectos de sonido'),
            subtitle: const Text('Activar/desactivar todos'),
            value: _soundEnabled,
            onChanged: _setEnabled,
            secondary: const Icon(Icons.volume_up),
          ),
          const Divider(),
          ListTile(
            title: const Text('Sonido felicitación (éxito)'),
            subtitle: Text(_options[_successSound]),
            leading: const Icon(Icons.emoji_events, color: Colors.green),
            trailing: DropdownButton<int>(
              value: _successSound,
              items: List.generate(
                _options.length,
                (i) => DropdownMenuItem(
                  value: i,
                  child: Text(_options[i]),
                ),
              ),
              onChanged: _soundEnabled
                  ? (v) {
                      if (v != null) _setSuccess(v);
                    }
                  : null,
            ),
          ),
          const Divider(),
          ListTile(
            title: const Text('Sonido felicitación (final)'),
            subtitle: Text(_options[_finalSound]),
            leading: const Icon(Icons.emoji_events, color: Colors.amber),
            trailing: DropdownButton<int>(
              value: _finalSound,
              items: List.generate(
                _options.length,
                (i) => DropdownMenuItem(
                  value: i,
                  child: Text(_options[i]),
                ),
              ),
              onChanged: _soundEnabled
                  ? (v) {
                      if (v != null) _setFinal(v);
                    }
                  : null,
            ),
          ),
          const Divider(),
          ListTile(
            title: const Text('Sonido trazo de letra'),
            subtitle: Text(_options[_tracePencil]),
            leading: const Icon(Icons.create, color: Colors.blue),
            trailing: DropdownButton<int>(
              value: _tracePencil,
              items: List.generate(
                _options.length,
                (i) => DropdownMenuItem(
                  value: i,
                  child: Text(_options[i]),
                ),
              ),
              onChanged: _soundEnabled
                  ? (v) {
                      if (v != null) _setPencil(v);
                    }
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
