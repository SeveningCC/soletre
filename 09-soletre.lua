---@diagnostic disable: undefined-global
local autocomplete_dir = "/sys/autocomplete"

if not fs.isDir(autocomplete_dir) then
    fs.makeDir(autocomplete_dir)
end

os.queueEvent("soletre_init")
os.pullEvent("soletre_init")

for _, file in ipairs(fs.list(autocomplete_dir)) do
    local path = fs.combine(autocomplete_dir, file)
    if not fs.isDir(path) then
        local chunk, err = loadfile(path, "t", _ENV)
        if not chunk then
            printError("soletre: " .. tostring(err))
        else
            local ok, err = pcall(chunk)
            if not ok then printError("soletre: " .. tostring(err)) end
        end
    end
end
