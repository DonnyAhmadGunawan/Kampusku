import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const KampuskuApp());
}

class MataKuliah {
  final String kode;
  final String nama;
  final String dosen;
  final int sks;
  final String jadwal;
  final String metode;
  String statusAbsensi;
  String statusTugas;
  final List<String> daftarTugas;

  MataKuliah({
    required this.kode,
    required this.nama,
    required this.dosen,
    required this.sks,
    required this.jadwal,
    required this.metode,
    this.statusAbsensi = 'Hadir',
    this.statusTugas = 'Belum Dikumpul',
    List<String>? daftarTugas,
  }) : daftarTugas = daftarTugas ?? [];
}

class _AvatarOption {
  final String label;
  final Color color;
  final IconData icon;

  const _AvatarOption({
    required this.label,
    required this.color,
    required this.icon,
  });
}

class AppRoutes {
  static const String home = '/';
  static const String detail = '/matkul';
  static const String formTugas = '/matkul/tugas-baru';
  static const String salah = '/salah';

  static Route<dynamic> generate(
    RouteSettings settings, {
    required VoidCallback onToggleTheme,
    required VoidCallback onLogout,
  }) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => MainShellPage(
            onToggleTheme: onToggleTheme,
            onLogout: onLogout,
          ),
        );

      case detail:
        final args = settings.arguments;
        if (args is MataKuliah) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => DetailMatkulPage(matkul: args),
          );
        }
        return _halamanError(
          'Argumen untuk ${settings.name} harus berupa objek MataKuliah.',
        );

      case formTugas:
        final args = settings.arguments;
        if (args is MataKuliah) {
          return MaterialPageRoute<String>(
            settings: settings,
            builder: (_) => FormTugasPage(matkul: args),
          );
        }
        return _halamanError(
          'Argumen untuk ${settings.name} harus berupa objek MataKuliah.',
        );

      case salah:
      default:
        return _halamanError(
          'Rute "${settings.name}" tidak ditemukan.',
        );
    }
  }

  static Route<dynamic> _halamanError(String pesan) {
    return MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Terjadi Kesalahan')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              pesan,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class KampuskuApp extends StatefulWidget {
  const KampuskuApp({super.key});

  @override
  State<KampuskuApp> createState() => _KampuskuAppState();
}

class _KampuskuAppState extends State<KampuskuApp> {
  ThemeMode _themeMode = ThemeMode.light;
  bool _isLoggedIn = false;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  void _handleLoginSuccess() {
    setState(() {
      _isLoggedIn = true;
    });
  }

  void _handleLogout() {
    setState(() {
      _isLoggedIn = false;
    });
  }

