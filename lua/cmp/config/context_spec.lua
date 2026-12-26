local context = require('cmp.config.context')
local treesitter = require('vim.treesitter')

describe('in_treesitter_capture', function()
  local get_captures
  local get_captures_at_pos
  local get_captures_at_position

  before_each(function()
    get_captures = treesitter.get_captures
    get_captures_at_pos = treesitter.get_captures_at_pos
    get_captures_at_position = treesitter.get_captures_at_position
  end)

  after_each(function()
    treesitter.get_captures = get_captures
    treesitter.get_captures_at_pos = get_captures_at_pos
    treesitter.get_captures_at_position = get_captures_at_position
  end)

  it('prefers the current API with zero-based byte coordinates', function()
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { '', '-- comment' })
    vim.api.nvim_win_set_cursor(0, { 2, 3 })
    treesitter.get_captures = function(buf, pos)
      assert.are.equal(vim.api.nvim_get_current_buf(), buf)
      assert.are.same({ 1, 3 }, pos)
      return { { capture = 'comment' } }
    end
    treesitter.get_captures_at_pos = function()
      error('deprecated capture API called')
    end

    assert.is_true(context.in_treesitter_capture('comment'))
    assert.is_true(context.in_treesitter_capture({ 'string', 'comment' }))
    assert.is_false(context.in_treesitter_capture('string'))
  end)

  for _, name in ipairs({ 'get_captures_at_pos', 'get_captures_at_position' }) do
    it('falls back to ' .. name, function()
      treesitter.get_captures = nil
      treesitter.get_captures_at_pos = nil
      treesitter.get_captures_at_position = nil
      treesitter[name] = function()
        return { { capture = 'comment' } }
      end

      assert.is_true(context.in_treesitter_capture('comment'))
    end)
  end
end)
