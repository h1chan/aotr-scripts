local RS = game:GetService("ReplicatedStorage")

-- all net objects in the game
print("=== GAME REMOTES ===")
local assets = RS:FindFirstChild("Assets")
if assets then
    for _, obj in  ipairs(assets:GetDescendants()) do
        if obj:IsA("RemoteEvent")
        or obj:IsA("UnreliableRemoteEvent")
        or obj:IsA("RemoteFunction") then
            print(obj.ClassName, obj:GetFullName())
        end
    end
end

-- various hook methods
local hooked = false

if hookmetamethod then
    local old
    old = hookmetamethod(game, "__namecall", function(self, ...)
        local m = getnamecallmethod()
        if m == "FireServer" or m == "InvokeServer" then
            print("[REMOTE]", self:GetFullName(), ...)
        end
        return old(self, ...)
    end)
    hooked = true
    print("HOOK: hookmetamethod")

elseif getrawmetatable then
    local mt = getrawmetatable(game)
    local old = mt.__namecall
    setreadonly(mt, false)
    mt.__namecall = newcclosure(function(self, ...)
        local m = getnamecallmethod()
        if m == "FireServer" or m == "InvokeServer" then
            print("[REMOTE]", self:GetFullName(), ...)
        end
        return old(self, ...)
    end)
    setreadonly(mt,true)
    hooked = true
    print("HOOK: getrawmetatable")

else
    print("HOOK: false there is no hookmetamethod or getrawmetatable")
end
