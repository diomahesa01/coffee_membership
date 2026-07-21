import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/admin_provider.dart';
import '../../constants/admin_design.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  Map<String, dynamic> _data = {};
  bool _isLoading = true;
  String? _errorMessage;
  bool _isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  String _formatNumber(dynamic value) {
    final num = int.tryParse('$value') ?? 0;
    if (num >= 1000000) {
      return '${(num / 1000000).toStringAsFixed(1)}jt';
    }
    if (num >= 1000) {
      return '${(num / 1000).toStringAsFixed(0)}rb';
    }
    return num.toString();
  }

  Future<void> _loadData() async {
    if (_isFirstLoad) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }
    try {
      final result = await ref.read(adminServiceProvider).getStatistik();
      if (mounted) {
        setState(() {
          _data = result;
          _isLoading = false;
          _errorMessage = null;
          _isFirstLoad = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Gagal memuat data. Periksa koneksi Anda.';
          _isFirstLoad = false;
        });
      }
    }
  }

  bool get _isEmpty {
    if (_data.isEmpty) return true;
    final keys = [
      'totalMember', 'totalKasir',
      'promoAktif', 'challengeAktif', 'totalReward', 'totalNotif'
    ];
    return keys.every((k) => (_data[k] ?? 0) == 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminStyle.bg,
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return AdminStyle.loadingState('Memuat data...');
    }

    if (_errorMessage != null) {
      return _buildErrorState();
    }

    if (_isEmpty) {
      return _buildEmptyState();
    }

    return _buildContent();
  }

  Widget _buildErrorState() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      children: [
        const SizedBox(height: 80),
        _buildHeader(),
        const SizedBox(height: 40),
        AdminStyle.errorState(
          message: _errorMessage!,
          onRetry: () {
            setState(() {
              _isLoading = true;
              _errorMessage = null;
            });
            _loadData();
          },
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      children: [
        const SizedBox(height: 80),
        _buildHeader(),
        const SizedBox(height: 40),
        AdminStyle.emptyState(
          icon: Icons.inbox_rounded,
          title: 'Belum Ada Data',
          subtitle: 'Data aplikasi masih kosong.\nSilakan kelola data melalui menu di bawah.',
        ),
      ],
    );
  }

  Widget _buildContent() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: AdminStyle.pagePaddingAll,
      children: [
        _buildHeader(),
        const SizedBox(height: 28),
        _buildRow(
          AdminStyle.statCard(
            value: _formatNumber(_data['totalMember']),
            label: 'Total Member',
            icon: Icons.people,
            color: AdminStyle.primary,
          ),
          AdminStyle.statCard(
            value: _formatNumber(_data['totalKasir']),
            label: 'Total Kasir',
            icon: Icons.badge,
            color: AdminStyle.accent,
          ),
        ),
        const SizedBox(height: 14),
        _buildRow(
          AdminStyle.statCard(
            value: _formatNumber(_data['promoAktif']),
            label: 'Promo Aktif',
            icon: Icons.campaign,
            color: AdminStyle.accent,
          ),
          AdminStyle.statCard(
            value: _formatNumber(_data['challengeAktif']),
            label: 'Challenge Aktif',
            icon: Icons.outlined_flag,
            color: AdminStyle.info,
          ),
        ),
        const SizedBox(height: 14),
        _buildRow(
          AdminStyle.statCard(
            value: _formatNumber(_data['totalReward']),
            label: 'Total Reward',
            icon: Icons.card_giftcard,
            color: AdminStyle.success,
          ),
          AdminStyle.statCard(
            value: _formatNumber(_data['totalNotif']),
            label: 'Total Notifikasi',
            icon: Icons.notifications,
            color: AdminStyle.ink,
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildHeader() {
    return AdminStyle.headerCard(
      title: 'Dashboard Admin',
      subtitle: 'Ringkasan data aplikasi',
      icon: Icons.dashboard_rounded,
    );
  }

  Widget _buildRow(Widget left, Widget right) {
    return Row(
      children: [
        Expanded(child: left),
        const SizedBox(width: 14),
        Expanded(child: right),
      ],
    );
  }
}
