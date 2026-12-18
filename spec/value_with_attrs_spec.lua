local xml2lua = require("xml2lua")

describe("xml2lua.isValueWithAttrs ::", function()
    it("accepts a text value with attributes", function()
        assert.is_true(xml2lua.isValueWithAttrs({ "v", _attr = { x = "1" } }))
    end)

    it("accepts a number value with attributes", function()
        assert.is_true(xml2lua.isValueWithAttrs({ 5, _attr = { x = "1" } }))
    end)

    it("rejects a value without attributes", function()
        assert.is_false(xml2lua.isValueWithAttrs({ "v" }))
    end)

    it("rejects attributes without a value", function()
        assert.is_false(xml2lua.isValueWithAttrs({ _attr = { x = "1" } }))
    end)

    it("rejects more than one value", function()
        assert.is_false(xml2lua.isValueWithAttrs({ "v1", "v2", _attr = { x = "1" } }))
    end)

    it("rejects a table at index 1", function()
        assert.is_false(xml2lua.isValueWithAttrs({ { "v" }, _attr = { x = "1" } }))
    end)

    it("rejects a value mixed with child tags", function()
        assert.is_false(xml2lua.isValueWithAttrs({ "v", b = "c", _attr = { x = "1" } }))
    end)
end)

describe("xml2lua.toXml with a value and attributes ::", function()
    it("writes the attributes and the value in the same tag", function()
        local xml = xml2lua.toXml({ a = { "v", _attr = { x = "1" } } })
        assert.is.equals('<a x="1">v</a>', xml)
    end)

    it("writes an empty tag when the value is empty", function()
        local xml = xml2lua.toXml({ a = { "", _attr = { x = "1" } } })
        assert.is.equals('<a x="1"/>', xml)
    end)

    it("writes each item of an array of values with attributes", function()
        local xml = xml2lua.toXml({ a = { { "v1", _attr = { x = "1" } }, { "v2", _attr = { x = "2" } } } })
        assert.is.equals('<a x="1">v1</a>\n<a x="2">v2</a>', xml)
    end)
end)
