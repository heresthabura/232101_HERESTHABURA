import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/api_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final ApiService apiService;

  AuthBloc({required this.apiService}) : super(AuthInitial()) {
    on<AuthCheckRequested>(_onCheckAuth);
    on<AuthLoginRequested>(_onLogin);
    on<AuthRegisterRequested>(_onRegister);
    on<AuthLogoutRequested>(_onLogout);
  }

  Future<void> _onCheckAuth(
      AuthCheckRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await apiService.me();
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(Unauthenticated());
      }
    } catch (_) {
      emit(Unauthenticated());
    }
  }

  Future<void> _onLogin(
      AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final result = await apiService.login(event.email, event.password);
      if (result['success'] == true) {
        emit(Authenticated(result['user']));
      } else {
        emit(AuthError(result['message'] ?? 'Login gagal'));
      }
    } catch (e) {
      emit(AuthError('Koneksi gagal. Pastikan server berjalan.'));
    }
  }

  Future<void> _onRegister(
      AuthRegisterRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final result =
          await apiService.register(event.name, event.email, event.password);
      if (result['success'] == true) {
        emit(Authenticated(result['user']));
      } else {
        emit(AuthError(result['message'] ?? 'Register gagal'));
      }
    } catch (e) {
      emit(AuthError('Koneksi gagal. Pastikan server berjalan.'));
    }
  }

  Future<void> _onLogout(
      AuthLogoutRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await apiService.logout();
    } catch (_) {}
    emit(Unauthenticated());
  }
}
