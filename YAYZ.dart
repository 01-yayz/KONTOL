import 'package:flutter/material.dart';
import 'package:flutter/animation.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Telegram Report System',
      theme: ThemeData.dark(),
      home: const TelegramReportComplete(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class TelegramReportComplete extends StatefulWidget {
  const TelegramReportComplete({super.key});

  @override
  State<TelegramReportComplete> createState() => _TelegramReportCompleteState();
}

class _TelegramReportCompleteState extends State<TelegramReportComplete>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Color?> _colorAnimation;

  int _currentStep = 1;
  ReportCategory? _selectedCategory;
  bool _isSubmitting = false;
  bool _showSuccess = false;
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String _selectedCount = "1";
  final List<String> _reportCounts = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "10+"];

  // Kategori laporan dengan warna menyala
  final List<ReportCategory> _categories = [
    ReportCategory(
      icon: Icons.report,
      title: "SPAM",
      color: const Color(0xFFFF5252), // Merah menyala
      description: "Pesan berulang yang tidak diinginkan",
      needsDescription: false,
    ),
    ReportCategory(
      icon: Icons.warning,
      title: "KEKERASAN",
      color: const Color(0xFFFF9800), // Oranye menyala
      description: "Konten mengandung kekerasan",
      needsDescription: false,
    ),
    ReportCategory(
      icon: Icons.block,
      title: "UJARAN KEBENCIAN",
      color: const Color(0xFFE040FB), // Ungu neon
      description: "Konten diskriminatif atau berbahaya",
      needsDescription: false,
    ),
    ReportCategory(
      icon: Icons.no_adult_content,
      title: "KONTEN DEWASA",
      color: const Color(0xFFFF4081), // Pink neon
      description: "Konten tidak pantas untuk umum",
      needsDescription: false,
    ),
    ReportCategory(
      icon: Icons.privacy_tip,
      title: "PELANGGARAN PRIVASI",
      color: const Color(0xFF40C4FF), // Biru cerah
      description: "Penyebaran informasi pribadi",
      needsDescription: false,
    ),
    ReportCategory(
      icon: Icons.psychology,
      title: "PENIPUAN",
      color: const Color(0xFFFFD740), // Kuning neon
      description: "Aktivitas penipuan atau scam",
      needsDescription: false,
    ),
    ReportCategory(
      icon: Icons.more_horiz,
      title: "LAINNYA",
      color: const Color(0xFF18FFFF), // Cyan neon
      description: "Alasan lainnya",
      needsDescription: true, // Butuh deskripsi
    ),
  ];

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeInOut),
      ),
    );
    
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.8, curve: Curves.elasticOut),
      ),
    );
    
    _colorAnimation = ColorTween(
      begin: const Color(0xFF182533),
      end: const Color(0xFF0A1A2C),
    ).animate(_controller);
    
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _usernameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 1 && _selectedCategory == null) return;
    if (_currentStep == 2 && _usernameController.text.isEmpty) return;
    if (_currentStep == 3 && _selectedCategory?.needsDescription == true && 
        _descriptionController.text.isEmpty) return;
    
    setState(() {
      _currentStep++;
      _controller.reset();
      _controller.forward();
    });
  }

  void _prevStep() {
    if (_currentStep > 1) {
      setState(() {
        _currentStep--;
        _controller.reset();
        _controller.forward();
      });
    }
  }

  Future<void> _submitReport() async {
    setState(() {
      _isSubmitting = true;
    });

    // Simulasi proses report
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isSubmitting = false;
      _showSuccess = true;
    });

    // Reset setelah 5 detik
    await Future.delayed(const Duration(seconds: 5));
    
    if (mounted) {
      setState(() {
        _showSuccess = false;
        _currentStep = 1;
        _selectedCategory = null;
        _usernameController.clear();
        _descriptionController.clear();
        _selectedCount = "1";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _colorAnimation.value,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            children: [
              // Background dengan efek glow
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.topCenter,
                      radius: 1.5,
                      colors: [
                        _selectedCategory?.color.withOpacity(0.05) ?? 
                          const Color(0xFF2B5278).withOpacity(0.1),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // Konten utama
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // AppBar dengan progress
                      _buildAppBar(),
                      
                      const SizedBox(height: 20),
                      
                      // Konten berdasarkan step
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 500),
                          child: _buildStepContent(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Success overlay
              if (_showSuccess) _buildSuccessOverlay(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAppBar() {
    return Column(
      children: [
        Row(
          children: [
            if (_currentStep > 1)
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: _prevStep,
              ),
            Expanded(
              child: Text(
                _getStepTitle(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            if (_currentStep > 1)
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () {
                  setState(() {
                    _currentStep = 1;
                    _selectedCategory = null;
                  });
                },
              ),
          ],
        ),
        
        const SizedBox(height: 20),
        
        // Progress indicator
        Row(
          children: List.generate(4, (index) {
            bool isActive = index < _currentStep;
            bool isCurrent = index + 1 == _currentStep;
            
            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                height: 6,
                decoration: BoxDecoration(
                  color: isActive
                      ? _selectedCategory?.color ?? const Color(0xFF40C4FF)
                      : Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: isCurrent
                      ? [
                          BoxShadow(
                            color: (_selectedCategory?.color ?? const Color(0xFF40C4FF))
                                .withOpacity(0.5),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  String _getStepTitle() {
    switch (_currentStep) {
      case 1: return "Pilih Jenis Pelanggaran";
      case 2: return "Masukkan Username Target";
      case 3: return _selectedCategory?.needsDescription == true 
          ? "Jelaskan Pelanggaran" 
          : "Konfirmasi Laporan";
      case 4: return "Proses Laporan";
      default: return "Laporkan Pengguna";
    }
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 1: return _buildStep1();
      case 2: return _buildStep2();
      case 3: return _buildStep3();
      case 4: return _buildStep4();
      default: return Container();
    }
  }

  Widget _buildStep1() {
    return Opacity(
      opacity: _fadeAnimation.value,
      child: Transform.scale(
        scale: _scaleAnimation.value,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Pilih jenis pelanggaran yang dilakukan:",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
              
              const SizedBox(height: 25),
              
              // Grid kategori
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 1.5,
                ),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  return _buildCategoryCard(_categories[index]);
                },
              ),
              
              const SizedBox(height: 30),
              
              // Keterangan
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info, color: Color(0xFF40C4FF), size: 24),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Kategori 'LAINNYA' membutuhkan deskripsi tambahan",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(ReportCategory category) {
    final isSelected = _selectedCategory == category;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = category;
        });
        Future.delayed(const Duration(milliseconds: 300), _nextStep);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isSelected 
              ? category.color.withOpacity(0.15)
              : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected 
                ? category.color.withOpacity(0.8)
                : Colors.transparent,
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: category.color.withOpacity(0.4),
                    blurRadius: 20,
                    spreadRadius: 3,
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon dengan glow effect
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: category.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: category.color.withOpacity(0.3),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Icon(
                category.icon,
                color: category.color,
                size: 28,
              ),
            ),
            
            const SizedBox(height: 10),
            
            Text(
              category.title,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                shadows: isSelected
                    ? [
                        Shadow(
                          color: category.color.withOpacity(0.8),
                          blurRadius: 10,
                        ),
                      ]
                    : null,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 5),
            
            Text(
              category.description,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep2() {
    return Opacity(
      opacity: _fadeAnimation.value,
      child: Transform.scale(
        scale: _scaleAnimation.value,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon username
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFF2B5278).withOpacity(0.3),
                borderRadius: BorderRadius.circular(50),
                border: Border.all(
                  color: const Color(0xFF40C4FF).withOpacity(0.5),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF40C4FF).withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.person_search,
                color: Color(0xFF40C4FF),
                size: 50,
              ),
            ),
            
            const SizedBox(height: 30),
            
            const Text(
              "Masukkan username yang ingin dilaporkan:",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 18,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 20),
            
            // Input username
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: const Color(0xFF40C4FF).withOpacity(0.3),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF40C4FF).withOpacity(0.1),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: TextField(
                controller: _usernameController,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  letterSpacing: 1,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: "@username",
                  hintStyle: TextStyle(
                    color: Colors.white54,
                    fontSize: 18,
                  ),
                  prefixIcon: Icon(Icons.alternate_email, color: Color(0xFF40C4FF)),
                ),
                textAlign: TextAlign.center,
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Jumlah report
            const Text(
              "Jumlah laporan untuk user ini:",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
            
            const SizedBox(height: 15),
            
            // Pilihan jumlah
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _reportCounts.map((count) {
                bool isSelected = _selectedCount == count;
                return ChoiceChip(
                  label: Text(
                    count == "10+" ? "10+" : "Ke-$count",
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: _selectedCategory?.color ?? const Color(0xFF40C4FF),
                  backgroundColor: Colors.white.withOpacity(0.05),
                  onSelected: (selected) {
                    setState(() {
                      _selectedCount = count;
                    });
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  side: BorderSide(
                    color: isSelected 
                        ? (_selectedCategory?.color ?? const Color(0xFF40C4FF))
                        : Colors.transparent,
                    width: 2,
                  ),
                );
              }).toList(),
            ),
            
            const SizedBox(height: 40),
            
            // Tombol lanjut
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _usernameController.text.isNotEmpty ? _nextStep : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedCategory?.color ?? const Color(0xFF40C4FF),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 10,
                  shadowColor: (_selectedCategory?.color ?? const Color(0xFF40C4FF))
                      .withOpacity(0.5),
                ),
                child: const Text(
                  "LANJUTKAN",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep3() {
    final needsDescription = _selectedCategory?.needsDescription == true;
    
    return Opacity(
      opacity: _fadeAnimation.value,
      child: Transform.scale(
        scale: _scaleAnimation.value,
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Ringkasan laporan
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _selectedCategory?.color.withOpacity(0.3) ?? 
                      const Color(0xFF40C4FF).withOpacity(0.3),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _selectedCategory?.color.withOpacity(0.1) ?? 
                              const Color(0xFF40C4FF).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            _selectedCategory?.icon ?? Icons.report,
                            color: _selectedCategory?.color ?? const Color(0xFF40C4FF),
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedCategory?.title ?? "PELANGGARAN",
                                style: TextStyle(
                                  color: _selectedCategory?.color ?? const Color(0xFF40C4FF),
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                "Username: ${_usernameController.text}",
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                "Jumlah Laporan: Ke-$_selectedCount",
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    if (needsDescription) ...[
                      const SizedBox(height: 20),
                      const Divider(color: Colors.white24),
                      const SizedBox(height: 20),
                      
                      const Text(
                        "Silakan jelaskan pelanggaran secara detail:",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                      
                      const SizedBox(height: 15),
                      
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.1),
                          ),
                        ),
                        child: TextField(
                          controller: _descriptionController,
                          style: const TextStyle(color: Colors.white),
                          maxLines: 5,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: "Deskripsikan pelanggaran yang dilakukan...",
                            hintStyle: TextStyle(
                              color: Colors.white54,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Tombol konfirmasi
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: needsDescription 
                      ? (_descriptionController.text.isNotEmpty ? _nextStep : null)
                      : _nextStep,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedCategory?.color ?? const Color(0xFF40C4FF),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 10,
                    shadowColor: (_selectedCategory?.color ?? const Color(0xFF40C4FF))
                        .withOpacity(0.5),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, size: 24),
                      SizedBox(width: 10),
                      Text(
                        "KONFIRMASI LAPORAN",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep4() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animasi loading
          Stack(
            alignment: Alignment.center,
            children: [
              // Outer circle animation
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          (_selectedCategory?.color ?? const Color(0xFF40C4FF))
                              .withOpacity(0.3),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: CircularProgressIndicator(
                      value: _isSubmitting ? null : 1.0,
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _selectedCategory?.color ?? const Color(0xFF40C4FF),
                      ),
                      backgroundColor: Colors.white.withOpacity(0.1),
                    ),
                  );
                },
              ),
              
              // Middle circle
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                  border: Border.all(
                    color: (_selectedCategory?.color ?? const Color(0xFF40C4FF))
                        .withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: _isSubmitting
                    ? const CircularProgressIndicator(
                        strokeWidth: 4,
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF40C4FF)),
                      )
                    : Icon(
                        Icons.verified,
                        color: _selectedCategory?.color ?? const Color(0xFF40C4FF),
                        size: 60,
                      ),
              ),
              
              // Inner icon
              if (!_isSubmitting)
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (_selectedCategory?.color ?? const Color(0xFF40C4FF))
                        .withOpacity(0.2),
                    boxShadow: [
                      BoxShadow(
                        color: (_selectedCategory?.color ?? const Color(0xFF40C4FF))
                            .withOpacity(0.4),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Icon(
                    _selectedCategory?.icon ?? Icons.check_circle,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
            ],
          ),
          
          const SizedBox(height: 40),
          
          Text(
            _isSubmitting ? "MEMPROSES LAPORAN..." : "LAPORAN BERHASIL!",
            style: TextStyle(
              color: _selectedCategory?.color ?? const Color(0xFF40C4FF),
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              shadows: [
                Shadow(
                  color: (_selectedCategory?.color ?? const Color(0xFF40C4FF))
                      .withOpacity(0.5),
                  blurRadius: 10,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              _isSubmitting
                  ? "Melaporkan ${_usernameController.text} untuk pelanggaran ${_selectedCategory?.title?.toLowerCase() ?? ""}..."
                  : "Laporan untuk ${_usernameController.text} telah berhasil dikirim! Tim kami akan meninjau dalam 24 jam.",
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
          ),
          
          const SizedBox(height: 40),
          
          if (!_isSubmitting)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _currentStep = 1;
                    _selectedCategory = null;
                    _usernameController.clear();
                    _descriptionController.clear();
                    _selectedCount = "1";
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedCategory?.color ?? const Color(0xFF40C4FF),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  "BUAT LAPORAN BARU",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSuccessOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Fireworks animation effect
            for (int i = 0; i < 5; i++)
              Positioned(
                top: 100 + i * 50,
                left: 50 + i * 70,
                child: Icon(
                  Icons.celebration,
                  color: [
                    Colors.red,
                    Colors.blue,
                    Colors.green,
                    Colors.yellow,
                    Colors.purple,
                  ][i],
                  size: 40,
                ),
              ),
            
            // Success message
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: const Color(0xFF182533),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF40C4FF),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF40C4FF).withOpacity(0.5),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.verified,
                    color: Colors.green,
                    size: 80,
                  ),
                  SizedBox(height: 20),
                  Text(
                    "LAPORAN BERHASIL!",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "Terima kasih telah menjaga komunitas\nTetap aman dan positif!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReportCategory {
  final IconData icon;
  final String title;
  final Color color;
  final String description;
  final bool needsDescription;
  
  ReportCategory({
    required this.icon,
    required this.title,
    required this.color,
    required this.description,
    required this.needsDescription,
  });
}
