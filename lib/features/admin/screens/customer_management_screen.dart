import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../providers/admin_provider.dart';
import '../../../utils/formatters.dart';

class CustomerManagementScreen extends ConsumerStatefulWidget {
  const CustomerManagementScreen({super.key});

  @override
  ConsumerState<CustomerManagementScreen> createState() => _CustomerManagementScreenState();
}

class _CustomerManagementScreenState extends ConsumerState<CustomerManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manajemen Pelanggan')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari pelanggan...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          Expanded(child: _buildUserList()),
        ],
      ),
    );
  }

  Widget _buildUserList() {
    final stream = _searchQuery.isEmpty
        ? ref.read(adminManagementServiceProvider).getAllUsers()
        : ref.read(adminManagementServiceProvider).searchUsers(_searchQuery);

    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final users = snapshot.data!.docs;
        if (users.isEmpty) return const Center(child: Text('Tidak ada pelanggan'));

        return ListView.builder(
          itemCount: users.length,
          itemBuilder: (context, index) {
            final doc = users[index];
            final data = doc.data() as Map<String, dynamic>;
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFF6F4E37),
                  child: Text(
                    (data['nama'] ?? '?').toString().substring(0, 1).toUpperCase(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(data['nama'] ?? 'Tanpa Nama'),
                subtitle: Text('${data['email'] ?? ''} | ${data['level'] ?? 'Bronze'}'),
                trailing: Text(
                  data['isMember'] == true ? 'Member' : 'Non-Member',
                  style: TextStyle(
                    color: data['isMember'] == true ? Colors.green : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onTap: () => _showUserDetail(doc.id, data),
              ),
            );
          },
        );
      },
    );
  }

  void _showUserDetail(String uid, Map<String, dynamic> data) {
    final levelController = TextEditingController(text: data['level'] ?? 'Bronze');
    final poinController = TextEditingController(text: '${data['poin'] ?? 0}');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: 16, right: 16, top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(data['nama'] ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Email: ${data['email'] ?? ''}'),
            Text('No HP: ${data['noHp'] ?? '-'}'),
            Text('Level: ${data['level'] ?? 'Bronze'}'),
            Text('Poin: ${data['poin'] ?? 0}'),
            Text('Total Transaksi: ${Formatters.currency(data['totalTransaksi'] ?? 0)}'),
            Text('Member: ${data['isMember'] == true ? 'Aktif' : 'Tidak'}'),
            const SizedBox(height: 16),
            TextField(
              controller: levelController,
              decoration: const InputDecoration(labelText: 'Level', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: poinController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Poin', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await ref.read(adminManagementServiceProvider).updateUserMembership(uid, level: levelController.text, poin: int.tryParse(poinController.text));
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Simpan Perubahan'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
