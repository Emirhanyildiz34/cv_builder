import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';
import 'edit_cv_screen.dart';
import '../widgets/glass_background.dart';
import '../widgets/glass_container.dart';

class CVDetailScreen extends StatefulWidget {
  final int cvId;
  const CVDetailScreen({super.key, required this.cvId});

  @override
  State<CVDetailScreen> createState() => _CVDetailScreenState();
}

class _CVDetailScreenState extends State<CVDetailScreen> {
  final ApiService _apiService = ApiService();
  late Future<Map<String, dynamic>> _cvFuture;

  // Her akordeyon bolumu icin acik/kapali durumu
  final Map<String, bool> _expanded = {};

  @override
  void initState() {
    super.initState();
    _refreshDetail();
  }

  void _refreshDetail() {
    setState(() {
      _cvFuture = _apiService.fetchCVDetail(widget.cvId);
    });
  }

  void _toggleSection(String key) {
    setState(() {
      _expanded[key] = !(_expanded[key] ?? false);
    });
  }

  bool _isExpanded(String key) => _expanded[key] ?? false;

  String _formatDateRange(dynamic start, dynamic end) {
    final s = start?.toString() ?? '';
    final e = end?.toString() ?? '';
    if (s.isNotEmpty && e.isNotEmpty) return '$s - $e';
    if (s.isNotEmpty) return s;
    if (e.isNotEmpty) return e;
    return '';
  }

  void _handleShare(Map<String, dynamic> cv) {
    final String pdfUrl = _apiService.getPdfUrl(cv['id']);
    final text =
        '${cv['full_name']} - ${cv['title']}\nCV\'mi goruntulemek icin tiklayin: $pdfUrl';

    if (kIsWeb) {
      _showShareDialog(text);
    } else {
      Share.share(text, subject: 'CV Paylasimi: ${cv['full_name']}');
    }
  }

