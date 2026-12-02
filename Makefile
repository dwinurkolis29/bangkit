# =============================================================================
# Makefile untuk Flutter - Bangkit
# =============================================================================
# Hanya fungsi yang sering dipakai (Windows & Unix Compatible).
# Platform proyek: Android lebih dulu, iOS menyusul. Tanpa server sendiri:
# backend hanya Firebase (Auth + Firestore) yang opsional, lihat docs/firebase-setup.md.
# =============================================================================

# OS Detection
ifeq '$(findstring ;,$(PATH))' ';'
    detected_OS := Windows
else
    detected_OS := $(shell uname 2>/dev/null || echo Unknown)
    detected_OS := $(patsubst CYGWIN%,Cygwin,$(detected_OS))
    detected_OS := $(patsubst MSYS%,MSYS,$(detected_OS))
    detected_OS := $(patsubst MINGW%,MSYS,$(detected_OS))
endif

# Gradle & OS specifics
ifeq ($(detected_OS),Windows)
  gradle := gradlew.bat
  open_cmd := explorer
  null_dev := nul
else
  gradle := ./gradlew
  null_dev := /dev/null
  ifeq ($(detected_OS),Darwin)
    open_cmd := open
  else
    open_cmd := xdg-open
  endif
endif

# Flutter & Dart Command Detection (pakai FVM jika tersedia)
ifeq ($(detected_OS),Windows)
  FVM := $(shell where fvm >nul 2>nul && echo fvm)
else
  FVM := $(shell which fvm >/dev/null 2>&1 && echo fvm)
endif
FLUTTER ?= $(if $(FVM),fvm flutter,flutter)
DART ?= $(if $(FVM),fvm dart,dart)

# Dynamic Android & iOS Device ID Query.
# Memakai `=` (lazy) agar adb / flutter devices hanya dipanggil oleh target
# yang membutuhkannya, bukan di setiap pemanggilan make.
ifeq ($(detected_OS),Windows)
  ANDROID_DEVICE = $(shell powershell -Command "(adb devices | Select-String -Pattern '\bdevice\b') | ForEach-Object { ($_.Line -split '\s+')[0] } | Select-Object -First 1" 2>nul)
else
  ANDROID_DEVICE = $(shell adb devices 2>/dev/null | grep -v "List" | grep "device$$" | head -n 1 | awk '{print $$1}')
  ifeq ($(detected_OS),Darwin)
    IOS_DEVICE = $(shell $(FLUTTER) devices 2>/dev/null | grep -i "• ios" | head -n 1 | awk -F'•' '{print $$2}' | tr -d ' ')
  endif
endif

PYTHON ?= python3

# Perintah adb yang menuju satu perangkat: device=<id> atau perangkat Android pertama.
ADB ?= adb
ADB_DEVICE = $(if $(device),$(device),$(ANDROID_DEVICE))
ADB_CMD = $(ADB) $(if $(ADB_DEVICE),-s $(ADB_DEVICE))
APK_DEBUG := build/app/outputs/flutter-apk/app-debug.apk

# Application Info Variables
name := Bangkit
org := nurkolis
identifier := id.nurkolis.bangkit

# Proyek Firebase (docs/firebase-setup.md) dan lokasi kunci debug Android
FIREBASE_PROJECT ?= bangkit-5db4f
DEBUG_KEYSTORE ?= $(HOME)/.android/debug.keystore

null :=
space := $(null) $(null)
filename ?= $(subst $(space),,$(name))

# Additional for KeyStore
jks_locale := Jakarta
jks_state := DKI Jakarta
jks_country := ID

# Generated password fallback if openssl is not present
ifeq (jks, $(firstword $(MAKECMDGOALS)))
  pass := $(shell openssl rand -hex 6 2>$(null_dev) || date +%s)
endif

.PHONY: help setup pub-get pub-upgrade \
        run run-release run-a run-i run-ar run-ir build-apk build-apk-debug build-aab build-ios \
        install uninstall clear-data logs shot sha icons firebase-rules firebase-login \
        clean fresh rebuild analyze format test test-one test-coverage lint check devices \
        emulators emu doctor licenses stop-daemon clean-android ip jks \
        create-properties keystore-gradle-kts open z

