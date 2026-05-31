/// Represents possible authentication failures.
sealed class AuthFailure {
  const AuthFailure(this.message);
  final String message;
}

/// Invalid email or password.
final class InvalidCredentials extends AuthFailure {
  const InvalidCredentials() : super('E-mail ou senha invalidos.');
}

/// Email already in use.
final class EmailAlreadyInUse extends AuthFailure {
  const EmailAlreadyInUse() : super('Este e-mail ja esta cadastrado.');
}

/// Therapist link code not found.
final class CodigoVinculoInvalido extends AuthFailure {
  const CodigoVinculoInvalido()
      : super('Codigo de vinculo invalido ou nao encontrado.');
}

/// Generic server or network failure.
final class ServerFailure extends AuthFailure {
  const ServerFailure([super.message = 'Ocorreu um erro. Tente novamente.']);
}
