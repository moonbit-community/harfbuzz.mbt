// Copyright 2026 International Digital Economy Academy
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

///|
/// COLRv0 layer record.
#derive(Eq, Debug, ToJson)
pub struct ColrLayer {
  glyph_id : Int32
  color_index : Int32
}

///|
/// COLRv0 base glyph record.
#derive(Eq, Debug, ToJson)
pub struct ColrBaseGlyph {
  glyph_id : Int32
  first_layer_index : Int32
  num_layers : Int32
}

///|
/// COLRv1 base glyph -> paint record.
#derive(Eq, Debug, ToJson)
pub struct BaseGlyphPaintRecord {
  glyph_id : Int32
  paint_offset : Int32
}

///|
/// Clip box data (format 1 or 2).
#derive(Eq, Debug, ToJson)
pub struct ClipBox {
  format : Int32
  x_min : Int32
  y_min : Int32
  x_max : Int32
  y_max : Int32
  var_idx_base : @paint.VarIdx?
}

///|
/// Clip record for a glyph range.
#derive(Eq, Debug, ToJson)
pub struct ClipRecord {
  start_glyph_id : Int32
  end_glyph_id : Int32
  clip_box : ClipBox
}

///|
/// Clip list (format 1) for COLRv1.
#derive(Eq, Debug, ToJson)
pub struct ClipList {
  format : Int32
  records : Array[ClipRecord]
}

///|
/// Clip extents for a glyph (y-bearing is y_max).
#derive(Eq, Debug, ToJson)
pub struct ClipExtents {
  x_bearing : Int32
  y_bearing : Int32
  width : Int32
  height : Int32
}
