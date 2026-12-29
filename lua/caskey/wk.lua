local lib = require "caskey.lib"
local internal = require "caskey.internal"
local utils = require "caskey.utils"

local M = vim.tbl_extend("keep", utils, {})

---@class WkConfig : Config
---@field wk any

---@param config Config
local function mk_wk_configs(config)
  local wk_configs = {}
  local all_modes =
    lib.nub(lib.concat { vim.tbl_keys(config.groups), vim.tbl_keys(config.mappings) })
  for _, mode in ipairs(all_modes) do
    local mode_config = { mode = mode }

    for lhs, mapping in pairs(config.mappings[mode] or {}) do
      local new_mapping = {}
      table.insert(new_mapping, lhs)
      table.insert(new_mapping, mapping.rhs)
      new_mapping = vim.tbl_extend("error", new_mapping, mapping.opts)
      table.insert(mode_config, new_mapping)
    end

    table.insert(wk_configs, mode_config)
  end

  return wk_configs
end

---@param config GlobalConfig
local function patch_autocommands(config)
  for _, au in pairs(config.autocommands) do
    au.wk = mk_wk_configs(au)
  end
end

---@param config WkConfig
---@param add_opts? Opts
local function setup_config(config, add_opts)
  local wk = require "which-key"
  -- for _, wk_config in ipairs(config.wk) do
  --   wk.register(wk_config[1], vim.tbl_extend("error", wk_config[2], add_opts))
  -- end
  wk.add(vim.tbl_extend("error", config.wk, add_opts))
end

---@param root Node
function M.setup(root)
  local wk = require "which-key"
  local config = internal.mk_config(root)
  local wk_configs = mk_wk_configs(config)
  wk.add(wk_configs)
  patch_autocommands(config)
  internal.setup_autocommands(config.autocommands, setup_config)
end

return M
