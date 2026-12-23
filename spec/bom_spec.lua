local xml2lua = require("xml2lua")
local tree = require("xmlhandler.tree")

-- UTF-8 encoded byte order mark (U+FEFF)
local BOM = "\239\187\191"

local function parse(xml)
    local handler = tree:new()
    local parser = xml2lua.parser(handler)
    parser:parse(xml)
    return handler.root
end

describe("UTF-8 byte order mark", function()
    it("is skipped before the XML declaration", function()
        local xml = '<?xml version="1.0" encoding="utf-8"?><root><a>1</a></root>'
        assert.same(parse(xml), parse(BOM .. xml))
    end)

    it("is skipped when there is no XML declaration", function()
        local xml = '<root><a>1</a></root>'
        assert.same(parse(xml), parse(BOM .. xml))
    end)
end)
