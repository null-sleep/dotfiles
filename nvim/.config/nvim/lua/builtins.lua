-- builtins.lua — Common built-in normal mode commands not covered by which-key presets.
--
-- Which-key presets (operators, motions, text objects, z/g/window/nav) cover
-- ~160 entries but miss fundamental editing commands. Neovim has no API to
-- enumerate built-in commands (they're hardcoded in C, not keymaps).
--
-- Descriptions sourced from :help normal-index ($VIMRUNTIME/doc/index.txt).
-- To verify or update: run `:help normal-index` and compare.
--
-- The `group` field mirrors which-key group labels and is included in the
-- search text so e.g. typing "scroll" finds all scrolling commands.
--
-- Entries carrying a `scope` are not built-ins at all — they're the only other
-- registry <leader>sk reads, for keys that live somewhere other than a real
-- nvim keymap (a picker, a panel, or Ghostty itself). Each block below says why
-- it's here.

return {
  { lhs = 'u',      group = 'Undo/Redo',           desc = 'Undo changes' },
  { lhs = 'U',      group = 'Undo/Redo',           desc = 'Undo all latest changes on one line' },
  { lhs = '<C-r>',  group = 'Undo/Redo',           desc = 'Redo changes which were undone with u' },
  -- Not built-ins: picker-local maps from the <leader>uu undo picker, listed
  -- here because that's the only registry <leader>sk reads besides real
  -- keymaps — and "how do I get a deleted line back" is an undo question, so
  -- this is where you'd look for them. The `scope` field tags them so
  -- <leader>sk's scope column names which picker they're confined to.
  { lhs = '<C-y>',   group = 'Undo/Redo', scope = 'undo', desc = 'Yank the added lines of an undo state, without restoring it' },
  { lhs = '<C-S-Y>', group = 'Undo/Redo', scope = 'undo', desc = 'Yank the removed lines of an undo state, without restoring it' },

  -- Also not built-ins: the custom action keys available in *any* snacks picker
  -- (scope 'picker'), mirrored from GUIDE.md's "Inside a picker" table — defined
  -- in picker.lua's win.input.keys. Several overload chords that mean something
  -- else outside a picker (<C-y> scroll, <C-x> decrement, <C-l> move-split); the
  -- <leader>sk merge keys on (lhs, scope), so each meaning gets its own row.
  { lhs = '<C-y>',   group = 'Yank',     scope = 'picker', desc = 'Copy the item path, cwd-relative (with :line on positioned rows)' },
  { lhs = '<C-S-Y>', group = 'Yank',     scope = 'picker', desc = 'Copy the item path, absolute (with :line on positioned rows)' },
  { lhs = '<C-S-U>', group = 'Yank',     scope = 'picker', desc = 'Copy the item GitHub permalink (HEAD-pinned)' },
  { lhs = '<C-q>',   group = 'Quickfix', scope = 'picker', desc = 'Send the selection (or all results) to the quickfix list' },
  { lhs = '<C-l>',   group = 'Quickfix', scope = 'picker', desc = 'Send the selection (or all results) to the location list' },
  { lhs = '<C-x>',   group = 'Delete',   scope = 'picker', desc = 'Delete/kill the item under the cursor (where the source supports it)' },
  { lhs = '<C-CR>',  group = 'AI',       scope = 'picker', desc = 'Send the selection to the sidekick AI CLI' },

  { lhs = 'p',      group = 'Put',                 desc = 'Put text after cursor' },
  { lhs = 'P',      group = 'Put',                 desc = 'Put text before cursor' },

  { lhs = 'x',      group = 'Delete/Substitute',   desc = 'Delete N characters under and after cursor' },
  { lhs = 'X',      group = 'Delete/Substitute',   desc = 'Delete N characters before cursor' },
  { lhs = 's',      group = 'Delete/Substitute',   desc = 'Substitute N characters and start insert' },
  { lhs = 'S',      group = 'Delete/Substitute',   desc = 'Substitute N lines and start insert (cc)' },

  { lhs = 'J',      group = 'Line operations',     desc = 'Join N lines' },
  { lhs = 'dd',     group = 'Line operations',     desc = 'Delete N lines' },
  { lhs = 'cc',     group = 'Line operations',     desc = 'Delete N lines and start insert' },
  { lhs = 'yy',     group = 'Line operations',     desc = 'Yank N lines' },
  { lhs = '>>',     group = 'Line operations',     desc = 'Shift N lines one shiftwidth right' },
  { lhs = '<<',     group = 'Line operations',     desc = 'Shift N lines one shiftwidth left' },
  { lhs = '==',     group = 'Line operations',     desc = 'Filter N lines through indent' },
  { lhs = '!!',     group = 'Line operations',     desc = 'Filter N lines through external command' },

  { lhs = 'i',      group = 'Insert',              desc = 'Insert text before cursor' },
  { lhs = 'I',      group = 'Insert',              desc = 'Insert text before first non-blank on line' },
  { lhs = 'a',      group = 'Insert',              desc = 'Append text after cursor' },
  { lhs = 'A',      group = 'Insert',              desc = 'Append text at end of line' },
  { lhs = 'o',      group = 'Insert',              desc = 'Open new line below and insert' },
  { lhs = 'O',      group = 'Insert',              desc = 'Open new line above and insert' },
  { lhs = 'R',      group = 'Insert',              desc = 'Enter replace mode' },

  { lhs = '.',      group = 'Repeat/Macro',        desc = 'Repeat last change' },
  { lhs = 'q',      group = 'Repeat/Macro',        desc = 'Record/stop recording into register' },
  { lhs = '@',      group = 'Repeat/Macro',        desc = 'Execute register contents' },
  { lhs = '@@',     group = 'Repeat/Macro',        desc = 'Repeat previous @{register}' },

  -- 0.13 multicursor (:help multicursor). Clearing is <Esc> here, not the
  -- stock <C-l> — see keymaps.lua.
  { lhs = 'Q',      group = 'Multicursor',         desc = 'Toggle a cursor here (visual: one per line)' },
  { lhs = 'zq',     group = 'Multicursor',         desc = 'Place cursors at every target of a motion (zq* = every match)' },
  { lhs = 'q=',     group = 'Multicursor',         desc = 'Toggle follow mode: motions move every cursor' },
  { lhs = 'gQ',     group = 'Multicursor',         desc = 'Restore the last cleared cursors' },

  { lhs = 'n',      group = 'Search',              desc = 'Repeat last search forward' },
  { lhs = 'N',      group = 'Search',              desc = 'Repeat last search backward' },
  { lhs = '*',      group = 'Search',              desc = 'Search forward for word under cursor' },
  { lhs = '#',      group = 'Search',              desc = 'Search backward for word under cursor' },
  { lhs = '&',      group = 'Search',              desc = 'Repeat last :s substitution' },

  { lhs = 'm',      group = 'Marks',               desc = 'Set mark at cursor position' },

  { lhs = '<C-d>',  group = 'Scrolling',           desc = 'Scroll down N lines (default: half screen)' },
  { lhs = '<C-u>',  group = 'Scrolling',           desc = 'Scroll up N lines (default: half screen)' },
  { lhs = '<C-f>',  group = 'Scrolling',           desc = 'Scroll N screens forward' },
  { lhs = '<C-b>',  group = 'Scrolling',           desc = 'Scroll N screens backward' },
  { lhs = '<C-e>',  group = 'Scrolling',           desc = 'Scroll window N lines downward' },
  { lhs = '<C-y>',  group = 'Scrolling',           desc = 'Scroll window N lines upward' },

  { lhs = '<C-o>',  group = 'Jump list/Tags',      desc = 'Go to N older entry in jump list' },
  { lhs = '<C-i>',  group = 'Jump list/Tags',      desc = 'Go to N newer entry in jump list (same as Tab)' },
  { lhs = '<C-t>',  group = 'Jump list/Tags',      desc = 'Jump to N older tag in tag list' },
  { lhs = '<C-]>',  group = 'Jump list/Tags',      desc = 'Jump to tag under cursor' },

  { lhs = 'K',      group = 'Help',                desc = 'Look up keyword under cursor' },
  { lhs = 'D',      group = 'Operator shortcuts',  desc = 'Delete to end of line (synonym for d$)' },
  { lhs = 'C',      group = 'Operator shortcuts',  desc = 'Change to end of line (synonym for c$)' },
  { lhs = 'Y',      group = 'Operator shortcuts',  desc = 'Yank N lines (mapped to y$ by default)' },
  { lhs = '<C-a>',  group = 'Increment/Decrement', desc = 'Add N to number at/after cursor' },
  { lhs = '<C-x>',  group = 'Increment/Decrement', desc = 'Subtract N from number at/after cursor' },

  { lhs = '<C-g>',  group = 'Display',             desc = 'Display current file name and position' },
  { lhs = '<C-l>',  group = 'Display',             desc = 'Redraw screen' },

  { lhs = '<C-v>',  group = 'Visual',              desc = 'Start blockwise visual mode' },

  { lhs = '+',      group = 'Line navigation',     desc = 'Cursor to first non-blank N lines lower' },
  { lhs = '-',      group = 'Line navigation',     desc = 'Cursor to first non-blank N lines higher' },
  { lhs = '_',      group = 'Line navigation',     desc = 'Cursor to first non-blank N-1 lines lower' },
  { lhs = '|',      group = 'Line navigation',     desc = 'Cursor to column N' },

  { lhs = '(',      group = 'Sentence/Paragraph',  desc = 'Cursor N sentences backward' },
  { lhs = ')',      group = 'Sentence/Paragraph',  desc = 'Cursor N sentences forward' },

  { lhs = 'do',     group = 'Diff',                desc = 'Diff obtain (same as :diffget)' },
  { lhs = 'dp',     group = 'Diff',                desc = 'Diff put (same as :diffput)' },

  { lhs = ':',      group = 'Command-line',        desc = 'Start entering an Ex command' },
  { lhs = 'q:',     group = 'Command-line',        desc = 'Edit Ex command-line in command-line window' },
  { lhs = 'q/',     group = 'Command-line',        desc = 'Edit search forward in command-line window' },
  { lhs = 'q?',     group = 'Command-line',        desc = 'Edit search backward in command-line window' },
  { lhs = '@:',     group = 'Command-line',        desc = 'Repeat previous Ex command N times' },

  { lhs = '<C-^>',  group = 'Buffer',              desc = 'Edit alternate file' },
  { lhs = '<C-c>',  group = 'Process',             desc = 'Interrupt current command' },
  { lhs = '<C-z>',  group = 'Process',             desc = 'Suspend program' },

  { lhs = 'ZZ',     group = 'Save/Quit',           desc = 'Write if changed and close window' },
  { lhs = 'ZQ',     group = 'Save/Quit',           desc = 'Close window without writing' },

  { lhs = 'gJ',     group = 'Go to',               desc = 'Join lines without inserting space' },
  { lhs = 'gd',     group = 'Go to',               desc = 'Go to local definition of word under cursor' },
  { lhs = 'gD',     group = 'Go to',               desc = 'Go to global definition of word under cursor' },
  { lhs = 'ga',     group = 'Go to',               desc = 'Print ascii value of character under cursor' },
  { lhs = 'g&',     group = 'Go to',               desc = 'Repeat last :s on all lines' },
  { lhs = 'gq',     group = 'Go to',               desc = 'Format text with motion' },

  { lhs = 'gc',     group = 'Comment',             desc = 'Toggle comment with motion (e.g. gcip, gc3j)' },
  { lhs = 'gcc',    group = 'Comment',             desc = 'Toggle comment on current line' },

  { lhs = 'dw',     group = 'Delete combos',       desc = 'Delete to next word boundary' },
  { lhs = 'diw',    group = 'Delete combos',       desc = 'Delete inner word' },
  { lhs = 'daw',    group = 'Delete combos',       desc = 'Delete a word (including surrounding space)' },
  { lhs = 'di"',    group = 'Delete combos',       desc = 'Delete inside double quotes' },
  { lhs = "di'",    group = 'Delete combos',       desc = 'Delete inside single quotes' },
  { lhs = 'di(',    group = 'Delete combos',       desc = 'Delete inside parentheses' },
  { lhs = 'da(',    group = 'Delete combos',       desc = 'Delete around parentheses' },
  { lhs = 'di{',    group = 'Delete combos',       desc = 'Delete inside curly braces' },
  { lhs = 'dip',    group = 'Delete combos',       desc = 'Delete inner paragraph' },

  { lhs = 'cw',     group = 'Change combos',       desc = 'Change to next word boundary' },
  { lhs = 'ciw',    group = 'Change combos',       desc = 'Change inner word' },
  { lhs = 'caw',    group = 'Change combos',       desc = 'Change a word (including surrounding space)' },
  { lhs = 'ci"',    group = 'Change combos',       desc = 'Change inside double quotes' },
  { lhs = "ci'",    group = 'Change combos',       desc = 'Change inside single quotes' },
  { lhs = 'ci(',    group = 'Change combos',       desc = 'Change inside parentheses' },
  { lhs = 'ca(',    group = 'Change combos',       desc = 'Change around parentheses' },
  { lhs = 'ci{',    group = 'Change combos',       desc = 'Change inside curly braces' },
  { lhs = 'cip',    group = 'Change combos',       desc = 'Change inner paragraph' },

  { lhs = 'yw',     group = 'Yank combos',         desc = 'Yank to next word boundary' },
  { lhs = 'yiw',    group = 'Yank combos',         desc = 'Yank inner word' },
  { lhs = 'yaw',    group = 'Yank combos',         desc = 'Yank a word (including surrounding space)' },
  { lhs = 'yip',    group = 'Yank combos',         desc = 'Yank inner paragraph' },

  { lhs = ':vs<CR>',   group = 'Split/Window',        desc = 'Split window vertically with current buffer' },
  { lhs = ':q<CR>',    group = 'Split/Window',        desc = 'Quit current window/split' },
  { lhs = ':only<CR>', group = 'Split/Window',        desc = 'Close all windows except current' },

  { lhs = 'jj',        group = 'Insert Mode',         desc = 'Exit insert mode (alternative to Escape)' },

  { lhs = 'g?',   group = 'Explorer',  scope = 'tree', desc = 'Show all nvim-tree keybindings' },

  -- Ghostty's own macOS keys (scope 'ghostty'), mirrored from README's
  -- `## Ghostty` → `### Keymaps` table. Deliberately leaking another app's
  -- bindings into nvim's picker: Ghostty is the primary terminal, so nvim is
  -- always open in it and <leader>sk is the fastest place to look a chord up.
  -- The scope tags them so the context column reads 'ghostty' and <CR>
  -- reports instead of firing the chord's nvim meaning. Notation is
  -- Ghostty's/README's (Cmd+D), not nvim's (<D-d>) — these are not nvim
  -- keymaps and shouldn't look like it. Shift+Enter and Cmd+Ctrl+T aren't
  -- mirrored on purpose: setup facts, not chords you reach for <leader>sk for.
  { lhs = 'Cmd+D',            group = 'Ghostty > Splits', scope = 'ghostty', desc = 'Split right' },
  { lhs = 'Cmd+Shift+D',      group = 'Ghostty > Splits', scope = 'ghostty', desc = 'Split down' },
  { lhs = 'Cmd+[',            group = 'Ghostty > Splits', scope = 'ghostty', desc = 'Focus previous split' },
  { lhs = 'Cmd+]',            group = 'Ghostty > Splits', scope = 'ghostty', desc = 'Focus next split' },
  { lhs = 'Cmd+Option+Arrow', group = 'Ghostty > Splits', scope = 'ghostty', desc = 'Focus the split in that direction' },
  { lhs = 'Cmd+Ctrl+Arrow',   group = 'Ghostty > Splits', scope = 'ghostty', desc = 'Resize the split in that direction' },

  { lhs = 'Cmd+T',            group = 'Ghostty > Tabs',   scope = 'ghostty', desc = 'New tab' },
  { lhs = 'Cmd+W',            group = 'Ghostty > Tabs',   scope = 'ghostty', desc = 'Close the current split/tab' },
  { lhs = 'Cmd+1-8',          group = 'Ghostty > Tabs',   scope = 'ghostty', desc = 'Jump to tab by number' },
  { lhs = 'Cmd+9',            group = 'Ghostty > Tabs',   scope = 'ghostty', desc = 'Jump to the last tab (not tab 9)' },
  { lhs = 'Cmd+Shift+[',      group = 'Ghostty > Tabs',   scope = 'ghostty', desc = 'Previous tab (cycle)' },
  { lhs = 'Cmd+Shift+]',      group = 'Ghostty > Tabs',   scope = 'ghostty', desc = 'Next tab (cycle)' },
  { lhs = 'Ctrl+Shift+Tab',   group = 'Ghostty > Tabs',   scope = 'ghostty', desc = 'Previous tab (cycle) — second binding' },
  { lhs = 'Ctrl+Tab',         group = 'Ghostty > Tabs',   scope = 'ghostty', desc = 'Next tab (cycle) — second binding' },

  { lhs = 'Cmd+Shift+,',      group = 'Ghostty > Config', scope = 'ghostty', desc = 'Reload the Ghostty config' },

  { lhs = ']s',   group = 'Spell',  desc = 'Next misspelled word' },
  { lhs = '[s',   group = 'Spell',  desc = 'Previous misspelled word' },
  { lhs = 'zg',   group = 'Spell',  desc = 'Add word under cursor to dictionary' },
  { lhs = 'zw',   group = 'Spell',  desc = 'Mark word under cursor as misspelled' },
  { lhs = 'z=',   group = 'Spell',  desc = 'Suggest corrections for word under cursor' },
  { lhs = '1z=',  group = 'Spell',  desc = 'Accept top spelling suggestion (no menu)' },
}
