import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class NewCycleScreen extends StatefulWidget {
  const NewCycleScreen({super.key});

  @override
  State<NewCycleScreen> createState() => _NewCycleScreenState();
}

class _NewCycleScreenState extends State<NewCycleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _chicksCtrl = TextEditingController();

  DateTime _startDate = DateTime.now();
  String? _selectedGrowerId;
  List<Grower> _growers = [];
  bool _loadingGrowers = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadGrowers();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _chicksCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadGrowers() async {
    try {
      final growers = await SupabaseService.getAllGrowers();
      if (mounted) {
        setState(() {
          _growers = growers;
          _loadingGrowers = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingGrowers = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppTheme.primary,
            onPrimary: AppTheme.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGrowerId == null) {
      _showError('Please select a grower');
      return;
    }

    setState(() => _submitting = true);
    try {
      await SupabaseService.createCycle(
        name: _nameCtrl.text.trim(),
        startDate: _startDate.toIso8601String().split('T')[0],
        totalChicks: int.parse(_chicksCtrl.text.trim()),
        growerId: _selectedGrowerId!,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cycle created successfully!'),
            backgroundColor: AppTheme.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      _showError('Failed to create cycle: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppTheme.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGray,
      appBar: AppBar(
        title: const Text('Start New Cycle'),
        backgroundColor: AppTheme.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppTheme.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Info banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        color: AppTheme.primary, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Creating a new cycle will initialize all tracking systems for your poultry production.',
                        style: const TextStyle(
                          fontFamily: AppTheme.fontName,
                          fontSize: 13,
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Form card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                color: AppTheme.white,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Cycle Information',
                        style: TextStyle(
                          fontFamily: AppTheme.fontName,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.nearlyBlack,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Cycle name
                      _buildLabel('Cycle Name'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Farm A - Batch 2024-01',
                          prefixIcon: Icon(Icons.layers_outlined,
                              color: AppTheme.primary),
                        ),
                        validator: (v) =>
                            v!.isEmpty ? 'Enter a cycle name' : null,
                      ),
                      const SizedBox(height: 16),

                      // Start Date
                      _buildLabel('Start Date'),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: _pickDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: AppTheme.lightGray,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today_outlined,
                                  color: AppTheme.primary, size: 20),
                              const SizedBox(width: 12),
                              Text(
                                '${_startDate.year}-${_startDate.month.toString().padLeft(2, '0')}-${_startDate.day.toString().padLeft(2, '0')}',
                                style: const TextStyle(
                                  fontFamily: AppTheme.fontName,
                                  fontSize: 15,
                                  color: AppTheme.nearlyBlack,
                                ),
                              ),
                              const Spacer(),
                              const Icon(Icons.arrow_drop_down_rounded,
                                  color: AppTheme.gray),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Chick count
                      _buildLabel('Number of Chicks'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _chicksCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          hintText: 'e.g. 5000',
                          prefixIcon: Icon(Icons.egg_outlined,
                              color: AppTheme.primary),
                        ),
                        validator: (v) {
                          if (v!.isEmpty) return 'Enter number of chicks';
                          final n = int.tryParse(v);
                          if (n == null || n <= 0) {
                            return 'Enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Grower selector
                      _buildLabel('Assign to Grower'),
                      const SizedBox(height: 8),
                      _loadingGrowers
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16),
                                child: CircularProgressIndicator(
                                    color: AppTheme.primary),
                              ),
                            )
                          : _growers.isEmpty
                              ? Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: AppTheme.lightGray,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'No growers registered yet',
                                    style: TextStyle(
                                        fontFamily: AppTheme.fontName,
                                        color: AppTheme.gray),
                                  ),
                                )
                              : Container(
                                  decoration: BoxDecoration(
                                    color: AppTheme.lightGray,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: DropdownButtonFormField<String>(
                                    value: _selectedGrowerId,
                                    hint: const Text(
                                      'Select a grower...',
                                      style: TextStyle(
                                          fontFamily: AppTheme.fontName,
                                          color: AppTheme.gray),
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      prefixIcon: Icon(
                                          Icons.agriculture_rounded,
                                          color: AppTheme.primary),
                                      contentPadding: EdgeInsets.symmetric(
                                          vertical: 4),
                                    ),
                                    items: _growers
                                        .map((g) => DropdownMenuItem(
                                              value: g.id,
                                              child: Text(
                                                g.name,
                                                style: const TextStyle(
                                                    fontFamily:
                                                        AppTheme.fontName,
                                                    fontSize: 14),
                                              ),
                                            ))
                                        .toList(),
                                    onChanged: (v) => setState(
                                        () => _selectedGrowerId = v),
                                  ),
                                ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Submit button
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _submitting ? null : _submit,
                  icon: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              color: AppTheme.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.check_circle_outline_rounded),
                  label: Text(_submitting
                      ? 'Creating...'
                      : 'Create New Cycle'),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(
        text,
        style: const TextStyle(
          fontFamily: AppTheme.fontName,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppTheme.darkGray,
        ),
      );
}
