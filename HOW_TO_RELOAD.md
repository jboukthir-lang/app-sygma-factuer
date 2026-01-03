# 🔄 How to Reload Flutter App

## The app is not showing latest changes?

### Option 1: Hot Restart (Recommended)

In the terminal where `flutter run` is running, press:

```
R
```

(Capital R for full restart)

### Option 2: Hot Reload

Press:

```
r
```

(Small r for quick reload)

### Option 3: Stop and Restart

1. Press `q` to quit
2. Run again:

```bash
flutter run -d chrome
```

### Option 4: Clear and Restart

1. Press `q` to quit
2. Run:

```bash
flutter clean
flutter pub get
flutter run -d chrome
```

## Current Issue

The PDF Euro fix and other changes need a restart to take effect.

**Press 'R' in your terminal now!** ✅
