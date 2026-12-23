local xml2lua = require("xml2lua")
local tree = require("xmlhandler.tree")

local function parse(xml, stripWS)
    local handler = tree:new()
    local parser = xml2lua.parser(handler)
    if stripWS ~= nil then
        parser.options.stripWS = stripWS
    end
    parser:parse(xml)
    return handler.root
end

-- Issues #80 and #83
describe("stripWS parser option ::", function()
    it("removes leading and trailing whitespace by default", function()
        assert.are.same({ a = "x  y" }, parse("<a>\n  x  y  </a>"))
    end)

    it("ignores a text having only whitespace by default", function()
        assert.are.same({ a = {} }, parse("<a>        </a>"))
    end)

    it("does not change CDATA sections", function()
        assert.are.same({ a = "  x  " }, parse("<a><![CDATA[  x  ]]></a>"))
        assert.are.same({ a = "    " }, parse("<a><![CDATA[    ]]></a>"))
    end)

    it("does not remove whitespace written as a character reference", function()
        assert.are.same({ a = " " }, parse("<a>&#32;</a>"))
        assert.are.same({ a = " x " }, parse("<a>&#32;x&#32;</a>"))
    end)

    it("keeps all the whitespace when disabled", function()
        assert.are.same({ a = "        " }, parse("<a>        </a>", false))
        assert.are.same({ a = { "\n ", "\n", b = "  " } }, parse("<a>\n <b>  </b>\n</a>", false))
    end)
end)
