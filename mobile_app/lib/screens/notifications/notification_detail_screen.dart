import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/app_notification.dart';
import '../../services/notification_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/relative_time.dart';

class NotificationDetailScreen extends StatefulWidget {
  const NotificationDetailScreen({super.key, this.notificationService, this.notificationId});

  final NotificationService? notificationService;
  final int? notificationId;

  @override
  State<NotificationDetailScreen> createState() => _NotificationDetailScreenState();
}

class _NotificationDetailScreenState extends State<NotificationDetailScreen> {
  late final NotificationService _service = widget.notificationService ?? NotificationService();
  final List<String> _errors = [];
  AppNotification? _notification;
  bool _loading = true;
  bool _failed = false;
  int? _id;

  @override
  void initState() {
    super.initState();
    _id = widget.notificationId;
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_id != null) return;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map && args['id'] is int) {
      _id = args['id'] as int;
      _load();
    }
  }

  Future<void> _load() async {
    final id = _id;
    if (id == null) return;

    setState(() {
      _loading = true;
      _failed = false;
    });

    try {
      var item = await _service.show(id);

      // Tandai sudah dibaca di server bila sebelumnya belum dibaca.
      if (!item.isRead) {
        try {
          item = await _service.markRead(id);
        } catch (_) {
          // Status baca gagal disimpan tidak boleh menggagalkan tampilan detail.
        }
      }

      if (!mounted) return;
      setState(() {
        _notification = item;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Notifikasi', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        backgroundColor: AppColors.topBar,
        elevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_failed || _notification == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 80),
          const Icon(Icons.cloud_off, size: 40, color: AppColors.textSecondary),
          const SizedBox(height: 12),
          const Text(
            'Tidak dapat memuat detail notifikasi',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 12),
          Center(child: TextButton(onPressed: _load, child: const Text('Coba lagi'))),
        ],
      );
    }

    final item = _notification!;
    final accent = switch (item.type) {
      'error' => AppColors.error,
      'warning' => AppColors.warning,
      _ => AppColors.info,
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
                child: Text(
                  item.typeLabel,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: accent),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                item.title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                relativeTime(item.createdAt),
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (item.isAlert) ...[
          _PumpAlertCard(notification: item),
          const SizedBox(height: 12),
        ],
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Pesan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              Text(
                item.message,
                style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _card(
          child: Column(
            children: [
              _detailRow('Kategori', item.typeLabel),
              _detailRow('Status', item.isRead ? 'Sudah dibaca' : 'Belum dibaca'),
              _detailRow(
                'Waktu kejadian',
                item.createdAt == null
                    ? '-'
                    : DateFormat('dd MMM yyyy, HH:mm').format(item.createdAt!.toLocal()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Data notifikasi dari server belum memuat informasi perangkat atau sensor terkait, '
          'jadi detail tersebut tidak ditampilkan.',
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        if (_errors.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_errors.join(' '), style: const TextStyle(fontSize: 11, color: AppColors.error)),
          ),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
      child: child,
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu peringatan perangkat. Isinya hanya data dari server: aplikasi tidak
/// mengetahui status pompa dan tidak bisa menyalakannya.
class _PumpAlertCard extends StatelessWidget {
  const _PumpAlertCard({required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    final isError = notification.type == 'error';
    final accent = isError ? AppColors.error : AppColors.warning;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.water_damage_outlined, color: accent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isError ? 'Peringatan perangkat' : 'Perlu diperiksa',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            notification.title,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            notification.message,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          const Text(
            'Aplikasi belum menerima status pompa dari perangkat dan belum memiliki endpoint perintah, '
            'jadi pompa tidak dapat dinyalakan dari sini.',
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
