import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../network/api_client.dart';
import '../network/security_error_handler.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Banca Segura')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () async {
                await _storage.write(
                  key: 'access_token',
                  value: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.test',
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Token guardado en secure storage')),
                );
              },
              child: const Text('Guardar Token'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                try {
                  final dio = await ApiClient.getInstance();
                  await dio.get('/api/health');
                } catch (e) {
                  final mensaje = SecurityErrorHandler.interpretar(e);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(mensaje),
                      backgroundColor: Colors.red.shade700,
                      duration: const Duration(seconds: 4),
                    ),
                  );
                  debugPrint("Error tipo: ${e.runtimeType}");
                  if (e is DioException) debugPrint("Causa: ${e.error}");
                }
              },
              child: const Text('Probar Conexion'),
            ),
          ],
        ),
      ),
    );
  }
}