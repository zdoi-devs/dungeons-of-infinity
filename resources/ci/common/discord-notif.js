const fileFuncs = require("../../utils/fs/fileFuncs") // Filesystem Helpers
const path = require("path") // System Path module
const moment = require("moment") // DateTime module

// Use CI_SETTINGS across all functions
let CI_SETTINGS = null
// Bucket for commits across all functions
let commits = []

/// @function check_colors(env)
/// @desc Check canned colors to see if we have a special one to set
/// @param {object} env Current environment variables
/// @return {object} Updated environment variables
async function check_colors(env) {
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
              const username = member?.nick ?? user?.global_name ?? user?.username
              const avatarHash = member.avatar ?? user.avatar
              const avatarURL = avatarHash ? `https://cdn.discordapp.com/avatars/${user.id}/${avatarHash}.png` : null
              // Set author to username and avatar
              env = await set_author(
                env,
                {
                  name: username,
                  avatar: avatarURL
                }
              )
            }
          } catch (error) {
            console.error(`POST request error: ${error}`)
            console.log(fetchArgs[0], fetchArgs[1].method)
          }
        }
      }
    }
  }

  return env
}

/// @function get_branch_data(source, [target])
/// @desc Analyze Source and Target and return differing information
/// @param {object} source Source User/Repo/Branch
/// @param {object|null} target Target User/Repo/Branch
/// @return {object} Differing data
async function get_branch_data(source, target=null) {
  // Buckets for Source and Target
  let sourceData = { label: [], sha: { label: "", url: "" } }
  let targetData = { label: [], sha: { label: "", url: "" } }

  // Get Source username, reponame, refname, url
  sourceData.username = source.repo.owner.login
  sourceData.reponame = source.repo.name
  sourceData.refname  = source.ref
  sourceData.url      = `http://github.com/${sourceData.username}/${sourceData.reponame}/tree/${sourceData.refname}`
  sourceData.sha = {
    label: source.sha.substring(0, 7),
    url: `http://github.com/${sourceData.username}/${sourceData.reponame}/commit/${source.sha}`
  }

  // If we have a Target
  if (target) {
    // Get Target username, reponame, refname, url
    targetData.username = target.repo.owner.login
    targetData.reponame = target.repo.name
    targetData.refname  = target.ref
    // If username is different
    if (sourceData.username != targetData.username) {
      // Add it to the label
      sourceData.label.push(sourceData.username)
      targetData.label.push(targetData.username)
    }
    // If reponame is different
    if (sourceData.reponame != targetData.reponame) {
      // Add it to the label
      sourceData.label.push(sourceData.reponame)
      targetData.label.push(targetData.reponame)
    }
    // If refname is different
    if (sourceData.refname != targetData.refname) {
      // Add it to the label
      sourceData.label.push(sourceData.refname)
      targetData.label.push(targetData.refname)
    }
    targetData.url = `http://github.com/${targetData.username}/${targetData.reponame}/tree/${targetData.refname}`
    targetData.sha = {
      label: target.sha.substring(0, 7),
      url: `http://github.com/${targetData.username}/${targetData.reponame}/commit/${target.sha}`
    }
  }

  let retData = { source: sourceData }
  if (target) {
    retData.target = targetData
  }

  return retData
}

