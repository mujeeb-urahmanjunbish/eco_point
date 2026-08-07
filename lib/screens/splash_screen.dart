import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:device_info_plus/device_info_plus.dart';
import '../services/api_service.dart';
import 'package:provider/provider.dart';
import '../services/auth_provider.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import 'debug_override_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String _status = "Initializing...";

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    setState(() => _status = "Checking Server...");
    // Limit health-check wait so splash screen doesn't block startup
    final isHealthy = await ApiService().checkHealth().timeout(const Duration(seconds: 3), onTimeout: () => false);
    
    if (!mounted) return;

    if (!isHealthy) {
       setState(() => _status = "Server unreachable. Retrying...");
       if (mounted) {
         if (kDebugMode) {
            // Detect device type and show actionable suggestion
            () async {
              String message = 'Cannot connect to server. Use Debug override.';
              List<SnackBarAction> actions = [];

              if (defaultTargetPlatform == TargetPlatform.android) {
                try {
                  final ai = await DeviceInfoPlugin().androidInfo;
                  final isPhysical = ai.isPhysicalDevice ?? true;
                  if (!isPhysical) {
                    message = 'Cannot connect: emulator cannot reach localhost. Use http://10.0.2.2:5000';
                    actions.add(SnackBarAction(
                      label: 'Apply 10.0.2.2',
                      onPressed: () async {
                        await ApiService.setLocalOverride('http://10.0.2.2:5000/api');
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Applied override to 10.0.2.2. Restart app.')));
                      },
                    ));
                  } else {
                    message = 'Cannot connect: physical device. Run `adb reverse tcp:5000 tcp:5000` or set debug override to your PC IP.';
                    actions.add(SnackBarAction(
                      label: 'Open Override',
                      onPressed: () {
                        if (!mounted) return;
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DebugOverrideScreen()));
                      },
                    ));
                  }
                } catch (e) {
                  // Fallback message
                  message = 'Cannot connect to server. Open debug override to set API host.';
                  actions.add(SnackBarAction(
                    label: 'Open Override',
                    onPressed: () {
                      if (!mounted) return;
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DebugOverrideScreen()));
                    },
                  ));
                }
              } else if (kIsWeb) {
                message = 'Cannot connect to server on web. Use http://127.0.0.1:5000/api in assets/api_config.json and ensure backend is running on 0.0.0.0:5000.';
                actions.add(SnackBarAction(
                  label: 'Open Override',
                  onPressed: () {
                    if (!mounted) return;
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DebugOverrideScreen()));
                  },
                ));
              } else {
                message = 'Cannot connect to server. Open debug override to set API host.';
                actions.add(SnackBarAction(
                  label: 'Open Override',
                  onPressed: () {
                    if (!mounted) return;
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DebugOverrideScreen()));
                  },
                ));
              }

              final snack = SnackBar(content: Text(message), action: actions.isNotEmpty ? actions.first : null);
              ScaffoldMessenger.of(context).showSnackBar(snack);
            }();
         } else {
           ScaffoldMessenger.of(context).showSnackBar(
             const SnackBar(content: Text('Cannot connect to server. Please check your connection.')),
           );
         }
       }
    }

    setState(() => _status = "Loading User...");
    final auth = Provider.of<AuthProvider>(context, listen: false);
    await auth.init();
    
    // Artificial delay for branding
    await Future.delayed(const Duration(milliseconds: 1200));

    if (!mounted) return;

    if (auth.isAuthenticated) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      Navigator.of(context).pushReplacementNamed('/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [kLightGreen, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 140,
                height: 140,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 12)],
                  image: DecorationImage(
                    image: AssetImage(kLogoPath),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text('EcoPoints', style: TextStyle(color: kNavy, fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Smart Recycling Reward System', style: TextStyle(color: kDarkGreen)),
              const SizedBox(height: 20),
              Text(_status, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 10),
              const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(kPrimaryGreen)),
            ],
          ),
        ),
      ),
    );
  }
}
