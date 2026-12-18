import 'package:flutter/material.dart';
import '../data/solar_repository.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repository});
  final SolarRepository? repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  bool _arabic = true;

  @override
  Widget build(BuildContext context) {
    final titles = _arabic
        ? ['الرئيسية', 'الشركات', 'الموديلات', 'الأعطال']
        : ['Home', 'Companies', 'Models', 'Fault codes'];

    final tables = ['companies', 'product_models', 'fault_codes'];
    final labels = _arabic
        ? ['الشركات', 'موديلات الأجهزة', 'أكواد الأعطال']
        : ['Companies', 'Device models', 'Fault codes'];

    return Directionality(
      textDirection: _arabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('SOLAR ENGINEER PRO',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: .5)),
          actions: [
            TextButton(
              onPressed: () => setState(() => _arabic = !_arabic),
              child: Text(_arabic ? 'EN' : 'عربي'),
            ),
          ],
        ),
        body: _index == 0
            ? _buildHome(labels)
            : _buildDataPage(tables[_index - 1], labels[_index - 1]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (value) => setState(() => _index = value),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              label: titles[0],
            ),
            NavigationDestination(
              icon: const Icon(Icons.business_outlined),
              label: titles[1],
            ),
            NavigationDestination(
              icon: const Icon(Icons.memory_outlined),
              label: titles[2],
            ),
            NavigationDestination(
              icon: const Icon(Icons.warning_amber_outlined),
              label: titles[3],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHome(List<String> labels) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          _arabic ? 'منصة المهندس الشمسي' : 'Solar engineering platform',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          _arabic
              ? 'قاعدة معرفة فنية وحاسبات وأدوات لإدارة مشاريع الطاقة الشمسية.'
              : 'Technical knowledge, calculators and tools for solar projects.',
          style: const TextStyle(color: Colors.white70),
        ),
        const SizedBox(height: 20),
        if (widget.repository == null)
          _notice(
            _arabic
                ? 'أدخل مفتاح Supabase Publishable Key لتفعيل الاتصال.'
                : 'Add the Supabase Publishable Key to enable the connection.',
            Icons.link_off,
          ),
        ...List.generate(labels.length, (i) {
          final icons = [
            Icons.business,
            Icons.memory,
            Icons.warning_amber,
          ];
          return Card(
            child: ListTile(
              leading: Icon(icons[i], color: const Color(0xFFF7B731)),
              title: Text(labels[i]),
              subtitle: Text(_arabic
                  ? 'قراءة مباشرة من قاعدة البيانات'
                  : 'Read from Supabase database'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => setState(() => _index = i + 1),
            ),
          );
        }),
        const SizedBox(height: 16),
        _notice(
          _arabic
              ? 'تنبيه هندسي: بيانات المواصفات والأعطال يجب أن تكون موثقة بمصدر الشركة ورقم الصفحة قبل اعتمادها.'
              : 'Engineering note: verify manufacturer source and page number before relying on technical data.',
          Icons.verified_user_outlined,
        ),
      ],
    );
  }

  Widget _buildDataPage(String table, String title) {
    if (widget.repository == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_arabic
              ? 'الاتصال غير مهيأ. أضف المفتاح ثم أعد تشغيل التطبيق.'
              : 'Connection is not configured. Add the key and restart the app.'),
        ),
      );
    }

    return _RemoteTable(
      key: ValueKey(table),
      title: title,
      loader: switch (table) {
        'companies' => widget.repository!.getCompanies,
        'product_models' => widget.repository!.getModels,
        _ => widget.repository!.getFaultCodes,
      },
      arabic: _arabic,
    );
  }

  Widget _notice(String text, IconData icon) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: const Color(0xFFF7B731)),
              const SizedBox(width: 12),
              Expanded(child: Text(text)),
            ],
          ),
        ),
      );
}

class _RemoteTable extends StatefulWidget {
  const _RemoteTable({
    super.key,
    required this.title,
    required this.loader,
    required this.arabic,
  });

  final String title;
  final Future<List<Map<String, dynamic>>> Function() loader;
  final bool arabic;

  @override
  State<_RemoteTable> createState() => _RemoteTableState();
}

class _RemoteTableState extends State<_RemoteTable> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.loader();
  }

  void _reload() => setState(() => _future = widget.loader());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _message(
            widget.arabic
                ? 'تعذر تحميل البيانات. تحقق من سياسات RLS واتصال Supabase.'
                : 'Could not load data. Check Supabase connection and RLS policies.',
            error: snapshot.error.toString(),
          );
        }
        final rows = snapshot.data ?? [];
        if (rows.isEmpty) {
          return _message(
            widget.arabic
                ? 'لا توجد سجلات منشورة أو مسموح بقراءتها حاليًا.'
                : 'No records are currently available to this client.',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => _reload(),
          child: ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final row = rows[index];
              final heading = _bestTitle(row);
              final details = row.entries
                  .where((e) => e.key != 'id' && e.value != null)
                  .take(5)
                  .map((e) => '${_pretty(e.key)}: ${e.value}')
                  .join('\n');
              return Card(
                child: ListTile(
                  title: Text(heading,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: details.isEmpty ? null : Text(details),
                  isThreeLine: details.contains('\n'),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _message(String message, {String? error}) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.info_outline, size: 36, color: Color(0xFFF7B731)),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              if (error != null) ...[
                const SizedBox(height: 12),
                SelectableText(error,
                    style: const TextStyle(fontSize: 11, color: Colors.white54)),
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _reload,
                icon: const Icon(Icons.refresh),
                label: Text(widget.arabic ? 'إعادة المحاولة' : 'Retry'),
              ),
            ],
          ),
        ),
      );

  String _bestTitle(Map<String, dynamic> row) {
    const preferred = [
      'name',
      'company_name',
      'model_name',
      'model',
      'code',
      'fault_code',
      'title',
      'id',
    ];
    for (final key in preferred) {
      final value = row[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return widget.arabic ? 'سجل بيانات' : 'Database record';
  }

  String _pretty(String key) => key.replaceAll('_', ' ');
}
