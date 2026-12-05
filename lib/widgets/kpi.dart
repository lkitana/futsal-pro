import 'package:flutter/material.dart';

import '../core/theme.dart';

class KpiCard extends StatelessWidget {
  const KpiCard({
    super.key,
    required this.label,
    required this.nilai,
    this.satuan,
    this.warnaNilai = AppColors.onSurface,
    this.keterangan,
    this.fullWidth = false,
  });

  final String label;
  final String nilai;
  final String? satuan;
  final Color warnaNilai;
  final String? keterangan;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    if (fullWidth) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.outline),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label.toUpperCase(), style: AppText.labelSm.warna(AppColors.textMuted)),
            Text(nilai, style: AppText.monoLg.warna(warnaNilai)),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.labelSm.warna(AppColors.textMuted),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                text: nilai,
                style: AppText.monoLg.warna(warnaNilai),
                children: [
                  if (satuan != null)
                    TextSpan(
                      text: ' ${satuan!.toUpperCase()}',
                      style: AppText.monoSm.warna(AppColors.textMuted),
                    ),
                ],
              ),
            ),
          ),
          if (keterangan != null) ...[
            const SizedBox(height: 2),
            Text(
              keterangan!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.monoSm.warna(AppColors.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

/// Layout grid 2-kolom untuk stat cards (gap 8px).
class KpiGrid extends StatelessWidget {
  const KpiGrid({super.key, required this.kartu});

  final List<Widget> kartu;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        const gap = 8.0;
        final halfWidth = (c.maxWidth - gap) / 2;
        final items = <Widget>[];

        for (final item in kartu) {
          if (item is KpiCard && item.fullWidth) {
            items.add(SizedBox(width: c.maxWidth, child: item));
          } else {
            items.add(SizedBox(width: halfWidth, child: item));
          }
        }

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: items,
        );
      },
    );
  }
}
