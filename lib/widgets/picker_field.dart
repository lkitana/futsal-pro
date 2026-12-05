import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'common.dart';

class PickerOption<T> {
  const PickerOption(this.value, this.label, {this.subtitle});

  final T value;
  final String label;
  final String? subtitle;
}

/// Kolom isian yang membuka daftar pilihan di lembar bawah.
/// Dipakai sebagai pengganti `<select>`.
class PickerField<T> extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.options,
    required this.onChanged,
    this.value,
    this.enabled = true,
  });

  final String label;
  final List<PickerOption<T>> options;
  final ValueChanged<T> onChanged;
  final T? value;
  final bool enabled;

  PickerOption<T>? get _terpilih {
    for (final o in options) {
      if (o.value == value) return o;
    }
    return null;
  }

  Future<void> _buka(BuildContext context) async {
    final hasil = await showModalBottomSheet<PickerOption<T>>(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(label.toUpperCase(), style: AppText.headlineMd),
            ),
            const Divider(height: 1, color: AppColors.outline),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final o in options)
                    ListTile(
                      title: Text(o.label, style: AppText.bodyMd),
                      subtitle: o.subtitle == null ? null : Text(o.subtitle!, style: AppText.monoSm),
                      trailing: o.value == value ? const Icon(Icons.check, color: AppColors.primary) : null,
                      onTap: () => Navigator.pop(ctx, o),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (hasil != null) onChanged(hasil.value);
  }

  @override
  Widget build(BuildContext context) {
    final terpilih = _terpilih;
    return InkWell(
      onTap: enabled ? () => _buka(context) : null,
      child: InputDecorator(
        isEmpty: terpilih == null,
        decoration: dekorasiField(label, suffix: const Icon(Icons.arrow_drop_down)),
        child: Text(terpilih?.label ?? '', style: AppText.bodyMd, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
