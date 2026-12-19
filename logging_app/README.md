# Fieldlog

Run `flutter pub get` and `flutter run` on an Android 7+ or iOS 13+ phone. Run `flutter test` for the two SQLite sync tests.

## Try an offline visit

1. Turn on airplane mode and disable Wi-Fi.
2. Tap **Log visit**, enter a shop, choose an outcome and optionally add a note and camera photo. Tap **Save visit**.
3. Confirm the visit shows **Pending**. Close and reopen the app on the same day to check the photo and details.
4. Reconnect and tap the sync icon or wait up to 30 seconds with the app open. The visit should show **Synced**.

## Storage and sync

The SQLite repository stores each visit and compressed photo in one SQLite insert before starting sync. The list uses local calendar dates. The queue includes older pending visits and runs on startup, save, resume, manual refresh and every 30 seconds while active.

StubEndpoint simulates acknowledgement when the device reports a network interface. It does not check internet reachability or create a remote backup. Clearing app data removes visits. For a real backend, replace StubEndpoint.send with an upload that returns only after acknowledgement and supports idempotent retries using a device-scoped visit ID.


Demo video: https://drive.google.com/file/d/1GbsLC1w8nNdqZ6OffgEdN5NbrCmF0cl3/view?usp=sharing