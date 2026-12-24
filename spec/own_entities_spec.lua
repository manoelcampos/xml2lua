local xml2lua = require("xml2lua")
local tree = require("xmlhandler.tree")

local function parse(xml, entities)
    local handler = tree:new()
    local parser = xml2lua.parser(handler)
    parser._ENTITIES = entities
    parser:parse(xml)
    return handler.root
end

describe("Parser with its own _ENTITIES table ::", function()
    it("keeps &amp; when the table doesn't have it", function()
        assert.are.same({ a = "&amp; (c) &lt;" }, parse("<a>&amp; &copy; &lt;</a>", { ["&copy;"] = "(c)" }))
    end)

    it("expands &amp; when the table has it", function()
        assert.are.same({ a = "& (c) &lt;" }, parse("<a>&amp; &copy; &lt;</a>", { ["&copy;"] = "(c)", ["&amp;"] = "&" }))
    end)
end)
