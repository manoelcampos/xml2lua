local xml2lua = require("xml2lua")
local tree = require("xmlhandler.tree")

local function parse(subHyphens)
    local handler = tree:new()
    local parser = xml2lua.parser(handler)
    if subHyphens ~= nil then
        parser.options.subHyphens = subHyphens
    end
    parser:parse("<my-tag/>")
    return handler.root
end

describe("subHyphens parser option", function()
    it("preserves hyphens by default", function()
        assert.same({ ["my-tag"] = {} }, parse())
    end)

    it("preserves hyphens when explicitly disabled", function()
        assert.same({ ["my-tag"] = {} }, parse(false))
    end)

    it("replaces hyphens with underscores when enabled", function()
        assert.same({ my_tag = {} }, parse(true))
    end)
end)
