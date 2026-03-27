import 'package:flutter/material.dart';

import '../models/bilgisayar.dart';
import '../services/bilgisayar_api_service.dart';

class BilgisayarListPage extends StatefulWidget {
  const BilgisayarListPage({super.key, required this.service});

  final BilgisayarApiService service;

  @override
  State<BilgisayarListPage> createState() => _BilgisayarListPageState();
}

class _BilgisayarListPageState extends State<BilgisayarListPage> {
  late Future<List<Bilgisayar>> _futureBilgisayarlar;

  @override
  void initState() {
    super.initState();
    _futureBilgisayarlar = widget.service.fetchBilgisayarlar();
  }

  Future<void> _reloadList() async {
    setState(() {
      _futureBilgisayarlar = widget.service.fetchBilgisayarlar();
    });

    await _futureBilgisayarlar;
  }

  Future<void> _refresh() async {
    await _reloadList();
  }

  Future<void> _openCreateForm() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BilgisayarFormPage(service: widget.service),
      ),
    );

    if (changed == true && mounted) {
      await _reloadList();
      _showMessage('Kayit eklendi.');
    }
  }

  Future<void> _openEditForm(Bilgisayar bilgisayar) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BilgisayarFormPage(
          service: widget.service,
          initialValue: bilgisayar,
        ),
      ),
    );

    if (changed == true && mounted) {
      await _reloadList();
      _showMessage('Kayit guncellendi.');
    }
  }

  Future<void> _deleteBilgisayar(Bilgisayar bilgisayar) async {
    final approved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Kaydi sil'),
          content: Text(
            '${bilgisayar.ad} kaydini silmek istiyor musun?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Vazgec'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFB42318),
              ),
              child: const Text('Sil'),
            ),
          ],
        );
      },
    );

    if (approved != true) {
      return;
    }

    try {
      await widget.service.deleteBilgisayar(bilgisayar.id);
      if (!mounted) {
        return;
      }
      await _reloadList();
      _showMessage('Kayit silindi.');
    } catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage('Silme hatasi: $error', isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? const Color(0xFF8A1C1C) : null,
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bilgisayar Islevleri'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateForm,
        icon: const Icon(Icons.add),
        label: const Text('Ekle'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Bilgisayar>>(
          future: _futureBilgisayarlar,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return _ErrorView(
                error: snapshot.error.toString(),
                baseUrl: widget.service.baseUrl,
                apiPath: widget.service.apiPath,
                onRetry: _reloadList,
              );
            }

            final bilgisayarlar = snapshot.requireData;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0D5C63), Color(0xFF44A1A0)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MVC API baglandi',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${bilgisayarlar.length} kayit listelendi',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${widget.service.baseUrl}${widget.service.apiPath}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ...bilgisayarlar.map(
                  (bilgisayar) => _BilgisayarCard(
                    bilgisayar: bilgisayar,
                    onEdit: () => _openEditForm(bilgisayar),
                    onDelete: () => _deleteBilgisayar(bilgisayar),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BilgisayarCard extends StatelessWidget {
  const _BilgisayarCard({
    required this.bilgisayar,
    required this.onEdit,
    required this.onDelete,
  });

  final Bilgisayar bilgisayar;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    bilgisayar.ad,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD9F0EE),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text('#${bilgisayar.id}'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Duzenle'),
                ),
                OutlinedButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Sil'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFB42318),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _SpecRow(label: 'CPU', value: bilgisayar.cpu),
            _SpecRow(label: 'GPU', value: bilgisayar.gpu),
            _SpecRow(label: 'RAM', value: bilgisayar.ram),
            _SpecRow(label: 'Disk', value: bilgisayar.disk),
            _SpecRow(label: 'Anakart', value: bilgisayar.anakart),
            _SpecRow(label: 'Guc Kaynagi', value: bilgisayar.gucKaynagi),
            _SpecRow(label: 'Kasa', value: bilgisayar.kasa),
          ],
        ),
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  const _SpecRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Color(0xFF0D5C63),
              ),
            ),
          ),
          Expanded(
            child: Text(value.isEmpty ? '-' : value),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.error,
    required this.baseUrl,
    required this.apiPath,
    required this.onRetry,
  });

  final String error;
  final String baseUrl;
  final String apiPath;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'MVC API baglantisi kurulamadı',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: const Color(0xFF8A1C1C),
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 12),
        Text('Adres: $baseUrl$apiPath'),
        const SizedBox(height: 8),
        Text('Detay: $error'),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: onRetry,
          child: const Text('Tekrar dene'),
        ),
      ],
    );
  }
}

