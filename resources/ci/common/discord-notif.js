const fileFuncs = require("../../utils/fs/fileFuncs") // Filesystem Helpers
const path = require("path") // System Path module
const moment = require("moment") // DateTime module

/// @function prepare_discord_notif()
/// @desc Prepares and sends a Discord Notification about this git event
async function prepare_discord_notif() {
  let doSend = true

  // Get CI Settings
  const CI_SETTINGS = fileFuncs.getAFile(["resources", "app", "manifests"], "ci.json")

  // Default Stuff
  const DEFAULT_EVENT = "event"
  const DEFAULT_REPO_SLUG = `${CI_SETTINGS.common.common.repo.username}/${CI_SETTINGS.common.common.repo.repository}`

  // Colors for Embed
  let colors = {}
  for (let [name, color] of Object.entries(CI_SETTINGS.common.prepare_discord_notif.colors)) {
    if (color) {
      colors[name] = parseInt(color, 16)
    }
  }

  // Get Environment Variables
  let env = {}

  // From common.prepare_env()

  // CI Data
  env.CI_SYSTEM = process.env.CI_SYSTEM ?? ""

  // git Data
  env.BRANCH = process.env.TRAVIS_BRANCH ?? ""
  env.GITHUB_ACTOR = process.env.GITHUB_ACTOR ?? CI_SETTINGS.common.common.actor
  env.GITHUB_SHA = process.env.GITHUB_SHA ?? ""
  env.GITHUB_RUN_NUMBER = process.env.GITHUB_RUN_NUMBER ?? ""
  env.GITHUB_SHA_SHORT = process.env.GITHUB_SHA ?? ""

  // Commit Data
  env.COMMIT_ID = process.env.TRAVIS_COMMIT ?? env.GITHUB_SHA ?? ""
  env.COMMIT_COMPARE = process.env.TRAVIS_COMMIT_RANGE ?? ""

  // Event Data
  env.EVENT_MESSAGE = process.env.TRAVIS_COMMIT_MESSAGE ?? ""
  env.EVENT_LOG = process.env.GITHUB_EVENT_PATH ?? ""
  env.EVENT_TYPE = process.env.TRAVIS_EVENT_TYPE ?? process.env.GITHUB_EVENT_NAME ?? DEFAULT_EVENT

  // Repo Data
  env.REPO_SLUG = process.env.TRAVIS_REPO_SLUG ?? process.env.GITHUB_REPOSITORY ?? DEFAULT_REPO_SLUG
  env.REPO_USERNAME = ""
  env.REPO_NAME = ""

  // Repo Slug
  if (env.REPO_SLUG.indexOf("/") > -1) {
    let tmp = env.REPO_SLUG.split("/")
    env.REPO_USERNAME = tmp[0]
    env.REPO_NAME = tmp[1]
  }

  // Set Default Commit Author/Avatar
  env.COMMIT_AUTHOR = CI_SETTINGS.common.prepare_discord_notif.actions.author
  env.COMMIT_AVATAR = CI_SETTINGS.common.prepare_discord_notif.actions.avatar

  // Set Default Action
  env.EVENT_ACTION = "new"

  let commits = [] // Bucket for commits
  let query = "" // Query
  let timestamp = "" // Timestamp for commit

  // Get Event Manifest
  let event_manifest = []

  // If there's a log, load it
  if (env.EVENT_LOG) {
    let filepath = env.EVENT_LOG
    let filename = filepath.split(path.sep).at(-1)
    let dirpath = filepath.split(path.sep).slice(0, -1)
    event_manifest = fileFuncs.getAFile([dirpath.join(path.sep)], filename)
    env["Event Log Received"] = event_manifest && Object.keys(event_manifest).length > 0
  }

  // Branch
  if (!env.BRANCH || env.BRANCH == "") {
    let ref = process.env.GITHUB_REF ?? ""
    if (ref != "") {
      ref = ref.split("/")
      for (let [varname, check] of Object.entries({
        BRANCH: "heads",
        TAG: "tag"
      })) {
        if (ref[1] == check) {
          env[varname] = ref[2]
        }
      }
    }
  }
  if (!env.BRANCH) {
    env.BRANCH = CI_SETTINGS?.common?.common?.repo?.master ?? "master"
  }

  // Author/Avatar
  let author = {}
  let thumbnail = { url: "" }
  if (event_manifest?.sender?.avatar_url) {
    env.COMMIT_AVATAR = event_manifest.sender.avatar_url
  }
  if (event_manifest?.sender?.login) {
    env.COMMIT_AUTHOR = event_manifest.sender.login
    author.url = `http://github.com/${env.COMMIT_AUTHOR}`
  }
  if (env.COMMIT_AUTHOR != "") {
    author.name = env.COMMIT_AUTHOR
  }
  if (env.COMMIT_AVATAR != "") {
    author.avatar = env.COMMIT_AVATAR
    thumbnail.url = env.COMMIT_AVATAR
  }

  // Embed Color
  let color = parseInt("0x000000", 16)
  if (colors[env.COMMIT_AUTHOR]) {
    color = colors[env.COMMIT_AUTHOR]
  }

  // Hack in Discord User data
  let discord_users = fileFuncs.getAFile([], "discord_users.json")
  // If we got the canned database of known users
  if (discord_users) {
    // If the committer is in the database
    if (discord_users[env.COMMIT_AUTHOR]) {
      // Get the canned guild ID
      let guildID = process.env.DISCORD_GUILD_ID
      if (guildID) {
        // Get the guild we're gonna load users from
        let userID = discord_users[env.COMMIT_AUTHOR]
        // Fetch data about this guild member
        let guildMemberURL = `https://discord.com/api/v10/guilds/${guildID}/members/${userID}`

        // If we've got a bot token
        if (process.env.DISCORD_TOKEN) {
          let fetchArgs = [
            guildMemberURL,
            {
              method: "GET",
              headers: {
                "Content-type": "application/json",
                "Accept": "application/json",
                "Authorization": `Bot ${process.env.DISCORD_TOKEN}`
              }
            }
          ]
          try {
            // Send Request
            let response = await fetch(...fetchArgs)

            if (!response.ok) {
              throw new Error(`Request failed: ${response.status} ${await response.text()}`)
            }

            const data = await response.json()

            // If we got a valid response from the API
            if (data) {
              // Gather information about this guild member
              const member = data
              const user = member.user
              const username = user.username
              const avatarHash = member.avatar ?? user.avatar
              const avatarURL = avatarHash ? `https://cdn.discordapp.com/avatars/${user.id}/${avatarHash}.png` : null
              if (username) {
                author.name = username
              }
              if (avatarURL) {
                author.avatar = avatarURL
                thumbnail.url = avatarURL
              }
            }
          } catch (error) {
            console.error(`POST request error: ${error}`)
            console.log(fetchArgs[0], fetchArgs[1].method)
          }
        }
      }
    }
  }

  let emoji = "" // Emoji to add to Embed title

  // Commit ID/Message
  if (event_manifest?.after) {
    if (!env.COMMIT_ID) {
      env.COMMIT_ID = event_manifest.after
    }
  }
  if (env.COMMIT_ID && env.COMMIT_ID != "") {
    emoji = "✏️"
    query = "commit/" + env.COMMIT_ID
  }
  if (env.COMMIT_COMPARE && env.COMMIT_COMPARE != "") {
    query = "compare/" + env.COMMIT_COMPARE
  }

  // If we haven't figured out the message yet
  if (!env.EVENT_MESSAGE) {
    // See if there's reported commits
    if (event_manifest?.commits?.length > 0) {
      // Gather info about commits
      emoji = "📝"
      for (let commit of event_manifest.commits) {
        let commit_message = commit.message
        // Commit Time for timestamp
        timestamp = commit.timestamp
        let commit_title = ""
        if (commit_message.indexOf("\n\n") > -1) {
          let commit_parts = commit_message.split("\n\n")
          commit_title = commit_parts.pop(0)
          commit_message = commit_parts.join("\n\n")
        } else {
          commit_title = commit_message
        }
        commit.url = commit.url.replace("***", CI_SETTINGS.common.common.repo.username)
        commits.push(`[\`${commit.id.substring(0, 7)}\`](${commit.url}) ${commit_title}`)
      }
    }
  } else {
    // Just one commit
    emoji = "✏️"
    let commit = {}
    let commit_message = env.EVENT_MESSAGE
    commit.id = env.COMMIT_ID
    let commit_title = ""
    if (commit_message.indexOf("\n\n") > -1) {
      let commit_parts = commit_message.split("\n\n")
      commit_title = commit_parts.pop(0)
      commit_message = commit_parts.join("\n\n")
    } else {
      commit_title = commit_message
    }
    commit.url = `https://github.com/${env.REPO_SLUG}/${query}`
    commit.url = commit.url.replace("***", CI_SETTINGS.common.common.repo.username)
    commits.push(`[\`${commit.id.substring(0, 7)}\`](${commit.url}) ${commit_title}`)
  }

  // Number of commits
  let num_events = commits.length
  if (num_events) {
    env.EVENT_MESSAGE = ""
    if (num_events == 1) {
      if (env.COMMIT_COMPARE != "") {
        num_events = "Many"
      }
    }
    for (let commit of commits) {
      env.EVENT_MESSAGE += commit + "\n"
    }
  }

  // Event Type
  // Pull Request
  if (env.EVENT_TYPE?.indexOf("pull") > -1) {
    emoji = "🔀"
    num_events = 1

    env.PULL_ID = process.env.TRAVIS_PULL_REQUEST ?? event_manifest?.number ?? ""
    env.PULL_BRANCH = process.env.TRAVIS_PULL_REQUEST_BRANCH ?? event_manifest?.pull_request?.base?.ref ?? ""
    env.PULL_SHA = process.env.TRAVIS_PULL_REQUEST_SHA ?? ""
    query = "pull/" + env.PULL_ID

    // If we've got Pull Request info
    if (event_manifest?.pull_request) {
      let pr = {
        id: env.PULL_ID,
        url: `http://github.com/` + env.REPO_SLUG + "/" + query
      }
      let pr_title = event_manifest?.pull_request?.title ?? "???"
  
      // Updated Time, if no timestamp yet
      if (!timestamp) {
        if (event_manifest.pull_request?.updated_at) {
          timestamp = event_manifest.pull_request.updated_at
        }
      }
      // Created Time, if no timestamp yet
      if (!timestamp) {
        if (event_manifest.pull_request?.created_at) {
          timestamp = event_manifest.pull_request.created_at
        }
      }

      // If we've got a branch name
      if (event_manifest.pull_request?.head?.ref) {
        // If we've got an account name
        if (event_manifest.pull_request?.head?.repo?.name) {
          // If the account name isn't the same as recipient
          if (event_manifest.pull_request.head.repo.name != env.REPO_NAME) {
            // Notate it
            pr.id += ":"
            pr.id += event_manifest.pull_request.head.repo.name
          }
        }
        // Notate branch name
        pr.id += ":"
        pr.id += event_manifest.pull_request.head.ref
      }
  
      // More-specific action for this Pull Request
      if (event_manifest?.action) {
        switch (event_manifest.action) {
          case "synchronize":
            env.EVENT_ACTION = "pushed to"
            break
          default:
            env.EVENT_ACTION = event_manifest.action
            break
        }
      }
  
      env.EVENT_MESSAGE = `[\`${pr.id}\`](${pr.url}) ${pr_title}`
    }
  }
  // Push
  if (env.EVENT_TYPE?.indexOf("push") > -1) {
    env.EVENT_TYPE = "commit"
  }
  // Release
  if (env.EVENT_TYPE?.indexOf("release") > -1) {
    emoji = "📀"
    if (event_manifest?.action) {
      env.EVENT_TYPE = event_manifest.action + " " + env.EVENT_TYPE
    }
    if (event_manifest?.release?.tag_name) {
      num_events = 1
      env.EVENT_MESSAGE = CI_SETTINGS.common.common.repo.title + " " + event_manifest.release.tag_name
      query = "releases/tag/" + event_manifest.release.tag_name
      if (event_manifest.release.assets) {
        console.log(event_manifest.release.assets)
      }
    }
  }

  // Repository Updated Time, if no timestamp yet
  if (!timestamp) {
    if (event_manifest?.repository?.updated_at) {
      timestamp = event_manifest.repository.updated_at
    }
  }

  // Current UTC Time, if no timestamp yet
  if (!timestamp) {
    let utc_now = moment.utc().format()
    timestamp = utc_now
  }

  // Embed Title
  let embed_title = ""
  if (emoji) {
    embed_title += emoji + " "
  }
  embed_title += "[" + env.REPO_NAME + ":" + env.BRANCH + "] "
  embed_title += num_events + " " + env.EVENT_ACTION + " " + env.EVENT_TYPE
  if (typeof num_events == "string" || (typeof num_events == "number" && num_events != 1)) {
    embed_title += "s"
  }

  // Build Payload
  let payload = {
    embeds: [
      {
        color: color,
        author: author,
        title: embed_title,
        url: `http://github.com/` + env.REPO_SLUG + "/" + query,
        thumbnail: thumbnail,
        description: env.EVENT_MESSAGE,
        timestamp: timestamp
      }
    ]
  }

  const DISCORD_WEBHOOK = process.env.DISCORD_WEBHOOK_UPDATES

  let fetchArgs = [
    DISCORD_WEBHOOK,
    {
      method: "POST",
      headers: {
        "Content-type": "application/json"
      },
      body: JSON.stringify(payload)
    }
  ]

  if (doSend) {
    if (DISCORD_WEBHOOK) {
      try {
        // Send Request
        let response = await fetch(...fetchArgs)

        if (!response.ok) {
          throw new Error(`Request failed: ${response.status}`)
        }
      } catch (error) {
        console.error(`POST request error: ${error}`)
        console.log(fetchArgs)
      }
    }
  }

  if (!DISCORD_WEBHOOK || !doSend) {
    console.log(fetchArgs)
  }
}

// if "__name__" == __main__
if (require.main === module) {
  ;(async () => {
    prepare_discord_notif()
  })()
}
