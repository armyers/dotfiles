---@meta
-- Type stubs for the Rex Lua API, for lua-language-server. Not loaded by Rex.
--
-- Rex ships no type definitions, so this is hand-written from the `rex` table
-- (introspected with `rex do -e`) and the calls init.lua makes. Signatures
-- marked `...any` aren't known in detail. `rex.session` methods are resolved
-- at runtime from the server API (`rex api list`, `rex api describe
-- session.<method>`), so only the ones used here are declared.

---@class RexContext
---@field session_id? string
---@field window_id? string
---@field block_id? string

---@class RexActionSpec
---@field name string Action name (no dots)
---@field title? string Title shown in the command palette
---@field args? table<string, string> Argument names and their types
---@field run fun(ctx: RexContext, args: table): any

---@class RexBlockSpec
---@field flavor string e.g. "com.superlogical.terminal.shell"
---@field label? string
---@field options? { cwd?: string, command?: string[], path_prepend?: string[] }

---@class RexSplitSpec
---@field direction "horizontal"|"vertical"
---@field ratio? number
---@field before RexLayout
---@field after RexLayout

---@alias RexLayout { block: RexBlockSpec }|{ split: RexSplitSpec }

---@class RexNewLayerArgs
---@field session_id? string
---@field bounds? number[] { x, y, width, height } as fractions of the window
---@field focus? boolean
---@field layout RexLayout

---@class RexSessionApi
local session = {}

---@param args RexNewLayerArgs
---@return table? result, string? err
function session.new_layer(args) end

---@param args { session_id?: string, block_id: string }
---@return table? result, string? err
function session.focus_block(args) end

---@param args? table
---@return { sessions: { session_id: string, label?: string }[] }? result, string? err
function session.list(args) end

---@class rex
---@field session RexSessionApi Server `session.*` methods
---@field session_id string
---@field block_id string
---@field args table
rex = {}

---Define an action that bindings, the palette and `rex do` can run.
---@param spec RexActionSpec
function rex.action(spec) end

---Bind a key, such as "cmd+shift+p", to an action.
---@param key string
---@param action string
---@param args? table
function rex.bind(key, action, args) end

---Remove a key binding.
---@param key string
function rex.unbind(key) end

---@return table
function rex.bindings() end

---Run another action (in scripts run by `rex do`).
---@param action string
---@param args? table
---@return any
function rex.invoke(action, args) end

---Call a server API method by name, as `rex api call` does.
---@param method string
---@param args? table
---@return any result, string? err
function rex.call(method, args) end

---Subscribe to an event. Not available in init.lua.
---@param event string
---@param fn function
function rex.on(event, fn) end

---@param ... any
function rex.after(...) end

---@param ... any
function rex.every(...) end

---@param ... any
function rex.sleep(...) end

---@param ... any
function rex.wait(...) end

---@param ... any
function rex.stop(...) end

---@param ... any
function rex.log(...) end

---@param ... any
function rex.mode(...) end

---@return table
function rex.modes() end

---@param ... any
function rex.host(...) end

---@param ... any
function rex.server(...) end

---@return table
function rex.servers() end

rex.client = {}

---Queue a client action (such as "session.switch"). Works inside actions only.
---@param action string
---@param args? table
function rex.client.queue(action, args) end

rex.block = {}

---Call a block method, such as ("com.superlogical.terminal", "write", {...}).
---@param creator string
---@param method string
---@param args? table
---@return any result, string? err
function rex.block.call(creator, method, args) end

---Run a program: rex.exec(argv, opts).
---@class RexExec
---@overload fun(argv: string[], opts?: table): any, string?
rex.exec = {}

---@param argv string[]
---@param opts? table
---@return any
function rex.exec.start(argv, opts) end

rex.json = {}

---@param value any
---@return string
function rex.json.encode(value) end

---@param text string
---@return any
function rex.json.decode(text) end

rex.layout = {}

---@param ... any
---@return RexLayout
function rex.layout.block(...) end

---@param ... any
---@return RexLayout
function rex.layout.horizontal(...) end

---@param ... any
---@return RexLayout
function rex.layout.vertical(...) end

rex.ui = {}

---Ask for text in the command palette.
---@param ... any
---@return string? value
function rex.ui.input(...) end

---Pick from a list in the command palette.
---@param ... any
---@return any choice
function rex.ui.pick(...) end
