-- gitui.lua — Neogit, a Magit-style git operations dashboard.
--
-- Named gitui.lua rather than neogit.lua: the plugin's own Lua module is also
-- called `neogit`, so a topic module named the same would shadow it and make
-- `require('neogit')` below recurse into itself (E5113 "loop ... loading
-- module 'neogit'"). Same reasoning as outline.lua wrapping aerial.nvim and
-- filetree.lua wrapping nvim-tree.lua under a descriptive, non-colliding name.
--
-- This is a transient, on-demand status buffer (open, stage/commit/push, close),
-- NOT an always-on window — the persistent gutter signs stay owned by gitsigns
-- (lua/git.lua). disable_signs below keeps Neogit from drawing its own gutter
-- signs on top of gitsigns'.
--
-- Deps already satisfied elsewhere: plenary.nvim (plugins.lua) and snacks.nvim
-- (picker.lua) for the selection menus; mini.icons mocks nvim-web-devicons
-- (init.lua) for file icons. diffview-plus.nvim (maintained fork of
-- diffview.nvim, same `diffview` module) is the one new dependency, added
-- purely for its rich side-by-side diff view via integrations.diffview.
vim.cmd.packadd('diffview-plus.nvim')
vim.cmd.packadd('neogit')

require('diffview').setup({
  -- Off: reopening diff tabs on <leader>qs isn't wanted, and it drops a
  -- <session>.diffview.json beside each session that cleanup.lua (which only
  -- matches *.vim) would never prune.
  restore_session = false,
})

require('neogit').setup({
  kind = 'tab',                 -- own tab page; per-view, so commit/log keep their own defaults.
                                 -- Never disturbs nvim-tree/aerial sidebars, toggleterm floats,
                                 -- or sidekick splits — closing restores the prior layout.
  -- kind = 'floating',         -- ALT (disabled): centered floating overlay instead of a tab
  graph_style = 'unicode',      -- portable pretty commit graph (no kitty graphics protocol needed)
  disable_signs = true,         -- gitsigns owns the gutter (see git.lua)
  integrations = {
    snacks = true,              -- snacks-backed selection menus (branches, commits, ...)
    diffview  = true,           -- rich diffs via diffview instead of Neogit's inline-only view
  },
})

-- <leader>G maps — mnemonics mirror the zsh git aliases (~/.zshrc_config.zsh) so
-- muscle memory transfers: gc/gp/gu/gl/gd/gb/gr/gw. open({}) opens the status
-- buffer; open({ '<popup>' }) opens a popup directly (verified against Neogit
-- source: the name is used verbatim as the neogit.popups.<name> module — no
-- alias table, no '_popup' suffix).
local function nmap(lhs, arg, desc)
  vim.keymap.set('n', lhs, function() require('neogit').open(arg) end, { desc = desc })
end
nmap('<leader>Gg', {},             'Git: Neogit status')
nmap('<leader>Gc', { 'commit' },   'Git: commit')     -- ≈ gc
nmap('<leader>Gp', { 'push' },     'Git: push')       -- ≈ gp
nmap('<leader>Gu', { 'pull' },     'Git: pull')       -- ≈ gu (shell: gu=pull, gp=push)
nmap('<leader>Gl', { 'log' },      'Git: log')        -- ≈ gl
nmap('<leader>Gd', { 'diff' },     'Git: diff')       -- ≈ gd
nmap('<leader>Gb', { 'branch' },   'Git: branch')     -- ≈ gcb / gnb
nmap('<leader>Gr', { 'rebase' },   'Git: rebase')     -- ≈ grb
nmap('<leader>Gw', { 'worktree' }, 'Git: worktree')   -- ≈ gw

-- Mirrors <leader>vq (diffview close, below). Neogit's status buffer already
-- closes on plain 'q'; this is just the leader-namespaced equivalent so both
-- git views close the same way.
vim.keymap.set('n', '<leader>Gq', function() require('neogit').close() end,
  { desc = 'Git: close status' })

-- Not mapped but reachable by one keystroke inside the status buffer:
-- s stage, u unstage, x discard, Z stash, P push, ? help, etc.

-- ALT (disabled): open the status buffer in a floating overlay without changing
-- the default tab binding. open() accepts a per-call `kind` (verified vs source).
-- Uncomment to enable a floating opener alongside <leader>Gg.
-- nmap('<leader>GG', { kind = 'floating' }, 'Git: status (floating)')

-- <leader>v maps — diffview direct entry points, kept in their own group
-- rather than folded into <leader>G* so Neogit's popups and diffview's views
-- stay visually distinct in which-key. require('diffview') is safe to call
-- top-level here: packadd('diffview-plus.nvim') already ran above.
--
-- <leader>vc (below) cycles the 2-way layout between diff2_horizontal
-- (side-by-side) and diff2_vertical (stacked) — same as the default g<C-x>,
-- just easier to reach. The fork also has a unified single-pane layout,
-- `diff1_inline`; add it to view.cycle_layouts.default in setup() above to put
-- it in the cycle. Neogit's status buffer (<leader>Gg, then <tab> on a file)
-- gives an inline diff too, independent of diffview.
local dv = require('diffview')

-- Remote-tracking base ref, e.g. 'origin/main' — never hardcode 'main'.
-- Mirrors the zsh git_base_branch() (~/.zshrc_config.zsh) so <leader>vp agrees
-- with the gdm shell alias about what "the base branch" is: fast local ref
-- first, network fallback second. Unlike the zsh version there is no final
-- 'main' fallback — silently guessing the base branch is worse than aborting.
local function base_ref()
  local out = vim.fn.systemlist({ 'git', 'symbolic-ref', 'refs/remotes/origin/HEAD' })
  if vim.v.shell_error == 0 and out[1] then
    return (out[1]:gsub('^refs/remotes/', ''))  -- 'refs/remotes/origin/main' -> 'origin/main'
  end
  -- Local ref not populated (git remote set-head origin --auto never run) —
  -- ask the remote directly, same as git_base_branch()'s slow path. This is
  -- a network call; the 3s timeout bounds how long <leader>vp can freeze the
  -- UI on a slow/absent remote (timeout kills the process → non-zero code →
  -- falls through to the warn below).
  local res = vim.system({ 'git', 'remote', 'show', 'origin' }, { text = true, timeout = 3000 }):wait()
  if res.code == 0 and res.stdout then
    local branch = res.stdout:match('HEAD branch:%s*(%S+)')
    if branch then return 'origin/' .. branch end
  end
  vim.notify("diffview: could not detect base branch — run 'git remote set-head origin --auto'",
    vim.log.levels.WARN)
  return nil
end

-- Resolve "how many commits back" for the range-based maps below. A count
-- prefix wins (5<leader>vn -> 5); with no count, prompt instead — starting
-- empty rather than defaulting to some arbitrary N. Empty/non-numeric input
-- cancels silently, same spirit as titling.lua's vim.ui.input cancel guard.
local function with_n(cb)
  local n = vim.v.count  -- 0 when no count was typed
  if n > 0 then return cb(n) end
  vim.ui.input({ prompt = 'Commits back: ' }, function(input)
    local num = tonumber(input)
    if not num or num < 1 then return end
    cb(math.floor(num))
  end)
end

vim.keymap.set('n', '<leader>vv', function() dv.open({}) end,
  { desc = 'Diffview: uncommitted changes' })
vim.keymap.set('n', '<leader>vc', function() require('diffview.actions').cycle_layout() end,
  { desc = 'Diffview: cycle layout (side-by-side/stacked)' })
  -- Leader-namespaced alternative to the default g<C-x>. No-ops outside a
  -- diffview view (cycle_layout checks lib.get_current_view() itself), so
  -- this is safe to leave mapped globally rather than buffer-local.
vim.keymap.set('n', '<leader>vp', function()
  local base = base_ref()
  if base then dv.open({ base .. '...HEAD' }) end
end, { desc = 'Diffview: PR vs base branch' })
vim.keymap.set('n', '<leader>vn', function()
  with_n(function(n) dv.open({ ('HEAD~%d..HEAD'):format(n) }) end)
end, { desc = 'Diffview: last N commits (squashed)' })
vim.keymap.set('n', '<leader>vh', function()
  with_n(function(n) dv.file_history(nil, { ('--range=HEAD~%d..HEAD'):format(n) }) end)
end, { desc = 'Diffview: walk last N commits' })
vim.keymap.set('n', '<leader>vf', function()
  dv.file_history(nil, { vim.fn.expand('%:p') })
end, { desc = 'Diffview: current file history' })
vim.keymap.set('n', '<leader>vq', function() dv.close() end,
  { desc = 'Diffview: close' })
