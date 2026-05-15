-- Basic Settings
vim.opt.number = true -- Line numbers
vim.opt.relativenumber = true -- Relative line numbers
vim.opt.cursorline = true -- Highlight current line
vim.opt.wrap = false -- Don't wrap lines
vim.opt.cmdheight = 1 -- Command line height
vim.opt.spelllang = { "en" } -- Set language for spellchecking

-- Scrolloff, some reason a whole ordeal
local scrolloff = 10 -- use a variable because it is used later for camera hack
vim.opt.scrolloff = scrolloff -- Keep 10 lines above/below cursor
vim.opt.sidescrolloff = 8 -- Keep 8 columns left/right of cursor

require("scrollEOF").setup({
  -- The pattern used for the internal autocmd to determine
  -- where to run scrollEOF. See https://neovim.io/doc/user/autocmd.html#autocmd-pattern
  pattern = '*',
  -- Whether or not scrollEOF should be enabled in insert mode
  insert_mode = true,
  -- Whether or not scrollEOF should be enabled in floating windows
  floating = true,
  -- List of filetypes to disable scrollEOF for.
  disabled_filetypes = { 'terminal' },
  -- List of modes to disable scrollEOF for. see https://neovim.io/doc/user/builtin.html#mode()
})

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

-- Search and replace 
-- Select text, press Ctrl+d, type replacement, press Esc. Then press . to repeat.
vim.keymap.set("v", "<C-d>", [["zy/\V<C-R>=escape(@z, '/\')<CR><CR>cgn]], { desc = "Replace next occurrence" })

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
vim.g.mapleader = " "
vim.opt.backspace = "indent,eol,start"
vim.keymap.set("i", "<M-BS>", "<C-w>", { noremap = true }) -- macOS-like opt+backspace
vim.keymap.set("n", "G", "Gzz", { noremap = true }) -- when jumping to EOF, center view
vim.keymap.set("n", "<Esc>", 
  function()
    vim.fn.setreg("/", "")
    vim.cmd("nohlsearch")
  end
) -- spam Esc to clear search buffer

-- janky ass camera implementation lmaoo, using this way instead of 
-- scrolloff trick for vscode integration. If only the scrolloff, or
-- even normal rebind worked.
local camera_mode = false
-- <C-o> and <C-i> are too much of a hassle. not worth fr. 
-- i can live with them not being "perfect".
local movements = {"j", "k", "n", "N", "G"} 
local saved_maps = {} -- safely restore to previous binding, some redundancy
vim.keymap.set('n', '<leader>z', function()
  camera_mode = not camera_mode

  if camera_mode then
    -- Center the cursor
    vim.cmd("normal! M")
    vim.cmd("normal! 0")
    
    -- Temporarily remap movement keys to auto-center
    -- `gg` is not needed for obvious reasons
    for index, value in ipairs(movements) do
      saved_maps[value] = vim.fn.maparg(key, 'n', false, true)

      vim.keymap.set("n", value, function()
        local cmd = vim.keycode(value)
        vim.cmd("silent! normal! " .. cmd)
        if vim.g.vscode then -- let vscode catch up.
          vim.defer_fn(function()
            vim.api.nvim_feedkeys("zz", "m", false)
          end, 10)
        else
          vim.api.nvim_feedkeys("zz", "m", false)
        end
      end)
    end
  else
    -- Safely delete the temporary mappings to restore normal behavior
    -- We use pcall (protected call) so it doesn't throw an error if the map doesn't exist
    for index, value in ipairs(movements) do
      pcall(vim.keymap.del, "n", value)
      local old_map = saved_maps[value]
      if old_map and not vim.tbl_isempty(old_map) then
        vim.fn.mapset("n", false, old_map)
      end
    end
    saved_maps = {}
  end
end, { desc = "Toggle scrolloff camera mode" })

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
