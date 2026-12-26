// Node 22.12+ and moon build --target js, no npm install.
import {readFileSync, writeFileSync} from 'node:fs';
import {audit} from './_build/js/debug/build/neon-shotcheck.js';
const [file, cueFile, ...extra] = process.argv.slice(2);
if (!file || extra.length) {
  console.error("Usage: node check.mjs input.json [new-file.vtt]");
  process.exitCode=2;
} else {
  try {
    const text=readFileSync(file,"utf8").replace(/^\uFEFF/u,"");
    const result=JSON.parse(audit(text));
    if (result.error) {
      console.error("Invalid board: "+result.error);
      process.exitCode=2;
    } else {
      if (cueFile) writeFileSync(cueFile,result.vtt,{flag:"wx"});
      console.log(JSON.stringify(result,null,2));
      process.exitCode=result.ready ? 0 : 1;
    }
  } catch (e) {
    console.error(e.message);
    process.exitCode=2;
  }
}
