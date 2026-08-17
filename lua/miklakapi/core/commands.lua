local function get_downloads_dir()
    return vim.fn.expand("~/Downloads")
end

local function get_current_file_path()
    return vim.fn.expand("%:p")
end

local function get_available_target_path(downloads_dir, filename)
    local base_name = vim.fn.fnamemodify(filename, ":r")
    local extension = vim.fn.fnamemodify(filename, ":e")

    local target_path = downloads_dir .. "/" .. filename

    if vim.fn.filereadable(target_path) == 0 then
        return target_path
    end

    local counter = 1

    while true do
        local numbered_filename

        if extension == "" then
            numbered_filename = base_name .. "(" .. counter .. ")"
        else
            numbered_filename = base_name .. "(" .. counter .. ")." .. extension
        end

        target_path = downloads_dir .. "/" .. numbered_filename

        if vim.fn.filereadable(target_path) == 0 then
            return target_path
        end

        counter = counter + 1
    end
end

local function copy_current_file_to_downloads()
    local source_path = get_current_file_path()
    local downloads_dir = get_downloads_dir()

    if source_path == "" then
        vim.notify("Current buffer is not associated with a file.", vim.log.levels.WARN)
        return
    end

    if vim.fn.filereadable(source_path) == 0 then
        vim.notify("Current file does not exist on disk.", vim.log.levels.ERROR)
        return
    end

    if vim.fn.isdirectory(downloads_dir) == 0 then
        vim.notify("Downloads directory not found: " .. downloads_dir, vim.log.levels.ERROR)
        return
    end

    local filename = vim.fn.fnamemodify(source_path, ":t")
    local target_path = get_available_target_path(downloads_dir, filename)

    local file_content = vim.fn.readfile(source_path, "b")
    local copy_result = vim.fn.writefile(file_content, target_path, "b")

    if copy_result ~= 0 then
        vim.notify("Failed to copy file to: " .. target_path, vim.log.levels.ERROR)
        return
    end

    vim.notify("Copied current file to: " .. target_path, vim.log.levels.INFO)
end

vim.api.nvim_create_user_command("Download", function()
    copy_current_file_to_downloads()
end, {
    desc = "Copy current file to ~/Downloads",
})

local function copy_files_to_clipboard()
    local current_dir = vim.fn.expand("%:p:h")

    if current_dir == "" or vim.fn.isdirectory(current_dir) == 0 then
        vim.notify("Current directory not found.", vim.log.levels.ERROR)
        return
    end

    local files = vim.fn.glob(current_dir .. "/*", false, true)

    local output = {}

    for _, path in ipairs(files) do
        if vim.fn.filereadable(path) == 1 then
            local filename = vim.fn.fnamemodify(path, ":t")

            table.insert(output, "===== " .. filename .. " =====")

            local content = vim.fn.readfile(path)
            vim.list_extend(output, content)

            table.insert(output, "")
        end
    end

    if #output == 0 then
        vim.notify("No files found in current directory.", vim.log.levels.WARN)
        return
    end

    vim.fn.setreg("+", table.concat(output, "\n"))

    vim.notify("Copied all files from current directory to clipboard.", vim.log.levels.INFO)
end

vim.api.nvim_create_user_command("CopyFiles", function()
    copy_files_to_clipboard()
end, {
    desc = "Copy all files from current directory to clipboard",
})