# =============================================================================
# Help
# =============================================================================
help: ## Tampilkan bantuan
	@echo ============================================================
	@echo           Makefile Flutter - $(name)
	@echo ============================================================
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage: make \033[36m<target>\033[0m\n\n"} /^[a-zA-Z_-]+:.*?##/ { printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

# =============================================================================
##@ Setup & Dependencies
# =============================================================================
setup: pub-get ## Setup proyek (install dependencies)
	@echo '[SUCCESS] Setup selesai!'

pub-get: ## Install dependencies
	@echo '[INFO] Installing dependencies...'
	@$(FLUTTER) pub get
	@echo '[SUCCESS] Dependencies installed!'

pub-upgrade: ## Upgrade dependencies
	@echo '[INFO] Upgrading dependencies...'
	@$(FLUTTER) pub upgrade
	@echo '[SUCCESS] Dependencies upgraded!'

# =============================================================================
##@ Run Aplikasi
# =============================================================================
run: ## Run aplikasi (debug; pilih device jika lebih dari satu)
	@$(FLUTTER) run

run-release: ## Run aplikasi (release)
	@$(FLUTTER) run --release

run-a: ## Run di Android (device=<id> untuk memilih)
	@$(FLUTTER) run -d $(if $(device),$(device),$(if $(ANDROID_DEVICE),$(ANDROID_DEVICE),android))

run-i: ## Run di iOS (device=<id> untuk memilih)
	@$(FLUTTER) run -d $(if $(device),$(device),$(if $(IOS_DEVICE),$(IOS_DEVICE),ios))

run-ar: ## Run di Android (release)
	@$(FLUTTER) run -d $(if $(device),$(device),$(if $(ANDROID_DEVICE),$(ANDROID_DEVICE),android)) --release

run-ir: ## Run di iOS (release)
	@$(FLUTTER) run -d $(if $(device),$(device),$(if $(IOS_DEVICE),$(IOS_DEVICE),ios)) --release

# =============================================================================
##@ Build Aplikasi
# =============================================================================
build-apk: ## Build APK Release
	@echo '[BUILD] Building APK Release...'
	@$(FLUTTER) build apk --release
	@echo '[SUCCESS] APK berhasil dibuat!'
	@echo 'Location: build/app/outputs/flutter-apk/app-release.apk'

build-aab: ## Build App Bundle (Play Store)
	@echo '[BUILD] Building App Bundle...'
	@$(FLUTTER) build appbundle --release
	@echo '[SUCCESS] App Bundle berhasil dibuat!'
	@echo 'Location: build/app/outputs/bundle/release/app-release.aab'

build-apk-debug: ## Build APK debug
	@$(FLUTTER) build apk --debug
	@echo 'Location: $(APK_DEBUG)'

build-ios: ## Build iOS
	@echo '[BUILD] Building iOS...'
	@$(FLUTTER) build ios --release
	@echo '[SUCCESS] iOS build berhasil!'

# =============================================================================
##@ Clean & Maintenance
# =============================================================================
clean: ## Clean build files
	@echo '[CLEAN] Cleaning...'
	@$(FLUTTER) clean
	@echo '[SUCCESS] Clean selesai!'

fresh: clean pub-get ## Fresh install (clean + pub get)
	@echo '[SUCCESS] Fresh install selesai!'

rebuild: clean pub-get build-apk ## Rebuild APK (clean + pub get + build)

# =============================================================================
##@ Code Quality
# =============================================================================
analyze: ## Analisis kode
	@echo '[ANALYZE] Analyzing code...'
	@$(FLUTTER) analyze
	@echo '[SUCCESS] Analysis selesai!'

format: ## Format kode
	@echo '[FORMAT] Formatting code...'
	@$(DART) format lib/ test/
	@echo '[SUCCESS] Formatting selesai!'

test: ## Jalankan semua tes (unit, controller, widget, ikon)
	@echo '[TEST] Running tests...'
	@$(FLUTTER) test --reporter failures-only
	@echo '[SUCCESS] Tests completed!'

test-one: ## Jalankan satu berkas/folder tes (file=test/core/progress, only="bagian nama tes")
	@$(FLUTTER) test $(if $(file),$(file),$(error Isi file, mis. make test-one file=test/core/progress)) $(if $(only),--plain-name "$(only)") --reporter expanded

test-coverage: ## Jalankan tests dengan coverage report
	@echo '[TEST] Running tests with coverage...'
	@$(FLUTTER) test --coverage
	@echo '[SUCCESS] Coverage report generated in coverage/lcov.info'

lint: format analyze ## Lint (format + analyze)

check: analyze test ## Cek sebelum commit (analyze + test)

# =============================================================================
##@ Perangkat Android (adb; device=<id> untuk memilih)
# =============================================================================
install: build-apk-debug ## Build debug lalu pasang ke HP (data aplikasi tetap)
	@$(ADB_CMD) install -r $(APK_DEBUG)

uninstall: ## Hapus aplikasi dari HP (juga menghapus datanya)
	@$(ADB_CMD) uninstall $(identifier)

clear-data: ## Kosongkan data aplikasi di HP (kemajuan, nama, sesi masuk), aplikasi tetap terpasang
	@$(ADB_CMD) shell pm clear $(identifier)

logs: ## Tampilkan log aplikasi dari HP (Ctrl+C untuk berhenti)
	@$(ADB_CMD) logcat -v time flutter:I *:S

shot: ## Ambil tangkapan layar HP ke screenshot.png
	@$(ADB_CMD) exec-out screencap -p > screenshot.png
	@echo '[SUCCESS] screenshot.png'

# =============================================================================
##@ Firebase & Merek
# =============================================================================
sha: ## Tampilkan SHA-1 dan SHA-256 kunci debug (daftarkan di Firebase untuk login Google)
	@keytool -list -v -alias androiddebugkey -keystore $(DEBUG_KEYSTORE) -storepass android -keypass android | grep -E "SHA1|SHA256"

firebase-login: ## Login firebase CLI (sekali)
	@firebase login

firebase-rules: ## Pasang firebase/firestore.rules ke proyek Firebase (FIREBASE_PROJECT=...)
	@cd firebase && firebase deploy --only firestore:rules --project $(FIREBASE_PROJECT)

icons: ## Buat ulang semua ikon dari assets/bangkit.svg (butuh Pillow; PYTHON=<python> bila perlu)
	@$(PYTHON) -c "import PIL" 2>$(null_dev) || { echo '[ERROR] Pillow belum ada untuk "$(PYTHON)". Pasang: $(PYTHON) -m pip install pillow  (atau make icons PYTHON=/path/ke/python3)'; exit 1; }
	@$(PYTHON) tool/icons/generate_icons.py

# =============================================================================
##@ Utility
# =============================================================================
devices: ## List connected devices
	@$(FLUTTER) devices

emulators: ## List emulator / simulator yang tersedia
	@$(FLUTTER) emulators

emu: ## Launch emulator (id=<emulator id>, lihat `make emulators`)
	@$(FLUTTER) emulators --launch $(if $(id),$(id),$(error Isi id, mis. make emu id=Medium_Phone_API_36))

doctor: ## Check development environment variables
	@echo ============================================================
	@echo           Environment and Config Diagnostics
	@echo ============================================================
	@echo OS              : $(detected_OS)
	@echo App Name        : $(name)
	@echo Package Name    : $(identifier)
	@echo Filename        : $(filename)
	@echo Organization    : $(org)
	@echo Firebase Project: $(FIREBASE_PROJECT)
	@echo ADB Device      : $(if $(ADB_DEVICE),$(ADB_DEVICE),tidak ada)
	@echo Flutter Command : $(FLUTTER)
	@echo Gradle Command  : $(gradle)
	@echo Open Command    : $(open_cmd)
	@echo ============================================================
	@$(FLUTTER) doctor

licenses: ## Terima lisensi Android SDK (interaktif)
	@$(FLUTTER) doctor --android-licenses

stop-daemon: ## Stop Gradle daemon to free memory
	@echo '[GRADLE] Stopping Gradle daemon...'
	@cd android && $(gradle) --stop
	@echo '[SUCCESS] Gradle daemon stopped.'

clean-android: ## Clean Android gradle build
	@echo '[CLEAN] Cleaning Android Gradle...'
	@cd android && $(gradle) clean
	@echo '[SUCCESS] Android Gradle clean completed.'

ip: ## Get current local IP address
	@echo '[INFO] Local IP Addresses:'
ifeq ($(detected_OS),Windows)
	@ipconfig | findstr /i "ipv4"
else
	@ifconfig | grep "inet " | grep -Fv 127.0.0.1 | awk '{print $$2}'
endif

open: ## Open Android build outputs folder
	@echo '[INFO] Opening build output directory...'
	@$(open_cmd) build/app/outputs/flutter-apk/

z: ## Zip project (backup/archive)
	@echo '[ARCHIVE] Archiving project to ../Archive-$(filename).zip...'
	@tar --exclude=".git" --exclude=".dart_tool" --exclude="build" --exclude=".gradle" --exclude=".idea" --exclude="*.iml" -caf ../Archive-$(filename).zip .
	@echo '[SUCCESS] Archive created: ../Archive-$(filename).zip'

# Rilis Android: `make jks` membuat keystore dan android/app/keystore.gradle.kts, yang sudah
# di-apply (bila android/key.properties ada) di akhir android/app/build.gradle.kts. Daftarkan
# SHA-1/SHA-256 kunci rilis di Firebase (docs/firebase-setup.md). Simpan keystore dan password
# di tempat aman: kehilangan kunci rilis berarti tidak bisa memperbarui aplikasi di Play Store.
#
# Catatan keystore: file properti ditulis ke android/key.properties — nama
# yang sudah di-ignore oleh android/.gitignore bawaan Flutter, agar password
# tidak ikut ter-commit.
jks: ## Generate Android JKS keystore & properties
	@echo '[KEYSTORE] Generating keystore...'
	@keytool -genkeypair -v -keystore android/app/$(filename).jks -alias $(filename) -keyalg RSA -keysize 2048 -validity 10000 -storepass $(pass) -keypass $(pass) -dname "CN=$(name), OU=Development, O=$(org), L=$(jks_locale), ST=$(jks_state), C=$(jks_country)"
	@echo ----------------------------------------
	@echo '[SUCCESS] Keystore successfully generated: android/app/$(filename).jks'
	@echo Password: $(pass)
	@$(MAKE) --no-print-directory create-properties pass=$(pass)
	@$(MAKE) --no-print-directory keystore-gradle-kts

create-properties:
	@echo storeFile=$(filename).jks > android/key.properties
	@echo keyAlias=$(filename) >> android/key.properties
	@echo storePassword=$(pass) >> android/key.properties
	@echo keyPassword=$(pass) >> android/key.properties
	@echo [SUCCESS] Created android/key.properties

keystore-gradle-kts:
	@printf '%s\n' \
	  '// Dibuat `make jks`; dipakai lewat apply(from = "keystore.gradle.kts") di build.gradle.kts.' \
	  'import com.android.build.gradle.internal.dsl.BaseAppModuleExtension' \
	  '' \
	  'val keystorePropertiesFile = rootProject.file("key.properties")' \
	  'val keystoreProperties = java.util.Properties()' \
	  'if (keystorePropertiesFile.exists()) {' \
	  '    keystoreProperties.load(java.io.FileInputStream(keystorePropertiesFile))' \
	  '}' \
	  'configure<BaseAppModuleExtension> {' \
	  '    signingConfigs {' \
	  '        create("releaseConfig") {' \
	  '            keyAlias = keystoreProperties["keyAlias"] as? String' \
	  '            keyPassword = keystoreProperties["keyPassword"] as? String' \
	  '            storeFile = keystoreProperties["storeFile"]?.let { file(it) }' \
	  '            storePassword = keystoreProperties["storePassword"] as? String' \
	  '        }' \
	  '    }' \
	  '    buildTypes {' \
	  '        getByName("release") {' \
	  '            signingConfig = signingConfigs.getByName("releaseConfig")' \
	  '        }' \
	  '    }' \
	  '}' > android/app/keystore.gradle.kts
	@echo [SUCCESS] Created android/app/keystore.gradle.kts

# =============================================================================
# Default target
# =============================================================================
.DEFAULT_GOAL := help
