import 'package:flutter_bloc/flutter_bloc.dart';
import '../states/auth_state.dart';
import '../services/auth_service.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthService _service = AuthService();

  AuthCubit() : super(AuthInitial());

  void login(String email, String pass) async {
    emit(AuthLoading());
    final result = await _service.login(email, pass);
    if (result == null) {
      emit(AuthSuccess());
    } else {
      emit(AuthFailure(result));
    }
  }

  void register(String email, String pass) async {
    emit(AuthLoading());
    final result = await _service.register(email, pass);
    if (result == null) {
      emit(AuthSuccess());
    } else {
      emit(AuthFailure(result));
    }
  }

  void logout() async {
    await _service.signOut();
  }
}
