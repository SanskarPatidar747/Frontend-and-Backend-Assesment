# Notes App - Flutter Frontend

A beautiful, responsive Flutter application for creating, managing, and syncing notes with offline support.

## Features

- 📝 Create, edit, and delete notes
- 🎨 Color-coded notes with 8 different colors
- 🖼️ Image attachment support
- 🔍 Full-text search functionality
- 🏷️ Filter notes by color tags
- 📱 Fully responsive design (mobile & tablet)
- ⚡ Offline-first architecture with Hive
- 🔄 Real-time sync with Spring Boot backend
- 👤 User authentication (signup/login/logout)
- ✨ Smooth animations and transitions

## Quick Start

### Prerequisites
- Flutter SDK 3.0 or higher
- Dart SDK (included with Flutter)
- Android Studio / Xcode / VS Code

### Installation

1. Clone the repository
```bash
cd notes-app-frontend
```

2. Install dependencies
```bash
flutter pub get
```

3. Configure Backend URL
   - For Android Emulator: Uses `10.0.2.2:8080` (default)
   - For Physical Device: Update `lib/constants/api_constants.dart` with your machine's IP
   ```dart
   static const String baseUrl = 'http://YOUR_IP:8080/api';
   ```

4. Run the app
```bash
flutter run
```

## Project Structure

```
lib/
├── api/                    # API client classes
│   ├── auth_api_client.dart
│   └── note_api_client.dart
├── constants/              # App constants
│   └── api_constants.dart
├── models/                 # Data models
│   ├── note.dart
│   └── user.dart
├── providers/              # State management
│   ├── auth_provider.dart
│   └── note_provider.dart
├── services/               # Business logic services
│   └── offline_storage_service.dart
├── screens/                # UI screens
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── signup_screen.dart
│   └── notes/
│       ├── home_screen.dart
│       └── add_note_screen.dart
├── theme/                  # App theming
│   └── app_theme.dart
└── main.dart              # App entry point

test/
├── models/                # Unit tests
│   └── note_test.dart
└── screens/               # Widget tests
    └── login_screen_test.dart
```

## State Management

The app uses **Provider** package with **ChangeNotifier**:

### AuthProvider
- Manages user authentication state
- Handles login, signup, and logout
- Persists user data locally

### NoteProvider
- Manages notes list and operations
- Handles create, read, update, delete operations
- Manages search and filter state
- Falls back to offline data when network unavailable

### OfflineStorageService
- Singleton service for Hive database operations
- Persists user and notes data locally
- Enables offline functionality

## Screens

### Authentication Screens
1. **Login Screen**
   - Email and password fields
   - Navigation to signup
   - Error handling and feedback

2. **Signup Screen**
   - Full name, email, and password fields
   - Input validation
   - User creation with backend

### Notes Screens
3. **Home Screen**
   - Grid view of all notes
   - Search bar with real-time search
   - Color tag filters with chips
   - Floating action button to create notes
   - Logout button in app bar
   - Responsive layout (2 columns on mobile, 3 on tablet)

4. **Add/Edit Note Screen**
   - Title and description input
   - Color tag selection with preview
   - Image picker for attachments
   - Create new or update existing note
   - Delete button for existing notes
   - Responsive padding and layout

## Color Tags

Eight vibrant colors to organize your notes:

```dart
- Yellow     (FFB300)
- Blue       (2196F3)
- Green      (4CAF50)
- Red        (F44336)
- Purple     (9C27B0)
- Orange     (FF9800)
- Pink       (E91E63)
- Cyan       (00BCD4)
```

## API Integration

### Authentication Endpoints
```
POST /api/auth/signup    - Create new user
POST /api/auth/login     - User login
POST /api/auth/logout    - User logout
```

### Notes Endpoints
```
GET    /api/notes/{userId}                    - Get all notes
POST   /api/notes/create/{userId}             - Create note
GET    /api/notes/{userId}/note/{noteId}      - Get specific note
PUT    /api/notes/update/{userId}/{noteId}    - Update note
DELETE /api/notes/delete/{userId}/{noteId}    - Delete note
GET    /api/notes/search/{userId}?query=...   - Search notes
GET    /api/notes/filter/{userId}/{colorTag}  - Filter by color
```

## Testing

### Unit Tests
Test Note model serialization and deserialization:
```bash
flutter test test/models/note_test.dart
```

### Widget Tests
Test Login screen UI components and functionality:
```bash
flutter test test/screens/login_screen_test.dart
```

### Run All Tests
```bash
flutter test
```

## Key Dependencies

```yaml
http: ^1.1.0              # HTTP client for API calls
hive: ^2.2.3              # NoSQL database for offline storage
hive_flutter: ^1.1.0      # Flutter integration for Hive
image_picker: ^0.8.7+5    # Image selection from gallery
intl: ^0.18.1             # Internationalization
provider: ^6.0.0          # State management
```

## Offline Support

The app includes robust offline support:

1. **Automatic Caching**
   - Notes are cached locally after fetching
   - User data is persisted locally

2. **Offline Fallback**
   - When API calls fail, data is loaded from local storage
   - User can still view and interact with notes offline

3. **Automatic Sync**
   - When connection is restored, changes are synced
   - Seamless transition between offline and online modes

## Responsive Design

### Mobile Layout
- Single column (2-column grid)
- Optimized padding and spacing
- Touch-friendly buttons

### Tablet Layout
- Multi-column (3-column grid)
- Larger padding for comfortable viewing
- Optimized for landscape orientation

## Error Handling

The app includes comprehensive error handling:
- Network error fallback to offline data
- User-friendly error messages
- Loading states for all async operations
- Input validation on all forms

## Performance Optimizations

- Lazy loading with GridView.builder
- Image compression in Base64 encoding
- Efficient local storage queries
- Debounced search with TextEditingController

## UI/UX Features

- **Material Design 3** components and theming
- **Smooth Animations**
  - Page transitions with MaterialPageRoute
  - AnimatedContainer for note card selection
  - Animated color filter chips
  
- **Visual Feedback**
  - Loading spinners during async operations
  - SnackBar notifications for user actions
  - Alert dialogs for confirmations

- **Accessibility**
  - Semantic labels on icons
  - High contrast colors
  - Large touch targets

## Troubleshooting

### Build Issues
```bash
flutter clean
flutter pub get
flutter pub upgrade
```

### Connection Issues
- Android Emulator: Ensure backend runs on `10.0.2.2:8080`
- Physical Device: Update IP in `api_constants.dart`
- Check backend is running: `curl http://YOUR_IP:8080/api`

### Database Issues
```bash
flutter clean
# Reinstall and run
flutter pub get
flutter run
```

## Future Enhancements

- [ ] Dark mode
- [ ] Note categories/folders
- [ ] Collaborative editing
- [ ] Voice notes
- [ ] Rich text editor
- [ ] Share via email
- [ ] Export to PDF
- [ ] Backup & restore
- [ ] Multiple images per note
- [ ] Reminders/notifications

## Performance Tips

- Use release build for testing: `flutter run --release`
- Monitor performance with DevTools: `flutter pub global run devtools`
- Profile your app: `flutter run --profile`

## Contributing

Contributions are welcome! Please feel free to submit pull requests.

## License

This project is open source and available under the MIT License.

---

**Built with ❤️ using Flutter**
