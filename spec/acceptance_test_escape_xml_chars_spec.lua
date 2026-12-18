local xml2lua = require("xml2lua")
local handler = require("xmlhandler.tree")

local function parse(xml)
    local h = handler:new()
    xml2lua.parser(h):parse(xml)
    return h.root
end

local luaTable = {
    expr = {
        condition = { "a < b && c > d", _attr = { op = [["and" & 'or']] } },
        literal = "&lt; is the escaped form of <",
    }
}

describe("Reserved XML characters Acceptance Tests ::", function()
    describe("From lua table to XML ::", function()
        it("produces XML that the parser accepts", function()
            local xml = xml2lua.toXml(luaTable)

            assert.has_no.errors(function() parse(xml) end)
            assert.is.falsy(string.find(xml, "a < b", 1, true))
        end)

        it("converts the table to XML and back to the same values", function()
            assert.are.same(luaTable, parse(xml2lua.toXml(luaTable)))
        end)
    end)
end)
