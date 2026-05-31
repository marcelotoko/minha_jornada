# Setup de Desenvolvimento

Guia passo a passo para configurar o ambiente após clonar o repositório.

---

## 1. Pré-requisitos

| Ferramenta | Versão mínima | Como instalar |
|---|---|---|
| Flutter SDK | 3.x | https://flutter.dev/docs/get-started/install |
| Dart SDK | 3.x | Incluído no Flutter |
| Firebase CLI | 14.x | `npm install -g firebase-tools` |
| FlutterFire CLI | 1.x | `dart pub global activate flutterfire_cli` |

Verifique as instalações:

```bash
flutter --version
firebase --version
flutterfire --version
```

> **macOS**: Adicione o pub cache ao PATH se o comando `flutterfire` não for encontrado:
> ```bash
> echo 'export PATH="$PATH":"$HOME/.pub-cache/bin"' >> ~/.zshrc
> source ~/.zshrc
> ```

---

## 2. Clonar o repositório

```bash
git clone https://github.com/marcelotn/minha-jornada.git
cd minha-jornada
```

---

## 3. Instalar dependências Flutter

```bash
flutter pub get
```

Isso instala todos os pacotes listados em `pubspec.yaml`, incluindo Firebase, Riverpod, GoRouter, etc.

---

## 4. Configurar o Firebase

Os arquivos `google-services.json`, `GoogleService-Info.plist` e `lib/firebase_options.dart` **não estão no repositório** por segurança. É preciso gerá-los conectando ao projeto Firebase.

### 4.1 Autenticar no Firebase

```bash
firebase login
```

Siga o link que aparece no terminal e autentique com a conta Google que tem acesso ao projeto `minha-jornada-mvp`.

### 4.2 Rodar o FlutterFire Configure

Execute o comando abaixo **dentro da pasta do projeto**:

```bash
flutterfire configure \
  --project=minha-jornada-mvp \
  --platforms=android,ios \
  --android-package-name=br.net.minhajornada.minha_jornada \
  --ios-bundle-id=br.net.minhajornada.minhaJornada \
  --yes
```

**O que esse comando faz:**
- Conecta ao projeto Firebase `minha-jornada-mvp`
- Registra os apps Android e iOS (se ainda não registrados)
- Gera automaticamente os três arquivos de configuração:
  - `lib/firebase_options.dart` — usado pelo código Dart
  - `android/app/google-services.json` — configuração Android
  - `ios/Runner/GoogleService-Info.plist` — configuração iOS

**Saída esperada:**
```
Firebase configuration file lib/firebase_options.dart generated successfully with the following Firebase apps:

Platform  Firebase App Id
android   1:56944040991:android:xxxxxxxxxxxxxxxx
ios       1:56944040991:ios:xxxxxxxxxxxxxxxx
```

---

## 5. Executar os apps

Com tudo configurado, rode cada app com seu entry point específico:

```bash
# App do Paciente
flutter run -t lib/main_paciente.dart

# App do Terapeuta
flutter run -t lib/main_terapeuta.dart
```

Para escolher o dispositivo:

```bash
# Listar dispositivos disponíveis
flutter devices

# Rodar em dispositivo específico
flutter run -t lib/main_paciente.dart -d <device-id>
```

---

## 6. Build para produção

```bash
# Android — APK
flutter build apk -t lib/main_paciente.dart --release

# Android — App Bundle (recomendado para Play Store)
flutter build appbundle -t lib/main_paciente.dart --release

# iOS
flutter build ios -t lib/main_paciente.dart --release
```

---

## 7. Atualizar dependências

Se o `pubspec.yaml` for atualizado por outro desenvolvedor (ex: após um `git pull`), rode novamente:

```bash
flutter pub get
```

Para atualizar para as versões mais recentes respeitando as restrições de versão:

```bash
flutter pub upgrade
```

---

## 8. Problemas comuns

### `flutterfire: command not found`
```bash
dart pub global activate flutterfire_cli
export PATH="$PATH":"$HOME/.pub-cache/bin"
```

### `firebase login` com token expirado
```bash
firebase login --reauth
```

### Erro de compilação após `git pull`
Sempre rode `flutter pub get` após atualizar o repositório:
```bash
git pull
flutter pub get
```

### Limpar cache de build
```bash
flutter clean
flutter pub get
```
