local xml2lua = require("xml2lua")
local tree = require("xmlhandler.tree")

local function parse(xml)
    local handler = tree:new()
    xml2lua.parser(handler):parse(xml)
    return handler.root
end

local function toXml(tb, tableName)
    -- Without indentation, since it's just formatting
    return (string.gsub(xml2lua.toXml(tb, tableName), "\n%s*", ""))
end

-- Issue #87
describe("toXml with the name of the root tag ::", function()
    it("keeps the tag of a single repeated child", function()
        assert.is.equals("<tag><tag1>A</tag1><tag1>B</tag1></tag>", toXml({ tag1 = { "A", "B" } }, "tag"))
    end)

    it("keeps the tag of a single child with a value", function()
        assert.is.equals("<root><a>x</a></root>", toXml({ a = "x" }, "root"))
    end)

    it("keeps the tag of a single child table", function()
        assert.is.equals('<root><a k="v"><b>1</b></a></root>', toXml({ a = { b = "1", _attr = { k = "v" } } }, "root"))
    end)

    it("writes the example in the README", function()
        local people = { person = { { name = "Manoel", _attr = { type = "natural" } }, { name = "Breno", _attr = { type = "legal" } } } }

        assert.is.equals('<people><person type="natural"><name>Manoel</name></person>' ..
            '<person type="legal"><name>Breno</name></person></people>', toXml(people, "people"))
    end)

    it("writes the attributes when there is nothing else in the table", function()
        assert.is.equals('<a k="v"/>', toXml({ _attr = { k = "v" } }, "a"))
    end)

    it("converts a tag read by the parser back to the same XML", function()
        local xml = "<tag><tag1>A</tag1><tag1>B</tag1></tag>"

        assert.is.equals(xml, toXml(parse(xml).tag, "tag"))
    end)

    it("indents the child", function()
        assert.is.equals("<root>\n  <a>x</a>\n</root>", xml2lua.toXml({ a = "x" }, "root"))
    end)
end)

describe("toXml when no root tag has to be added ::", function()
    it("uses the single child as the root", function()
        assert.is.equals("<tag><tag1>A</tag1><tag1>B</tag1></tag>", toXml({ tag = { tag1 = { "A", "B" } } }))
        assert.is.equals("<a>x</a>", toXml({ a = "x" }))
    end)

    it("does not repeat the tag when the single child already has the given name", function()
        assert.is.equals("<people><person>x</person></people>", toXml({ people = { person = "x" } }, "people"))
    end)

    it("uses the given name for each item of an array", function()
        assert.is.equals("<p><n>M</n></p><p><n>B</n></p>", toXml({ { n = "M" }, { n = "B" } }, "p"))
        assert.is.equals("<p><n>M</n></p>", toXml({ { n = "M" } }, "p"))
        assert.is.equals("<p>x</p>", toXml({ "x" }, "p"))
    end)
end)
