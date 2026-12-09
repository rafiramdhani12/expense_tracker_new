import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:android_app/providers/auth_provider.dart';
import 'package:android_app/providers/category_provider.dart';
import 'package:android_app/providers/expense_provider.dart';
import 'package:android_app/providers/wallet_provider.dart';
import 'package:android_app/pages/category_page.dart';
import 'package:android_app/pages/login_page.dart';
import 'package:android_app/widgets/dashboard_view.dart';
import 'package:android_app/widgets/wallet_view.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;
  final ImagePicker _picker = ImagePicker();

  void _onNavBarTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  InputDecoration _buildInputDecoration({
    required String label,
    required IconData icon,
    String? hint,
    String? prefixText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixText: prefixText,
      prefixIcon: Icon(icon, size: 20),
      filled: true,
      fillColor: Colors.grey.shade100,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.primary,
          width: 1.5,
        ),
      ),
    );
  }

  // MODAL FORM TAMBAH PENGELUARAN
  Future<void> _showAddTransactionModal(BuildContext context) async {
    final walletProvider = context.read<WalletProvider>();
    final categoryProvider = context.read<CategoryProvider>();
    final userId = context.read<AuthProvider>().user?.id;

    if (userId == null) return;

    // Pastikan data dompet dan kategori terbaru sudah dimuat
    await Future.wait([
      walletProvider.fetchWallets(userId),
      categoryProvider.fetchCategories(userId),
    ]);
    if (!context.mounted) return;

    if (walletProvider.wallets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Buat dompet terlebih dahulu di menu Wallets!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (categoryProvider.categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Buat kategori terlebih dahulu di ikon kategori atas!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final TextEditingController titleController = TextEditingController();
    final TextEditingController subtitleController = TextEditingController();
    final TextEditingController nominalController = TextEditingController();

    List<File> selectedImages = [];
    int? selectedWalletId = walletProvider.wallets.first.id;
    int? selectedCategoryId = categoryProvider.categories.first.id;
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            Future<void> pickFromGallery() async {
              try {
                final List<XFile> pickedFiles = await _picker.pickMultiImage(
                  maxWidth: 1080,
                  imageQuality: 85,
                );
                if (pickedFiles.isNotEmpty) {
                  setModalState(() {
                    selectedImages.addAll(
                      pickedFiles.map((file) => File(file.path)),
                    );
                  });
                }
              } catch (e) {
                debugPrint('Gagal memilih gambar: $e');
              }
            }

            Future<void> pickFromCamera() async {
              try {
                final XFile? pickedFile = await _picker.pickImage(
                  source: ImageSource.camera,
                  maxWidth: 1080,
                  imageQuality: 85,
                );
                if (pickedFile != null) {
                  setModalState(() {
                    selectedImages.add(File(pickedFile.path));
                  });
                }
              } catch (e) {
                debugPrint('Gagal mengambil foto: $e');
              }
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
                left: 20,
                right: 20,
                top: 12,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Drag Handle
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    // Header Modal
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Catat Pengeluaran',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close, color: Colors.grey),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 1. Input Title
                    TextField(
                      controller: titleController,
                      textInputAction: TextInputAction.next,
                      decoration: _buildInputDecoration(
                        label: 'Judul Pengeluaran',
                        hint: 'cth: Makan Malam',
                        icon: Icons.receipt_long_outlined,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 2. Input Subtitle
                    TextField(
                      controller: subtitleController,
                      textInputAction: TextInputAction.next,
                      decoration: _buildInputDecoration(
                        label: 'Catatan / Subtitle (Opsional)',
                        hint: 'cth: Pecel Lele + Es Teh',
                        icon: Icons.notes_rounded,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 3. Input Nominal
                    TextField(
                      controller: nominalController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      decoration: _buildInputDecoration(
                        label: 'Nominal',
                        hint: '0',
                        prefixText: 'Rp ',
                        icon: Icons.payments_outlined,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 4. Dropdown Pilih Dompet
                    DropdownButtonFormField<int>(
                      value: selectedWalletId,
                      decoration: _buildInputDecoration(
                        label: 'Dompet',
                        icon: Icons.account_balance_wallet_outlined,
                      ),
                      items: walletProvider.wallets.map((w) {
                        return DropdownMenuItem(
                          value: w.id,
                          child: Text(w.name),
                        );
                      }).toList(),
                      onChanged: (val) =>
                          setModalState(() => selectedWalletId = val),
                    ),
                    const SizedBox(height: 12),

                    // 5. Dropdown Pilih Kategori
                    DropdownButtonFormField<int>(
                      value: selectedCategoryId,
                      decoration: _buildInputDecoration(
                        label: 'Kategori',
                        icon: Icons.category_outlined,
                      ),
                      items: categoryProvider.categories.map((c) {
                        return DropdownMenuItem(
                          value: c.id,
                          child: Text(c.name),
                        );
                      }).toList(),
                      onChanged: (val) =>
                          setModalState(() => selectedCategoryId = val),
                    ),
                    const SizedBox(height: 16),

                    // 6. Section Lampiran Foto (Sesuai kolom image: text[])
                    Text(
                      'Lampiran Struk (${selectedImages.length})',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: pickFromGallery,
                            icon: const Icon(Icons.photo_library_outlined, size: 18),
                            label: const Text('Galeri'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: pickFromCamera,
                            icon: const Icon(Icons.camera_alt_outlined, size: 18),
                            label: const Text('Kamera'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Preview Thumbnail Gambar
                    if (selectedImages.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 84,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: selectedImages.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            return Stack(
                              clipBehavior: Clip.none,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(
                                    selectedImages[index],
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: -6,
                                  right: -6,
                                  child: GestureDetector(
                                    onTap: () {
                                      setModalState(() {
                                        selectedImages.removeAt(index);
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),

                    // Tombol Submit
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                final title = titleController.text.trim();
                                final subtitle = subtitleController.text.trim();
                                final nominal = int.tryParse(
                                  nominalController.text.trim(),
                                );

                                if (title.isEmpty ||
                                    nominal == null ||
                                    nominal <= 0 ||
                                    selectedWalletId == null ||
                                    selectedCategoryId == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Lengkapi judul, nominal, dompet, dan kategori!',
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                  return;
                                }

                                setModalState(() => isSubmitting = true);

                                final imagePaths = selectedImages
                                    .map((file) => file.path)
                                    .toList();

                                final success = await context
                                    .read<ExpenseProvider>()
                                    .addTransaction(
                                      title: title,
                                      subtitle: subtitle,
                                      nominal: nominal,
                                      image: imagePaths,
                                      userId: userId,
                                      categoryId: selectedCategoryId!,
                                      walletId: selectedWalletId!,
                                    );

                                if (ctx.mounted) {
                                  setModalState(() => isSubmitting = false);
                                  if (success) {
                                    Navigator.pop(ctx);
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Gagal menyimpan pengeluaran'),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                }
                              },
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: isSubmitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Simpan Pengeluaran',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final initial = (user != null && user.username.isNotEmpty)
        ? user.username[0].toUpperCase()
        : 'U';

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Text(
                initial,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selamat datang,',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                Text(
                  user != null ? user.username : 'Lolok Tracker',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Kelola Kategori',
            icon: const Icon(Icons.category_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CategoryPage()),
              );
            },
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            onPressed: () {
              context.read<AuthProvider>().logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
          ),
        ],
      ),
      body: _selectedIndex == 0
          ? const DashboardView()
          : const WalletsView(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTransactionModal(context),
        shape: const CircleBorder(),
        elevation: 3,
        child: const Icon(Icons.add, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: Colors.white,
        elevation: 10,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                index: 0,
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'Home',
              ),
              const SizedBox(width: 48), // Ruang untuk lekukan FAB tengah
              _buildNavItem(
                index: 1,
                icon: Icons.account_balance_wallet_outlined,
                activeIcon: Icons.account_balance_wallet_rounded,
                label: 'Wallets',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    final isSelected = _selectedIndex == index;
    final color = isSelected
        ? Theme.of(context).colorScheme.primary
        : Colors.grey.shade500;

    return InkWell(
      onTap: () => _onNavBarTapped(index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isSelected ? activeIcon : icon, color: color, size: 24),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}