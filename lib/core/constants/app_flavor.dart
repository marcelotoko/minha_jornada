enum Flavor { paciente, terapeuta }

class AppFlavor {
  AppFlavor._();

  static Flavor _flavor = Flavor.paciente;

  static void init(Flavor flavor) {
    _flavor = flavor;
  }

  static Flavor get current => _flavor;

  static bool get isPaciente => _flavor == Flavor.paciente;
  static bool get isTerapeuta => _flavor == Flavor.terapeuta;
}
