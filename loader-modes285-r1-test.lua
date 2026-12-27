-- Luau - versioned TEST285 entry with the official licensed loader.
assert(game.GameId==7074860883,'This test is for Arise')
local url="https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/arise-modes285/loader-modes285-test.lua?resume="..tostring(os.time())
return assert(loadstring(game:HttpGet(url,false),'VykronModes285CurrentEntry'))()
