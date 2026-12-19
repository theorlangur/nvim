-- Ukrainian keyboard layout support.
--
-- 1. Duplicates every active keymap (modes n/v/i/c/t/o/x/s/l) so the same
--    commands also fire when the OS layout is switched to Ukrainian: the lhs
--    letters are translated to the keys that produce them on that layout.
-- 2. Maps the built-in normal-mode keys (h, j, k, l, w, b, e, G, ... and the
--    punctuation that differs between the layouts) to their Ukrainian
--    positions, since built-in keys are not keymaps and cannot be discovered.
--
-- The letter table is the X11 'ua' layout (the default "Ukrainian" entry,
-- see /usr/share/X11/xkb/symbols/ua). Digits and Space are layout-independent.
--
-- Keymaps created after startup (e.g. by lazily loaded plugins) are picked up
-- on VeryLazy and on FileType (debounced); run :UkrainianKeys to re-apply
-- manually if needed.

local en_to_ua = {
  q = 'й', w = 'ц', e = 'у', r = 'к', t = 'е', y = 'н', u = 'г',
  i = 'ш', o = 'щ', p = 'з',
  a = 'ф', s = 'і', d = 'в', f = 'а', g = 'п', h = 'р', j = 'о',
  k = 'л', l = 'д',
  z = 'я', x = 'ч', c = 'с', v = 'м', b = 'и', n = 'т', m = 'ь',
  Q = 'Й', W = 'Ц', E = 'У', R = 'К', T = 'Е', Y = 'Н', U = 'Г',
  I = 'Ш', O = 'Щ', P = 'З',
  A = 'Ф', S = 'І', D = 'В', F = 'А', G = 'П', H = 'Р', J = 'О',
  K = 'Л', L = 'Д',
  Z = 'Я', X = 'Ч', C = 'С', V = 'М', B = 'И', N = 'Т', M = 'Ь',
  ['['] = 'х', [']'] = 'ї', [';'] = 'ж', ["'"] = 'є',
  [','] = 'б', ['.'] = 'ю', ['\\'] = 'ґ',
}

local ua_to_en = {}
for en, ua in pairs(en_to_ua) do
  ua_to_en[ua] = en
end

-- Translate the letters of a keymap lhs, e.g. '<leader>nga' -> '<leader>тпф'.
-- <...> notation tags are kept as-is, except modifier tags like <A-h>.
local function convert(lhs)
  local tags = {}
  local masked = lhs:gsub('<[^>]*>', function(tag)
    tags[#tags + 1] = tag
    return '\27' .. #tags .. '\27'
  end)
  -- translate letters and the punctuation that differs between the layouts
  masked = masked:gsub("[a-zA-Z%[%]\\';,.]", function(ch)
    return en_to_ua[ch] or ch
  end)
  return masked:gsub('\27(%d+)\27', function(idx)
    local tag = tags[tonumber(idx)]
    local mod, ch = tag:match('^<([A-Za-z]+)-([%a%u])>$')
    if mod and en_to_ua[ch] then
      return '<' .. mod .. '-' .. en_to_ua[ch] .. '>'
    end
    return tag
  end)
end

local modes = { 'n', 'v', 'i', 'c', 't', 'o', 'x', 's', 'l' }

-- <Plug>/<SNR>/<SID> lhs are not typeable keys; no need for duplicates.
-- (Lua patterns have no alternation, so compare prefixes directly.)
local function is_internal_lhs(lhs)
  return lhs:sub(1, 6) == '<Plug>'
    or lhs:sub(1, 5) == '<SNR>'
    or lhs:sub(1, 5) == '<SID>'
end

local function duplicate_keymaps()
  for _, mode in ipairs(modes) do
    local kms = vim.api.nvim_get_keymap(mode)
    -- exact-match set: mapcheck() would also match prefixes (e.g. the
    -- <Space> -> <Nop> map blocks every '<leader>...' duplicate)
    local existing = {}
    for _, km in ipairs(kms) do
      existing[km.lhs] = true
    end
    for _, km in ipairs(kms) do
      local ua_lhs = convert(km.lhs)
      -- callback maps report rhs == nil; vim.keymap.set() rejects nil rhs
      local rhs = km.rhs or ''
      if ua_lhs ~= km.lhs
          and not is_internal_lhs(km.lhs)
          and (rhs ~= '' or km.callback)
          and not existing[ua_lhs] then
        existing[ua_lhs] = true
        local opts = {
          desc = km.desc,
          expr = km.expr == 1 and true or nil,
          silent = km.silent == 1 and true or nil,
          nowait = km.nowait == 1 and true or nil,
          remap = km.remap == 1 and true or nil,
        }
        if km.callback then
          opts.callback = km.callback
        end
        pcall(vim.keymap.set, mode, ua_lhs, rhs, opts)
      end
    end
  end
end

-- remap = true lets sequences compose, e.g. 'рр' behaves like 'gg'.
local function map_builtin_keys()
  for ua, en in pairs(ua_to_en) do
    if vim.fn.mapcheck(ua, 'n') == '' then
      vim.keymap.set('n', ua, en, { remap = true, desc = 'UA layout: ' .. en })
    end
  end
end

local function setup()
  duplicate_keymaps()
  map_builtin_keys()
end

vim.api.nvim_create_user_command('UkrainianKeys', setup,
  { desc = 'Re-create Ukrainian-layout keymap equivalents' })

local scheduled = false
local function schedule_setup()
  if scheduled then
    return
  end
  scheduled = true
  vim.schedule(function()
    scheduled = false
    setup()
  end)
end

vim.api.nvim_create_autocmd('User', {
  pattern = 'VeryLazy',
  callback = schedule_setup,
})

vim.api.nvim_create_autocmd('FileType', {
  callback = schedule_setup,
})

setup()
