import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:first/services/http_service.dart';
import 'package:first/controllers/thisUserController.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OtpPage extends StatelessWidget {
  OtpPage({super.key});

  final TextEditingController otpController = TextEditingController();
  final Thisusercontroller userController = Get.find();

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments;
    final userId = args["userId"];

    return Scaffold(
      appBar: AppBar(title: const Text("Enter OTP")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 40),

            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "OTP Code",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {
                final otp = otpController.text.trim();
                print('otp page user id = $userId');
                print('otp page otp = $otp');
                try {
                  final res = await HttpService().postRequest(
                    "${HttpService().url}/api/users/verify-otp",
                    {"userId": userId, "otpCode": otp},
                  );
                  print(res);
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('token', res['token']);
                  await prefs.setInt("userid", res["userid"]);
                  await prefs.setString("firstName", res["firstName"]);
                  await prefs.setString("lastName", res["lastName"]);
                  await prefs.setString("phone", res["phone"]);
                  userController.setUser({
                    "userid": res["userid"],
                    "firstName": res["firstName"],
                    "lastName": res["lastName"],
                    "phone": res["phone"],
                  });

                  Get.offAllNamed('/home');
                } catch (e) {
                  Get.snackbar("Error", "Invalid OTP");
                }
              },
              child: const Text("Verify"),
            ),
            TextButton(
              onPressed: () async {
                final args = Get.arguments;
                final phone = args["phone"];
                Map<String, dynamic> body = {"phone": phone};
                try {
                  final res = await HttpService().postRequest(
                    "${HttpService().url}/api/users/resend-otp",
                    body,
                  );

                  print("NEW OTP = ${res['otp']}");

                  Get.snackbar("Done", "OTP resent successfully");
                } catch (e) {
                  print('phone nnumber is $phone');
                  print('resend error = $e');
                  Get.snackbar("Error", "Failed to resend OTP");
                }
              },
              child: const Text("Resend OTP"),
            ),
          ],
        ),
      ),
    );
  }
}