  ThemeData _buildTheme(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    const Color primaryBlue = Color(0xFF1565C0);
    const Color secondaryBlue = Color(0xFF1E88E5);
    final Color surfaceColor =
        isDark ? const Color(0xFF121822) : const Color(0xFFF4F8FC);
    final Color cardColor = isDark ? const Color(0xFF1A2332) : Colors.white;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryBlue,
        brightness: brightness,
        primary: isDark ? const Color(0xFF64B5F6) : primaryBlue,
        secondary: secondaryBlue,
        surface: surfaceColor,
      ),
      scaffoldBackgroundColor: surfaceColor,
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 1.5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isDark
                ? const Color(0xFF2B3A52)
                : const Color(0xFFD6E4F5),
          ),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 1,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = _themeMode == ThemeMode.dark;

    return MaterialApp(
      title: 'Kampusku',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: _isLoggedIn
          ? MainShellPage(
              onToggleTheme: _toggleTheme,
              onLogout: _handleLogout,
            )
          : LoginPage(
              isDarkMode: isDark,
              onToggleTheme: _toggleTheme,
              onLoginSuccess: _handleLoginSuccess,
            ),
      onGenerateRoute: (settings) => AppRoutes.generate(
        settings,
        onToggleTheme: _toggleTheme,
        onLogout: _handleLogout,
      ),
      onUnknownRoute: (settings) => AppRoutes.generate(
        settings,
        onToggleTheme: _toggleTheme,
        onLogout: _handleLogout,
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final VoidCallback onLoginSuccess;

  const LoginPage({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onLoginSuccess,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _errorMessage;

  static const String _validUsername = 'Donny';
  static const String _validPassword = 'nice123';

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitLogin() {
    final String user = _usernameController.text.trim();
    final String pass = _passwordController.text;

    if (user == _validUsername && pass == _validPassword) {
      setState(() {
        _errorMessage = null;
      });
      widget.onLoginSuccess();
    } else {
      setState(() {
        _errorMessage = 'Username atau password salah.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    const Color titleBlue = Color(0xFF1565C0);
    final Color headingBlue = isDark ? const Color(0xFF64B5F6) : titleBlue;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kampusku'),
        actions: [
          IconButton(
            tooltip: widget.isDarkMode ? 'Mode Terang' : 'Mode Gelap',
            onPressed: widget.onToggleTheme,
            icon: Icon(
              widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.school_rounded,
                      size: 48,
                      color: Color(0xFF1E88E5),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'LOGIN KAMPUSKU',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: headingBlue,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Silakan masuk untuk mengakses menu akademik',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _usernameController,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Username',
                        prefixIcon: const Icon(Icons.person_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      onSubmitted: (_) => _submitLogin(),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? 'Tampilkan password'
                              : 'Sembunyikan password',
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _errorMessage!,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: _submitLogin,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF1565C0),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Masuk',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MainShellPage extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final VoidCallback onLogout;

  const MainShellPage({
    super.key,
    required this.onToggleTheme,
    required this.onLogout,
  });

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  // 0 = Menu Utama, 1 = Tugas, 2 = Jadwal, 3 = Absensi, 4 = Foto Profil
  int _selectedIndex = 0;

  static const String _namaMahasiswa = 'Donny Ahmad Gunawan';
  static const String _nimMahasiswa = '24552011172';

  int _selectedAvatarIndex = 0;
  final List<_AvatarOption> _avatarOptions = const [
    _AvatarOption(
      label: 'Biru Kampus',
      color: Color(0xFF1565C0),
      icon: Icons.person,
    ),
    _AvatarOption(
      label: 'Biru Laut',
      color: Color(0xFF0277BD),
      icon: Icons.school,
    ),
    _AvatarOption(
      label: 'Indigo',
      color: Color(0xFF283593),
      icon: Icons.account_circle,
    ),
    _AvatarOption(
      label: 'Teal Biru',
      color: Color(0xFF00695C),
      icon: Icons.badge,
    ),
  ];

  final List<MataKuliah> _matakuliahList = [
    MataKuliah(
      kode: 'IF-SIE',
      nama: 'Sistem Informasi Enterprise',
      dosen: 'Dede Sulaeman',
      sks: 3,
      jadwal: 'Selasa 10:00 - 12:00',
      metode: 'Online',
    ),
    MataKuliah(
      kode: 'IF-MIK',
      nama: 'Sistem Mikroprosesor',
      dosen: 'Ari Hadhiwibowo, S.T., M.Kom.',
      sks: 3,
      jadwal: 'Selasa 14:00 - 18:00',
      metode: 'Offline',
    ),
    MataKuliah(
      kode: 'IF-WEB1',
      nama: 'Pemrograman Web I',
      dosen: 'Deni Heryanto, A.Md.Kom., ST., M.Kom',
      sks: 3,
      jadwal: 'Kamis 08:00 - 10:00',
      metode: 'Offline',
    ),
    MataKuliah(
      kode: 'IF-ARVR',
      nama: 'Augmented Reality & Virtual Reality',
      dosen: 'Hendi Suhendi, ST., M.Kom.',
      sks: 3,
      jadwal: 'Kamis 10:00 - 12:00',
      metode: 'Offline',
    ),
    MataKuliah(
      kode: 'IF-024',
      nama: 'Pemrograman Mobile II',
      dosen: 'Sutani, S.T.',
      sks: 3,
      jadwal: 'Kamis 13:00 - 15:00',
      metode: 'Offline',
    ),
    MataKuliah(
      kode: 'IF-DKAG',
      nama: 'Design Kreatif Aplikasi dan Game',
      dosen: 'Syarif Hidayat, S.Kom.',
      sks: 3,
      jadwal: 'Jumat 13:00 - 15:00',
      metode: 'Offline',
    ),
  ];

  String _getAppBarTitle() {
    switch (_selectedIndex) {
      case 0:
        return 'Kampusku - Menu';
      case 1:
        return 'Kampusku - Tugas';
      case 2:
        return 'Kampusku - Jadwal';
      case 3:
        return 'Kampusku - Absensi';
      case 4:
        return 'Kampusku - Foto Profil';
      default:
        return 'Kampusku';
    }
  }

  int _bottomNavIndex() {
    if (_selectedIndex == 1) return 0;
    if (_selectedIndex == 2) return 1;
    if (_selectedIndex == 3) return 2;
    return 0;
  }

  void _onBottomNavTap(int navIndex) {
    setState(() {
      if (navIndex == 0) _selectedIndex = 1;
      if (navIndex == 1) _selectedIndex = 2;
      if (navIndex == 2) _selectedIndex = 3;
    });
  }

  Future<void> _bukaDetailMatkul(MataKuliah mk) async {
    await Navigator.pushNamed(
      context,
      AppRoutes.detail,
      arguments: mk,
    );
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final _AvatarOption currentAvatar = _avatarOptions[_selectedAvatarIndex];
    final bool isBottomNavActive =
        _selectedIndex == 1 || _selectedIndex == 2 || _selectedIndex == 3;

    return Scaffold(
      appBar: AppBar(
        title: Text(_getAppBarTitle()),
        actions: [
          IconButton(
            tooltip: 'Halaman Menu',
            onPressed: () => setState(() => _selectedIndex = 0),
            icon: const Icon(Icons.home),
          ),
          IconButton(
            tooltip: 'Foto Profil',
            onPressed: () => setState(() => _selectedIndex = 4),
            icon: const Icon(Icons.account_circle),
          ),
          IconButton(
            tooltip: isDark ? 'Mode Terang' : 'Mode Gelap',
            onPressed: widget.onToggleTheme,
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF1565C0)),
              child: InkWell(
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _selectedIndex = 4);
                },
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: 27,
                        backgroundColor: currentAvatar.color,
                        child: Icon(
                          currentAvatar.icon,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            _namaMahasiswa,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4),
                          Text(
                            'NIM $_nimMahasiswa',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Foto Profil'),
              selected: _selectedIndex == 4,
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedIndex = 4);
              },
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Halaman'),
              selected: _selectedIndex == 0,
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedIndex = 0);
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_month),
              title: const Text('Jadwal'),
              selected: _selectedIndex == 2,
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedIndex = 2);
              },
            ),
            ListTile(
              leading: const Icon(Icons.fact_check),
              title: const Text('Absensi'),
              selected: _selectedIndex == 3,
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedIndex = 3);
              },
            ),
            ListTile(
              leading: const Icon(Icons.assignment),
              title: const Text('Tugas'),
              selected: _selectedIndex == 1,
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedIndex = 1);
              },
            ),
            ListTile(
              leading: const Icon(Icons.error_outline),
              title: const Text('Uji Rute /salah'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.salah);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Keluar'),
              onTap: () {
                Navigator.pop(context);
                widget.onLogout();
              },
            ),
          ],
        ),
      ),
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _bottomNavIndex(),
        selectedItemColor:
            isBottomNavActive ? const Color(0xFF1565C0) : Colors.grey,
        unselectedItemColor: Colors.grey,
        onTap: _onBottomNavTap,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: 'Tugas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: 'Jadwal',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fact_check),
            label: 'Absensi',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _MenuThreeColumnsView(
          items: _matakuliahList,
          onSelectMatkul: _bukaDetailMatkul,
          onOpenJadwal: () => setState(() => _selectedIndex = 2),
          onOpenAbsensi: () => setState(() => _selectedIndex = 3),
          onOpenTugas: () => setState(() => _selectedIndex = 1),
        );
      case 1:
        return _TugasView(
          items: _matakuliahList,
          onSelectMatkul: _bukaDetailMatkul,
          onChanged: () => setState(() {}),
        );
      case 2:
        return _JadwalTableView(items: _matakuliahList);
      case 3:
        return _AbsensiTableView(
          items: _matakuliahList,
          onChanged: () => setState(() {}),
        );
      case 4:
        return _ProfilePhotoView(
          nama: _namaMahasiswa,
          nim: _nimMahasiswa,
          options: _avatarOptions,
          selectedIndex: _selectedAvatarIndex,
          onSelectAvatar: (idx) => setState(() => _selectedAvatarIndex = idx),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

class _MenuThreeColumnsView extends StatelessWidget {
  final List<MataKuliah> items;
  final ValueChanged<MataKuliah> onSelectMatkul;
  final VoidCallback onOpenJadwal;
  final VoidCallback onOpenAbsensi;
  final VoidCallback onOpenTugas;

  const _MenuThreeColumnsView({
    required this.items,
    required this.onSelectMatkul,
    required this.onOpenJadwal,
    required this.onOpenAbsensi,
    required this.onOpenTugas,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color headerBg =
        isDark ? const Color(0xFF1E3A5F) : const Color(0xFFE3F0FC);
    final Color headerText =
        isDark ? const Color(0xFF90CAF9) : const Color(0xFF1565C0);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Kolom 1: Mata Kuliah
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 10,
                      ),
                      decoration: BoxDecoration(
                        color: headerBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Mata Kuliah',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: headerText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(items.length, (index) {
                      final mk = items[index];
                      return InkWell(
                        onTap: () => onSelectMatkul(mk),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isDark
                                  ? const Color(0xFF2B3A52)
                                  : const Color(0xFFD6E4F5),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${index + 1}. ${mk.nama}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Dosen: ${mk.dosen}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color:
                                      isDark ? Colors.white70 : Colors.black87,
                                ),
                              ),
                              Text(
                                'SKS ${mk.sks} (${mk.jadwal}, ${mk.metode})',
                                style: TextStyle(
                                  fontSize: 11,
                                  color:
                                      isDark ? Colors.white60 : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    TextButton(
                      onPressed: onOpenJadwal,
                      child: const Text('Lihat Jadwal'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Kolom 2: Absensi
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 10,
                      ),
                      decoration: BoxDecoration(
                        color: headerBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Absensi',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: headerText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(items.length, (index) {
                      final mk = items[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF2B3A52)
                                : const Color(0xFFD6E4F5),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${index + 1}. ${mk.nama}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Status: ${mk.statusAbsensi}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: headerText,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    TextButton(
                      onPressed: onOpenAbsensi,
                      child: const Text('Kelola Absensi'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Kolom 3: Tugas
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 10,
                      ),
                      decoration: BoxDecoration(
                        color: headerBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Tugas',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: headerText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(items.length, (index) {
                      final mk = items[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF2B3A52)
                                : const Color(0xFFD6E4F5),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${index + 1}. ${mk.nama}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Status: ${mk.statusTugas} (${mk.daftarTugas.length} item)',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: headerText,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    TextButton(
                      onPressed: onOpenTugas,
                      child: const Text('Kelola Tugas'),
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
}

class _JadwalTableView extends StatelessWidget {
  final List<MataKuliah> items;

  const _JadwalTableView({required this.items});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color headerColor =
        isDark ? const Color(0xFF1E3A5F) : const Color(0xFFE3F0FC);
    final Color rowEvenColor =
        isDark ? const Color(0xFF1A2332) : Colors.white;
    final Color rowOddColor =
        isDark ? const Color(0xFF151E2B) : const Color(0xFFF7FAFF);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(headerColor),
              columns: const [
                DataColumn(label: Text('No')),
                DataColumn(label: Text('Mata Kuliah')),
                DataColumn(label: Text('Dosen')),
                DataColumn(label: Text('SKS')),
                DataColumn(label: Text('Hari & Jam')),
                DataColumn(label: Text('Metode')),
              ],
              rows: List.generate(items.length, (index) {
                final mk = items[index];
                return DataRow(
                  color: WidgetStateProperty.all(
                    index.isEven ? rowEvenColor : rowOddColor,
                  ),
                  cells: [
                    DataCell(Text('${index + 1}')),
                    DataCell(Text(mk.nama)),
                    DataCell(Text(mk.dosen)),
                    DataCell(Text('${mk.sks}')),
                    DataCell(Text(mk.jadwal)),
                    DataCell(Text(mk.metode)),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _AbsensiTableView extends StatelessWidget {
  final List<MataKuliah> items;
  final VoidCallback onChanged;

  const _AbsensiTableView({
    required this.items,
    required this.onChanged,
  });

  static const List<String> _opsiAbsensi = ['Hadir', 'Izin', 'Sakit', 'Alpa'];

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color headerColor =
        isDark ? const Color(0xFF1E3A5F) : const Color(0xFFE3F0FC);
    final Color rowEvenColor =
        isDark ? const Color(0xFF1A2332) : Colors.white;
    final Color rowOddColor =
        isDark ? const Color(0xFF151E2B) : const Color(0xFFF7FAFF);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(headerColor),
              columns: const [
                DataColumn(label: Text('No')),
                DataColumn(label: Text('Mata Kuliah')),
                DataColumn(label: Text('Dosen')),
                DataColumn(label: Text('Status Absensi')),
              ],
              rows: List.generate(items.length, (index) {
                final mk = items[index];
                return DataRow(
                  color: WidgetStateProperty.all(
                    index.isEven ? rowEvenColor : rowOddColor,
                  ),
                  cells: [
                    DataCell(Text('${index + 1}')),
                    DataCell(Text(mk.nama)),
                    DataCell(Text(mk.dosen)),
                    DataCell(
                      DropdownButton<String>(
                        value: mk.statusAbsensi,
                        items: _opsiAbsensi
                            .map(
                              (status) => DropdownMenuItem<String>(
                                value: status,
                                child: Text(status),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value == null) return;
                          mk.statusAbsensi = value;
                          onChanged();
                        },
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _TugasView extends StatelessWidget {
  final List<MataKuliah> items;
  final ValueChanged<MataKuliah> onSelectMatkul;
  final VoidCallback onChanged;

  const _TugasView({
    required this.items,
    required this.onSelectMatkul,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final mk = items[index];
        final bool sudahKumpul = mk.statusTugas == 'Sudah Dikumpul';

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(
              mk.nama,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              'Dosen: ${mk.dosen}\nStatus: ${mk.statusTugas} • Tugas: ${mk.daftarTugas.length}',
            ),
            isThreeLine: true,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: sudahKumpul
                      ? 'Tandai Belum Dikumpul'
                      : 'Tandai Sudah Dikumpul',
                  icon: Icon(
                    sudahKumpul
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: sudahKumpul ? Colors.green : null,
                  ),
                  onPressed: () {
                    mk.statusTugas =
                        sudahKumpul ? 'Belum Dikumpul' : 'Sudah Dikumpul';
                    onChanged();
                  },
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
            onTap: () => onSelectMatkul(mk),
          ),
        );
      },
    );
  }
}

class DetailMatkulPage extends StatefulWidget {
  final MataKuliah matkul;

  const DetailMatkulPage({super.key, required this.matkul});

  @override
  State<DetailMatkulPage> createState() => _DetailMatkulPageState();
}

class _DetailMatkulPageState extends State<DetailMatkulPage> {
  Future<void> _bukaFormTugas() async {
    final String? judul = await Navigator.pushNamed<String>(
      context,
      AppRoutes.formTugas,
      arguments: widget.matkul,
    );

    if (judul == null || !mounted) return;

    setState(() {
      widget.matkul.daftarTugas.add(judul);
      widget.matkul.statusTugas = 'Sudah Dikumpul';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Tugas "$judul" ditambahkan')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mk = widget.matkul;

    return Scaffold(
      appBar: AppBar(title: Text(mk.kode)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _bukaFormTugas,
        icon: const Icon(Icons.add),
        label: const Text('Tugas'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mk.nama,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text('Dosen: ${mk.dosen}'),
                  Text('${mk.sks} SKS • ${mk.jadwal} (${mk.metode})'),
                  Text('Status Absensi: ${mk.statusAbsensi}'),
                  Text('Status Tugas: ${mk.statusTugas}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Daftar Tugas',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (mk.daftarTugas.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Belum ada tugas untuk mata kuliah ini.'),
              ),
            )
          else
            for (final judulTugas in mk.daftarTugas)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.assignment_outlined),
                  title: Text(judulTugas),
                ),
              ),
        ],
      ),
    );
  }
}

class FormTugasPage extends StatefulWidget {
  final MataKuliah matkul;

  const FormTugasPage({super.key, required this.matkul});

  @override
  State<FormTugasPage> createState() => _FormTugasPageState();
}

class _FormTugasPageState extends State<FormTugasPage> {
  final TextEditingController _controller = TextEditingController();
  bool _adaPerubahan = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<bool> _konfirmasiBuangPerubahan() async {
    final bool? keluar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Buang perubahan?'),
        content: const Text('Tugas yang sedang diketik belum disimpan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Buang'),
          ),
        ],
      ),
    );
    return keluar ?? false;
  }

  void _simpan() {
    final String judul = _controller.text.trim();
    if (judul.isEmpty) return;
    Navigator.pop<String>(context, judul);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<String>(
      canPop: !_adaPerubahan,
      onPopInvokedWithResult: (bool didPop, String? result) async {
        if (didPop) return;

        final bool keluar = await _konfirmasiBuangPerubahan();
        if (keluar && mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text('Form Tugas - ${widget.matkul.kode}')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  labelText: 'Judul tugas',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    _adaPerubahan = value.trim().isNotEmpty;
                  });
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _simpan,
                  icon: const Icon(Icons.save),
                  label: const Text('Simpan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfilePhotoView extends StatelessWidget {
  final String nama;
  final String nim;
  final List<_AvatarOption> options;
  final int selectedIndex;
  final ValueChanged<int> onSelectAvatar;

  const _ProfilePhotoView({
    required this.nama,
    required this.nim,
    required this.options,
    required this.selectedIndex,
    required this.onSelectAvatar,
  });

  @override
  Widget build(BuildContext context) {
    final _AvatarOption current = options[selectedIndex];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: current.color,
                    child: Icon(
                      current.icon,
                      size: 52,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    nama,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('NIM $nim'),
                  const SizedBox(height: 20),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Pilih Gaya Avatar:',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: List.generate(options.length, (index) {
                      final option = options[index];
                      final bool terpilih = index == selectedIndex;
                      return ChoiceChip(
                        label: Text(option.label),
                        selected: terpilih,
                        avatar: Icon(
                          option.icon,
                          size: 18,
                          color: terpilih ? Colors.white : option.color,
                        ),
                        onSelected: (_) => onSelectAvatar(index),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}