import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../data/app_store.dart';

/// Memuat data lewat [muat] lalu menampilkannya dengan [builder].
///
/// Dimuat ulang otomatis saat data di [AppStore] berubah atau saat [kunci]
/// berganti (mis. tanggal atau kata pencarian). Data lama tetap tampil selama
/// pemuatan ulang sehingga layar tidak berkedip.
class DataLoader<T> extends StatefulWidget {
  const DataLoader({super.key, required this.muat, required this.builder, this.kunci});

  final Future<T> Function(AppStore store) muat;
  final Widget Function(BuildContext context, T data) builder;
  final Object? kunci;

  @override
  State<DataLoader<T>> createState() => _DataLoaderState<T>();
}

class _DataLoaderState<T> extends State<DataLoader<T>> {
  T? _data;
  Object? _galat;
  bool _sudahAda = false;
  int _revisi = -1;
  Object? _kunci;
  int _tiket = 0;

  void _muat(AppStore store) {
    final tiket = ++_tiket;
    widget.muat(store).then((d) {
      if (!mounted || tiket != _tiket) return;
      setState(() {
        _data = d;
        _sudahAda = true;
        _galat = null;
      });
    }, onError: (Object e) {
      if (!mounted || tiket != _tiket) return;
      setState(() => _galat = e);
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    if (store.revisi != _revisi || widget.kunci != _kunci) {
      _revisi = store.revisi;
      _kunci = widget.kunci;
      _muat(store);
    }
    if (_galat != null && !_sudahAda) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text('Gagal memuat data: $_galat', style: AppText.bodyMd.warna(AppColors.error)),
      );
    }
    if (!_sudahAda) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return widget.builder(context, _data as T);
  }
}
