mergeInto(LibraryManager.library, {
    DownloadFileToLocal: function (arrayPtr, size, fileNamePtr) {
        // Convert pointers back to JavaScript strings and data types
        var fileName = UTF8ToString(fileNamePtr);
        var bytes = new Uint8Array(size);
        
        // Copy the memory byte-by-byte from Unity's HEAP into the JS array
        for (var i = 0; i < size; i++) {
            bytes[i] = HEAPU8[arrayPtr + i];
        }

        // Create a blob from the binary data
        var blob = new Blob([bytes], { type: "application/octet-stream" });
        
        // Create an invisible anchor link and trigger a click event to force download
        var link = document.createElement('a');
        link.href = window.URL.createObjectURL(blob);
        link.download = fileName;
        
        document.body.appendChild(link);
        link.click();
        
        // Clean up memory
        document.body.removeChild(link);
        window.URL.revokeObjectURL(link.href);
    }
});