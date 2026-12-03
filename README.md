# NU-Q Admissions merchandise

A view-only dashboard of the Admissions Office merchandise in the Pantry and the Main storage room.

- `index.html` is the whole app. On GitHub Pages it reads `data.json` and runs view-only.
- `data.json` is the stock snapshot. Replace it to update the numbers; the page shows when it was taken.
- `photos/` holds the product photos, `vendor/` holds three.js and SheetJS.

Every push to `main` republishes the site through `.github/workflows/pages.yml`.
