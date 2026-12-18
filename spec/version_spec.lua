local xml2lua = require("xml2lua")

-- The version is in xml2lua._VERSION and in the rockspec (file name and content),
-- so a version bump must change all of them.
describe("Version ::", function()
    it("matches the rockspec file", function()
        local rockspecPath = "xml2lua-" .. xml2lua._VERSION .. ".rockspec"
        local file = assert(io.open(rockspecPath, "r"), "missing " .. rockspecPath)
        local content = file:read("*a")
        file:close()

        assert.is.truthy(string.find(content, 'version = "' .. xml2lua._VERSION .. '"', 1, true))
        assert.is.truthy(string.find(content, 'tag = "v' .. xml2lua._VERSION .. '"', 1, true))
    end)
end)
