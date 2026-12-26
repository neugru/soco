/// Current synchronization status of local data relative to cloud storage.
enum SyncStatus {
  /// Running locally on device with no signed-in cloud account.
  localOnly,

  /// Signed in, currently offline with local changes queued if any.
  offline,

  /// Actively pushing or pulling records with the cloud backend.
  syncing,

  /// Local database is up to date with the cloud backend.
  synced,

  /// Last synchronization attempt failed and needs attention or retry.
  error,
}
