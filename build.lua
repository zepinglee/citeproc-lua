#!/usr/bin/env texlua
---@diagnostic disable: lowercase-global

-- Configuration file for use with "l3build"

module = "citation-style-language"

docfiledir = "./docs"
testfiledir = "./tests/latex/testfiles"
testsuppdir = "./tests/latex/support"

exefiles = {"citeproc-lua.lua", "**/citeproc-lua.lua"}
installfiles = {
  "**/*.lua",
  "**/*.sty",
  "**/csl-locales-*.xml",
  "**/*.csl",
}
scriptfiles = {"**/*.lua"}
scriptmanfiles = {"citeproc-lua.1"}
sourcefiles = {
  "citeproc/*.lua",
  "latex/*.sty",
  "submodules/locales/csl-locales-*.xml",
  "submodules/styles/*.csl",
}
tagfiles = {
  "CHANGELOG.md",
  "LICENSE",
  "citeproc/*.lua",
  "docs/citation-style-language-doc.tex",
  "docs/citeproc-lua.1",
  "latex/*.sty",
}
textfiles = {"docs/README.md", "CHANGELOG.md", "DEPENDS.txt"}
typesetfiles = {"*.tex"}

checkengines = {"luatex"}
stdengine = "luatex"
checkconfigs = {
  "build",
  -- "tests/latex/config-luatex-1",
  "tests/latex/config-luatex-2",
  "tests/latex/config-pdftex-1",
  "tests/latex/config-pdftex-2",
}

-- Since LuaTeX 2024-01-04, the `debug` library must be enabled with `--luadebug` argument.
checkopts = "-interaction=nonstopmode --luadebug"

asciiengines = {}
packtdszip = true

tdslocations = {
  "tex/latex/citation-style-language/styles/*.csl",
  "tex/latex/citation-style-language/locales/csl-locales-*.xml",
}

tlgext = ".luatex-1.tlg"

local version_pattern = "[%d.]+[%l%d.-]*"

local f = assert(io.open("CHANGELOG.md", "r"))
local changelog_content = f:read("*all")
f:close()
local package_version, package_date = string.match(changelog_content,
  "## %[(" .. version_pattern .. ")%] %- (%d%d%d%d%-%d%d%-%d%d)")

local ok, mydata = pcall(require, "zepingleedata.lua")
if not ok then
  mydata = {}
end

local package_repository = "https://github.com/zepinglee/citeproc-lua"

uploadconfig = {
  pkg = module,
  version = package_version .. " " .. package_date,
  author = "Zeping Lee",
  license = {"mit", "cc-by-sa-3", "cc0"},
  uploader = mydata.name,
  email = mydata.email,
  summary = "Bibliography formatting with Citation Style Language",
  description =
  [[The Citation Style Language (CSL) is an XML-based language that defines the formats of citations and bibliography. There are currently thousands of styles in CSL including the most widely used APA, Chicago, Vancouver, etc. The citation-style-language package is aimed to provide another reference formatting method for LaTeX that utilizes the CSL styles. It contains a citation processor implemented in pure Lua (citeproc-lua) which reads bibliographic metadata and performs sorting and formatting on both citations and bibliography according to the selected CSL style. A LaTeX package (citation-style-language.sty) is provided to communicate with the processor.]],
  ctanPath = "/biblio/citation-style-language",
  repository = package_repository,
  bugtracker = package_repository .. "/issues",
  topic = {"biblio", "tagged-pdf-incompatible", "use-lua"},
  update = true,
}

function update_tag(file, content, tagname, tagdate)
  local version = string.gsub(tagname, "^v", "")

  content = string.gsub(content,
    "Copyright %([Cc]%) (%d%d%d%d)%-+%d%d%d%d",
    "Copyright (c) %1-" .. os.date("%Y"))

  if file == "CHANGELOG.md" then
    local previous = string.match(content, "/compare/v(" .. version_pattern .. ")%.%.%.HEAD")
    if version ~= previous then
      content = string.gsub(content,
        "## %[Unreleased%]",
        "## [Unreleased]\n\n## [" .. version .. "] - " .. tagdate)
      content = string.gsub(content,
        "v" .. version_pattern .. "%.%.%.HEAD",
        "v" .. version .. "...HEAD\n[" .. version .. "]: " .. package_repository .. "/compare/v" .. previous
        .. "...v" .. version)
    end

  elseif file == "citeproc.lua" then
    content = string.gsub(content,
      'citeproc%.__VERSION__ = "' .. version_pattern .. '"',
      'citeproc.__VERSION__ = "' .. version .. '"')

  elseif string.match(file, "%.sty$") then
    content = string.gsub(content,
      "\\ProvidesExplPackage {(.-)} {.-} {.-}",
      "\\ProvidesExplPackage {%1} {" .. tagdate .. "} {" .. version .. "}")

  elseif string.match(file, "%-doc%.tex$") then
    content = string.gsub(content,
      "\\date{(.-)}",
      "\\date{" .. tagdate .. " v" .. version .. "}")

  elseif file == "citeproc-lua.1" then
    content = string.gsub(content,
      '%.TH citeproc%-lua 1 "' .. version_pattern .. '"',
      '.TH citeproc-lua 1 "' .. version .. '"')
  end
  return content
end
