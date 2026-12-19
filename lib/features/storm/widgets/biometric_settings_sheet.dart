import 'package:code_store_biometrics/code_store_biometrics.dart';
import 'package:code_store_core/code_store_core.dart';
import 'package:code_store_theme/code_store_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/app_constants.dart';
import '../models/storm_models.dart';

Future<void> showSecurityAndThemeSheet(
  BuildContext context, {
  StormHealth? health,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _SecurityAndThemeSheet(health: health),
  );
}

class _SecurityAndThemeSheet extends StatefulWidget {
  final StormHealth? health;

  const _SecurityAndThemeSheet({this.health});

  @override
  State<_SecurityAndThemeSheet> createState() => _SecurityAndThemeSheetState();
}

class _SecurityAndThemeSheetState extends State<_SecurityAndThemeSheet> {
  final IBiometricService _biometrics = getIt<IBiometricService>();
  bool _loading = true;
  bool _supported = false;
  bool _enrolled = false;
  bool _appLockEnabled = false;
  List<BiometricType> _types = const [];

  @override
  void initState() {
    super.initState();
    _loadBiometrics();
  }

  Future<void> _loadBiometrics() async {
    final supported = await _biometrics.isDeviceSupported();
    final enrolled = await _biometrics.hasEnrolledBiometrics();
    final types = await _biometrics.getAvailableBiometrics();
    final enabled = await _biometrics.isAppLockEnabled();
    if (!mounted) return;
    setState(() {
      _supported = supported;
      _enrolled = enrolled;
      _types = types;
      _appLockEnabled = enabled;
      _loading = false;
    });
  }

  Future<void> _toggleAppLock(bool value) async {
    final result = await _biometrics.authenticate(
      localizedReason: value
          ? 'Verify Face ID or Fingerprint to enable Storm Desk App Lock'
          : 'Verify Face ID or Fingerprint to disable Storm Desk App Lock',
    );
    if (!mounted) return;
    if (result.isSuccess) {
      await _biometrics.setAppLockEnabled(value);
      setState(() => _appLockEnabled = value);
      getIt<IToastService>().showSuccess(
        value ? 'Biometric App Lock enabled' : 'Biometric App Lock disabled',
      );
    } else {
      getIt<IToastService>().showError(
        result.errorMessage ?? 'Biometric verification canceled',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final biometricLabel = _types.isEmpty
        ? (_supported
              ? 'Device Passcode / Biometrics'
              : 'Unavailable on simulator')
        : _types.map((t) => t.name.toUpperCase()).join(', ');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Security & Appearance',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),

          // Theme selector using code_store_theme ThemeBloc
          BlocBuilder<ThemeBloc, ThemeState>(
            builder: (context, themeState) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Theme',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: themeState.availableThemes.map((t) {
                      final selected = t.id == themeState.currentTheme.id;
                      return ChoiceChip(
                        selected: selected,
                        label: Text(t.name),
                        avatar: t.icon is IconData
                            ? Icon(t.icon as IconData, size: 16)
                            : null,
                        onSelected: (_) {
                          context.read<ThemeBloc>().add(
                            ThemeEventChangeById(t.id),
                          );
                        },
                      );
                    }).toList(),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),

          // Biometric App Lock card using code_store_biometrics
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: _loading
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : Column(
                    children: [
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        secondary: Icon(
                          Icons.fingerprint_rounded,
                          color: colors.primary,
                        ),
                        title: const Text(
                          'Biometric App Lock',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          'Require Face ID / Fingerprint on launch & resume ($biometricLabel)',
                          style: theme.textTheme.bodySmall,
                        ),
                        value: _appLockEnabled,
                        onChanged: (_supported || _enrolled)
                            ? _toggleAppLock
                            : null,
                      ),
                      if (_appLockEnabled)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () {
                              Navigator.of(context).pop();
                              _biometrics.lock();
                            },
                            icon: const Icon(
                              Icons.lock_outline_rounded,
                              size: 16,
                            ),
                            label: const Text('Lock App Now'),
                          ),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 14),

          // Backend connection info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Connected Backend',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppConstants.apiBaseUrl,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
                if (widget.health != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Source: ${widget.health!.dataSource.toUpperCase()} · '
                    '${widget.health!.extractedReports}/${widget.health!.totalReports} extracted · '
                    '${widget.health!.mappedReports} mapped',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
