import '../l10n/app_localizations.dart';
import '../services/api_service.dart';

/// Turns an error into a plain message in the app's language.
String errorMessage(Object error, AppLocalizations t) {
  if (error is ApiException) {
    switch (error.statusCode) {
      case 0:
        return t.errorNoConnection;
      case 401:
        return t.errorSessionExpired;
      case 409:
        return t.errorEmailTaken;
      case 413:
        return t.errorPhotoTooLarge;
      case 422:
        return t.errorPhotoNotRead;
      case 423:
        return t.errorLocked;
      case 503:
        return t.errorAiBusy;
    }
  }
  return t.errorGeneric;
}
