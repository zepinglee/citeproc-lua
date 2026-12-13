---@diagnostic disable: lowercase-global

checkengines = {"pdftex"}
stdengine = "pdftex"

checkruns = 1

tlgext = ".pdftex-1.tlg"
test_types.log.reference = ".pdftex-1.tlg"

-- function runtest_tasks(name, run)
--   if run == 1 then
--     return "texlua citeproc-lua.lua " .. name
--   else
--     return ""
--   end
-- end
