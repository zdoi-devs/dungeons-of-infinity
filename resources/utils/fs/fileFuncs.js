const path = require("path") // System Path module
const fs = require("fs") // Filesystem module

/// @function getAPath(directory, [filename])
/// @desc Builds a filepath
/// @param {string|object} directory Directory to process
/// @param {string} filename Filename to process
/// @return {string} Calculated filepath
function getAPath(directory = [], filename = "") {
  let dirpath = ""
  // If directory is a string
  if (typeof directory === "string") {
    // If we have a filename
    if (filename) {
      // Join the directory with the filename and return it
      return path.join(directory, filename)
    } else {
      // Return just the directory
      return directory
    }
  }

  // If we have a directory, it's an array, and it's got a value in the first element
  // Check for special-case folders
  if (
    directory[0] &&
    (directory[0].includes(`home${path.sep}minerva`) || // HP All-in-One
      directory[0].includes(`home${path.sep}runner`) || // GHA
      directory[0].includes(`opt${path.sep}rookbot`) || // rookbot
      directory[0].includes(`opt${path.sep}minrook`) || // minrook
      directory[0].includes(`mnt${path.sep}c`) || // GHA Emulator
      directory[0].includes(`:${path.sep}`) ||
      directory[0].includes(`:${path.sep}${path.sep}`))
  ) {
    // If it's a special-case folder
    // Just build from the sent directory information
    dirpath = path.join(...directory)
  } else {
    // If it's not a special-case folder
    // Build from current working directory and sent directory information
    dirpath = path.join(process.cwd(), ...directory)
  }

  // Return joined directory and filename
  return path.join(dirpath, filename)
}

/// @function getAURL(url, [format])
/// @desc Fetch a URL and return its contents in a useful format
/// @param {string} url URL to fetch
/// @param {string} [format] Format to coerce return value
/// @return {object|Buffer|string} Gathered file contents
async function getAURL(url, format = null) {
  // Get the base filename
  let filename = url.split("/").at(-1)
  // Get the file extension
  let filext = format ?? filename.split(".").at(-1)
  try {
    // Send request
    let req = await fetch(url)
    // If it's JSON
    if (["json"].includes(filext)) {
      // Return JSON
      let json = await req.json()
      return json
    } else if (format == "binary") {
      // If it's coerced to binary
      let bin = await req.arrayBuffer()
      if (Object.getPrototypeOf(bin)?.constructor?.name == "ArrayBuffer") {
        bin = Buffer.from(bin)
      }
      // Return Buffer()
      return bin
    } else {
      // Failing all that, just return it as plaintext
      let txt = await req.text()
      return txt
    }
  } catch (e) {
    console.log([url, e.stack].join("\n"))
  }
}

/// @function getAFile(directory, filename, [format])
/// @desc Get a local file and return its contents in a useful format
/// @param {object} directory Directory to process
/// @param {string} filename Filename to process
/// @param {string} [format] Format to coerce return value
/// @return {object|Buffer|string} Gathered file contents
function getAFile(directory = [], filename = "", format = "") {
  // Get the filepath
  let filepath = getAPath(directory, filename)
  // Check to see if it exists
  if (fs.existsSync(filepath)) {
    // Get the base filename
    let basefilename = filepath.split("/").at(-1)
    // Get the file extension
    let filext = format ?? basefilename.split(".").at(-1)
    let isText = false
    // If it's JSON
    if ((filepath.endsWith(".json") || filepath.endsWith(".js")) && format == "") {
      // Return JSON
      return require(filepath.replace(".json", "").replace(".js", ""))
    } else if (format == "binary") {
      // If it's coerced to binary
      let bin = null
      try {
        bin = fs.readFileSync(filepath)
        if (Object.getPrototypeOf(bin)?.constructor?.name == "ArrayBuffer") {
          bin = Buffer.from(bin)
        }
      } catch (error) {
        console.log(error)
      }
      // Return Buffer()
      return bin
    } else {
      // Failing all that, just return as plaintext
      return fs.readFileSync(filepath, { encoding: "utf-8" })
    }
  } else {
    // console.log(`${filepath} not found!`)
  }

  return false
}

/// @function getAllFiles(directory, [mode])
/// @desc Get all files in a directory and return a list of filenames
/// @param {string|object} directory Directory to process
/// @param {string} [mode] Mode, default to "files"; determines All|Files|Dirs
/// @return {object} Object{dirs:[],files:[]}; dirs: Directories, files: Filenames
/// @return {object} Array of returned filenames if mode is dirs or files
function getAllFiles(directory, mode = "files") {
  let fileNames = []

  // If sent directory isn't an object, make it one
  if (typeof directory != "object") {
    directory = [directory]
  }

  // If we can't calculate a path, return empty
  if (!getAPath(directory)) {
    return fileNames
  }

  // Get a list of files in this directory
  const files = fs.readdirSync(getAPath(directory), { withFileTypes: true })

  // If mode is "all", split directories and files
  if (mode == "all") {
    fileNames = {
      dirs: [],
      files: []
    }
  }

  // Cycle through files
  for (const file of files) {
    // Calculate filepath
    const filePath = getAPath(directory, file.name)

    // If mode is "dirs"
    if (mode == "dirs") {
      // If it's a directory
      if (file.isDirectory()) {
        // Collect it
        fileNames.push(filePath)
      }
    } else if (mode == "files") {
      // If mode is "files"
      // If it's a file
      if (file.isFile()) {
        // Collect it
        fileNames.push(filePath)
      }
    } else if (mode == "all") {
      // If mode is "all"
      if (file.isDirectory()) {
        // If it's a directory
        // Collect it as a dir
        fileNames.dirs.push(filePath)
      } else if (file.isFile()) {
        // If it's a file
        // Collect it as a file
        fileNames.files.push(filePath)
      } else {
        // If we don't know, push it
        fileNames.push(filePath)
      }
    } else {
      // If we don't have a mode or it's invalid, push it
      fileNames.push(filePath)
    }
  }

  // console.log(
  //   directory,
  //   getAPath(directory),
  //   fileNames
  // )

  return fileNames
}

module.exports = {
  getAFile,
  getAPath,
  getAURL,
  getAllFiles
}