class BilgisayarFormPage extends StatefulWidget {
  const BilgisayarFormPage({
    super.key,
    required this.service,
    this.initialValue,
  });

  final BilgisayarApiService service;
  final Bilgisayar? initialValue;

  bool get isEdit => initialValue != null;

  @override
  State<BilgisayarFormPage> createState() => _BilgisayarFormPageState();
}

class _BilgisayarFormPageState extends State<BilgisayarFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _adController;
  late final TextEditingController _ramController;
  late final TextEditingController _cpuController;
  late final TextEditingController _gpuController;
  late final TextEditingController _diskController;
  late final TextEditingController _anakartController;
  late final TextEditingController _gucKaynagiController;
  late final TextEditingController _kasaController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final item = widget.initialValue;
    _adController = TextEditingController(text: item?.ad ?? '');
    _ramController = TextEditingController(text: item?.ram ?? '');
    _cpuController = TextEditingController(text: item?.cpu ?? '');
    _gpuController = TextEditingController(text: item?.gpu ?? '');
    _diskController = TextEditingController(text: item?.disk ?? '');
    _anakartController = TextEditingController(text: item?.anakart ?? '');
    _gucKaynagiController = TextEditingController(text: item?.gucKaynagi ?? '');
    _kasaController = TextEditingController(text: item?.kasa ?? '');
  }

  @override
  void dispose() {
    _adController.dispose();
    _ramController.dispose();
    _cpuController.dispose();
    _gpuController.dispose();
    _diskController.dispose();
    _anakartController.dispose();
    _gucKaynagiController.dispose();
    _kasaController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final bilgisayar = Bilgisayar(
      id: widget.initialValue?.id ?? 0,
      ad: _adController.text.trim(),
      ram: _ramController.text.trim(),
      cpu: _cpuController.text.trim(),
      gpu: _gpuController.text.trim(),
      disk: _diskController.text.trim(),
      anakart: _anakartController.text.trim(),
      gucKaynagi: _gucKaynagiController.text.trim(),
      kasa: _kasaController.text.trim(),
    );

    try {
      if (widget.isEdit) {
        await widget.service.updateBilgisayar(bilgisayar);
      } else {
        await widget.service.createBilgisayar(bilgisayar);
      }

      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF8A1C1C),
          content: Text('Kayit islemi basarisiz: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bu alan zorunludur.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Bilgisayar Duzenle' : 'Bilgisayar Ekle'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _FormField(
                controller: _adController,
                label: 'Ad',
                validator: _requiredValidator,
              ),
              _FormField(
                controller: _ramController,
                label: 'RAM',
                validator: _requiredValidator,
              ),
              _FormField(
                controller: _cpuController,
                label: 'CPU',
                validator: _requiredValidator,
              ),
              _FormField(
                controller: _gpuController,
                label: 'GPU',
                validator: _requiredValidator,
              ),
              _FormField(
                controller: _diskController,
                label: 'Disk',
                validator: _requiredValidator,
              ),
              _FormField(
                controller: _anakartController,
                label: 'Anakart',
              ),
              _FormField(
                controller: _gucKaynagiController,
                label: 'Guc Kaynagi',
              ),
              _FormField(
                controller: _kasaController,
                label: 'Kasa',
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_isSaving ? 'Kaydediliyor...' : 'Kaydet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.controller,
    required this.label,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}
