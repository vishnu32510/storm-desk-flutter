import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/storm_desk_cubit.dart';
import '../cubit/storm_desk_state.dart';

class ModelSelectorBar extends StatelessWidget {
  const ModelSelectorBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocBuilder<StormDeskCubit, StormDeskState>(
      builder: (context, state) {
        final cubit = context.read<StormDeskCubit>();
        final providers = state.catalog?.providers ?? const [];
        final currentProvider = state.currentProviderItem;
        final models = currentProvider?.models ?? const [];

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(
              bottom: BorderSide(color: colors.outlineVariant),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // Engine toggle (ADK Multi-Turn Chat vs Single Query)
                Container(
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.all(2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _EngineChip(
                        label: 'ADK Chat',
                        selected: state.engine == 'adk',
                        onTap: () => cubit.setEngine('adk'),
                      ),
                      _EngineChip(
                        label: 'Single',
                        selected: state.engine == 'planner',
                        onTap: () => cubit.setEngine('planner'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Provider dropdown (Gemini / Groq)
                if (providers.isNotEmpty)
                  _CompactDropdown<String>(
                    value: providers.any((p) => p.id == state.selectedProvider)
                        ? state.selectedProvider
                        : providers.first.id,
                    items: providers
                        .map(
                          (p) => DropdownMenuItem<String>(
                            value: p.id,
                            child: Text(
                              p.id == 'gemini' ? 'Gemini' : 'Groq',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) cubit.setProvider(val);
                    },
                  ),

                const SizedBox(width: 8),

                // Curated Model dropdown (Gemini: 3.1, 3.5, Helium; Groq: all)
                if (models.isNotEmpty)
                  _CompactDropdown<String>(
                    value: models.any((m) => m.id == state.selectedModel)
                        ? state.selectedModel
                        : models.first.id,
                    items: models
                        .map(
                          (m) => DropdownMenuItem<String>(
                            value: m.id,
                            child: Text(
                              _shortModelLabel(m.id, m.label),
                              style: theme.textTheme.labelMedium,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) cubit.setModel(val);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _shortModelLabel(String id, String label) {
    final clean = label.replaceAll(RegExp(r'\s*\([^)]*\)'), '').trim();
    return clean.isNotEmpty ? clean : id;
  }
}

class _EngineChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _EngineChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? colors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? colors.onPrimary : colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _CompactDropdown<T> extends StatelessWidget {
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const _CompactDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          borderRadius: BorderRadius.circular(12),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 16,
            color: colors.onSurfaceVariant,
          ),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
