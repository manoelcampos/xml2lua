local xml2lua = require("xml2lua")
local tree = require("xmlhandler.tree")

local function parse(xml)
    local handler = tree:new()
    xml2lua.parser(handler):parse(xml)
    return handler.root
end

describe("toXml escaping ::", function()
    it("escapes reserved characters in text values", function()
        assert.is.equals("<a>x &lt; y &amp;&amp; y &gt; z</a>", xml2lua.toXml({ a = "x < y && y > z" }))
    end)

    it("escapes quotes in text values", function()
        assert.is.equals("<a>&quot;hi&quot; &apos;there&apos;</a>", xml2lua.toXml({ a = [["hi" 'there']] }))
    end)

    it("escapes reserved characters in attribute values", function()
        local xml = xml2lua.toXml({ a = { _attr = { b = [[1 < 2 & "q"]] } } })
        assert.is.equals('<a b="1 &lt; 2 &amp; &quot;q&quot;"/>', xml)
    end)

    it("escapes an existing entity only once", function()
        assert.is.equals("<a>&amp;lt;</a>", xml2lua.toXml({ a = "&lt;" }))
    end)

    it("writes number and boolean attribute values", function()
        assert.is.equals('<a b="true"/>', xml2lua.toXml({ a = { _attr = { b = true } } }))
        assert.is.equals('<a b="5"/>', xml2lua.toXml({ a = { _attr = { b = 5 } } }))
    end)

    it("keeps values without reserved characters unchanged", function()
        assert.is.equals("<a>plain text</a>", xml2lua.toXml({ a = "plain text" }))
    end)
end)

describe("Parser entity expansion ::", function()
    it("expands &amp; last, so an escaped entity is decoded only once", function()
        assert.is.equals("x &lt; y", parse("<a>x &amp;lt; y</a>").a)
    end)

    it("expands &amp; last in attribute values", function()
        assert.is.equals("&gt;", parse('<a b="&amp;gt;"/>').a._attr.b)
    end)
end)
