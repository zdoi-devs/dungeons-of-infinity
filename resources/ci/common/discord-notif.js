const fileFuncs = require('../../utils/fs/fileFuncs')
const path = require('path')
const moment = require('moment')

async function prepare_discord_notif() {
  let doSend = true

  // Get CI Settings
  const CI_SETTINGS = fileFuncs.getAFile(
    [
      "resources",
      "app",
      "manifests"
    ],
    "ci.json"
  )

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
  env.BRANCH            = process.env.TRAVIS_BRANCH ?? ""
  env.GITHUB_ACTOR      = process.env.GITHUB_ACTOR ?? CI_SETTINGS.common.common.actor
  env.GITHUB_SHA        = process.env.GITHUB_SHA ?? ""
  env.GITHUB_RUN_NUMBER = process.env.GITHUB_RUN_NUMBER ?? ""
  env.GITHUB_SHA_SHORT  = process.env.GITHUB_SHA ?? ""

  // Commit Data
  env.COMMIT_ID       = process.env.TRAVIS_COMMIT ?? env.GITHUB_SHA ?? ""
  env.COMMIT_COMPARE  = process.env.TRAVIS_COMMIT_RANGE ?? ""

    // Event Data
  env.EVENT_MESSAGE = process.env.TRAVIS_COMMIT_MESSAGE ?? ""
  env.EVENT_LOG     = process.env.GITHUB_EVENT_PATH ?? ""
  env.EVENT_TYPE    = process.env.TRAVIS_EVENT_TYPE ?? process.env.GITHUB_EVENT_NAME ?? DEFAULT_EVENT

  // Repo Data
  env.REPO_SLUG     = process.env.TRAVIS_REPO_SLUG ?? process.env.GITHUB_REPOSITORY ?? DEFAULT_REPO_SLUG
  env.REPO_USERNAME = ""
  env.REPO_NAME     = ""

  // Repo Slug
  if (env.REPO_SLUG.indexOf('/') > -1) {
    let tmp           = env.REPO_SLUG.split('/')
    env.REPO_USERNAME = tmp[0]
    env.REPO_NAME     = tmp[1]
  }

  // Set Default Commit Author/Avatar
  env.COMMIT_AUTHOR = CI_SETTINGS.common.prepare_discord_notif.actions.author
  env.COMMIT_AVATAR = CI_SETTINGS.common.prepare_discord_notif.actions.avatar

  let commits   = []  // Bucket for commits
  let query     = ""  // Query
  let timestamp = ""  // Timestamp for commit

  // Get Event Manifest
  let event_manifest = []

  // If there's a log, load it
  if (env.EVENT_LOG) {
    // env["Event Log Exists"]   = true
    // env["Event Log Filepath"] = env.EVENT_LOG
    if (env.EVENT_LOG) {
      let filepath    = env.EVENT_LOG
      let filename    = filepath.split(path.sep).at(-1)
      let dirpath     = filepath.split(path.sep).slice(0,-1)
      event_manifest  = fileFuncs.getAFile(
        [dirpath.join(path.sep)],
        filename
      )
      env["Event Log Received"] = (event_manifest && (Object.keys(event_manifest).length > 0))
    }
  }

  // Branch
  if ((!env.BRANCH) || (env.BRANCH == "")) {
    let ref = process.env.GITHUB_REF ?? ""
    if (ref != "") {
      ref = ref.split('/')
      for (let [varname, check] of Object.entries(
        {
          "BRANCH": "heads",
          "TAG":    "tag"
        }
      )) {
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
    author.url        = `http://github.com/${env.COMMIT_AUTHOR}`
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
  if (discord_users) {
    if (discord_users[env.COMMIT_AUTHOR]) {
      let guildID         = process.env.DISCORD_GUILD_ID
      if (guildID) {
        let userID          = discord_users[env.COMMIT_AUTHOR]
        let guildMemberURL  = `https://discord.com/api/v10/guilds/${guildID}/members/${userID}`
  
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
    
            if (data) {
              const member      = data
              const user        = member.user
              const username    = user.username
              const avatarHash  = member.avatar ?? user.avatar
              const avatarURL   = avatarHash
                ? `https://cdn.discordapp.com/avatars/${user.id}/${avatarHash}.png`
                : null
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
            console.log(fetchArgs[0],fetchArgs[1].method)
          }
        }
      }
    }
  }

  let emoji = ""

  // Commit ID/Message
  if (event_manifest?.after) {
    if (!env.COMMIT_ID) {
      env.COMMIT_ID = event_manifest.after
    }
  }
  if (env.COMMIT_ID && (env.COMMIT_ID != "")) {
    emoji = "✏️"
    query = "commit/" + env.COMMIT_ID
  }
  if (env.COMMIT_COMPARE && (env.COMMIT_COMPARE != "")) {
    query = "compare/" + env.COMMIT_COMPARE
  }

  if (!env.EVENT_MESSAGE) {
    if (event_manifest?.commits?.length > 0) {
      emoji = "📝"
      for (let commit of event_manifest.commits) {
        let commit_message  = commit.message
        timestamp           = commit.timestamp
        let commit_title    = ""
        if (commit_message.indexOf("\n\n") > -1) {
          let commit_parts  = commit_message.split("\n\n")
          commit_title      = commit_parts.pop(0)
          commit_message    = commit_parts.join("\n\n")
        } else {
          commit_title = commit_message
        }
        commit.url = commit.url.replace(
          "***",
          CI_SETTINGS.common.common.repo.username
        )
        commits.push(
          `[\`${commit.id.substring(0,7)}\`](${commit.url}) ${commit_title}`
        )
      }
    }
  } else {
    emoji = "✏️"
    let commit = {}
    let commit_message = env.EVENT_MESSAGE
    commit.id = env.COMMIT_ID
    let commit_title = ""
    if (commit_message.indexOf("\n\n") > -1) {
      let commit_parts  = commit_message.split("\n\n")
      commit_title      = commit_parts.pop(0)
      commit_message    = commit_parts.join("\n\n")
    } else {
      commit_title      = commit_message
    }
    commit.url = `https://github.com/${env.REPO_SLUG}/${query}`
    commit.url = commit.url.replace(
      "***",
      CI_SETTINGS.common.common.repo.username
    )
    commits.push(
      `[\`${commit.id.substring(0,7)}\`](${commit.url}) ${commit_title}`
    )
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

    env.PULL_ID     = process.env.TRAVIS_PULL_REQUEST         ?? event_manifest?.number ?? ""
    env.PULL_BRANCH = process.env.TRAVIS_PULL_REQUEST_BRANCH  ?? event_manifest?.pull_request?.base?.ref ?? ""
    env.PULL_SHA    = process.env.TRAVIS_PULL_REQUEST_SHA     ?? ""
    query = "pull/" + env.PULL_ID

    let pr = {
      id: env.PULL_ID,
      url: `http://github.com/` + env.REPO_SLUG + '/' + query
    }
    let pr_title = event_manifest?.pull_request?.title ?? "???"

    if (event_manifest?.pull_request?.head?.ref) {
      pr.id += ':' + event_manifest.pull_request.head.ref
    }

    env.EVENT_MESSAGE = `[\`${pr.id}\`](${pr.url}) ${pr_title}`
  }
  // Push
  if (env.EVENT_TYPE?.indexOf("push") > -1) {
    env.EVENT_TYPE = "commit"
  }
  // Release
  if (env.EVENT_TYPE?.indexOf("release") > -1) {
    emoji = "📀"
    if (event_manifest?.action) {
      env.EVENT_TYPE = event_manifest.action + ' ' + env.EVENT_TYPE
    }
    if (event_manifest?.release?.tag_name) {
      num_events = 1
      env.EVENT_MESSAGE = CI_SETTINGS.common.common.repo.title + ' ' + event_manifest.release.tag_name
      query = "releases/tag/" + event_manifest.release.tag_name
      if (event_manifest.release.assets) {
        console.log(event_manifest.release.assets)
      }
    }
  }

  // Timestamp
  if (!timestamp) {
    if (event_manifest?.repository?.updated_at) {
      timestamp = event_manifest.repository.updated_at
    }
  }
  if (!timestamp) {
    let utc_now = moment.utc().format()
    timestamp = utc_now
  }

  // Embed Title
  let embed_title = ""
  if (emoji) {
    embed_title += emoji + ' '
  }
  embed_title += '[' + env.REPO_NAME + ':' + env.BRANCH + '] '
  embed_title += (num_events+"") + " new " + env.EVENT_TYPE
  if ((typeof num_events == "string") || (typeof num_events == "number") && (num_events != 1)) {
    embed_title += "s"
  }

  // Build Payload
  let payload = {
    embeds: [
      {
        color: color,
        author: author,
        title: embed_title,
        url: `http://github.com/` + env.REPO_SLUG + '/' + query,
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

        // const data = await response.json()
        // console.log(data)
      } catch (error) {
        console.error(`POST request error: ${error}`)
        console.log(fetchArgs)
      }
    }
  }

  if ((!DISCORD_WEBHOOK) || (!doSend)) {
    console.log(fetchArgs)
  }
}

// if "__name__" == __main__
if (require.main === module) {
  (async () => {
    prepare_discord_notif()
  })();
}
