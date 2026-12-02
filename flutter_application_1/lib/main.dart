import 'package:flutter/material.dart';

import 'dart:math' as math;
import 'dart:async';

void main() {
  SessionTracker.instance.startSession();
  runApp(const MindGuideApp());
}

bool _isHiddenAdminRequested() {
  final uri = Uri.base;
  final fullUrl = uri.toString();
  return uri.queryParameters['admin'] == 'ruwwad2026' ||
      uri.fragment == '/ruwwad-stats' ||
      fullUrl.contains('admin=ruwwad2026') ||
      fullUrl.contains('/ruwwad-stats');
}

class SessionTracker {
  SessionTracker._();
  static final SessionTracker instance = SessionTracker._();

  DateTime? _sessionStart;
  final List<String> _enteredNames = [];

  void startSession() {
    _sessionStart ??= DateTime.now();
  }

  void recordNameEntry(String name) {
    startSession();
    if (name.trim().isNotEmpty) {
      _enteredNames.add(name.trim());
    }
  }

  int get nameEntriesCount => _enteredNames.length;
  List<String> get enteredNames => List.unmodifiable(_enteredNames);

  Duration get currentDuration {
    if (_sessionStart == null) return Duration.zero;
    return DateTime.now().difference(_sessionStart!);
  }

  String get formattedDuration {
    final totalSeconds = currentDuration.inSeconds;
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes د و $seconds ث';
  }
}

class MindGuideApp extends StatelessWidget {
  const MindGuideApp({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isAdminLink = _isHiddenAdminRequested();

    return MaterialApp(
      title: 'دليلك للتوازن النفسي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFF8F5F0),
        primaryColor: const Color(0xFF5A8F76),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5A8F76),
          secondary: const Color(0xFF8BB19E),
        ),
      ),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: isAdminLink
            ? const AdminStatsGateScreen()
            : const WelcomeNameScreen(),
      ),
    );
  }
}

// =============================================================================
// 🔐 بوابة الأدمن وكلمة المرور ثم صفحة الإحصائيات
// =============================================================================
class AdminStatsGateScreen extends StatefulWidget {
  const AdminStatsGateScreen({super.key});

  @override
  State<AdminStatsGateScreen> createState() => _AdminStatsGateScreenState();
}

class _AdminStatsGateScreenState extends State<AdminStatsGateScreen> {
  final TextEditingController _codeController = TextEditingController();
  bool _unlocked = false;
  String? _error;

  static const String _secretCode = 'ruwwad2026';

