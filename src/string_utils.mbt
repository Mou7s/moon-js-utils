///|
/// String helpers in lodash style. Lengths are always counted in Unicode
/// scalar values (via `String::to_array`), never bytes or UTF-16 code
/// units, so multi-byte characters behave as a user would expect.

// ---------------------------------------------------------------------------
// Truncate / capitalize
// ---------------------------------------------------------------------------

///|
/// Truncate `s` to at most `length` characters (counted as Unicode scalar
/// values via `String::to_array`), appending `omission` when truncation
/// happens (lodash `_.truncate`).
///
/// If `length` is shorter than the omission marker itself, the marker is
/// simply clipped to `length` characters so the result never exceeds the
/// requested length. A negative `length` behaves like 0.
pub fn truncate(
  s : String,
  length : Int32,
  omission~ : String = "…",
) -> String {
  if length <= 0 {
    return ""
  }
  let chars = s.to_array()
  if chars.length() <= length {
    return s
  }
  let omit_chars = omission.to_array()
  let keep = length - omit_chars.length()
  if keep <= 0 {
    // Not enough room even for the marker: clip the marker itself.
    let clipped : Array[Char] = []
    let mut i = 0
    while i < length && i < omit_chars.length() {
      clipped.push(omit_chars[i])
      i = i + 1
    }
    return String::from_array(clipped)
  }
  let head : Array[Char] = []
  let mut i = 0
  while i < keep {
    head.push(chars[i])
    i = i + 1
  }
  let mut k = 0
  while k < omit_chars.length() {
    head.push(omit_chars[k])
    k = k + 1
  }
  String::from_array(head)
}

///|
/// Capitalize the first character of `s` and lowercase the rest
/// (lodash `_.capitalize`). The empty string stays empty.
///
/// `Char` has no case-conversion method in core, so this lowercases the
/// whole string with `String::to_lower` first, then uppercases the first
/// character when it is an ASCII lowercase letter.
pub fn capitalize(s : String) -> String {
  let lowered = s.to_lower()
  let chars = lowered.to_array()
  if chars.length() == 0 {
    return ""
  }
  let first = chars[0]
  let first_upper : Char = if first.is_ascii() && first.is_ascii_lowercase() {
    // ASCII uppercase = lowercase - 32. Codes are exact for a-z/A-Z.
    let code : Int32 = first.to_int()
    (code - 32).unsafe_to_char()
  } else {
    first
  }
  let out : Array[Char] = [first_upper]
  let mut i = 1
  while i < chars.length() {
    out.push(chars[i])
    i = i + 1
  }
  String::from_array(out)
}

// ---------------------------------------------------------------------------
// HTML escaping
// ---------------------------------------------------------------------------

///|
/// Escape the five HTML-special characters (`& < > " '`) the way lodash
/// `_.escape` does. This is the correct escaping for interpolating text
/// into HTML content and double-quoted attributes.
pub fn escape_html(s : String) -> String {
  let chars = s.to_array()
  let out : Array[Char] = []
  for c in chars {
    match c {
      '&' =>
        for ec in "&amp;".to_array() {
          out.push(ec)
        }
      '<' =>
        for ec in "&lt;".to_array() {
          out.push(ec)
        }
      '>' =>
        for ec in "&gt;".to_array() {
          out.push(ec)
        }
      '"' =>
        for ec in "&quot;".to_array() {
          out.push(ec)
        }
      '\'' =>
        for ec in "&#39;".to_array() {
          out.push(ec)
        }
      _ => out.push(c)
    }
  }
  String::from_array(out)
}

///|
/// Inverse of `escape_html` for the entities produced above, plus the
/// `&apos;` spelling. Unknown or malformed entities are left untouched.
pub fn unescape_html(s : String) -> String {
  // Single left-to-right scan. Using String::replace would re-introduce
  // double-unescaping ("&amp;lt;" -> "<" on second pass), so we decode
  // each entity exactly once.
  let chars = s.to_array()
  let n = chars.length()
  let out : Array[Char] = []
  let mut i = 0
  while i < n {
    if chars[i] == '&' {
      // Try to read "&...;" starting here.
      let mut j = i + 1
      while j < n && chars[j] != ';' && j - i <= 10 {
        j = j + 1
      }
      if j < n && chars[j] == ';' {
        let entity : Array[Char] = []
        let mut k = i + 1
        while k < j {
          entity.push(chars[k])
          k = k + 1
        }
        let name = String::from_array(entity)
        let decoded : Char? = match name {
          "amp" => Some('&')
          "lt" => Some('<')
          "gt" => Some('>')
          "quot" => Some('"')
          "apos" => Some('\'')
          "#39" => Some('\'')
          _ => None
        }
        match decoded {
          Some(c) => {
            out.push(c)
            i = j + 1
          }
          None => {
            out.push(chars[i])
            i = i + 1
          }
        }
      } else {
        out.push(chars[i])
        i = i + 1
      }
    } else {
      out.push(chars[i])
      i = i + 1
    }
  }
  String::from_array(out)
}
