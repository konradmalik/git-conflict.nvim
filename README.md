# git-conflict.nvim

My refactored, simplified and in some cases extended version of [git-conflict](https://github.com/akinsho/git-conflict.nvim).

Main aim:

- simple, very lightweight and maintainable by me
- full control when and how it's executed

## TL;DR

Default config (no need to call setup if you're not changing the default config):

```lua
require('git-conflict').setup({
    highlights = {
        -- note that highlights need to have a bg
        -- otherwise default color will be used
        current = "DiffText",
        incoming = "DiffAdd",
        ancestor = "DiffChange",
    },
    labels = {
        current = "(Current Change)",
        incoming = "(Incoming Change)",
        ancestor = "(Base Change)",
    },
    enable_diagnostics = true,
})

```

This plugin defines a `GitConflict` `User` event that is triggered on every `M.refresh(bufnr)` that detected any conflicts.

It's useful to define other buffer-specific commands, autocommands or keymaps based on that event.

Buffers are refreshed when they are read or written, and after choosing a side. Other changes, including undoing a
choice, do not refresh highlights and diagnostics until the next write. To update them right away, call
`require("git-conflict").refresh()`.

Exemplary usage in my Neovim configuration:

```lua
local opts_with_desc = function(desc) return { desc = "[GitConflict] " .. desc } end

local choices = {
    {
        name = "Ours",
        key = "o",
        fn = "buf_conflict_choose_current",
        desc = "Choose ours (current/HEAD/LOCAL)",
    },
    {
        name = "Theirs",
        key = "t",
        fn = "buf_conflict_choose_incoming",
        desc = "Choose theirs (incoming/REMOTE)",
    },
    { name = "Both", key = "b", fn = "buf_conflict_choose_both", desc = "Choose both" },
    { name = "None", key = "n", fn = "buf_conflict_choose_none", desc = "Choose none" },
}

vim.keymap.set(
    "n",
    "]x",
    require("git-conflict.commands").buf_next_conflict,
    opts_with_desc("Next Conflict")
)
vim.keymap.set(
    "n",
    "[x",
    require("git-conflict.commands").buf_prev_conflict,
    opts_with_desc("Previous Conflict")
)
vim.keymap.set(
    "n",
    "<leader>xq",
    require("git-conflict.commands").send_conflicts_to_qf,
    opts_with_desc("Send repo conflicts to QF")
)

vim.api.nvim_create_autocmd("User", {
    group = vim.api.nvim_create_augroup("OnGitConflict", { clear = true }),
    pattern = "GitConflict",
    callback = function(args)
        local buf = args.data.buf
        for _, choice in ipairs(choices) do
            local function choose() require("git-conflict.commands")[choice.fn](buf) end
            local opts = opts_with_desc(choice.desc)
            vim.api.nvim_buf_create_user_command(buf, "ConflictChoose" .. choice.name, choose, opts)
            opts.buffer = buf
            vim.keymap.set("n", "<localleader>c" .. choice.key, choose, opts)
        end
    end,
})
```

## Notable features:

- publishes `GitConflict` `User` autocommand for easy integration
- creates diagnostics for conflicts
- commands (see `commands.lua`)
    - jump to prev/next conflict
    - choose ours/theirs/both versions
    - send conflicts in current repo to a QF list

See the code for more details.

Notably the module returned in `init.lua` should be self-explanatory.
Useful functions can be imported and used via `require("git-conflict.commands")`.

## Development

Enter the devshell with `nix develop` (or direnv, see `.envrc`). It links a generated `.luarc.json` for
lua-language-server.

```bash
$ nix fmt
$ nix flake check
```

`nix fmt` formats everything through treefmt (`treefmt.nix`). `nix flake check` covers formatting, shellcheck,
luacheck, and the tests (busted using nvim as an interpreter). In the devshell, `busted --lua=nlua` runs the tests
directly.
