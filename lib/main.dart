import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:webfire/login_screen.dart';
import 'package:webfire/prodect_screen.dart';
import 'firebase_options.dart';

// واجهة المنتجات

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 1. تشغيل الفايربيس
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 2. السطر السحري: ننتظر الفايربيس ثانية وحدة بس عشان يتأكد هل فيه ايميل مسجل أو لا
  await FirebaseAuth.instance.authStateChanges().first;

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Admin Panel',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // 1. حالة التحميل
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // 2. إذا فيه بيانات مستخدم (وهذا اللي ظاهر عندك في الـ Console)
          if (snapshot.hasData && snapshot.data != null) {
            print("انتبهي: المستخدم موجود، المفروض تظهر صفحة المنتجات الآن");
            return const ProductsScreen(); // تأكدي إن اسم الكلاس كذا بالضبط
          }

          // 3. إذا ما فيه مستخدم
          return const LoginScreen();
        },
      ),
    );
  }
}
