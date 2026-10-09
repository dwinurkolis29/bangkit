.DEFAULT_GOAL := help
FLUTTER ?= fvm flutter
DART ?= dart
device ?=

DEVICE_FLAG := $(if $(device),-d $(device),)

.PHONY: help setup pub-get pub-upgrade run run-release run-a run-i build-apk build-aab build-ios \
        clean fresh analyze format test lint check devices emulators doctor licenses

help: ## Tampilkan bantuan
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}'

setup: pub-get ## Setup proyek (install dependencies)

pub-get: ## Install dependencies
	$(FLUTTER) pub get

pub-upgrade: ## Upgrade dependencies
	$(FLUTTER) pub upgrade

run: ## Run aplikasi (debug; device=<id> untuk memilih)
	$(FLUTTER) run $(DEVICE_FLAG)

run-release: ## Run aplikasi (release)
	$(FLUTTER) run --release $(DEVICE_FLAG)

run-a: ## Run di Android (device=<id>)
	$(FLUTTER) run $(DEVICE_FLAG)

run-i: ## Run di iOS (device=<id>)
	$(FLUTTER) run $(DEVICE_FLAG)

build-apk: ## Build APK release
	$(FLUTTER) build apk --release

build-aab: ## Build App Bundle (Play Store)
	$(FLUTTER) build appbundle --release

build-ios: ## Build iOS (tanpa codesign)
	$(FLUTTER) build ios --no-codesign

clean: ## Bersihkan build
	$(FLUTTER) clean

fresh: clean pub-get ## Clean + pub get

analyze: ## Analisis kode
	$(FLUTTER) analyze

format: ## Format kode
	$(DART) format lib test

test: ## Jalankan semua tes
	$(FLUTTER) test --reporter failures-only

lint: format analyze ## Format + analyze

check: analyze test ## Cek sebelum commit (analyze + test)

devices: ## Daftar device terhubung
	$(FLUTTER) devices

emulators: ## Daftar emulator/simulator
	$(FLUTTER) emulators

doctor: ## Cek lingkungan pengembangan
	$(FLUTTER) doctor

licenses: ## Terima lisensi Android SDK (interaktif)
	$(FLUTTER) doctor --android-licenses
