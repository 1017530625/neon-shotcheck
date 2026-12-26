///|
#derive(@json.FromJson)
priv struct Prop {
  name : String
  available : Int32
  consumed : Bool
  counts : Array[Int32]
}

///|
#derive(@json.FromJson)
priv struct Board {
  labels : Array[String]
  seconds : Array[Int32]
  locked : Array[Bool]
  target : Int32
  fps : Int32
  overlaps : Array[Int32]
  props : Array[Prop]
}

///|
#derive(@json.ToJson)
priv struct Finding {
  name : String
  required : Int32
  available : Int32
  first_short_take : Int32
}

///|
#derive(@json.ToJson)
priv struct Report {
  ready : Bool
  seconds : Array[Int32]
  frames : Array[(Int32, Int32)]
  runtime_frames : Int32
  stock : Array[Finding]
  vtt : String
}

///|
fn reject(msg : String) -> String {
  "{\"error\":\"" + msg + "\"}"
}

///|
/// Entry point for Node and the browser. A cut length target excludes dissolves.
#export_name("audit")
pub fn audit(text : String) -> String {
  if text.length() > 262144 {
    return reject("input_too_long")
  }
  let board : Board = @json.from_json(
    @json.parse(text, reject_duplicate_keys=true),
  ) catch {
    _ => return reject("bad_board")
  }
  guard retime_locked(board.seconds, board.locked, board.target)
    is Some(durations) else {
    return reject("timing")
  }
  guard frame_windows(durations, board.fps, board.overlaps) is Some(windows) else {
    return reject("transitions")
  }
  guard captions(durations, board.labels, board.fps, board.overlaps)
    is Some(vtt) else {
    return reject("labels")
  }
  let stock : Array[Finding] = []
  let mut ready = true
  let seen : Map[String, Bool] = Map([])
  if board.props.length() > 128 {
    return reject("too_many_props")
  }
  for prop in board.props {
    if prop.name.length() == 0 ||
      prop.name.length() > 128 ||
      seen.contains(prop.name) ||
      prop.counts.length() != durations.length() {
      return reject("props")
    }
    seen[prop.name] = true
    guard stock_check(prop.counts, prop.available, prop.consumed)
      is Some((required, first)) else {
      return reject("quantity")
    }
    if first > 0 {
      ready = false
    }
    stock.push({
      name: prop.name,
      required,
      available: prop.available,
      first_short_take: first,
    })
  }
  let (_, runtime_frames) = windows[windows.length() - 1]
  let report : Report = {
    ready,
    seconds: durations,
    frames: windows,
    runtime_frames,
    stock,
    vtt,
  }
  @json.ToJson::to_json(report).stringify()
}

///|
test "check a short film as a single JSON document" {
  let input =
    #|{"labels":["A","B","C"],"seconds":[6,5,4],"target":20,"locked":[false,false,false],"fps":25,"overlaps":[0,1],"props":[{"name":"lamp","available":1,"consumed":false,"counts":[0,0,2]}]}
  let got = @json.parse(audit(input))
  assert_true(got is { "runtime_frames": 499, "ready": false, .. })
  assert_true(audit("{}") == reject("bad_board"))
  assert_true(audit("{") == reject("bad_board"))
}
