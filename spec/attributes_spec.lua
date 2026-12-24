local xml2lua = require("xml2lua")
local tree = require("xmlhandler.tree")

local function attrs(xml)
    local handler = tree:new()
    xml2lua.parser(handler):parse(xml)
    return handler.root.a._attr
end

describe("Attribute values that look like attributes ::", function()
    it("don't create other attributes", function()
        assert.are.same({ p = 'q r="s"' }, attrs([[<a p='q r="s"'/>]]))
        assert.are.same({ f = "if (x) y='2'" }, attrs([[<a f="if (x) y='2'"/>]]))
    end)

    it("don't replace the real attributes", function()
        assert.are.same({ x = "1", note = 'set x="9"' }, attrs([[<a x="1" note='set x="9"'/>]]))
        assert.are.same({ x = "1", note = "set x='9'" }, attrs([[<a x='1' note="set x='9'"/>]]))
    end)
end)

describe("Attribute names ::", function()
    it("accept dots", function()
        assert.are.same({ ["min.x"] = "1", ["max.x"] = "2" }, attrs('<a min.x="1" max.x="2"/>'))
    end)

    it("accept UTF-8 characters", function()
        assert.are.same({ ["ação"] = "1", ["é"] = "2" }, attrs('<a ação="1" é="2"/>'))
    end)

    it("accept a single underscore", function()
        assert.are.same({ _ = "1", b = "2" }, attrs('<a _="1" b="2"/>'))
        assert.are.same({ _ = "1" }, attrs('<a _="1"/>'))
    end)

    it("accept letters, digits, hyphens, colons and underscores", function()
        assert.are.same({ x1 = "1", ["a-b"] = "2", ["xml:lang"] = "en", _c = "4" },
            attrs([[<a x1="1" a-b='2' xml:lang="en" _c='4'/>]]))
    end)
end)

describe("Attributes ::", function()
    it("accept both kinds of quote, spaces around the equal sign and empty values", function()
        assert.are.same({ x = "1", y = "2", z = "", w = "" }, attrs([[<a x = "1"
            y= '2' z="" w=''/>]]))
    end)

    it("accept the other kind of quote and equal signs in the value", function()
        assert.are.same({ b = "it's", c = 'say "hi"', d = "x=" }, attrs([[<a b="it's" c='say "hi"' d="x="/>]]))
    end)

    it("are nil when the tag doesn't have any", function()
        assert.is_nil(attrs("<a/>"))
        assert.is_nil(attrs("<a >x</a>"))
    end)
end)
