import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'dart:ui';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Date & Time Picker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'SF Pro Display',
      ),
      home: const DateTimePickerPage(),
    );
  }
}

class DateTimePickerPage extends StatefulWidget {
  const DateTimePickerPage({super.key});

  @override
  State<DateTimePickerPage> createState() => _DateTimePickerPageState();
}

class _DateTimePickerPageState extends State<DateTimePickerPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _titleController = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  DateTime? _selectedDateTime;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  // Color Palette
  static const Color _bgDeep = Color(0xFF0A0A1A);
  static const Color _bgCard = Color(0xFF12122A);
  static const Color _accentPurple = Color(0xFF7C6FFF);
  static const Color _accentCyan = Color(0xFF00D4FF);
  static const Color _accentPink = Color(0xFFFF6B9D);
  static const Color _textPrimary = Color(0xFFEEEEFF);
  static const Color _textSecondary = Color(0xFF8888AA);
  static const Color _glassWhite = Color(0x14FFFFFF);
  static const Color _glassBorder = Color(0x22FFFFFF);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  // ---------- PICKERS ----------

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (ctx, child) => _datePickerTheme(ctx, child),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (ctx, child) => _timePickerTheme(ctx, child),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _pickDateRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: (_rangeStart != null && _rangeEnd != null)
          ? DateTimeRange(start: _rangeStart!, end: _rangeEnd!)
          : null,
      builder: (ctx, child) => _datePickerTheme(ctx, child),
    );
    if (range != null) {
      setState(() {
        _rangeStart = range.start;
        _rangeEnd = range.end;
      });
    }
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (ctx, child) => _datePickerTheme(ctx, child),
    );
    if (date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedDateTime != null
          ? TimeOfDay.fromDateTime(_selectedDateTime!)
          : TimeOfDay.now(),
      builder: (ctx, child) => _timePickerTheme(ctx, child),
    );
    if (time != null) {
      setState(() {
        _selectedDateTime = DateTime(
          date.year, date.month, date.day, time.hour, time.minute,
        );
      });
    }
  }

  Widget _datePickerTheme(BuildContext ctx, Widget? child) {
    return Theme(
      data: ThemeData.dark().copyWith(
        colorScheme: const ColorScheme.dark(
          primary: _accentPurple,
          onPrimary: Colors.white,
          surface: _bgCard,
          onSurface: _textPrimary,
        ),
        dialogBackgroundColor: _bgDeep,
      ),
      child: child!,
    );
  }

  Widget _timePickerTheme(BuildContext ctx, Widget? child) {
    return Theme(
      data: ThemeData.dark().copyWith(
        colorScheme: const ColorScheme.dark(
          primary: _accentCyan,
          onPrimary: Colors.white,
          surface: _bgCard,
          onSurface: _textPrimary,
        ),
        dialogBackgroundColor: _bgDeep,
        timePickerTheme: const TimePickerThemeData(
          backgroundColor: _bgDeep,
          hourMinuteColor: _bgCard,
          dialBackgroundColor: _bgCard,
        ),
      ),
      child: child!,
    );
  }

  // ---------- SAVE & RESET ----------

  void _save() {
    if (_titleController.text.isEmpty) {
      _showSnack('Judul acara tidak boleh kosong!', _accentPink);
      return;
    }
    _showSnack('Data berhasil disimpan ✓', _accentCyan);
  }

  void _reset() {
    setState(() {
      _titleController.clear();
      _selectedDate = null;
      _selectedTime = null;
      _rangeStart = null;
      _rangeEnd = null;
      _selectedDateTime = null;
    });
    _showSnack('Form direset', _textSecondary);
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        backgroundColor: color.withOpacity(0.9),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ---------- HELPERS ----------

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} ${_monthName(d.month)} ${d.year}';

  String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  String _formatDateTime(DateTime dt) =>
      '${_formatDate(dt)}, ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  String _monthName(int m) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return months[m - 1];
  }

  bool get _hasPreview =>
      _titleController.text.isNotEmpty ||
      _selectedDate != null ||
      _selectedTime != null ||
      _rangeStart != null ||
      _selectedDateTime != null;

  // ============================================================
  //  BUILD
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDeep,
      body: Stack(
        children: [
          // Background mesh glow
          _buildBackground(),

          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Column(
                  children: [
                    _buildAppBar(),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        physics: const BouncingScrollPhysics(),
                        children: [
                          _buildInfoSection(),
                          const SizedBox(height: 16),
                          _buildPickerSection(),
                          const SizedBox(height: 16),
                          _buildActionButtons(),
                          const SizedBox(height: 16),
                          if (_hasPreview) _buildPreviewCard(),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---- BACKGROUND ----
  Widget _buildBackground() {
    return Stack(
      children: [
        Positioned(
          top: -100, left: -80,
          child: _glowBlob(_accentPurple.withOpacity(0.25), 320),
        ),
        Positioned(
          bottom: 100, right: -100,
          child: _glowBlob(_accentCyan.withOpacity(0.15), 280),
        ),
        Positioned(
          top: 300, right: 40,
          child: _glowBlob(_accentPink.withOpacity(0.10), 180),
        ),
      ],
    );
  }

  Widget _glowBlob(Color color, double size) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, Colors.transparent]),
      ),
    );
  }

  // ---- APPBAR ----
  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          _glassButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () {},
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Date & Time',
                  style: TextStyle(
                    color: _textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  'Picker',
                  style: TextStyle(
                    color: _accentPurple,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    height: 0.9,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_accentPurple, _accentCyan],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: _accentPurple.withOpacity(0.4),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.calendar_month_rounded, color: Colors.white, size: 22),
          ),
        ],
      ),
    );
  }

  Widget _glassButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: _glassWhite,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _glassBorder),
            ),
            child: Icon(icon, color: _textPrimary, size: 18),
          ),
        ),
      ),
    );
  }

  // ---- INFO SECTION ----
  Widget _buildInfoSection() {
    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(Icons.info_outline_rounded, 'Informasi Acara', _accentPurple),
          const SizedBox(height: 14),
          _styledTextField(),
        ],
      ),
    );
  }

  Widget _styledTextField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
      ),
      child: TextField(
        controller: _titleController,
        style: const TextStyle(color: _textPrimary, fontSize: 15),
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Judul Acara...',
          hintStyle: TextStyle(color: _textSecondary),
          prefixIcon: Icon(Icons.title_rounded, color: _accentPurple, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  // ---- PICKER SECTION ----
  Widget _buildPickerSection() {
    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(Icons.tune_rounded, 'Pilih Tanggal & Waktu', _accentCyan),
          const SizedBox(height: 14),
          _pickerTile(
            icon: Icons.calendar_today_rounded,
            iconColor: _accentPurple,
            label: 'Pilih Tanggal',
            value: _selectedDate != null ? _formatDate(_selectedDate!) : null,
            hint: 'Tap untuk memilih tanggal',
            onTap: _pickDate,
          ),
          _divider(),
          _pickerTile(
            icon: Icons.access_time_rounded,
            iconColor: _accentCyan,
            label: 'Pilih Waktu',
            value: _selectedTime != null ? _formatTime(_selectedTime!) : null,
            hint: 'Tap untuk memilih waktu',
            onTap: _pickTime,
          ),
          _divider(),
          _pickerTile(
            icon: Icons.date_range_rounded,
            iconColor: _accentPink,
            label: 'Rentang Tanggal',
            value: (_rangeStart != null && _rangeEnd != null)
                ? '${_formatDate(_rangeStart!)} → ${_formatDate(_rangeEnd!)}'
                : null,
            hint: 'Tap untuk memilih rentang',
            onTap: _pickDateRange,
          ),
          _divider(),
          _pickerTile(
            icon: Icons.schedule_rounded,
            iconColor: const Color(0xFFFFB347),
            label: 'Tanggal & Waktu Sekaligus',
            value: _selectedDateTime != null ? _formatDateTime(_selectedDateTime!) : null,
            hint: 'Tap untuk memilih keduanya',
            onTap: _pickDateTime,
          ),
        ],
      ),
    );
  }

  Widget _pickerTile({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String? value,
    required String hint,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: _textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value ?? hint,
                    style: TextStyle(
                      color: value != null ? iconColor : _textSecondary,
                      fontSize: 12,
                      fontWeight: value != null ? FontWeight.w500 : FontWeight.w400,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              value != null
                  ? Icons.check_circle_rounded
                  : Icons.chevron_right_rounded,
              color: value != null ? iconColor : _textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() {
    return Divider(
      color: Colors.white.withOpacity(0.06),
      height: 1,
      thickness: 1,
    );
  }

  // ---- ACTION BUTTONS ----
  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: _gradientButton(
            label: 'Simpan',
            icon: Icons.save_rounded,
            gradient: const LinearGradient(
              colors: [_accentPurple, _accentCyan],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            onTap: _save,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: _outlineButton(
            label: 'Reset',
            icon: Icons.refresh_rounded,
            onTap: _reset,
          ),
        ),
      ],
    );
  }

  Widget _gradientButton({
    required String label,
    required IconData icon,
    required Gradient gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _accentPurple.withOpacity(0.45),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 15,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _outlineButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: _glassWhite,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _glassBorder, width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: _textSecondary, size: 20),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    color: _textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---- PREVIEW CARD ----
  Widget _buildPreviewCard() {
    return _glassCard(
      accentColor: _accentCyan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(Icons.preview_rounded, 'Preview Data', _accentCyan),
          const SizedBox(height: 14),
          if (_titleController.text.isNotEmpty)
            _previewRow(Icons.title_rounded, 'Judul', _titleController.text, _accentPurple),
          if (_selectedDate != null)
            _previewRow(Icons.calendar_today_rounded, 'Tanggal', _formatDate(_selectedDate!), _accentPurple),
          if (_selectedTime != null)
            _previewRow(Icons.access_time_rounded, 'Waktu', _formatTime(_selectedTime!), _accentCyan),
          if (_rangeStart != null && _rangeEnd != null)
            _previewRow(
              Icons.date_range_rounded,
              'Rentang',
              '${_formatDate(_rangeStart!)} — ${_formatDate(_rangeEnd!)}',
              _accentPink,
            ),
          if (_selectedDateTime != null)
            _previewRow(
              Icons.schedule_rounded,
              'Tgl & Waktu',
              _formatDateTime(_selectedDateTime!),
              const Color(0xFFFFB347),
            ),
        ],
      ),
    );
  }

  Widget _previewRow(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: const TextStyle(color: _textSecondary, fontSize: 13),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: _textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // ---- SHARED WIDGETS ----
  Widget _glassCard({required Widget child, Color? accentColor}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _bgCard.withOpacity(0.8),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: accentColor?.withOpacity(0.25) ?? _glassBorder,
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _sectionHeader(IconData icon, String title, Color color) {
    return Row(
      children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(0.3), color.withOpacity(0.1)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            color: _textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
        const Spacer(),
        Container(
          width: 6, height: 6,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: color.withOpacity(0.8), blurRadius: 6)],
          ),
        ),
      ],
    );
  }
}