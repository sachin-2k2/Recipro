import 'package:expense/repositories/auth_repository.dart';
import 'package:expense/repositories/person_repository.dart';
import 'package:expense/repositories/transaction_repositery.dart';
import 'package:expense/viewmodels/home_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AuthStatus { idle, loading, success, error }

class AuthState {
  final AuthStatus status;
  final String? errorMessage;

  const AuthState({this.status = AuthStatus.idle, this.errorMessage});

  bool get isLoading => status == AuthStatus.loading;

  AuthState copyWith({AuthStatus? status, String? errorMessage}) {
    return AuthState(status: status ?? this.status, errorMessage: errorMessage);
  }
}

//Auth ViewModel
class AuthViewModel extends Notifier<AuthState>{
  @override
  AuthState build()=>const AuthState();
  AuthRepository get _repo=>ref.read(authRepositoryProvider);

  // Sign in with email
  Future<void>signInWithEmail(String email , String password)async{
    state=state.copyWith(status: AuthStatus.loading,errorMessage: null);
    try {
      await _repo.signInWithEmail(email, password);
    state=state.copyWith(status: AuthStatus.success);
    }on Exception catch (e) {
      state=state.copyWith(status: AuthStatus.error,errorMessage: _parseError(e.toString()));
    }
  } 

  //Sign up with email
  Future<void>signUpWithEmail(String email, String password)async{
    state=state.copyWith(status: AuthStatus.loading,errorMessage: null);
    try {
      await _repo.signUpWithEmail(email, password);
        // refresh all providers for new user
      ref.invalidate(allPersonsStreamProvider);
      ref.invalidate(personRepositoryProvider);
      ref.invalidate(transactionRepositoryProvider);
      state=state.copyWith(status: AuthStatus.success);
    }on Exception catch (e) {
      state=state.copyWith(status: AuthStatus.error,errorMessage: _parseError(e.toString()));
    }

  }

  //Sign in With Google
  Future<void>signInWithGoogle()async{
    state=state.copyWith(status: AuthStatus.loading,errorMessage: null);
    try {
      await _repo.signInWithGoogle();
       ref.invalidate(allPersonsStreamProvider);
      ref.invalidate(personRepositoryProvider);
      ref.invalidate(transactionRepositoryProvider);
      state=state.copyWith(status: AuthStatus.success);
    }on Exception catch (e) {
      state=state.copyWith(status: AuthStatus.error,errorMessage: _parseError(e.toString()));
      
    }
  }

  //sign out
  Future<void>signOut()async{
    await _repo.signOut();
    state=const AuthState();
    ref.invalidate(allPersonsStreamProvider);
    ref.invalidate(personRepositoryProvider);
    ref.invalidate(transactionRepositoryProvider);
    ref.invalidate(searchQueryProvider);
    ref.invalidate(filterTypeProvider);
  }

  //Reset state
  void resetState()=>state=const AuthState();

  // ── Forgot password ─────────────────────────────────────────
  Future<String?> sendPasswordResetEmail(String email) async {
    if (email.trim().isEmpty) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Please enter your email first',
      );
      return 'Please enter your email first';
    }
    state = state.copyWith(status: AuthStatus.loading);
    try {
      await _repo.sendPasswordResetEmail(email);
      state = state.copyWith(status: AuthStatus.success);
      return null;
    } on Exception catch (e) {
      final errorMsg = _parseError(e.toString());
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: errorMsg,
      );
      return errorMsg;
    }
  }

  // ── Send email verification ──────────────────────────────────
  Future<void> sendEmailVerification() async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      await _repo.sendEmailVerification();
      state = state.copyWith(status: AuthStatus.idle);
    } on Exception catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: _parseError(e.toString()),
      );
    }
  }

  // ── Check if email verified ──────────────────────────────────
  bool get isEmailVerified => _repo.isEmailVerified;

  //Parse Firebase error messages
  String  _parseError(String error){
    if(error.contains('user-not-found')){
      return 'No account found with this email';
    }
    else  if(error.contains('wrong-password')){
      return 'Incorrect password';
    }else if(error.contains('email-already-in-use')){
      return 'This email is already registered';
    }else if(error.contains('weak-password')){
      return 'Password must be al least 6 charecters';
    }else if(error.contains('invalid-emial')){
      return 'please enter a valid email';

    }else if(error.contains('invalid-credential')){
      return 'Invalid email or password';
    }else if(error.contains('network-request-failed')){
      return 'No internet connection';
    }else{
      return 'Something went wrong Please try again';
    }
  }

}
  //Provider
final authViewModelProvider =
    NotifierProvider<AuthViewModel, AuthState>(AuthViewModel.new);
