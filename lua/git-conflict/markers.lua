-- markers are exactly 7 characters long, git uses longer ones for conflicts nested in the ancestor section
return {
    -- lua patterns
    conflict_start = "^<<<<<<<%f[^<]",
    conflict_middle = "^=======$",
    conflict_end = "^>>>>>>>%f[^>]",
    conflict_ancestor = "^|||||||%f[^|]",
    -- conflict_start in other dialects
    conflict_start_vim = [[^<<<<<<<<\@!]],
    conflict_start_ere = "^<<<<<<<([^<]|$)",
}
