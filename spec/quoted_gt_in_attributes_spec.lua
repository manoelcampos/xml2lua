local xml2lua = require("xml2lua")
local tree = require("xmlhandler.tree")

local function parse(xml)
    local handler = tree:new()
    xml2lua.parser(handler):parse(xml)
    return handler.root
end

-- Issue #109
describe("Character > inside attribute values ::", function()
    it("does not end a self-closing tag", function()
        local root = parse('<enumdefine><enumitem ename="Test1" /><enumitem ename="test2>=1" /></enumdefine>')

        assert.are.same({ { _attr = { ename = "Test1" } }, { _attr = { ename = "test2>=1" } } }, root.enumdefine.enumitem)
    end)

    it("does not end an opening tag", function()
        assert.are.same({ a = { "text", _attr = { b = "1>2" } } }, parse('<a b="1>2">text</a>'))
    end)

    it("is accepted between single quotes", function()
        assert.are.same({ a = { "text", _attr = { b = "1>2" } } }, parse("<a b='1>2'>text</a>"))
    end)

    it("is accepted more than once, in any attribute", function()
        local root = parse([[<a b=">>" c='x > "y" > z' d="it's > 1">text</a>]])

        assert.are.same({ b = ">>", c = 'x > "y" > z', d = "it's > 1" }, root.a._attr)
    end)

    it("keeps a slash before it", function()
        assert.are.same({ a = { _attr = { b = "x/>y", c = "/>" } } }, parse('<a b="x/>y" c="/>"/>'))
    end)

    it("does not swallow the following tags", function()
        assert.are.same({ r = { a = { _attr = { x = ">" } }, b = "t" } }, parse('<r><a x=">"/><b>t</b></r>'))
    end)

    it("gives the handler the position where the tag really ends", function()
        local first, last
        local handler = { starttag = function(_, _, s, e) first, last = s, e end, endtag = function() end }
        xml2lua.parser(handler):parse('<a b=">"/>')

        assert.are.same({ 1, 10 }, { first, last })
    end)
end)

describe("Attribute values without > ::", function()
    -- Issue #8
    it("accept an equal sign before the closing quote", function()
        assert.are.same({ a = { "text", _attr = { b = "x=", c = "y==" } } }, parse([[<a b="x=" c='y=='>text</a>]]))
    end)

    it("accept the other kind of quote", function()
        assert.are.same({ a = { "text", _attr = { b = "it's", c = 'say "hi"' } } }, parse([[<a b="it's" c='say "hi"'>text</a>]]))
    end)
end)

describe("Quote that doesn't start an attribute value ::", function()
    it("is still ignored", function()
        assert.are.same({ a = { "text", _attr = { b = "x" } } }, parse('<a b="x"">text</a>'))
    end)
end)

describe("Attribute value without the closing quote ::", function()
    it("is reported as an error", function()
        for _, xml in ipairs({ '<a b="x>text</a>', "<a b='x>text</a>", '<a b="x' .. "'>text</a>" }) do
            local ok, message = pcall(parse, xml)

            assert.is_false(ok)
            assert.is.truthy(string.find(message, "Error Parsing XML", 1, true), message)
        end
    end)

    it("doesn't take the following tags as part of the value", function()
        for _, xml in ipairs({ '<r><a b="x>t</a><c d="y"/></r>', "<r><a b='x>t</a><c d='y'/></r>" }) do
            local ok, message = pcall(parse, xml)
            assert.is_false(ok)
            assert.is.truthy(string.find(message, "Error Parsing XML [char=4]", 1, true), message)
        end
    end)

    it("is still ignored when the error handler doesn't stop the parser", function()
        for _, xml in ipairs({ '<r><a b="x>t</a><c d="y"/></r>', "<r><a b='x>t</a><c d='y'/></r>" }) do
            local handler, errors = tree:new(), 0
            local parser = xml2lua.parser(handler)
            parser.options.errorHandler = function() errors = errors + 1 end
            parser:parse(xml)

            assert.is.equals(1, errors)
            assert.are.same({ r = { a = "t", c = { _attr = { d = "y" } } } }, handler.root)
        end
    end)
end)
