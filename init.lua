

-- Basic Settings
vim.opt.number = true -- Line numbers
vim.opt.relativenumber = true -- Relative line numbers
vim.opt.cursorline = true -- Highlight current line
vim.opt.scrolloff = 10 -- Keep 10 lines above/below cursor
vim.opt.sidescrolloff = 8 -- Keep 8 columns left/right of cursor
vim.opt.wrap = false -- Don't wrap lines
vim.opt.cmdheight = 1 -- Command line height
vim.opt.spelllang = { "en" } -- Set language for spellchecking

-- tabs 
vim.opt.tabstop = 2 -- Tab width
vim.opt.shiftwidth = 2 -- Indent width
vim.opt.softtabstop = 2 -- Soft tab stop
vim.opt.expandtab = true -- Use spaces instead of tabs

-- Search Settings
vim.opt.ignorecase = true -- Case-insensitive search
vim.opt.smartcase = true -- Case-sensitive if uppercase in search
vim.opt.hlsearch = true  -- show highlight
vim.opt.incsearch = true -- Show matches as you type

-- colors, visuals
vim.opt.termguicolors = true
vim.cmd.colorscheme("unokai")
vim.opt.colorcolumn = "80"
vim.opt.signcolumn = "yes"

-- editor stuff
vim.api.nvim_create_autocmd("FileType", {
  pattern = "lua",
  callback = function()
    vim.opt_local.formatoptions:remove({ "r", "o" })
  end,
})  -- disable continuation for lua files
vim.opt.completeopt = "menuone,noinsert,noselect" -- Completion options
vim.opt.wildmode = "longest:full,full" -- command mode completion menu
vim.opt.wildignorecase = true -- ignore case for tab complete in commands

-- Keymap
vim.opt.backspace = "indent,eol,start"
vim.keymap.set("i", "<M-BS>", "<C-w>", { noremap = true }) -- macOS-like opt+backspace
vim.keymap.set("n", "G", "Gzz", { noremap = true }) -- when jumping to EOF, center view
vim.keymap.set("n", "<Esc>", 
  function()
    vim.fn.setreg("/", "")
    vim.cmd("nohlsearch")
  end
) -- spam Esc to clear search buffer

-- Cursor Settings
vim.opt.guicursor = {
	"n-v-c:block", -- Normal, Visual, Command-line
	"i-ci-ve:ver25", -- Insert, Command-line Insert, Visual-exclusive (vertical bar)
	"r-cr:hor20", -- Replace, Command-line Replace (underline)
	"o:hor50", -- Operator-pending
	"a:blinkwait300-blinkoff150-blinkon200", -- All modes: blinking behavior
	"sm:block-blinkwait175-blinkoff150-blinkon175", -- Showmatch mode
}

-- Split Behavior
vim.opt.splitbelow = true -- Horizontal splits open below
vim.opt.splitright = true -- Vertical splits open to the right
