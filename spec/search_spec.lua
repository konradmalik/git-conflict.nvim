local search = require("git-conflict.search")

describe("search", function()
    it("parses git grep output", function()
        -- act
        local actual_items = search.to_qf_items({ "dir/file.lua\0003\0<<<<<<< a:12:b" }, "/repo")

        -- assert
        assert.are.same({
            {
                filename = "/repo/dir/file.lua",
                lnum = 3,
                text = "Conflict marker",
                type = "E",
            },
        }, actual_items)
    end)

    it("keeps special characters in filenames", function()
        -- act
        local actual_items = search.to_qf_items({ "zażółć:12:.lua\0003\0<<<<<<< a" }, "/repo")

        -- assert
        assert.are.same("/repo/zażółć:12:.lua", actual_items[1].filename)
        assert.are.same(3, actual_items[1].lnum)
    end)
end)
