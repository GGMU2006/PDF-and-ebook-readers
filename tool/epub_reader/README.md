# EPUB runtime build notes

The reader uses modules copied from
[johnfactotum/foliate-js](https://github.com/johnfactotum/foliate-js) at commit
`78914ae` (license: MIT, see `vendor/LICENSE`).

Copied modules: `view.js`, `epub.js`, `epubcfi.js`, `overlayer.js`,
`paginator.js`, `progress.js`, `text-walker.js`, `fixed-layout.js` and
`vendor/zip.js`. `main.js` adds the small app bridge (CSP-safe local loading,
TOC/relocate messages, font/theme settings, byte transfer, WebView 114
polyfills for `Object.groupBy` and `Map.groupBy`). It also repairs EPUBs whose
regenerated OPF omits manifest entries for images/CSS/fonts by adding the
missing ZIP resources to `book.resources.manifest` before the first section
loads (real-book fix in 0.9.1+12).

M7 adds text selections and CFI-anchored annotations: `selectionchange` is
debounced and converted to a CFI range + quote context, highlights are drawn
with `Overlayer.highlight`, and `create-overlay` re-attaches saved annotations
for each section. Flutter calls `addAnnotation`, `updateAnnotation`,
`removeAnnotation`, `clearSelection`, and `goToCfi` through the same bridge.
The benign Chromium `ResizeObserver loop …` global error is ignored so an
overlay draw does not show the reading-error banner.

M8 adds the fixed-layout PDF export state machine: `beginPdfExport(scope)`
remembers the original CFI and jumps to the start of the current section or the
first linear section; after each page Dart captures, `advancePdfExport()` turns
one page and posts `pdfExportPage` or `pdfExportDone`; `finishPdfExport()`
restores the saved CFI and posts `pdfExportRestored`. The page text/flow is
never reflowed into a separate print document — the JPEG is taken from the
actual WebView current page. Do not change this protocol without updating the
`EpubReaderView` message handlers and re-running the real-device export check.

Build the committed bundle with esbuild:

```powershell
esbuild tool/epub_reader/main.js --bundle --format=iife --target=es2020 --minify `
  --outfile=packages/reader_epub/assets/epub_reader/reader_bundle.js `
  --external:./comic-book.js --external:./fb2.js --external:./pdf.js `
  --external:./mobi.js --external:./vendor/fflate.js --external:./search.js `
  --external:./tts.js
```

Only the EPUB path is bundled; other format branches remain dynamic imports and
are not used by `reader_epub`. The HTML uses
`packages/reader_epub/assets/epub_reader/index.html` and a restrictive CSP
(`script-src 'self'`, `frame-src blob: data:`), and the app adds no INTERNET
permission.
