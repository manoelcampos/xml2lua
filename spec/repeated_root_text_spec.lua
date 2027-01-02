local xml2lua = require("xml2lua")
local handler = require("xmlhandler.tree")

local function parse(xml)
    local tree = handler:new()
    xml2lua.parser(tree):parse(xml)
    return tree.root
end

describe("Repeated root tags with text ::", function()
    it("keeps the text of each tag", function()
        assert.are.same({a = {"x", "y", "z"}}, parse("<a>x</a><a>y</a><a>z</a>"))
    end)

    it("keeps a tag with attributes and text separate from the next one", function()
        assert.are.same({a = {{_attr = {id = "1"}, "x"}, "y"}}, parse('<a id="1">x</a><a>y</a>'))
    end)
end)
