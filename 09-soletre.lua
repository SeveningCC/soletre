local autocomplete_dir = "/sys/autocomplete"

if fs.isDir(autocomplete_dir) then
    for _, file in ipairs(fs.list(autocomplete_dir)) do
        local path = fs.combine(autocomplete_dir, file)
        if not fs.isDir(path) then
            dofile(path)
        end
    end
end
