-- Generic local preferences. File access is optional; there are no network calls.
local Settings = {}

function Settings.new(namespace, userId)
    local self = {values = {}, persistent = false}
    local folder = namespace or "StarterBase"
    local path = folder .. "/preferences-" .. tostring(userId or "local") .. ".json"
    local HttpService = game:GetService("HttpService")
    if type(readfile) == "function" then
        local ok, decoded = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
        if ok and type(decoded) == "table" then self.values = decoded end
    end
    function self:Get(key, fallback)
        local value = self.values[key]
        if value == nil then return fallback end
        return value
    end
    function self:Set(key, value)
        self.values[key] = value
        if type(writefile) ~= "function" then return false, "Local files unavailable" end
        local ok, problem = pcall(function()
            if type(makefolder) == "function" then pcall(makefolder, folder) end
            writefile(path, HttpService:JSONEncode(self.values))
        end)
        self.persistent = ok
        return ok, problem
    end
    return self
end

return Settings
