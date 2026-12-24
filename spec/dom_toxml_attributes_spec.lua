local xml2lua = require("xml2lua")
local dom = require("xmlhandler.dom")

local function parse(xml)
    local handler = dom:new()
    xml2lua.parser(handler):parse(xml)
    return handler
end

---Gets the first element of the document, which may be inside a ROOT node
local function firstElement(handler)
    local node = handler.root
    if node._type == "ROOT" then
        for _, child in ipairs(node._children) do
            if child._type == "ELEMENT" then
                return child
            end
        end
    end
    return node
end

---Converts an element to XML and returns the attributes read from that XML
local function roundTrip(attrs)
    local xml = dom:toXml({ _type = "ELEMENT", _name = "a", _attr = attrs, _children = {} })
    return firstElement(parse(xml))._attr
end

describe("dom:toXml attributes ::", function()
    it("writes all the attributes of a tag", function()
        local attrs = { x = "1", y = "2", z = "3", ["xml:lang"] = "en" }

        assert.are.same(attrs, roundTrip(attrs))
    end)

    it("writes a single attribute", function()
        assert.is.equals('<a x="1"/>\n', dom:toXml(parse('<a x="1"/>').root))
    end)

    it("escapes the reserved characters", function()
        local handler = parse('<a x="1 &lt; 2 &amp;&amp; 3 &gt; 2"/>')

        assert.is.equals('<a x="1 &lt; 2 &amp;&amp; 3 &gt; 2"/>\n', dom:toXml(handler.root))
    end)

    it("keeps a value that looks like an entity", function()
        assert.are.same({ x = "&lt;" }, roundTrip({ x = "&lt;" }))
    end)

    it("preserves tabs and line breaks through XML attribute normalization", function()
        local attrs = { x = "a\tb\nc\rd" }
        local xml = dom:toXml({ _type = "ELEMENT", _name = "a", _attr = attrs })
        assert.are.equals('<a x="a&#9;b&#10;c&#13;d"/>\n', xml)
        assert.are.same(attrs, roundTrip(attrs))
    end)

    it("keeps the quotes", function()
        local attrs = { single = "it's", double = 'say "hi"', both = [[it's "ok"]] }

        assert.are.same(attrs, roundTrip(attrs))
    end)

    it("keeps attribute-like text inside its value", function()
        local attrs = { val = [[both " and bogus='here']] }
        assert.are.same(attrs, roundTrip(attrs))
    end)

    it("accepts values that are not strings", function()
        assert.are.same({ n = "5", b = "true" }, roundTrip({ n = 5, b = true }))
    end)

    it("writes the attributes of the XML declaration in the order required by XML", function()
        local function toXml(attrs)
            return dom:toXml({ _type = "DECL", _name = "xml", _attr = attrs })
        end

        assert.is.equals('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n',
            toXml({ standalone = "yes", encoding = "UTF-8", version = "1.0" }))
        assert.is.equals('<?xml version="1.0"?>\n', toXml({ version = "1.0" }))
    end)
end)
