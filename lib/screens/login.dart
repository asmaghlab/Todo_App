import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/auth_cubit.dart';
import '../states/auth_state.dart';
import 'register.dart';

class LoginScreen extends StatelessWidget {
  final email = TextEditingController();
  final pass = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
         
          }

          if (state is AuthFailure) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          return Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("LOGIN",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    )),

                SizedBox(height: 20),

                TextField(
                  controller: email,
                  decoration: InputDecoration(labelText: "Email"),
                ),

                SizedBox(height: 10),

                TextField(
                  controller: pass,
                  obscureText: true,
                  decoration: InputDecoration(labelText: "Password"),
                ),

                SizedBox(height: 20),

                if (state is AuthLoading)
                  CircularProgressIndicator()
                else
                  ElevatedButton(
                    child: Text("Login"),
                    onPressed: () {
                      context.read<AuthCubit>().login(
                            email.text.trim(),
                            pass.text.trim(),
                          );
                    },
                  ),

                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => RegisterScreen()),
                    );
                  },
                  child: Text("Create Account"),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