/// @function check_colors(env)
/// @desc Check canned colors to see if we have a special one to set
/// @param {object} env Current environment variables
/// @param {object} parent Object that contains commits at parent.commits
/// @return {object} Updated environment variables
async function gather_commits(env, parent) {
  if (parent?.commits?.length > 0) {
    // Gather info about commits
    emoji = "📝"
    for (let commit of parent.commits) {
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

  return env
}

/// @function set_author(author_parts)
/// @desc Set author/avatar based on sent information
/// @param {object} env Current environment variables
/// @param {object} author_parts Author Parts: name, avatar
/// @return {object} Updated environment variables
async function set_author(env, author_parts) {
  if (author_parts?.name) {
    env.COMMIT_AUTHOR = author_parts.name
  }
  if (author_parts?.avatar) {
    env.COMMIT_AVATAR = author_parts.avatar
  }

  return env
}

/// @function set_branch()
/// @desc Determine branch being affected and set it
/// @return {object} Updated environment variables
async function set_branch(env) {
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

  return env
}

/// @function prepare_env()
/// @desc Prepares environment variables for action
async function prepare_env() {
  // Default Stuff
  const DEFAULT_EVENT = "event"
  const DEFAULT_REPO_SLUG = `${CI_SETTINGS.common.common.repo.username}/${CI_SETTINGS.common.common.repo.repository}`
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

  return env
}

/// @function prepare_discord_notif()
/// @desc Prepares and sends a Discord Notification about this git event
async function prepare_discord_notif() {
  let doSend = true

  // Get CI Settings
  CI_SETTINGS = fileFuncs.getAFile(["resources", "app", "manifests"], "ci.json")

  let env = await prepare_env()

  // Colors for Embed
  let colors = {}
  for (let [name, color] of Object.entries(CI_SETTINGS.common.prepare_discord_notif.colors)) {
    if (color) {
      colors[name] = parseInt(color, 16)
    }
  }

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

  // Event Log
  // event_manifest ("EM")
  // EM.sender:       Author -> COMMIT_AUTHOR
  // EM.after:        SHA after event -> COMMIT_ID
  // EM.commits:      Commits in this Push (if 'push' event) -> commits
  // EM.number:       Pull Request ID (if 'pull_request' event) -> PULL_ID
  // EM.pull_request: PR Data ("PR")
  // PR.base.ref:     PR Target Branch -> PULL_BRANCH
  // PR.head:         PR Source Data
  // PR.title:        PR Description
  // PR.updated_at:   PR Updated Time
  // PR.created_at:   PR Created Time

  env = await set_branch(env)

  // Author/Avatar
  let author = {}
  let thumbnail = { url: "" }

  // Set author to Sender
  if (event_manifest?.sender) {
    const sender = event_manifest.sender
    env = await set_author(
      env,
      {
        name: sender?.login,
        avatar: sender?.avatar_url
      }
    )
  }

  // Embed Color
  let color = parseInt("0x000000", 16)
  if (colors[env.COMMIT_AUTHOR]) {
    color = colors[env.COMMIT_AUTHOR]
  }

  // Embed fields
  let fields = []

  env = await check_colors(env)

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
      env = await gather_commits(env, event_manifest)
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

  // Event Type
  // Pull Request
  if (env.EVENT_TYPE?.indexOf("pull") > -1) {
    emoji = "🔀"
    env.NUM_EVENTS = 1

    env.PULL_ID = process.env.TRAVIS_PULL_REQUEST ?? event_manifest?.number ?? ""
    env.PULL_BRANCH = process.env.TRAVIS_PULL_REQUEST_BRANCH ?? event_manifest?.pull_request?.base?.ref ?? ""
    env.PULL_SHA = process.env.TRAVIS_PULL_REQUEST_SHA ?? ""
    query = "pull/" + env.PULL_ID

    // If we've got Pull Request info
    if (event_manifest?.pull_request) {
      const PR_DATA = event_manifest.pull_request
      let pr = {
        id: env.PULL_ID,
        url: `http://github.com/` + env.REPO_SLUG + "/" + query
      }
      let pr_title = PR_DATA?.title ?? "???"

      // Head of the PR is the Source
      // Base of the PR is the Target
      let refData = await get_branch_data(PR_DATA?.head, PR_DATA?.base)

      // Document Target Data
      fields.push(
        {
          name: "Target",
          value: `[\`${refData.target.label.join(':')}\`](<${refData.target.url}>)`,
          inline: true
        }
      )
      // Document Target SHA
      fields.push(
        {
          name: "Target SHA",
          value: `[\`${refData.target.sha.label}\`](<${refData.target.sha.url}>)`,
          inline: true
        }
      )
      // Blank third column, so the next pair starts on a new row
      fields.push(
        {
          name: "\u200b",
          value: "\u200b",
          inline: true
        }
      )

      // Updated Time, if no timestamp yet
      if (!timestamp) {
        if (PR_DATA?.updated_at) {
          timestamp = PR_DATA.updated_at
        }
      }
      // Created Time, if no timestamp yet
      if (!timestamp) {
        if (PR_DATA?.created_at) {
          timestamp = PR_DATA.created_at
        }
      }

      // If we've got Source data
      if (PR_DATA?.head) {
        let pr_head = PR_DATA.head
        if (pr_head?.sha) {
          pr.url = `http://github.com/` + env.REPO_SLUG + "/commit/" + pr_head?.sha
        } else {
          pr.url = refData.source.url
        }
        // Document Source Data
        fields.push(
          {
            name: "Source",
            value: `[\`${refData.source.label.join(':')}\`](<${refData.source.url}>)`,
            inline: true
          }
        )
      }
      // Document Source SHA
      fields.push(
        {
          name: "Source SHA",
          value: `[\`${refData.source.sha.label}\`](<${refData.source.sha.url}>)`,
          inline: true
        }
      )
      // Blank third column, so the next pair starts on a new row
      fields.push(
        {
          name: "\u200b",
          value: "\u200b",
          inline: true
        }
      )

      // Document Pull Request ID
      fields.push(
        {
          name: "PR ID",
          value: `[\`${env.PULL_ID}\`](<http://github.com/${env.REPO_SLUG}/${query}>)`,
          inline: true
        }
      )
      // Document Pull Request SHA
      // For Pull Requests, GITHUB_SHA is the test merge of Source into Target
      if (env.GITHUB_SHA) {
        let shaShort = env.GITHUB_SHA.substring(0, 7)
        fields.push(
          {
            name: "PR SHA",
            value: `[\`${shaShort}\`](<http://github.com/${env.REPO_SLUG}/commit/${env.GITHUB_SHA}>)`,
            inline: true
          }
        )
      }
      // Blank third column, so the next pair starts on a new row
      fields.push(
        {
          name: "\u200b",
          value: "\u200b",
          inline: true
        }
      )
  
      // More-specific action for this Pull Request
      if (event_manifest?.action) {
        switch (event_manifest.action) {
          case "synchronize":
            env.EVENT_ACTION = "pushed-to"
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
    env.NUM_EVENTS = commits.length
    if (env.NUM_EVENTS == 1) {
      if (env.COMMIT_COMPARE != "") {
        env.NUM_EVENTS = "Many"
      }
    }
  }
  // Release
  if (env.EVENT_TYPE?.indexOf("release") > -1) {
    emoji = "📀"
    if (event_manifest?.action) {
      env.EVENT_TYPE = event_manifest.action + " " + env.EVENT_TYPE
    }
    if (event_manifest?.release?.tag_name) {
      env.NUM_EVENTS = 1
      env.EVENT_MESSAGE = CI_SETTINGS.common.common.repo.title + " " + event_manifest.release.tag_name
      query = "releases/tag/" + event_manifest.release.tag_name
      if (event_manifest.release.assets) {
        console.log(event_manifest.release.assets)
      }
    }
  }

  // Add Commits to Message
  for (let commit of commits) {
    env.EVENT_MESSAGE += commit + "\n"
  }

  // Set Author
  if (env.COMMIT_AUTHOR != "") {
    author.name = env.COMMIT_AUTHOR
  }
  // Set Avatar
  if (env.COMMIT_AVATAR != "") {
    author.avatar = env.COMMIT_AVATAR
    thumbnail.url = env.COMMIT_AVATAR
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
  embed_title += env.NUM_EVENTS + " " + env.EVENT_ACTION + " " + env.EVENT_TYPE
  if (typeof num_events == "string" || (typeof num_events == "number" && num_events != 1)) {
    embed_title += "s"
  }

  // Build Payload
  let payload = {}
  let embed = {
    color,
    author,
    title: embed_title,
    url: `http://github.com/` + env.REPO_SLUG + "/" + query,
    thumbnail,
    description: env.EVENT_MESSAGE,
    timestamp
  }
  // Add Embed fields if we got 'em
  if (fields) {
    embed.fields = fields
  }
  payload.embeds = [ embed ]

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
