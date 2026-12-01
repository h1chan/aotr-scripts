print("[SPY] boot")
print("[SPY] getrawmetatable=" .. tostring(getrawmetatable ~= nil)
    .. " setreadonly=" .. tostring(setreadonly ~= nil)
    .. " newcclosure=" .. tostring(newcclosure ~= nil))

local function dump(v, depth)
    depth = depth or 0
    local t = type(v)
    if t == "string" then
        return string.format("%q", v)
    elseif t ~= "table" then
        return tostring(v)
    end
    if depth >= 3 then return "{...}" end
    local parts = {}
    for k, val in pairs(v) do
        parts[#parts + 1] = tostring(k) .. "=" .. dump(val, depth + 1)
    end
    return "{" .. table.concat(parts, ", ") .. "}"
end

local mt = getrawmetatable(game)
local old = mt.__namecall

local function onNamecall(self, ...)
    local m = getnamecallmethod()
    if m == "FireServer" or m == "InvokeServer" then
        local args = { ... }
        local out = {}
        for i = 1, #args do
            out[i] = dump(args[i])
        end
        print("[REMOTE] " .. self:GetFullName() .. "(" .. table.concat(out, ", ") .. ")")
    end
    return old(self, ...)
end

local wrapped = newcclosure and newcclosure(onNamecall) or onNamecall

if setreadonly then setreadonly(mt, false) end
local ok, err = pcall(function()
    mt.__namecall = wrapped
end)
if setreadonly then setreadonly(mt, true) end

if ok then
    print("[SPY] installed OK")
else
    print("[SPY] FAILED: " .. tostring(err))
end
