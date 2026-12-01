import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'create_cv_screen.dart';
import 'cv_detail_screen.dart';
import '../widgets/glass_background.dart';
import '../widgets/glass_container.dart';
import '../../main.dart' show apiService;

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<List<dynamic>> _cvsFuture;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _refreshCVs();
  }

  void _refreshCVs() {
    setState(() {
      _cvsFuture = apiService.fetchCVs();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            GlassContainer(
              padding: const EdgeInsets.all(8),
              borderRadius: BorderRadius.circular(10),
              child: const Text(
                'L2',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Text('LinkedIn2CV', style: TextStyle(color: Colors.white)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _refreshCVs,
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
          IconButton(
            onPressed: () async {
              await apiService.logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/');
              }
            },
            icon: const Icon(Icons.logout, color: Colors.white70),
            tooltip: 'Çıkış Yap',
          ),
        ],
      ),
      body: GlassBackground(
        child: FutureBuilder<List<dynamic>>(
        future: _cvsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            final errStr = snapshot.error.toString();
            final isAuthError =
                errStr.contains('Oturum') || errStr.contains('401');
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isAuthError ? Icons.lock_outline : Icons.error_outline,
                      size: 60,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'CV listesi su anda alinamadi.\n$errStr',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 16),
                    if (isAuthError)
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pushReplacementNamed(context, '/');
                        },
                        icon: const Icon(Icons.login),
                        label: const Text('Giriş Yap'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4F46E5),
                          foregroundColor: Colors.white,
                        ),
                      )
                    else
                      ElevatedButton(
                        onPressed: _refreshCVs,
                        child: const Text('Tekrar Dene'),
                      ),
                  ],
                ),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState();
          }

          final cvs = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: cvs.length,
            itemBuilder: (context, index) {
              final cv = cvs[index];
              return _buildCVCard(cv);
            },
          );
        },
      ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateCVScreen()),
          );
          if (result == true) _refreshCVs();
        },
        icon: const Icon(Icons.add),
        label: const Text('Yeni CV'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: GlassContainer(
        padding: const EdgeInsets.all(32),
        margin: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.folder_open, size: 80, color: Colors.white.withValues(alpha: 0.8)),
            const SizedBox(height: 16),
            const Text(
              'Henüz CV Yok',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          const SizedBox(height: 8),
            Text(
              'İlk CV\'nizi oluşturarak başlayın.',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCVCard(Map<String, dynamic> cv) {
    return GlassContainer(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CVDetailScreen(cvId: cv['id']),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: const Color(0xFFEEF2FF),
                      backgroundImage: cv['profile_image_url'] != null
                          ? NetworkImage(cv['profile_image_url'])
                          : null,
                      child: cv['profile_image_url'] == null
                          ? const Icon(Icons.person, color: Color(0xFF818CF8))
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cv['full_name'] ?? 'İsimsiz',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            cv['title'] ?? 'Ünvan Yok',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: cv['language'] == 'en'
                            ? Colors.blue[50]
                            : Colors.green[50],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        (cv['language'] ?? 'tr').toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: cv['language'] == 'en'
                              ? Colors.blue[700]
                              : Colors.green[700],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (cv['location'] != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 14, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            cv['location'],
                            style: TextStyle(
                                fontSize: 12, color: Colors.white.withValues(alpha: 0.7)),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                Row(
                  children: [
                    const Icon(FontAwesomeIcons.linkedin,
                        size: 14, color: Color(0xFF3B82F6)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        cv['linkedin_url'] ?? '',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.white70),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                CVDetailScreen(cvId: cv['id']),
                          ),
                        );
                      },
                      child: const Text('Görüntüle', style: TextStyle(color: Colors.white)),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.download_outlined, size: 20, color: Colors.white),
                          onPressed: () async {
                            final pdfUrl = apiService.getPdfUrl(cv['id']);
                            final uri = Uri.parse(pdfUrl);
                            try {
                              if (!await launchUrl(uri,
                                  mode: LaunchMode.externalApplication)) {
                                await launchUrl(uri,
                                    mode: LaunchMode.inAppBrowserView);
                              }
                            } catch (_) {}
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.redAccent, size: 20),
                          onPressed: () =>
                              _confirmDelete(cv['id'], cv['full_name']),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(int id, String name) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('CV Silinecek'),
        content:
            Text('"$name" isimli CV kalıcı olarak silinecektir. Emin misiniz?'),
        actions: [
          TextButton(
            onPressed: _isDeleting ? null : () => Navigator.pop(dialogContext),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: _isDeleting
                ? null
                : () async {
                    setState(() {
                      _isDeleting = true;
                    });
                    Navigator.pop(dialogContext);

                    final scaffoldMessenger = ScaffoldMessenger.of(context);
                    scaffoldMessenger.showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Text('"$name" siliniyor...'),
                          ],
                        ),
                        duration: const Duration(days: 1),
                      ),
                    );

                    try {
                      final success = await apiService.deleteCV(id);
                      scaffoldMessenger.hideCurrentSnackBar();
                      if (mounted) {
                        if (success) {
                          _refreshCVs();
                          scaffoldMessenger.showSnackBar(
                            const SnackBar(
                              content: Text('CV başarıyla silindi.'),
                              backgroundColor: Colors.green,
                              duration: Duration(seconds: 2),
                            ),
                          );
                        } else {
                          scaffoldMessenger.showSnackBar(
                            const SnackBar(
                              content: Text('CV silinirken bir hata oluştu.'),
                              backgroundColor: Colors.red,
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      }
                    } catch (e) {
                      scaffoldMessenger.hideCurrentSnackBar();
                      if (mounted) {
                        scaffoldMessenger.showSnackBar(
                          SnackBar(
                            content: Text('Hata: ${e.toString()}'),
                            backgroundColor: Colors.red,
                            duration: const Duration(seconds: 3),
                          ),
                        );
                      }
                    } finally {
                      if (mounted) {
                        setState(() {
                          _isDeleting = false;
                        });
                      }
                    }
                  },
            child: const Text('Kalıcı Olarak Sil',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
