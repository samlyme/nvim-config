vim.opt_local.cindent = true
vim.opt_local.cinoptions = "l1"

local function code_only(line)
  return line:gsub("//.*$", ""):gsub("/%*.*%*/%s*$", "")
end

local function case_body(line)
  line = code_only(line)
  return line:match("^%s*case%s+.*:%s*(.*)$") or line:match("^%s*default%s*:%s*(.*)$")
end

local function is_case_or_default(line)
  return code_only(line):match("^%s*case%s+") or code_only(line):match("^%s*default%s*:")
end

local function case_body_is_complete(body)
  return body:match("%f[%w_]break%f[^%w_].*;%s*$")
    or body:match("%f[%w_]return%f[^%w_].*;%s*$")
    or body:match("%f[%w_]continue%f[^%w_].*;%s*$")
    or body:match("%f[%w_]goto%f[^%w_].*;%s*$")
end

local function previous_case(lnum)
  for candidate = lnum - 1, 1, -1 do
    local body = case_body(vim.fn.getline(candidate))
    if body then
      return candidate, body
    end
  end
end

local function brace_depth(from_lnum, to_lnum)
  local depth = 0
  for lnum = from_lnum, to_lnum do
    local line = code_only(vim.fn.getline(lnum))
    local opens = select(2, line:gsub("{", ""))
    local closes = select(2, line:gsub("}", ""))
    depth = depth + opens - closes
  end
  return depth
end

function _G.c_switch_indent()
  local line = vim.fn.getline(vim.v.lnum)
  local cindent = vim.fn.cindent(vim.v.lnum)

  if line:match("^%s*}") or is_case_or_default(line) then
    return cindent
  end

  local previous = vim.fn.prevnonblank(vim.v.lnum - 1)
  if previous > 0 then
    local body = case_body(vim.fn.getline(previous))
    if body then
      if body == "" then
        return vim.fn.indent(previous) + vim.fn.shiftwidth()
      end

      if case_body_is_complete(body) then
        return vim.fn.indent(previous)
      end

      return vim.fn.indent(previous) + vim.fn.shiftwidth()
    end
  end

  local case_lnum = previous_case(vim.v.lnum)
  if case_lnum then
    local base_indent = vim.fn.indent(case_lnum) + vim.fn.shiftwidth()
    if cindent > base_indent and brace_depth(case_lnum, previous) <= 0 then
      return base_indent
    end
  end

  return cindent
end

vim.opt_local.indentexpr = "v:lua.c_switch_indent()"
