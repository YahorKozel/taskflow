# TaskFlow

Aplikacja do zarządzania zadaniami napisana w Flutter.

## Wymagania

- Flutter SDK >= 3.2.0
- Dart >= 3.2.0

## Uruchomienie

```bash
# Pobranie zależności
flutter pub get

# Generowanie lokalizacji
flutter gen-l10n

# Generowanie kodu (Hive, Freezed)
dart run build_runner build --delete-conflicting-outputs

# Uruchomienie aplikacji
flutter run
```

## Użyte technologie

### Obowiązkowe (5/5)
- **GoRouter** - nawigacja (push, pop, replace, named routes)
- **Riverpod** - zarządzanie stanem (FutureProvider, StateNotifier)
- **FlexColorScheme** - dark/light mode
- **GoogleFonts** - czcionka Montserrat
- **Formularze** - pola tekstowe, wybór daty, wybór pliku

### Dodatkowe (4/7)
- **Dio + Freezed** - komunikacja z API (zenquotes.io)
- **Hive** - lokalna baza danych obiektowa
- **SharedPreferences** - przechowywanie ustawień
- **i18n/l10n** - obsługa języków (PL/EN)

## Struktura projektu

```
lib/
├── main.dart              # Punkt wejścia
├── app.dart               # Konfiguracja MaterialApp
├── core/
│   ├── l10n/              # Lokalizacja (app_en.arb, app_pl.arb)
│   ├── router/            # Konfiguracja GoRouter
│   └── theme/             # Kolory i motywy
├── data/
│   ├── models/            # Modele (Task, Project, Quote)
│   ├── repositories/      # Repozytoria
│   └── sources/           # Źródła danych (Hive, Dio)
├── features/
│   ├── home/              # Ekran główny
│   ├── tasks/             # Lista i formularz zadań
│   ├── projects/          # Lista i formularz projektów
│   └── settings/          # Ustawienia (motyw, język)
└── shared/
    ├── providers/         # Globalne providery
    └── widgets/           # Komponenty UI
```

## Backend (synchronizacja)

Pliki do wdrożenia API znajdują się w `.VPS/`.

**Adres:** `https://taskflow.arseni-lab.com`


### API

| Endpoint | Opis |
|----------|------|
| `GET /health` | Status serwera |
| `POST /api/sync` | Synchronizacja (wymaga `X-API-Key`) |


Projekt studencki - Programowanie aplikacji mobilnych (Flutter)
