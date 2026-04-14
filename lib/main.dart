import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'screens/login_screen.dart';
import 'providers/patient_provider.dart';
import 'theme/app_theme.dart';
import 'widgets/main_layout.dart';
import 'services/websocket_service.dart';

void main() {
  // Ensure foundation is initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Disable all debug banners, watermarks and visual debug aids
  debugPaintSizeEnabled = false;
  debugPaintBaselinesEnabled = false;
  debugPaintLayerBordersEnabled = false;
  debugPaintPointersEnabled = false;
  debugRepaintRainbowEnabled = false;
  debugDisableShadows = false;
  
  // Disable checkerboard debugging visualizations
  debugCheckIntrinsicSizes = false;
  debugDisableClipLayers = true;
  debugDisablePhysicalShapeLayers = true;
  debugDisableOpacityLayers = true;
  
  // Set preferred screen orientation
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.white,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  runApp(const NurseApp());
}

class NurseApp extends StatelessWidget {
  const NurseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<WebSocketService>(
          create: (_) => WebSocketService(),
          dispose: (_, service) => service.dispose(),
        ),
        ChangeNotifierProvider(create: (_) => PatientProvider()),
      ],
      child: MaterialApp(
        title: 'Nurse App',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        checkerboardRasterCacheImages: false,
        checkerboardOffscreenLayers: false,
        showPerformanceOverlay: false,
        showSemanticsDebugger: false,
        useInheritedMediaQuery: true,
        builder: (context, child) {
          // Simplified approach to avoid layout issues
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: EdgeInsets.zero,
              viewPadding: EdgeInsets.zero,
              viewInsets: EdgeInsets.zero,
              displayFeatures: [],
            ),
            child: Banner(
              message: '',
              location: BannerLocation.topEnd,
              color: Colors.transparent,
              child: child!,
            ),
          );
        },
        initialRoute: '/',
        routes: {
          '/': (context) => LoginScreen(),
          '/main': (context) => const MainLayout(
            currentIndex: 0,
            child: Scaffold(
              body: Center(
                child: Text('Main Screen'),
              ),
            ),
          ),
        },
      ),
    );
  }
} 