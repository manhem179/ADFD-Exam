# TASC Travel - Flutter Application

A Flutter mobile application for travel destination browsing and booking, built for TASC company.

## Features

✅ **Home Page** - Beautiful landing page with greeting and search functionality
✅ **Popular Destinations** - Horizontally scrollable list of travel destinations
✅ **Category Navigation** - Browse by Hotels, Flights, or All destinations
✅ **Dynamic API Integration** - Fetches destination data from backend API
✅ **Responsive Design** - Optimized for various screen sizes

## Project Structure

```
lib/
├── main.dart              # Application entry point
├── pages/
│   └── home_page.dart    # Home page with destination display
└── services/
    └── place_service.dart # API service for fetching places
```

## Installation & Running

1. **Install dependencies:**
```bash
flutter pub get
```

2. **Run the app:**
```bash
flutter run
```

## API Configuration

The app expects backend API on `http://localhost:8080/api`

**Endpoint:** `GET /api/places`

**Response format:**
```json
[
  {"id": 1, "name": "Ha Noi", "image": "url", "isFavorite": false}
]
```

## Exam Requirements ✅

| Requirement | Status |
|---|---|
| Create API getAIlPlace | ✅ |
| Create home_page | ✅ |
| Call API to load data | ✅ |
| Coding convention | ✅ |

## Key Features

- Scrollable Popular Destinations carousel
- Search bar for destination lookup
- Category tabs (Hotels, Flights, All)
- Favorite button on destination cards
- Loading indicators and error handling
- Material Design 3 UI
