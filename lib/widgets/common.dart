import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/models/enums.dart';

const _sudutStandard = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(6)));
const _sudutKecil = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4)));

ButtonStyle tombolUtama({double tinggi = 44}) => FilledButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.onPrimary,
      minimumSize: Size(0, tinggi),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      shape: _sudutStandard,
      textStyle: AppText.bodyMd.copyWith(fontWeight: FontWeight.w600),
    );

ButtonStyle tombolNetral({double tinggi = 44}) => OutlinedButton.styleFrom(
      backgroundColor: AppColors.surfaceCard,
      foregroundColor: AppColors.onSurface,
      side: const BorderSide(color: AppColors.outline),
      minimumSize: Size(0, tinggi),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      shape: _sudutStandard,
      textStyle: AppText.bodyMd.copyWith(fontWeight: FontWeight.w600),
    );

ButtonStyle tombolTeks({Color warna = AppColors.primary}) => TextButton.styleFrom(
      foregroundColor: warna,
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      shape: _sudutStandard,
      textStyle: AppText.bodyMd.copyWith(fontWeight: FontWeight.w600),
    );

InputDecoration dekorasiField(String label, {String? hint, Widget? prefix, Widget? suffix}) => InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: prefix,
      suffixIcon: suffix,
      filled: true,
      fillColor: AppColors.surfaceCard,
      isDense: false,
      labelStyle: AppText.labelSm.warna(AppColors.onSurfaceVariant),
      hintStyle: AppText.bodyMd.warna(AppColors.textMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(6)),
        borderSide: BorderSide(color: AppColors.outline),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(6)),
        borderSide: BorderSide(color: AppColors.outline),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(6)),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(6)),
        borderSide: BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(6)),
        borderSide: BorderSide(color: AppColors.error, width: 1.5),
      ),
    );

/// Flat white card dengan border 1px outline
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.judul,
    this.aksi,
    this.padding = const EdgeInsets.all(16),
    this.warna = AppColors.surfaceCard,
  });

  final Widget child;
  final String? judul;
  final Widget? aksi;
  final EdgeInsetsGeometry padding;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (judul != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.outline)),
              ),
              child: Row(
                children: [
                  Expanded(child: Text(judul!, style: AppText.headlineMd)),
                  if (aksi != null) aksi!,
                ],
              ),
            ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}

/// Tag label kecil (badge)
class Tag extends StatelessWidget {
  const Tag(this.teks, {super.key, this.latar = AppColors.surfaceSubtle, this.warna = AppColors.onSurfaceVariant, this.tebal = false});

  final String teks;
  final Color latar;
  final Color warna;
  final bool tebal;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: latar, borderRadius: BorderRadius.circular(4)),
      child: Text(
        teks,
        style: AppText.labelSm.warna(warna).copyWith(fontWeight: tebal ? FontWeight.w700 : FontWeight.w600),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final (latar, warna) = switch (status) {
      BookingStatus.confirmed => (AppColors.statusConfirmedBg, AppColors.statusConfirmedText),
      BookingStatus.pending => (AppColors.statusPendingBg, AppColors.statusPendingText),
      BookingStatus.completed => (AppColors.statusCompletedBg, AppColors.statusCompletedText),
      BookingStatus.cancelled => (AppColors.statusCancelledBg, AppColors.statusCancelledText),
    };
    return Tag(status.label, latar: latar, warna: warna);
  }
}

/// Kotak galat / peringatan banner
class PesanBox extends StatelessWidget {
  const PesanBox(this.pesan, {super.key, this.galat = true});

  final List<String> pesan;
  final bool galat;

  @override
  Widget build(BuildContext context) {
    final latar = galat ? AppColors.errorContainer : AppColors.statusConfirmedBg;
    final warna = galat ? AppColors.onErrorContainer : AppColors.statusConfirmedText;
    final border = galat ? AppColors.error : AppColors.statusConfirmedText;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(galat ? Icons.error : Icons.check_circle, size: 20, color: warna),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final p in pesan) Text(p, style: AppText.bodyMd.warna(warna).copyWith(fontWeight: FontWeight.w600))],
            ),
          ),
        ],
      ),
    );
  }
}

class KosongBox extends StatelessWidget {
  const KosongBox(this.teks, {super.key, this.ikon = Icons.receipt_long});

  final String teks;
  final IconData ikon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outline),
      ),
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 40, color: AppColors.textMuted),
          const SizedBox(height: 8),
          Text(teks, textAlign: TextAlign.center, style: AppText.bodyMd.warna(AppColors.textMuted)),
        ],
      ),
    );
  }
}

/// Dark snackbar persis dari design system (bg #181818, text #FFFFFF)
void tampilkanPesan(BuildContext context, String pesan, {bool galat = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: AppColors.snackbarBg,
        behavior: SnackBarBehavior.floating,
        shape: _sudutKecil,
        duration: const Duration(seconds: 3),
        content: Row(
          children: [
            Icon(galat ? Icons.error_outline : Icons.check_circle_outline, size: 18, color: AppColors.snackbarText),
            const SizedBox(width: 8),
            Expanded(child: Text(pesan, style: AppText.bodyMd.warna(AppColors.snackbarText))),
          ],
        ),
      ),
    );
}

/// Dialog konfirmasi (misal Hapus booking)
Future<bool> konfirmasi(
  BuildContext context, {
  required String judul,
  required String pesan,
  String tombol = 'Hapus',
}) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surfaceCard,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        side: BorderSide(color: AppColors.outline),
      ),
      title: Text(judul, style: AppText.headlineMd),
      content: Text(pesan, style: AppText.bodyMd.warna(AppColors.onSurfaceVariant)),
      actions: [
        OutlinedButton(
          style: tombolNetral(tinggi: 40),
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: AppColors.onError,
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            shape: _sudutStandard,
            textStyle: AppText.bodyMd.copyWith(fontWeight: FontWeight.w600),
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(tombol),
        ),
      ],
    ),
  );
  return hasil ?? false;
}

/// Body container dengan margin & max-width 390px (mobile) atau fluid
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        ),
      ],
    );
  }
}
