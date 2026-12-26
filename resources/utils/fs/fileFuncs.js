const path = require('path')
// const yaml = require(`js-yaml`)
const fs = require('fs')

function getAPath(directory=[], filename="") {
  let dirpath = ""
  if (typeof directory === "string") {
    if (filename) {
      return path.join(directory, filename)
    } else {
      return directory
    }
  }

  if (
    directory[0] &&
    (
      directory[0].includes(`home${path.sep}minerva`) ||  // HP All-in-One
      directory[0].includes(`home${path.sep}runner`) ||   // GHA
      directory[0].includes(`opt${path.sep}rookbot`) ||   // rookbot
      directory[0].includes(`opt${path.sep}minrook`) ||   // minrook
      directory[0].includes(`mnt${path.sep}c`) ||         // GHA Emulator
      directory[0].includes(`:${path.sep}`) ||
      directory[0].includes(`:${path.sep}${path.sep}`)
    )
  ) {
    dirpath = path.join(...directory)
  } else {
    dirpath = path.join(
      process.cwd(),
      ...directory
    )
  }

  return path.join(dirpath,filename)
}

async function getAURL(url, format=null) {
  let filename = url.split("/").at(-1)
  let filext = format ?? filename.split(".").at(-1)
  try {
    let req = await fetch(url)
    if (["json"].includes(filext)) {
      let json = await req.json()
      return json
    // } else if (["yaml","yml"].includes(filext)) {
    //   let yStr = await req.text()
    //   let yData = yaml.load(yStr)
    //   return yData
    } else if (format == "binary") {
      let bin = await req.arrayBuffer()
      if (Object.getPrototypeOf(bin)?.constructor?.name == "ArrayBuffer") {
        bin = Buffer.from(bin)
      }
      return bin
    } else {
      let txt = await req.text()
      return txt
    }
  } catch(e) {
    console.log(
      [
        url,
        e.stack
      ].join("\n")
    )
  }
}

function getAFile(directory=[], filename="", format="") {
  let filepath = getAPath(directory, filename)
  if (fs.existsSync(filepath)) {
    let basefilename = filepath.split("/").at(-1)
    let filext = format ?? basefilename.split(".").at(-1)
    let isText = false
    if (
      (
        filepath.endsWith(".json") ||
        filepath.endsWith(".js")
      ) &&
      (format == "")
    ) {
      console.log("Returning as JSON")
      return require(
        filepath
          .replace(".json","")
          .replace(".js","")
      )
    } else if (format == "binary") {
      let bin = null
      try {
        bin = fs.readFileSync(filepath)
        if (Object.getPrototypeOf(bin)?.constructor?.name == "ArrayBuffer") {
          bin = Buffer.from(bin)
        }
      } catch (error) {
        console.log(error)
      }
      return bin
    } else {
      console.log("Returning as Text")
      return fs.readFileSync(filepath, { encoding: "utf-8" })
    }
  } else {
    console.log(`${filepath} not found!`)
  }

  return false
}

function getAllFiles(directory, mode="files") {
  let fileNames = []

  if (typeof directory != "object") {
    directory = [ directory ]
  }

  if (!getAPath(directory)) {
    return fileNames
  }

  const files = fs.readdirSync(
    getAPath(directory),
    { withFileTypes: true }
  )

  if (mode == "all") {
    fileNames = {
      dirs:   [],
      files:  []
    }
  }

  for (const file of files) {
    const filePath = getAPath(
      directory,
      file.name
    )

    if (mode == "dirs") {
      if (file.isDirectory()) {
        fileNames.push(filePath)
      }
    } else if (mode == "files") {
      if (file.isFile()) {
        fileNames.push(filePath)
      }
    } else if (mode == "all") {
      if (file.isDirectory()) {
        fileNames.dirs.push(filePath)
      } else if (file.isFile()) {
        fileNames.files.push(filePath)
      } else {
        fileNames.push(filePath)
      }
    } else {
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
