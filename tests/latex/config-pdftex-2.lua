---@diagnostic disable: lowercase-global

checkengines = {"pdftex"}
stdengine = "pdftex"

checkruns = 2

tlgext = ".pdftex-2.tlg"
test_types.log.reference = ".pdftex-2.tlg"

function runtest_tasks(name, run)
  if run == 1 then
    return "texlua citeproc-lua.lua " .. name
  else
    return ""
  end
end
