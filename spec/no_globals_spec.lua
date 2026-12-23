local xml2lua = require("xml2lua")

-- Lua 5.1 can load the parser in a different environment from the spec.
local getEnv = rawget(_G, "getfenv")
local env = getEnv and getEnv(xml2lua.parser) or _G

local function parseWithGlobal(handlerName, value)
    local handler = require("xmlhandler." .. handlerName):new()
    local previous = rawget(env, "_")
    rawset(env, "_", value)
    local ok, message = pcall(function()
        xml2lua.parser(handler):parse('<!DOCTYPE a SYSTEM "a.dtd"><a/>')
    end)
    local result = rawget(env, "_")
    rawset(env, "_", previous)

    assert.is_true(ok, message)
    return result
end

describe("Global variable _ ::", function()
    for _, name in ipairs({ "tree", "dom" }) do
        it("is not created when parsing a DOCTYPE with the " .. name .. " handler", function()
            assert.is_nil(parseWithGlobal(name, nil))
        end)

        it("is not changed when parsing a DOCTYPE with the " .. name .. " handler", function()
            assert.are.equal("value of the application", parseWithGlobal(name, "value of the application"))
        end)
    end
end)
