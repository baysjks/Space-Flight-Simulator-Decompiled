mergeInto(LibraryManager.library, {
    SyncIndexedDB: function () {
        if (typeof FS !== 'undefined' && FS.syncfs) {
            FS.syncfs(false, function (err) {
                if (err) {
                    console.error("IndexedDBSync Error: ", err);
                }
            });
        }
    }
});