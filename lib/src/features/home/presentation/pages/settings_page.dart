// lib/src/features/home/presentation/pages/settings_page.dart

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // global
  static const _kLangKey = 'localeChoice';
  bool _soundEnabled = true;
  int _languageValue = 0;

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
  final _options = [
    'option_ding'.tr(),
    'option_bell'.tr(),
    'option_triumphal'.tr(),
    'option_biunfal'.tr(),
    'option_pencil'.tr(),
  ];

  final _labels = [
    'lang_auto'.tr(),
    'lang_es'.tr(),
    'lang_en'.tr(),
    'lang_ko'.tr(),
  ];

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _languageValue = prefs.getInt(_kLangKey) ?? 0;
      _soundEnabled = prefs.getBool(_kEnabledKey) ?? true;
      _successSound = prefs.getInt(_kSuccessKey) ?? 0;
      _finalSound = prefs.getInt(_kFinalKey) ?? 1;
      _traceSound = prefs.getInt(_kTraceKey) ?? 2;
      _tracePencil = prefs.getInt(_kTracePencil) ?? 4;
    });
  }

  Future<void> _setLanguage(int v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kLangKey, v);
    setState(() => _languageValue = v);

    // Aplicamos la localización en caliente:
    late Locale newLocale;
    if (v == 0) {
      // Usar sistema: buscamos el locale de sistema dentro de nuestros soportados
      final sys = WidgetsBinding.instance.window.locale;
      newLocale = context.supportedLocales.firstWhere(
        (l) => l.languageCode == sys.languageCode,
        orElse: () => context.fallbackLocale!,
      );
    } else if (v == 1) {
      newLocale = const Locale('es');
    } else if (v == 2) {
      newLocale = const Locale('en');
    } else {
      newLocale = const Locale('ko');
    }

    await context.setLocale(newLocale);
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
        title: Text('settings_title'.tr()),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: Text('sound_effects'.tr()),
            subtitle: Text('sound_effects_subtitle'.tr()),
            value: _soundEnabled,
            onChanged: _setEnabled,
            secondary: const Icon(Icons.volume_up),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.emoji_events, color: Colors.green),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'sound_success'.tr(),
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: DropdownButton<int>(
                    isExpanded: true,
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
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.emoji_events, color: Colors.amber),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'sound_final'.tr(),
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: DropdownButton<int>(
                    isExpanded: true,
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
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.create, color: Colors.blue),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'sound_trace'.tr(),
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: DropdownButton<int>(
                    isExpanded: true,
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
          ),
          const Divider(),
          ListTile(
            title: Text('language'.tr()),
            subtitle: Text(_labels[_languageValue]),
            leading: const Icon(Icons.language),
            trailing: DropdownButton<int>(
              value: _languageValue,
              items: List.generate(
                _labels.length,
                (i) => DropdownMenuItem(
                  value: i,
                  child: Text(_labels[i]),
                ),
              ),
              onChanged: (v) {
                if (v != null) _setLanguage(v);
              },
            ),
          ),
        ],
      ),
    );
  }
}
