import 'package:material_ui/material_ui.dart';
import 'package:sakulink/screens/home_screen.dart';
import 'package:sakulink/screens/me_screen.dart';
import 'package:sakulink/screens/saved_screen.dart';
import 'package:sakulink/screens/settings_screen.dart';
import 'package:sakulink/state/app_controller.dart';
import 'package:sakulink/theme/app_theme.dart';
import 'package:sakulink/widgets/floating_nav_bar.dart';
import 'package:sakulink/widgets/toast_banner.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SakuLinkApp());
}

class SakuLinkApp extends StatefulWidget {
  final AppController? controller;

  const SakuLinkApp({super.key, this.controller});

  @override
  State<SakuLinkApp> createState() => _SakuLinkAppState();
}

class _SakuLinkAppState extends State<SakuLinkApp>
    with WidgetsBindingObserver {
  late final AppController _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = widget.controller ?? AppController();
    _controller.init();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _controller.checkSharedIntent();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'SakuLink',
          debugShowCheckedModeBanner: false,
          themeMode: _controller.themeMode,
          theme: SakuTheme.build(SakuPalette.light),
          darkTheme: SakuTheme.build(SakuPalette.dark),
          home: _MainShell(controller: _controller),
        );
      },
    );
  }
}

class _MainShell extends StatelessWidget {
  final AppController controller;

  const _MainShell({required this.controller});

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    if (!controller.initialized) {
      return Scaffold(
        backgroundColor: p.bg,
        body: Center(
          child: CircularProgressIndicator(color: p.primary),
        ),
      );
    }

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            IndexedStack(
              index: controller.currentTab,
              children: [
                HomeScreen(controller: controller),
                SavedScreen(controller: controller),
                MeScreen(controller: controller),
                SettingsScreen(controller: controller),
              ],
            ),
            if (controller.toastMessage != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: controller.currentTab == 1 && controller.isSelecting
                    ? 148
                    : 12,
                child: ToastBanner(
                  message: controller.toastMessage!,
                  companion: controller.companion.current,
                  strings: controller.tr,
                  onDismiss: controller.dismissToast,
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: FloatingNavBar(
        currentIndex: controller.currentTab,
        strings: controller.tr,
        onSelect: controller.setTab,
      ),
    );
  }
}
