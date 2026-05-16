# App Review Notes

OnePDF is a native iPhone document scanning utility.

- No login is required.
- No subscription or in-app purchase is required.
- No server or test account is required.
- Camera access is required to scan documents.
- Scans are processed on device.
- The generated PDF is shared with `UIActivityViewController`.

Testing flow:

1. Launch OnePDF on an iPhone.
2. Allow camera access.
3. Scan one or more document pages.
4. Review the page thumbnails.
5. Optionally delete a page.
6. Tap Share PDF.

