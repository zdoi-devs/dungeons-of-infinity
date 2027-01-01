const fileFuncs = require("../../utils/fs/fileFuncs") // Filesystem Helpers
const path = require("path") // System Path module
const moment = require("moment") // DateTime module

// Use CI_SETTINGS across all functions
let CI_SETTINGS = null
// Bucket for commits across all functions
let commits = []

/// @function get_discord_member(env)
/// @desc Check canned colors to see if we have a special one to set
/// @param {object} env Current environment variables
/// @return {object} Updated environment variables
async function get_discord_member(git_username) {
  // Hack in Discord User data
  let discord_users = fileFuncs.getAFile([], "discord_users.json")
  // If we got the canned database of known users
  if (discord_users) {
    // If the committer is in the database
    if (discord_users[git_username]) {
      // Get the canned guild ID
      let guildID = process.env.DISCORD_GUILD_ID
      if (guildID) {
        // Get the guild we're gonna load users from
        let userID = discord_users[git_username]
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
              const avatar_hash = member.avatar ?? user.avatar
              const avatar_url = avatar_hash ? `https://cdn.discordapp.com/avatars/${user.id}/${avatar_hash}.png` : null
              return {
                username: username,
                avatar: avatar_url,
                id: user.id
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

  return null
}

/// @function get_branch_data(source, [target])
/// @desc Analyze Source and Target and return differing information
/// @param {object} source Source User/Repo/Branch
/// @param {object|null} target Target User/Repo/Branch
/// @return {object} Differing data
async function get_branch_data(source, target = null) {
  // Buckets for Source and Target
  let sourceData = { label: [], sha: { label: "", url: "" } }
  let targetData = { label: [], sha: { label: "", url: "" } }

  // Get Source username, reponame, refname, url
  sourceData.username = source.repo.owner.login
  sourceData.reponame = source.repo.name
  sourceData.refname = source.ref
  sourceData.url = `http://github.com/${sourceData.username}/${sourceData.reponame}/tree/${sourceData.refname}`
  sourceData.sha = {
    label: source.sha.substring(0, 7),
    url: `http://github.com/${sourceData.username}/${sourceData.reponame}/commit/${source.sha}`
  }

  // If we have a Target
  if (target) {
    // Get Target username, reponame, refname, url
    targetData.username = target.repo.owner.login
    targetData.reponame = target.repo.name
    targetData.refname = target.ref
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

/**
 * Base class for GitHub webhook event handlers.
 *
 * Each handler receives the normalized CI environment and the GitHub event
 * payload. Its `apply()` method sets event-specific notification data; shared
 * code later uses that data to build and send the Discord embed.
 *
 * Subclasses should implement `static matches(env, event)` and `async apply()`.
 *
 * @property {object} env Normalized notification environment; handlers may update it.
 * @property {object} event GitHub webhook payload.
 * @property {object[]} fields Discord embed fields for this event.
 * @property {string} emoji Prefix emoji for the embed title.
 * @property {string} timestamp Event timestamp, if available.
 * @property {string} query GitHub URL path for the embed.
 * @property {string[]} commits Commit descriptions to append to the message.
 */
class GitHubEvent {
  /**
   * @param {object} env Normalized notification environment.
   * @param {object} event GitHub webhook payload.
   */
  constructor(env, event) {
    this.env = env
    this.event = event ?? {}
    this.fields = []
    this.emoji = ""
    this.timestamp = ""
    this.query = ""
    this.commits = []
  }

  /**
   * Populate event-specific notification data.
   * Override this in subclasses.
   * @returns {Promise<void>|void}
   */
  async apply() {}

  /**
   * Return whether this handler supports the supplied event.
   * Override this in subclasses.
   * @param {object} env Normalized notification environment.
   * @param {object} event GitHub webhook payload.
   * @returns {boolean}
   */
  static matches() {
    return false
  }

  /**
   * Select and instantiate the first registered handler that matches.
   * Falls back to the base class when no handler matches.
   * @param {object} env Normalized notification environment.
   * @param {object} event GitHub webhook payload.
   * @returns {GitHubEvent}
   */
  static from(env, event) {
    const EventClass = this.registry.find((EventClass) => EventClass.matches(env, event))

    return new (EventClass ?? GitHubEvent)(env, event)
  }
}

/**
 * Handles GitHub `push` webhook events.
 * Builds commit links and sets the event count, title emoji, and compare URL.
 */
class PushEvent extends GitHubEvent {
  /**
   * Matches only the GitHub `push` event.
   * @param {object} env Normalized notification environment.
   * @returns {boolean}
   */
  static matches(env) {
    return env.EVENT_TYPE === "push"
  }

  /** Populate notification data from the push payload. */
  async apply() {
    const { env, event } = this

    this.emoji = "📝"
    env.EVENT_TYPE = "commit"
    env.EVENT_ACTION = "new"
    env.NUM_EVENTS = event.commits?.length ?? 0

    if (event.after && !env.COMMIT_ID) {
      env.COMMIT_ID = event.after
    }

    // GitHub commit timestamps are ISO 8601; normalize to UTC for Discord.
    const commitTimestamp = event.commits.at(-1)?.timestamp
    if (commitTimestamp) {
      const date = new Date(commitTimestamp)
      if (!Number.isNaN(date.getTime())) {
        this.timestamp = date.toISOString()
      }
    }

    this.query = event.compare ? `compare/${event.before}...${event.after}` : `commit/${event.after ?? env.COMMIT_ID}`

    for (const commit of event.commits ?? []) {
      const title = commit.message.split("\n\n", 1)[0]
      const url = commit.url.replace("***", CI_SETTINGS.common.common.repo.username)
      this.commits.push(`[\`${commit.id.substring(0, 7)}\`](${url}) ${title}`)
    }

    env.NUM_EVENTS = event.commits?.length ?? 0
  }
}

/**
 * Handles GitHub `pull_request` webhook events, including their action
 * (for example, `opened` or `synchronize`).
 */
class PullRequestEvent extends GitHubEvent {
  /**
   * Matches only the GitHub `pull_request` event.
   * @param {object} env Normalized notification environment.
   * @returns {boolean}
   */
  static matches(env) {
    return env.EVENT_TYPE === "pull_request"
  }

  /** Populate notification data from the pull request payload. */
  async apply() {
    const { env, event } = this
    const pr = event.pull_request

    this.emoji = "🔀"
    env.NUM_EVENTS = 1
    env.EVENT_ACTION = event.action ?? "updated"

    switch (env.EVENT_ACTION) {
      case "assigned":
        this.emoji += "👤"
        break
      case "labeled":
        this.emoji += "🏷️"
        break
      case "reopened":
        this.emoji += "♻️"
        break
      case "ready_for_review":
      case "review_requested":
        this.emoji += "🧮"
        break
      case "synchronize":
        this.emoji += "📝"
        env.EVENT_ACTION = "pushed-to"
        break
    }

    env.PULL_ID = event.number ?? ""
    env.PULL_BRANCH = pr?.base?.ref ?? ""
    this.query = `pull/${env.PULL_ID}`

    if (!pr) return

    this.timestamp = pr.updated_at ?? pr.created_at ?? ""

    const refData = await get_branch_data(pr.head, pr.base)

    // Requested Reviewers
    let reviewers = []
    if (event?.requested_reviewer) {
      let reviewer_name = event.requested_reviewer?.login
      if (reviewer_name) {
        let reviewer_link = ""
        const member = await get_discord_member(reviewer_name)
        if (member && member?.id) {
          reviewer_link = `<@${member.id}>`
          reviewer_name = "*"
        }
        reviewer_link += `[\`${reviewer_name}\`](https://github.com/${event.requested_reviewer.login})`
        reviewers.push(reviewer_link)
      }
    }
    if (pr?.requested_reviewers) {
      for (let reviewer of pr.requested_reviewers) {
        let reviewer_name = reviewer?.login
        if (reviewer_name) {
          let reviewer_link = ""
          const member = await get_discord_member(reviewer_name)
          if (member && member?.id) {
            reviewer_link = `<@${member.id}>`
            reviewer_name = "*"
          }
          reviewer_link += `[\`${reviewer_name}\`](https://github.com/${reviewer.login})`
          reviewers.push(reviewer_link)
        }
      }
    }
    if (event?.requested_team && event?.organization) {
      let reviewer_org = event.organization.login
      let reviewer_name = event.requested_team?.slug ?? event.requested_team?.name
      if (reviewer_name) {
        let reviewer_link = ""
        const member = await get_discord_member(reviewer_name)
        if (member && member?.id) {
          reviewer_link = `<@${member.id}>`
          reviewer_name = "*"
        }
        reviewer_link += `[\`${reviewer_org}/${reviewer_name}\`](https://github.com/orgs/${reviewer_org}/teams/${reviewer_name})`
        reviewers.push(reviewer_link)
      }
    }
    if (reviewers.length > 0) {
      this.fields.push({
        name: "Reviewers",
        value: reviewers.join(", ")
      })
    }

    this.fields.push(
      {
        name: "Target",
        value: `[\`${refData.target.label.join(":")}\`](<${refData.target.url}>)`,
        inline: true
      },
      {
        name: "Target SHA",
        value: `[\`${refData.target.sha.label}\`](<${refData.target.sha.url}>)`,
        inline: true
      },
      { name: "\u200b", value: "\u200b", inline: true },
      {
        name: "Source",
        value: `[\`${refData.source.label.join(":")}\`](<${refData.source.url}>)`,
        inline: true
      },
      {
        name: "Source SHA",
        value: `[\`${refData.source.sha.label}\`](<${refData.source.sha.url}>)`,
        inline: true
      },
      { name: "\u200b", value: "\u200b", inline: true },
      {
        name: "PR ID",
        value: `[\`${env.PULL_ID}\`](<https://github.com/${env.REPO_SLUG}/${this.query}>)`,
        inline: true
      }
    )

    if (pr.head?.sha) {
      const headRepoURL = pr.head.repo?.html_url ?? `https://github.com/${env.REPO_SLUG}`

      this.fields.push(
        {
          name: "PR SHA",
          value: `[\`${pr.head.sha.substring(0, 7)}\`](<${headRepoURL}/commit/${pr.head.sha}>)`,
          inline: true
        },
        { name: "\u200b", value: "\u200b", inline: true }
      )
    }

    env.EVENT_MESSAGE = `[\`${env.PULL_ID}\`](https://github.com/${env.REPO_SLUG}/${this.query}) ${pr.title ?? "Untitled pull request"}`
  }
}

/**
 * Handles newly opened GitHub issues.
 *
 * Other `issues` actions are deliberately ignored until corresponding
 * notification behavior is added.
 */
class IssuesEvent extends GitHubEvent {
  /**
   * Matches GitHub `issues` payloads whose action is `opened`.
   * @param {object} env Normalized notification environment.
   * @param {object} event GitHub webhook payload.
   * @returns {boolean}
   */
  static matches(env, event) {
    return env.EVENT_TYPE === "issues" && event.action === "opened"
  }

  /** Populate notification data from the opened issue payload. */
  async apply() {
    const { env, event } = this
    const issue = event.issue

    this.emoji = "⚠️"

    switch (env.EVENT_ACTION) {
      case "assigned":
        this.emoji += "👤"
        break
      case "labeled":
        this.emoji += "🏷️"
        break
      case "reopened":
        this.emoji += "♻️"
        break
    }

    this.query = `issues/${issue.number}`
    this.timestamp = issue.created_at ?? ""
    env.NUM_EVENTS = 1
    env.EVENT_ACTION = "opened"
    env.EVENT_MESSAGE = `[\`#${issue.number}\`](https://github.com/${env.REPO_SLUG}/${this.query}) ${issue.title ?? "Untitled issue"}`

    // Whodunnit?
    if (issue.user?.login) {
      let opener_name = issue.user.login
      let opener_link = ""
      const member = await get_discord_member(opener_name)
      if (member && member?.id) {
        opener_link = `<@${member.id}>`
        opener_name = "*"
      }
      opener_link += `[\`${opener_name}\`](https://github.com/${issue.user.login})`
      this.fields.push({
        name: "Opened by",
        value: opener_link
      })
    }

    // Labels?
    if (issue?.labels) {
      let labels = []
      for (let label of issue.labels) {
        labels.push(
          `[\`${label.name}\`]` +
            `(https://github.com/${env.REPO_SLUG}/issues/?q=` +
            encodeURI(`state:open label:"${label.name}"`) +
            `)`
        )
      }
      this.fields.push({
        name: "Labels",
        value: labels.join(", ")
      })
    }

    // Assignees?
    if (issue?.assignees) {
      let assignees = []
      for (let assignee of issue.assignees) {
        let assignee_name = assignee.login
        let assignee_link = ""
        const member = await get_discord_member(assignee_name)
        if (member && member?.id) {
          assignee_link = `<@${member.id}>`
          assignee_name = "*"
        }
        assignee_link += `[\`${assignee_name}\`](https://github.com/${assignee.login})`
        assignees.push(assignee_link)
      }
      this.fields.push({
        name: "Assignees",
        value: assignees.join(", ")
      })
    }
  }
}

/**
 * Event handlers are checked in this order. Keep handlers with more specific
 * matching rules ahead of broader handlers if future matches overlap.
 * @type {Array<typeof GitHubEvent>}
 */
GitHubEvent.registry = [PullRequestEvent, IssuesEvent, PushEvent]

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

  env = await set_branch(env)

  // Author/Avatar
  let author = {}
  let thumbnail = { url: "" }

  // Embed Color
  let color = parseInt("0x000000", 16)

  // Set author to Sender
  if (event_manifest?.sender) {
    // Get Sender
    const sender = event_manifest.sender
    if (sender?.login) {
      // Use Sender to check for special Embed Color
      if (colors[sender.login]) {
        color = colors[sender.login]
      }
      // See if there's a Member
      const member = await get_discord_member(sender.login)
      if (member) {
        // Set Author to Member
        env = await set_author(env, {
          name: member.username,
          avatar: member.avatar
        })
      } else {
        // If no Member, set Author to Sender
        env = await set_author(env, {
          name: sender?.login,
          avatar: sender?.avatar_url
        })
      }
    }
  }

  const eventHandler = GitHubEvent.from(env, event_manifest)
  await eventHandler.apply()

  let emoji = eventHandler.emoji
  let timestamp = eventHandler.timestamp
  let query = eventHandler.query
  let fields = eventHandler.fields

  for (const commit of eventHandler.commits) {
    env.EVENT_MESSAGE += `${commit}\n`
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

  // Event Handler Time, if no timestamp yet
  if (!timestamp) {
    timestamp = eventHandler.timestamp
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
  embed_title += `${env.NUM_EVENTS} ${env.EVENT_ACTION} ${env.EVENT_TYPE}`

  if (Number(env.NUM_EVENTS) !== 1) {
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
  if (fields?.length && fields.length > 0) {
    embed.fields = fields
  }
  payload.embeds = [embed]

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
