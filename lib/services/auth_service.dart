import '../models/user.dart';

class AuthService {
  // Usuário fixo para demonstração
  static final List<User> _users = [
    User(username: 'treinador', password: '123456'),
  ];

  static String? login(String username, String password) {
    if (username.isEmpty || password.isEmpty) {
      return 'Usuário e senha são obrigatórios';
    }
    if (password.length < 6) {
      return 'A senha deve ter no mínimo 6 caracteres';
    }

    final found = _users.any(
      (u) => u.username == username && u.password == password,
    );

    if (!found) {
      return 'Usuário ou senha inválidos';
    }
    return null; // sucesso
  }
}