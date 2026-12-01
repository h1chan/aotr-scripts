for _, obj  in  ipairs(game:GetDescendants()) do
    if obj:IsA("RemoteEvent") then
        print(obj:GetFullName())
    end
end

local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    if method == "FireServer" or method == "InvokeServer" then
        print("[REMOTE]"), self:GetFullName(), ...)
    end
    return oldNamecall(self, ...)
end)