---@diagnostic disable: lowercase-global

checkengines = {"luatex"}
stdengine = "luatex"

-- Since LuaTeX 2024-01-04, the `debug` library must be enabled with `--luadebug` argument.
checkopts = "-interaction=nonstopmode --luadebug"

checkruns = 2

tlgext = ".luatex-2.tlg"
test_types.log.reference = ".luatex-2.tlg"