  void _verify() {
    if (_codeController.text.trim() == _secretCode) {
      setState(() {
        _unlocked = true;
        _error = null;
      });
    } else {
      setState(() {
        _error = 'رمز الدخول غير صحيح';
      });
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_unlocked) {
      return const SiteUsageStatsScreen();
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F0),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 44,
                  color: Color(0xFF5A8F76),
                ),
                const SizedBox(height: 12),
                const Text(
                  'دخول المشرفين',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E35),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _codeController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'كلمة المرور',
                    errorText: _error,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onSubmitted: (_) => _verify(),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5A8F76),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _verify,
                    child: const Text(
                      'دخول للإحصائيات',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SiteUsageStatsScreen extends StatefulWidget {
  const SiteUsageStatsScreen({super.key});

  @override
  State<SiteUsageStatsScreen> createState() => _SiteUsageStatsScreenState();
}

class _SiteUsageStatsScreenState extends State<SiteUsageStatsScreen> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tracker = SessionTracker.instance;
    final names = tracker.enteredNames;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F0),
      appBar: AppBar(
        title: const Text('إحصائيات الجلسة والموقع'),
        backgroundColor: const Color(0xFF5A8F76),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.timer, color: Color(0xFF5A8F76)),
              title: const Text('مدة البقاء الحالية في الجلسة'),
              subtitle: Text(tracker.formattedDuration),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.person_add, color: Color(0xFF5A8F76)),
              title: const Text('عدد مرات إدخال الاسم في هذه الجلسة'),
              subtitle: Text('${tracker.nameEntriesCount}'),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'الأسماء المدخلة في هذه الجلسة:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          if (names.isEmpty)
            const Text('لا توجد أسماء مسجلة في هذه الجلسة بعد.')
          else
            ...names.map(
              (n) => Card(
                child: ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: Text(n),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class DirectionalityScaffold extends StatelessWidget {
  final Widget child;
  const DirectionalityScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Directionality(textDirection: TextDirection.rtl, child: child);
  }
}

// =============================================================================
// 🏁 0. شاشة إدخال الاسم الأولية
// =============================================================================
class WelcomeNameScreen extends StatefulWidget {
  const WelcomeNameScreen({super.key});

  @override
  State<WelcomeNameScreen> createState() => _WelcomeNameScreenState();
}

class _WelcomeNameScreenState extends State<WelcomeNameScreen> {
  final TextEditingController _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  void _submitName() {
    if (_formKey.currentState!.validate()) {
      String userName = _nameController.text.trim();
      SessionTracker.instance.recordNameEntry(userName);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => DirectionalityScaffold(
            child: MainNavigationScreen(userName: userName),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F0),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE8F0EA),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.eco,
                      size: 60,
                      color: Color(0xFF5A8F76),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    "أهلاً بك في مساحتك الآمنة 🌿",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E35),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "قبل الدخول لمساحتك الهادئة، ما هو الاسم الذي تحب أن نناديك به؟",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _nameController,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "يرجى كتابة اسمك أولاً للدخول";
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      hintText: "اكتب اسمك هنا...",
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 18,
                        horizontal: 20,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: const BorderSide(
                          color: Color(0xFF5A8F76),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5A8F76),
                      minimumSize: const Size(double.infinity, 54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 2,
                    ),
                    onPressed: _submitName,
                    child: const Text(
                      "ادخل لمساحتك الآمنة ➔",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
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

// =============================================================================
// 🧭 حاوية التنقل الرئيسية
// =============================================================================
class MainNavigationScreen extends StatefulWidget {
  final String userName;
  const MainNavigationScreen({super.key, required this.userName});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomeScreen(userName: widget.userName),
      const QuickTipsPage(),
      const CalmMomentsPage(),
      const AboutSpacePage(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF5A8F76),
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(
            icon: Icon(Icons.lightbulb),
            label: 'رسائل إيجابية',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.spa), label: 'تأمل سريع'),
          BottomNavigationBarItem(
            icon: Icon(Icons.info_outline),
            label: 'عن التطبيق',
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// 📱 1. الصفحة الرئيسية
// =============================================================================
class HomeScreen extends StatelessWidget {
  final String userName;
  const HomeScreen({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 220,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFD4E6DC), Color(0xFFE8F0EA)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: const Color(0xFFC2D9CC),
                    width: 1.5,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: 10,
                      left: 15,
                      child: Icon(
                        Icons.cloud,
                        size: 65,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    Positioned(
                      top: 35,
                      left: 95,
                      child: Icon(
                        Icons.cloud,
                        size: 50,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                    Positioned(
                      top: 15,
                      left: 170,
                      child: Icon(
                        Icons.cloud,
                        size: 40,
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                    Positioned(
                      top: 25,
                      right: 210,
                      child: Icon(
                        Icons.cloud,
                        size: 55,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                    Positioned(
                      top: 5,
                      right: 15,
                      child: Icon(
                        Icons.park,
                        size: 90,
                        color: const Color(0xFF5A8F76).withOpacity(0.7),
                      ),
                    ),
                    Positioned(
                      top: 20,
                      right: 85,
                      child: Icon(
                        Icons.forest,
                        size: 75,
                        color: const Color(0xFF5A8F76).withOpacity(0.5),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 145,
                      child: Icon(
                        Icons.park,
                        size: 65,
                        color: const Color(0xFF5A8F76).withOpacity(0.6),
                      ),
                    ),
                    Positioned(
                      top: 30,
                      right: 200,
                      child: Icon(
                        Icons.park,
                        size: 55,
                        color: const Color(0xFF5A8F76).withOpacity(0.4),
                      ),
                    ),
                    Positioned(
                      bottom: 20,
                      right: 20,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.95),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.self_improvement,
                              size: 42,
                              color: Color(0xFF5A8F76),
                            ),
                          ),
                          const SizedBox(width: 14),
                          const Text(
                            "مساحة هادئة وطبيعية لتصفية الذهن 🌳",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2C3E35),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  "أهلاً يا $userName!\nمساحتك الآمنة واستعادة هدوئك.",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E35),
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _buildMainCard(
                context,
                title: "تفريغ الشحنة والتنفس العميق",
                subtitle: "تمرين التنفس وصندوق التفريغ الرقمي",
                icon: Icons.bolt,
                color: const Color(0xFFE2EFCB),
                iconColor: Colors.amber.shade800,
                destination: const DischargeAndBreathingPage(),
              ),
              const SizedBox(height: 16),
              _buildMainCard(
                context,
                title: "أدوات سريعة للمود",
                subtitle: "أفكار وسلوكيات سريعة لمدة 10 دقائق",
                icon: Icons.palette,
                color: const Color(0xFFDCEAF5),
                iconColor: const Color(0xFF4A7C9D),
                destination: const QuickToolsPage(),
              ),
              const SizedBox(height: 16),
              _buildMainCard(
                context,
                title: "طلب الدعم والمساعدة",
                subtitle: "مراكز المساندة وإرشادات التواصل الآمن",
                icon: Icons.handshake,
                color: const Color(0xFFE8E1EF),
                iconColor: const Color(0xFF7A5C91),
                destination: const SupportAndHelpPage(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color iconColor,
    required Widget destination,
  }) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DirectionalityScaffold(child: destination),
          ),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E35),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// 💡 الصفحات الجديدة في شريط التنقل السفلي
// =============================================================================

class QuickTipsPage extends StatelessWidget {
  const QuickTipsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'رسائل إيجابية لليافعين',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF5A8F76),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          _TipCard(
            text: "خذ نفس عميق.. مشكلتك مو نهاية العالم، وكل شي بينحل بهدوء 🌿",
          ),
          SizedBox(height: 14),
          _TipCard(
            text: "أنت مو لحالك باللي عم تحسه، عادي تتعب وعادي ترتاح ☀️",
          ),
          SizedBox(height: 14),
          _TipCard(text: "خطوة صغيرة كل يوم بترجع لك توازنك وضحكتك ✨"),
          SizedBox(height: 14),
          _TipCard(
            text: "أحياناً بتجيك أفكار بتخوف أو بتزعجك، تذكر دائماً: الأفكار مو حقيقة، هي مجرد غيوم عابرة رح تمر وتصفى السما من جديد ☁️",
          ),
          SizedBox(height: 14),
          _TipCard(
            text: "أنك تحكي وتطلب المساعدة من شخص تثق فيه أو من مركز مختص، هي أجرأ وأقوى خطوة ممكن تعملها بحياتك. ما تخبي وجعك جواتك 🤝",
          ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final String text;
  const _TipCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8),
        ],
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          height: 1.5,
          color: Color(0xFF2C3E35),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class CalmMomentsPage extends StatelessWidget {
  const CalmMomentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'لحظات تأمل سريع',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF5A8F76),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F0EA),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.self_improvement,
                    size: 60,
                    color: Color(0xFF5A8F76),
                  ),
                  SizedBox(height: 16),
                  Text(
                    "توقف لـ 30 ثانية",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E35),
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "أغمض عينيك، خذ نفساً عميقاً من أنفك، وأخرجه ببطء من فمك.\nاستشعر هدوء المكان حولك الآن ✨",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: Colors.black87,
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

class AboutSpacePage extends StatelessWidget {
  const AboutSpacePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'عن مساحتك الآمنة',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF5A8F76),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              "لماذا هذه المساحة؟ 🌿",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E35),
              ),
            ),
            SizedBox(height: 12),
            Text(
              "تم تصميم هذا التطبيق ليكون ملجأً لليافعين للمساعدة على تفريغ الضغوط النفسية، استعادة التركيز، وممارسة التمارين البسيطة التي تعيد التوازن في أي وقت وأي مكان.",
              style: TextStyle(
                fontSize: 15,
                height: 1.6,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 20),
            Text(
              "الخصوصية والأمان تامان تماماً ولا يتطلبان أي حفظ بيانات شخصية.",
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// 🌩️ 2. الصفحة الثانية: تفريغ الشحنة والتنفس العميق
// =============================================================================
class DischargeAndBreathingPage extends StatefulWidget {
  const DischargeAndBreathingPage({super.key});

  @override
  State<DischargeAndBreathingPage> createState() =>
      _DischargeAndBreathingPageState();
}

class _DischargeAndBreathingPageState extends State<DischargeAndBreathingPage>
    with TickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  late AnimationController _shredController;
  bool _isShredding = false;
  bool _isDischarged = false;

  Timer? _breathTimer;
  int _remainingSeconds = 10;
  bool _isBreathingActive = false;
  String _breathPhase = "شهيق";
  String _breathInstruction = "اضغط على الدائرة لبدء التمرين";
  double _circleScale = 1.0;

  @override
  void initState() {
    super.initState();
    _shredController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _shredController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _textController.clear();
          _isShredding = false;
          _isDischarged = true;
        });
        _shredController.reset();
      }
    });
  }

  void _startBreathingExercise() {
    if (_isBreathingActive) return;

    setState(() {
      _isBreathingActive = true;
      _remainingSeconds = 10;
      _breathPhase = "شهيق";
      _breathInstruction = "خذ شهيقاً عميقاً ببطء...";
      _circleScale = 1.25;
    });

    _breathTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 1) {
          _remainingSeconds--;
          if (_remainingSeconds == 6) {
            _breathPhase = "حبس النفس";
            _breathInstruction = "احبس نفسك لثوانٍ...";
            _circleScale = 1.25;
          } else if (_remainingSeconds <= 5) {
            _breathPhase = "زفير";
            _breathInstruction = "أخرج الهواء ببطء وهدوء...";
            _circleScale = 0.95;
          }
        } else {
          _breathTimer?.cancel();
          _isBreathingActive = false;
          _breathPhase = "تم التمرين";
          _breathInstruction = "أحسنت! استشعر الهدوء والاسترخاء الآن ✨";
          _circleScale = 1.0;
        }
      });
    });
  }

  @override
  void dispose() {
    _breathTimer?.cancel();
    _shredController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _startShreddingProcess() {
    if (_textController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: Text('اكتب أفكارك أولاً لتتمكن من تقطيعها!'),
          ),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _isShredding = true;
      _isDischarged = false;
    });
    _shredController.forward(from: 0);
  }

  Widget _buildPaperFragment(int index, double areaWidth, double areaHeight) {
    final random = math.Random(index * 23 + 11);

    final double safeWidth = math.max(areaWidth, 240);
    final double safeHeight = math.max(areaHeight, 160);

    final double startX = random.nextDouble() * (safeWidth - 40);
    final double startY = random.nextDouble() * (safeHeight - 24);

    final double endX = random.nextDouble() * (safeWidth - 40);
    final double endY = random.nextDouble() * (safeHeight - 24);

    final double rotation = random.nextDouble() * 6 - 3;

    final double progress = Curves.easeOutCubic.transform(
      _shredController.value,
    );

    final double fade = (1.0 - _shredController.value).clamp(0.0, 1.0);

    final double x = startX + ((endX - startX) * progress);
    final double y = startY + ((endY - startY) * progress);

    return Positioned(
      left: x,
      top: y,
      child: Opacity(
        opacity: fade,
        child: Transform.rotate(
          angle: rotation * progress,
          child: Container(
            width: 24 + random.nextDouble() * 18,
            height: 10 + random.nextDouble() * 10,
            decoration: BoxDecoration(
              color: [
                const Color(0xFFE2EFCB),
                const Color(0xFFC8E3D4),
                const Color(0xFFB3D8C4),
                const Color(0xFFD8EDE1),
              ][index % 4],
              borderRadius: BorderRadius.circular(random.nextInt(5).toDouble()),
              border: Border.all(
                color: const Color(0xFF5A8F76).withOpacity(0.5),
                width: 0.7,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'تفريغ الشحنة والتنفس العميق',
          style: TextStyle(
            color: Color(0xFF2C3E35),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF2C3E35)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7E6),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      "تمرين التنفس العميق",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E35),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _breathInstruction,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: _isBreathingActive
                          ? null
                          : _startBreathingExercise,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.easeInOut,
                        width: 130 * _circleScale,
                        height: 130 * _circleScale,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFE2EFCB).withOpacity(0.6),
                          border: Border.all(
                            color: const Color(0xFF5A8F76),
                            width: 5,
                          ),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _isBreathingActive
                                    ? "$_remainingSeconds"
                                    : "ابدأ",
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2C3E35),
                                ),
                              ),
                              Text(
                                _breathPhase,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF5A8F76),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isBreathingActive
                            ? Colors.grey.shade400
                            : const Color(0xFF5A8F76),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 10,
                        ),
                      ),
                      onPressed: _isBreathingActive
                          ? null
                          : _startBreathingExercise,
                      child: Text(
                        _isBreathingActive
                            ? "التمرين جارٍ..."
                            : "اضغط هنا لبدء التمرين (10 ثوانٍ)",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2EFCB).withOpacity(0.65),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: const Color(0xFF5A8F76).withOpacity(0.4),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.edit_note,
                          color: Color(0xFF5A8F76),
                          size: 26,
                        ),
                        SizedBox(width: 8),
                        Text(
                          "تفكير ومشاعر على الورق",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C3E35),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        const double areaHeight = 185;
                        final double areaWidth = constraints.maxWidth;

                        return AnimatedBuilder(
                          animation: _shredController,
                          builder: (context, child) {
                            return SizedBox(
                              width: areaWidth,
                              height: areaHeight,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  if (!_isShredding)
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: const Color(0xFF5A8F76)
                                              .withOpacity(0.35),
                                        ),
                                      ),
                                      child: TextField(
                                        controller: _textController,
                                        maxLines: 5,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF2C3E35),
                                        ),
                                        decoration: const InputDecoration(
                                          hintText: "اكتب كل ما يزعجك هنا...\nفكّر فيها كأفكار عابرة على الورق.",
                                          hintStyle: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey,
                                          ),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                  if (_isShredding)
                                    ...List.generate(
                                      28,
                                      (index) => _buildPaperFragment(
                                        index,
                                        areaWidth,
                                        areaHeight,
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5A8F76),
                        minimumSize: const Size(double.infinity, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        elevation: 2,
                      ),
                      onPressed: _isShredding ? null : _startShreddingProcess,
                      icon: const Icon(
                        Icons.content_cut,
                        color: Colors.white,
                        size: 20,
                      ),
                      label: Text(
                        _isShredding
                            ? "تتحرر الأفكار..."
                            : "اكتب واقطع للتخلص من التوتر",
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_isDischarged) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Color(0xFF5A8F76),
                        size: 22,
                      ),
                      SizedBox(width: 8),
                      Text(
                        "تم التفريغ وتقطيع الورقة! لقد أعدت الهدوء.",
                        style: TextStyle(
                          color: Color(0xFF2C3E35),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// 🧩 3. الصفحة الثالثة: أدوات سريعة للمود
// =============================================================================
class QuickToolsPage extends StatelessWidget {
  const QuickToolsPage({super.key});

  void _showToolAction(
    BuildContext context,
    String title,
    String description,
    IconData icon,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F0EA),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 40, color: const Color(0xFF5A8F76)),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E35),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5A8F76),
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "تم، ابدأ الآن ✨",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3EEE3),
      appBar: AppBar(
        title: const Text(
          'أدوات سريعة للمود',
          style: TextStyle(
            color: Color(0xFF4A6B5D),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4A6B5D)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              Expanded(
                child: CustomPaint(
                  painter: PuzzlePiecePainter(
                    color: const Color(0xFFD3E2EE),
                    hasLeftTab: false,
                    hasRightTab: true,
                    hasBottomTab: true,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.power,
                                size: 46,
                                color: Color(0xFF1E3A8A),
                              ),
                              SizedBox(width: 8),
                              Icon(
                                Icons.access_time_filled,
                                size: 46,
                                color: Color(0xFFEA580C),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "افصل الفيش",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2C3E35),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                "ابدأ 10 دقائق (تمرين للتوقف وإعادة الاتصال)",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () => _showToolAction(
                            context,
                            "افصل الفيش 🔌",
                            "اترك الهاتف والمهام جانباً لمدة 10 دقائق كاملة، اذهب للشباك واستنشق هواءً نقيّاً لتعيد صفاء ذهنيك.",
                            Icons.power_off_rounded,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: const Text(
                              "START",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF5A8F76),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: CustomPaint(
                  painter: PuzzlePiecePainter(
                    color: const Color(0xFFF7D5C4),
                    hasLeftTab: true,
                    hasRightTab: true,
                    hasBottomTab: true,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.back_hand,
                                size: 44,
                                color: Color(0xFF9A3412),
                              ),
                              SizedBox(width: 8),
                              Icon(
                                Icons.bubble_chart_rounded,
                                size: 46,
                                color: Color(0xFFE11D48),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "فجر البالون",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2C3E35),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                "ابدأ 10 دقائق (اكتب وافرغ للتنفس)",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () => _showToolAction(
                            context,
                            "فجر البالون 🎈",
                            "تخيل الضغط النفسي والتوتر كأنه بالون كبير، اضغط عليه وافرقع الأفكار المزعجة لتتخلص منها نهائياً.",
                            Icons.bubble_chart_rounded,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: const Text(
                              "START",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF5A8F76),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: CustomPaint(
                  painter: PuzzlePiecePainter(
                    color: const Color(0xFFDED3E7),
                    hasLeftTab: true,
                    hasRightTab: false,
                    hasBottomTab: false,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.menu_book,
                                size: 44,
                                color: Color(0xFF581C87),
                              ),
                              SizedBox(width: 8),
                              Icon(
                                Icons.window,
                                size: 46,
                                color: Color(0xFF059669),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "غيّر مكانك",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2C3E35),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                "ابدأ 10 دقائق (غير المشهد لتغير الشعور)",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () => _showToolAction(
                            context,
                            "غيّر مكانك 🚶",
                            "قم من موقعك الحالي، تجول قليلاً في البيت أو الحديقة، أو غيّر إضاءة الغرفة لكسر روتين التوتر.",
                            Icons.directions_walk_rounded,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: const Text(
                              "START",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF5A8F76),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PuzzlePiecePainter extends CustomPainter {
  final Color color;
  final bool hasLeftTab;
  final bool hasRightTab;
  final bool hasBottomTab;

  PuzzlePiecePainter({
    required this.color,
    required this.hasLeftTab,
    required this.hasRightTab,
    required this.hasBottomTab,
  });

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    Paint borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;

    Path path = Path();
    double w = size.width;
    double h = size.height;
    double r = 16.0;

    path.moveTo(r, 0);
    path.lineTo(w - r, 0);
    path.quadraticBezierTo(w, 0, w, r);

    if (hasRightTab) {
      path.lineTo(w, h * 0.35);
      path.cubicTo(w + 14, h * 0.35, w + 14, h * 0.65, w, h * 0.65);
    }
    path.lineTo(w, h - r);
    path.quadraticBezierTo(w, h, w - r, h);

    if (hasBottomTab) {
      path.lineTo(w * 0.62, h);
      path.cubicTo(w * 0.62, h + 14, w * 0.38, h + 14, w * 0.38, h);
    }
    path.lineTo(r, h);
    path.quadraticBezierTo(0, h, 0, h - r);

    if (hasLeftTab) {
      path.lineTo(0, h * 0.65);
      path.cubicTo(0 - 14, h * 0.65, 0 - 14, h * 0.35, 0, h * 0.35);
    }
    path.lineTo(0, r);
    path.quadraticBezierTo(0, 0, r, 0);

    path.close();

    canvas.drawShadow(path, Colors.black.withOpacity(0.08), 5, true);
    canvas.drawPath(path, paint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// =============================================================================
// 🤝 4. الصفحة الرابعة: طلب الدعم والمساعدة
// =============================================================================
class SupportAndHelpPage extends StatelessWidget {
  const SupportAndHelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F0),
      appBar: AppBar(
        title: const Text(
          'طلب الدعم والمساعدة',
          style: TextStyle(
            color: Color(0xFF2C3E35),
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF2C3E35)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 780),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      const double spacing = 18;
                      final int columns = constraints.maxWidth >= 500 ? 2 : 1;
                      final double cardWidth =
                          (constraints.maxWidth - (spacing * (columns - 1))) /
                          columns;

                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: [
                          _MiniCenterTile(
                            width: cardWidth,
                            title: "الطوارئ",
                            subtitle: "خطر فوري على السلامة",
                            phone: "911",
                            icon: Icons.warning_amber_rounded,
                            topBarColor: const Color(0xFFD65A5A),
                            cardColor: const Color(0xFFFFF6F5),
                            accentColor: const Color(0xFFB83B3B),
                          ),
                          _MiniCenterTile(
                            width: cardWidth,
                            title: "خط 110 للأسرة والطفل",
                            subtitle: "استشارة ودعم نفسي، مجاني وسري",
                            phone: "110",
                            icon: Icons.support_agent,
                            topBarColor: const Color(0xFF5A8F76),
                            cardColor: const Color(0xFFF3F9F6),
                            accentColor: const Color(0xFF3E6F58),
                          ),
                          _MiniCenterTile(
                            width: cardWidth,
                            title: "معهد العناية بصحة الأسرة",
                            subtitle: "دعم نفسي واجتماعي، شرق عمان",
                            phone: "0795742298",
                            icon: Icons.favorite_rounded,
                            topBarColor: const Color(0xFF4A7C9D),
                            cardColor: const Color(0xFFF2F8FC),
                            accentColor: const Color(0xFF355E7A),
                          ),
                          _MiniCenterTile(
                            width: cardWidth,
                            title: "حماية الأسرة",
                            subtitle: "عنف أسري أو إساءة للأطفال",
                            phone: "06-5815826",
                            icon: Icons.verified_user_rounded,
                            topBarColor: const Color(0xFF7A5C91),
                            cardColor: const Color(0xFFF7F4FA),
                            accentColor: const Color(0xFF5B4170),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 44),
              const Text(
                "قبل ما أتصل",
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E35),
                ),
              ),
              const SizedBox(height: 14),
              const _PlainAdviceLine(
                bullet: "1.",
                child: Text(
                  "أسأل: هل بتستقبلوا يافعين؟ هل لازم أهلي يكونوا معي؟ هل الخدمة مجانية؟",
                  style: TextStyle(
                    fontSize: 15.5,
                    color: Color(0xFF2C3E35),
                    height: 1.65,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _PlainAdviceLine(
                bullet: "2.",
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 15.5,
                      color: Color(0xFF2C3E35),
                      height: 1.65,
                      fontFamily: 'Roboto',
                    ),
                    children: [
                      TextSpan(
                        text: "ما بروح لحالي. ",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(
                        text: 'بطلب من أهلي يرافقوني (بطاقة "كيف أخبر أهلي").',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const _PlainAdviceLine(
                bullet: "3.",
                child: Text(
                  "ما باخد أدوية أو مكمّلات من النت بدون طبيب.",
                  style: TextStyle(
                    fontSize: 15.5,
                    color: Color(0xFF2C3E35),
                    height: 1.65,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "في خطر فوري؟ أتصل بـ ٩١١.",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFB83B3B),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniCenterTile extends StatelessWidget {
  final double width;
  final String title;
  final String subtitle;
  final String phone;
  final IconData icon;
  final Color topBarColor;
  final Color cardColor;
  final Color accentColor;

  const _MiniCenterTile({
    required this.width,
    required this.title,
    required this.subtitle,
    required this.phone,
    required this.icon,
    required this.topBarColor,
    required this.cardColor,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5DFD5), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 5, color: topBarColor),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(icon, color: accentColor, size: 24),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: topBarColor.withOpacity(0.45),
                        ),
                      ),
                      child: Text(
                        phone,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: accentColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E35),
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade800,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlainAdviceLine extends StatelessWidget {
  final String bullet;
  final Widget child;

  const _PlainAdviceLine({required this.bullet, required this.child});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          bullet,
          style: const TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.bold,
            color: Color(0xFF5A8F76),
            height: 1.65,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: child),
      ],
    );
  }
}
