# Ράδιο Ζυγός για iPhone

Απαιτεί iOS 16 ή νεότερο. Το IPA στο GitHub δεν έχει υπογραφή. Για δοκιμή σε δικό σας iPhone χρησιμοποιήστε το Xcode σε Mac.

## Προετοιμασία

Με εγκατεστημένα Xcode και Homebrew εκτελέστε τις παρακάτω εντολές στο Terminal.

```sh
git clone --branch ios --single-branch https://github.com/vpapaion/RadioZygos.git
cd RadioZygos/ios
brew install xcodegen
xcodegen generate
open RadioZygos.xcodeproj
```

1. Στο Xcode προσθέστε τον λογαριασμό Apple στις ρυθμίσεις.
2. Επιλέξτε το target RadioZygos και ανοίξτε το Signing & Capabilities. Επιλέξτε Automatically manage signing και τη δική σας ομάδα. Αν ζητηθεί, ορίστε μοναδικό Bundle Identifier.
3. Συνδέστε το iPhone, επιλέξτε το ως συσκευή εκτέλεσης και πατήστε Run. Ακολουθήστε τις οδηγίες του Xcode για τη συσκευή.
4. Δοκιμάστε την αναπαραγωγή με Wi-Fi και δεδομένα, το κλείδωμα οθόνης, την παύση και την επανεκκίνηση της ζωντανής ροής.

Για διανομή μέσω TestFlight χρειάζονται λογαριασμός Apple Developer Program, εικονίδιο εφαρμογής, υπογεγραμμένο archive και ρύθμιση της εφαρμογής στο App Store Connect.
