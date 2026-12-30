// @ts-nocheck

const AsciiTable = require("ascii-table") // Pretty-print Ascii Tables module
const shell = require("shelljs") // Shell-level execution module
const fs = require("fs") // Filesystem module

// Get node package information
let PACKAGE = JSON.parse(fs.readFileSync("./package.json", "utf8"))

// Bucket for gathering data
let data = {}
// Cycle through interested modules
// node, npm
for (let module of ["node", "npm"]) {
  // Create a bucket for this module
  data[module] = {}
  // Current Version
  data[module].current = ""
  let current = ""
  // If it's node or npm
  if (["node", "npm"].includes(module)) {
    // Run version on that command
    let current_exec = shell.exec(`${module} -v`, { silent: true })
    // Get output
    current = current_exec.stdout.trim()
    // If it starts with 'v'
    if (current.startsWith("v")) {
      // Chop it
      current = current.substring(1)
    }
    data[module].current = current
  } else {
    // Else, it's not a special module
    // Run list command for module
    let listing_exec = shell.exec(`npm list ${module} --depth=0`, { silent: true })
    // Get output
    current = listing_exec.stdout.trim()
    // Lift version number
    let matches = current.match(`${module}@(.*)`)
    // If we got matches
    if (matches) {
      // Get the first match
      current = matches[1]
    }
    // If it starts with 'v'
    if (current.startsWith("v")) {
      // Chop it
      current = current.substring(1)
    }
    // Save this version
    data[module].current = current
  }
  // Find out and save latest version
  data[module].latest = shell.exec(`npm v ${module} version`, { silent: true }).stdout.trim()
}
// Save Package version
data[PACKAGE.name] = { current: `${PACKAGE.version}` }

// Print out a pretty table
// App Name, Current Version, Latest Version
let Table = new AsciiTable(`🔺 ${PACKAGE.name} 🔺`, {})
  .setBorder("|", "-", "•", "•")
  .setHeading("App", "Current", "Latest")
for (let [module, mData] of Object.entries(data)) {
  let mName = module
  if (mName == "npm") {
    mName = mName.toUpperCase()
  } else {
    mName = mName.charAt(0).toUpperCase() + mName.slice(1)
  }
  let cur = data[module].current
  let lat = data[module].latest

  if (cur && cur.charAt(0).toLowerCase() !== "v") {
    cur = `v${cur}`
  }
  if (lat && lat.charAt(0).toLowerCase() !== "v") {
    lat = `v${lat}`
  }

  Table.addRow(mName, cur, lat)
}
console.log(Table.toString())
