local xml2lua = require("xml2lua")
local handler = require("xmlhandler.tree")

local xml = [[
<avp>
  <Session-Id type="string" vendor="0">846</Session-Id>
</avp>
]]

local function parse(xmlStr)
    local h = handler:new()
    xml2lua.parser(h):parse(xmlStr)
    return h.root
end

-- Issue #101
describe("Tags with both attributes and a value Acceptance Tests ::", function()
    describe("From XML to lua table ::", function()
        it("keeps the value at index 1 and the attributes in _attr", function()
            local sessionId = parse(xml).avp["Session-Id"]

            assert.is.equals("846", sessionId[1])
            assert.is.equals("string", sessionId._attr.type)
            assert.is.equals("0", sessionId._attr.vendor)
        end)
    end)

    describe("From lua table to XML ::", function()
        it("writes the attributes and the value in the same tag", function()
            local luaTable = { avp = { ["Session-Id"] = { "846", _attr = { type = "string" } } } }
            local parsedXml = xml2lua.toXml(luaTable, "root")

            assert.is.truthy(string.find(parsedXml, '<Session-Id type="string">846</Session-Id>', 1, true))
        end)

        it("converts the parsed table back to the same XML data", function()
            local root = parse(xml)
            local reparsed = parse(xml2lua.toXml(root))

            assert.are.same(root, reparsed)
        end)
    end)
end)