  void _showShareDialog(String text) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('CV Paylas'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Asagidaki linki kopyalayin veya paylasin:'),
            const SizedBox(height: 12),
            SelectableText(text,
                style: TextStyle(
                    fontSize: 13, color: Colors.white.withValues(alpha: 0.9))),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Kapat')),
        ],
      ),
    );
  }

  Future<void> _handleDownload() async {
    final String pdfUrl = _apiService.getPdfUrl(widget.cvId);
    final Uri url = Uri.parse(pdfUrl);
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        if (!await launchUrl(url, mode: LaunchMode.platformDefault)) {
          _showError('PDF indirilemedi. Tarayici acilamiyor.');
        }
      }
    } catch (e) {
      try {
        await launchUrl(url, mode: LaunchMode.platformDefault);
      } catch (_) {
        _showError('PDF indirilemedi: $e');
      }
    }
  }

  void _showError(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('CV Detayi', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Duzenle',
            onPressed: () async {
              final cv = await _cvFuture;
              if (!context.mounted) return;
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => EditCVScreen(cv: cv)),
              );
              if (result == true) _refreshDetail();
            },
          ),
          IconButton(
            icon: const Icon(Icons.download_outlined),
            tooltip: 'PDF Indir',
            onPressed: _handleDownload,
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Paylas',
            onPressed: () async {
              final cv = await _cvFuture;
              _handleShare(cv);
            },
          ),
        ],
      ),
      body: GlassBackground(
        child: FutureBuilder<Map<String, dynamic>>(
          future: _cvFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(color: Colors.white));
            } else if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 56, color: Colors.redAccent),
                      const SizedBox(height: 16),
                      const Text('Veri yuklenemedi',
                          style: TextStyle(fontSize: 18, color: Colors.white)),
                      const SizedBox(height: 8),
                      Text('${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withValues(alpha: 0.6))),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: _refreshDetail,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Tekrar Dene'),
                      ),
                    ],
                  ),
                ),
              );
            } else if (!snapshot.hasData) {
              return const Center(
                  child: Text('Veri bulunamadi',
                      style: TextStyle(color: Colors.white)));
            }

            final cv = snapshot.data!;
            return _buildAccordionBody(cv);
          },
        ),
      ),
    );
  }

  Widget _buildAccordionBody(Map<String, dynamic> cv) {
    final experiences = cv['experiences'] as List? ?? [];
    final educations = cv['educations'] as List? ?? [];
    final skills = cv['skills'] as List? ?? [];
    final certifications = cv['certifications'] as List? ?? [];
    final projects = cv['projects'] as List? ?? [];
    final awards = cv['awards'] as List? ?? [];
    final volunteers = cv['volunteers'] as List? ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 40),
      child: Column(
        children: [
          _buildHeader(cv),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                if (cv['summary'] != null &&
                    cv['summary'].toString().isNotEmpty)
                  _accordionTile(
                    key: 'summary',
                    icon: Icons.person_outline,
                    title: 'Hakkinda',
                    color: const Color(0xFFF97316),
                    badge: null,
                    child: Text(cv['summary'].toString(),
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            height: 1.6,
                            fontSize: 14)),
                  ),
                if (experiences.isNotEmpty)
                  _accordionTile(
                    key: 'experience',
                    icon: Icons.work_outline,
                    title: 'Is Deneyimi',
                    color: const Color(0xFF3B82F6),
                    badge: '${experiences.length}',
                    child: Column(
                        children: experiences
                            .map((e) => _experienceItem(e))
                            .toList()),
                  ),
                if (educations.isNotEmpty)
                  _accordionTile(
                    key: 'education',
                    icon: Icons.school_outlined,
                    title: 'Egitim',
                    color: const Color(0xFF10B981),
                    badge: '${educations.length}',
                    child: Column(
                        children: educations
                            .map((e) => _educationItem(e))
                            .toList()),
                  ),
                if (skills.isNotEmpty)
                  _accordionTile(
                    key: 'skills',
                    icon: Icons.stars_outlined,
                    title: 'Yetenekler',
                    color: const Color(0xFF8B5CF6),
                    badge: '${skills.length}',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: skills.map((s) => _skillChip(s)).toList(),
                    ),
                  ),
                if (certifications.isNotEmpty)
                  _accordionTile(
                    key: 'certifications',
                    icon: Icons.verified_outlined,
                    title: 'Sertifikalar',
                    color: const Color(0xFFEAB308),
                    badge: '${certifications.length}',
                    child: Column(
                        children: certifications
                            .map((c) => _certificationItem(c))
                            .toList()),
                  ),
                if (projects.isNotEmpty)
                  _accordionTile(
                    key: 'projects',
                    icon: Icons.rocket_launch_outlined,
                    title: 'Projeler',
                    color: const Color(0xFF14B8A6),
                    badge: '${projects.length}',
                    child: Column(
                        children: projects
                            .map((p) => _projectItem(p))
                            .toList()),
                  ),
                if (awards.isNotEmpty)
                  _accordionTile(
                    key: 'awards',
                    icon: Icons.emoji_events_outlined,
                    title: 'Onur ve Oduller',
                    color: const Color(0xFFF59E0B),
                    badge: '${awards.length}',
                    child: Column(
                        children:
                            awards.map((a) => _awardItem(a)).toList()),
                  ),
                if (volunteers.isNotEmpty)
                  _accordionTile(
                    key: 'volunteers',
                    icon: Icons.volunteer_activism_outlined,
                    title: 'Gonullu Deneyim',
                    color: const Color(0xFF22C55E),
                    badge: '${volunteers.length}',
                    child: Column(
                        children: volunteers
                            .map((v) => _volunteerItem(v))
                            .toList()),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(Map<String, dynamic> cv) {
    return GlassContainer(
      margin: const EdgeInsets.only(
          top: kToolbarHeight + 20, left: 16, right: 16, bottom: 8),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: const Color(0xFFEEF2FF),
            backgroundImage: cv['profile_image_url'] != null
                ? NetworkImage(cv['profile_image_url'])
                : null,
            child: cv['profile_image_url'] == null
                ? const Icon(Icons.person, size: 50, color: Color(0xFF818CF8))
                : null,
          ),
          const SizedBox(height: 16),
          Text(
            cv['full_name']?.toString() ?? '',
            style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            cv['title']?.toString() ?? '',
            style: TextStyle(
                fontSize: 16, color: Colors.white.withValues(alpha: 0.8)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          if (cv['email'] != null && cv['email'].toString().isNotEmpty)
            _infoRow(Icons.email_outlined, cv['email'].toString()),
          if (cv['phone'] != null && cv['phone'].toString().isNotEmpty) ...[
            const SizedBox(height: 8),
            _infoRow(Icons.phone_outlined, cv['phone'].toString()),
          ],
          if (cv['location'] != null &&
              cv['location'].toString().isNotEmpty) ...[
            const SizedBox(height: 8),
            _infoRow(Icons.location_on_outlined, cv['location'].toString()),
          ],
          if (cv['linkedin_url'] != null &&
              cv['linkedin_url'].toString().isNotEmpty) ...[
            const SizedBox(height: 8),
            _infoRow(Icons.link, cv['linkedin_url'].toString()),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: Colors.white.withValues(alpha: 0.7)),
        const SizedBox(width: 8),
        Flexible(
          child: Text(text,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
              overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }

  Widget _accordionTile({
    required String key,
    required IconData icon,
    required String title,
    required Color color,
    required String? badge,
    required Widget child,
  }) {
    final open = _isExpanded(key);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassContainer(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => _toggleSection(key),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, size: 20, color: color),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(title,
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white)),
                    ),
                    if (badge != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(badge,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: color)),
                      ),
                      const SizedBox(width: 8),
                    ],
                    AnimatedRotation(
                      turns: open ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 250),
                      child: Icon(Icons.keyboard_arrow_down_rounded,
                          color: Colors.white.withValues(alpha: 0.5), size: 24),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedCrossFade(
              firstChild:
                  const SizedBox(width: double.infinity, height: 0),
              secondChild: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Divider(
                        color: Colors.white.withValues(alpha: 0.1), height: 1),
                    const SizedBox(height: 16),
                    child,
                  ],
                ),
              ),
              crossFadeState: open
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
              sizeCurve: Curves.easeInOut,
            ),
          ],
        ),
      ),
    );
  }

  Widget _experienceItem(dynamic exp) {
    if (exp is! Map<String, dynamic>) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: exp['logo_url'] != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(exp['logo_url'],
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                            Icons.business, color: Colors.grey)))
                : const Icon(Icons.business, color: Colors.grey),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exp['position']?.toString() ?? '',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, color: Colors.white)),
                Text(exp['company']?.toString() ?? '',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8), fontSize: 14)),
                const SizedBox(height: 2),
                Text(
                    _formatDateRange(exp['start_date'], exp['end_date']),
                    style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.5))),
                if (exp['description'] != null &&
                    exp['description'].toString().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(exp['description'].toString(),
                      style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.8),
                          height: 1.5)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _educationItem(dynamic edu) {
    if (edu is! Map<String, dynamic>) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: edu['logo_url'] != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(edu['logo_url'],
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(Icons.school,
                            color: Colors.white.withValues(alpha: 0.8))))
                : Icon(Icons.school,
                    color: Colors.white.withValues(alpha: 0.8)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(edu['school']?.toString() ?? '',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, color: Colors.white)),
                if (edu['degree'] != null)
                  Text(edu['degree'].toString(),
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 14)),
                if (edu['field'] != null)
                  Text(edu['field'].toString(),
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 13)),
                const SizedBox(height: 2),
                Text(
                    _formatDateRange(edu['start_date'], edu['end_date']),
                    style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.5))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _skillChip(dynamic s) {
    final name = s is Map ? (s['name'] ?? '') : s.toString();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Text(name,
          style: TextStyle(
              fontSize: 13, color: Colors.white.withValues(alpha: 0.9))),
    );
  }

  Widget _certificationItem(dynamic cert) {
    if (cert is! Map<String, dynamic>) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: cert['image_url'] != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(cert['image_url'],
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                            Icons.verified, color: Color(0xFFF59E0B))))
                : const Icon(Icons.verified, color: Color(0xFFF59E0B)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cert['name']?.toString() ?? '',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, color: Colors.white)),
                if (cert['issuer'] != null)
                  Text(cert['issuer'].toString(),
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 14)),
                if (cert['issue_date'] != null)
                  Text(cert['issue_date'].toString(),
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.5))),
              ],
            ),
          ),
          if (cert['url'] != null)
            IconButton(
              icon: const Icon(Icons.open_in_new,
                  size: 18, color: Color(0xFF3B82F6)),
              onPressed: () async {
                final uri = Uri.parse(cert['url']);
                await launchUrl(uri,
                    mode: LaunchMode.externalApplication);
              },
            ),
        ],
      ),
    );
  }

  Widget _projectItem(dynamic proj) {
    if (proj is! Map<String, dynamic>) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.folder_outlined,
                  size: 18, color: Color(0xFF14B8A6)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(proj['name']?.toString() ?? '',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, color: Colors.white)),
              ),
              if (proj['url'] != null)
                IconButton(
                  icon: const Icon(Icons.open_in_new,
                      size: 18, color: Color(0xFF3B82F6)),
                  onPressed: () async {
                    final uri = Uri.parse(proj['url']);
                    await launchUrl(uri,
                        mode: LaunchMode.externalApplication);
                  },
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                ),
            ],
          ),
          if (proj['start_date'] != null || proj['end_date'] != null)
            Padding(
              padding: const EdgeInsets.only(left: 26, top: 4),
              child: Text(
                  _formatDateRange(proj['start_date'], proj['end_date']),
                  style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.5))),
            ),
          if (proj['description'] != null &&
              proj['description'].toString().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 26, top: 6),
              child: Text(proj['description'].toString(),
                  style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.8),
                      height: 1.5)),
            ),
        ],
      ),
    );
  }

  Widget _awardItem(dynamic award) {
    if (award is! Map<String, dynamic>) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(8),
            ),
            child:
                const Icon(Icons.emoji_events, color: Color(0xFFF59E0B)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(award['title']?.toString() ?? '',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, color: Colors.white)),
                if (award['issuer'] != null &&
                    award['issuer'].toString().isNotEmpty)
                  Text(award['issuer'].toString(),
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 14)),
                if (award['date'] != null)
                  Text(award['date'].toString(),
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.5))),
                if (award['description'] != null &&
                    award['description'].toString().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(award['description'].toString(),
                      style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.8),
                          height: 1.5)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _volunteerItem(dynamic vol) {
    if (vol is! Map<String, dynamic>) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.volunteer_activism,
                color: Color(0xFF22C55E)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(vol['role']?.toString() ?? '',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, color: Colors.white)),
                if (vol['organization'] != null &&
                    vol['organization'].toString().isNotEmpty)
                  Text(vol['organization'].toString(),
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 14)),
                if (vol['start_date'] != null ||
                    vol['end_date'] != null)
                  Text(
                      _formatDateRange(vol['start_date'], vol['end_date']),
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.5))),
                if (vol['description'] != null &&
                    vol['description'].toString().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(vol['description'].toString(),
                      style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.8),
                          height: 1.5)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
