process.argv.splice(2, 0, "monitor");
var entry = "./harnessim.mjs";
await import(entry);
