///|
fn digits(value : Int32, width : Int32) -> String {
  let str = value.to_string()
  let mut pad = ""
  for _ in str.length()..<width {
    pad = pad + "0"
  }
  pad + str
}

///|
fn stamp(frame : Int32, fps : Int32) -> String {
  let s = frame / fps
  let ms = (frame % fps * 1000 + fps / 2) / fps
  digits(s / 3600, 2) +
  ":" +
  digits(s / 60 % 60, 2) +
  ":" +
  digits(s % 60, 2) +
  "." +
  digits(ms, 3)
}

///|
/// Plain captions only. Round absolute frame times to the nearest ms.
pub fn captions(
  seconds : Array[Int32],
  labels : Array[String],
  fps : Int32,
  overlap : Array[Int32],
) -> String? {
  guard frame_windows(seconds, fps, overlap) is Some(ranges) else {
    return None
  }
  if labels.length() != ranges.length() {
    return None
  }
  let buf = StringBuilder()
  buf.write_string("WEBVTT\n\n")
  for i, label in labels {
    if label.length() == 0 || label.length() > 256 {
      return None
    }
    let (start, end) = ranges[i]
    buf.write_string(stamp(start, fps) + " --> " + stamp(end, fps) + "\n")
    for c in label {
      match c {
        '\n' | '\r' | '\u0000' => return None
        '<' => buf.write_string("&lt;")
        '>' => buf.write_string("&gt;")
        '&' => buf.write_string("&amp;")
        _ => buf.write_char(c)
      }
    }
    buf.write_string("\n\n")
  }
  Some(buf.to_string())
}

///|
test "escape and overlap" {
  assert_true(
    captions([1, 1], ["A&B", "<b>"], 24, [1]) ==
    Some(
      "WEBVTT\n\n00:00:00.000 --> 00:00:01.000\nA&amp;B\n\n00:00:00.958 --> 00:00:01.958\n&lt;b&gt;\n\n",
    ),
  )
  assert_true(captions([2], ["A\n\nB"], 30, []) == None)
}
