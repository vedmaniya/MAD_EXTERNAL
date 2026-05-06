import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'models/file_model.dart';
import 'providers/file_provider.dart';
import 'providers/sync_provider.dart';
import 'screens/splash_screen.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppTheme.scaffoldBg,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // Initialize Hive
  await Hive.initFlutter();

  // Register adapters
  Hive.registerAdapter(FileModelAdapter());
  Hive.registerAdapter(VersionModelAdapter());
  Hive.registerAdapter(CommentModelAdapter());

  // Open boxes
  final fileBox = await Hive.openBox<FileModel>('files');

  runApp(MyApp(fileBox: fileBox));
}

class MyApp extends StatelessWidget {
  final Box<FileModel> fileBox;

  const MyApp({super.key, required this.fileBox});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => FileProvider(fileBox),
        ),
        ChangeNotifierProxyProvider<FileProvider, SyncProvider>(
          create: (ctx) => SyncProvider(ctx.read<FileProvider>()),
          update: (ctx, fileProvider, previous) =>
              previous ?? SyncProvider(fileProvider),
        ),
      ],
      child: MaterialApp(
        title: 'FileSync - Offline File Manager',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
