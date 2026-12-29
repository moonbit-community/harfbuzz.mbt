<!--
Copyright 2026 International Digital Economy Academy

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
-->

---
description: Subset fonts to a codepoint set (TrueType glyf/loca; CFF1 charstrings/charset; CFF2 outlines).
---

# Subsetting (subset package)

This package provides a minimal subsetting pipeline.
It fully subsets TrueType (glyf/loca) fonts and currently rebuilds these tables:

- `head` (patches indexToLocFormat)
- `maxp` (numGlyphs)
- `hhea` (numberOfHMetrics)
- `hmtx` (per-glyph metrics)
- `vhea` (numberOfVMetrics, if present)
- `vmtx` (per-glyph vertical metrics, if present)
- `loca` (long format)
- `glyf` (glyph data, with composite component remapping)
- `cmap` (format 12 built from input codepoints; format 4 for BMP-only subsets)

Optional tables `name`, `OS/2` (first/last char indices updated),
`gasp`, `cvt `, `fpgm`, `prep`, `VDMX`,
`fvar`, `avar`, `STAT`, `MVAR`, `cvar`, `CPAL`, and `meta` are copied through
unchanged if present.
The `post` table is copied through unchanged for identity subsets; for remapped
subsets format 2.0 is rebuilt and format 3.0 is preserved.
Layout tables that reference glyph IDs (GSUB/GPOS, BASE/JSTF, AAT tables)
are copied through only when the subset preserves all glyphs (identity);
otherwise they are dropped.
gvar/HVAR/VVAR tables are rebuilt for remapped subsets (delta maps subset and
ItemVariationStore bytes copied as-is).
VARC tables are rebuilt for remapped subsets (coverage + records subset with
component glyph IDs remapped; var store/axis indices/condition lists copied
as-is).
`VORG` is rebuilt from the glyph subset when present.
`kern` format 0/2/3 subtables are rebuilt for remapped subsets (formats 2/3 are
expanded to format 0); other formats are dropped.
COLR v0/v1 tables are rebuilt for remapped subsets.
SVG tables are rebuilt for remapped subsets.
sbix tables are rebuilt for remapped subsets.
CBDT/CBLC tables are rebuilt for remapped subsets.
GDEF is rebuilt with glyph/mark class definitions, attach lists, ligature caret
lists, and mark glyph sets.
GSUB lookup types 1/2/3/4/5/6/7/8 (single/multiple/alternate/ligature/contextual/
chaining/extension/reverse chaining substitution) and GPOS lookup types 1/2/3/4/5/6/7/8
(single/pair/cursive/mark-to-*/contextual/chaining) plus extension lookup type 9
(wrapping 1-8) are rebuilt for remapped subsets; other GSUB/GPOS lookups are dropped.

For CFF1 fonts, the subset path rebuilds the `CFF ` table by slicing
CharStrings/charset to the selected glyph set (CFF subrs are copied as-is).
For CFF2 fonts, the subset path rebuilds the `CFF2` table by slicing
CharStrings to the selected glyph set and rebuilding FDSelect/FDArray to match.
The ItemVariationStore bytes are copied through unchanged if present.

**Limitations**

- CFF1 subrs are copied as-is; unused subroutines are not removed.
- CFF2 private subrs and var store bytes are copied as-is; unused subroutines are not removed.
- GPOS subsetting supports format 1 for lookup types 3-8 and anchor formats 1/2 only
  (format 3/device anchors are dropped).
- COLR v1 subsetting remaps base glyph IDs and paint glyph references, but drops
  the clip list and does not prune layer list entries.
- sbix subsetting copies glyph records as-is (including any `dupe` payloads).
- CBDT/CBLC subsetting supports index subtable formats 1 and 3; other formats are skipped.
- gvar/HVAR/VVAR/VARC subsetting keeps ItemVariationStore/axis/condition bytes
  unchanged; VARC drops components whose glyphs are not in the subset.
- Layout tables that reference glyph IDs are not subset yet (except `VORG`,
  COLR v0/v1, GDEF class defs/attach/lig caret/mark sets, GSUB lookup types
  1/2/3/4/5/6/7/8, GPOS lookup types 1-8 plus extension type 9, SVG, and `kern`
  format 0/2/3); they are only preserved when the subset keeps all glyphs.
- `loca` is always written in long format.
- `cmap` is rebuilt only from the supplied codepoints.

## Subset data test coverage

The subset data harness in `src/subset/subset_data_test.mbt` exercises
fixtures from `refs/harfbuzz/test/subset/data`.
Current exclusions:

- Suites skipped in `scripts/gen_subset_smoke_data.mbtx` (`skip_suites`), mostly
  covering layout-heavy or variable-font cases not yet supported by the subset
  data harness.
- Subsets with `*` or `no-unicodes`, and cases with non-default `OPTIONS`.
- `basics.tests` is limited to `Roboto-Regular.abc.ttf` (see `suite_font_allow`).

## Usage

```mbt nocheck
///|
let input = @subset.SubsetInput::from_codepoints([0x41U, 0x42U])

///|
let bytes = match @subset.subset(font, input) {
  Err(err) => fail("subset failed: \{err}")
  Ok(value) => value
}

///|
let subset_font = @font.Font::from_bytes(bytes)
```
