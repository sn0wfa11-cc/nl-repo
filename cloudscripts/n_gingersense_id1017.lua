-- codex: inlined local require loader
local __codex_inlined_modules = __codex_inlined_modules or {}
local function __codex_require(name, loader)
    local cached = __codex_inlined_modules[name]
    if cached ~= nil then
        return cached
    end

    local value = loader()
    if value == nil then
        value = true
    end

    __codex_inlined_modules[name] = value
    return value
end

local _ = require("ffi");
local l_pui_0 = __codex_require("neverlose/pui", function()



    -- perfect user interface
    ----- neverlose



    --------------------------------------------------------------------------------
    -- #region :: Header


    --
    -- #region : Definitions

    local _PUIVERSION = 1

    --#region: localization

    local print, require, print_raw, print_error, color, next, vector, type, pairs, ipairs, getmetatable, setmetatable, assert, rawget, rawset, rawequal, rawlen, unpack, select, tonumber, tostring, error, pcall, xpcall, print_dev =
    	  print, require, print_raw, print_error, color, next, vector, type, pairs, ipairs, getmetatable, setmetatable, assert, rawget, rawset, rawequal, rawlen, unpack, select, tonumber, tostring, error, pcall, xpcall, print_dev


    local C = function (t) local c = {} for k, v in next, t do c[k] = v end return c end

    local table, math, string, ui = C(table), C(math), C(string), C(ui)

    --#endregion

    --#region: global table

    table.find = function (t, j)  for k, v in next, t do if v == j then return k end end return false  end
    table.ifind = function (t, j)  for i = 1, table.maxn(t) do if t[i] == j then return i end end  end
    table.ihas = function (t, ...) local arg = {...} for i = 1, table.maxn(t) do for j = 1, #arg do if t[i] == arg[j] then return true end end end return false end

    table.filter = function (t)  local res = {} for i = 1, table.maxn(t) do if t[i] ~= nil then res[#res+1] = t[i] end end return res  end
    table.append = function (t, ...)  for i, v in ipairs{...} do table.insert(t, v) end  end
    table.appendf = function (t, ...)  local arg = {...} for i = 1, table.maxn(arg) do local v = arg[i] if v ~= nil then t[#t+1] = v end end  end
    table.range = function (t, i, j)  local r = {} for l = i or 0, j or #t do r[#r+1] = t[l] end return r  end
    table.copy = function (o) if type(o) ~= "table" then return o end local r = {} for k, v in next, o do r[table.copy(k)] = table.copy(v) end return r end

    math.round = function (value)  return math.floor (value + 0.5)  end
    math.lerp = function (a, b, w)  return a + (b - a) * w  end

    local ternary = function (c, a, b)  if c then return a else return b end  end
    local aserror = function (a, msg, level) if not a then error(msg, level and level + 1 or 4) end end
    local contend = function (func, callback, ...)
    	local t = { pcall(func, ...) }
    	if not t[1] then if type(callback) == "function" then return callback(t[2]) else error(t[2], callback or 2) end end
    	return unpack(t, 2)
    end

    local debug = setmetatable({
    	warning = function (...)
    		print_raw("[\ae09334ffpui", "] ", ...)
    	end,
    	error = function (...)
    		print_raw("[\aef6060ffpui", "] ", ...)
    		cvar.play:call("ui/menu_invalid.wav")
    		error()
    	end
    }, {
    	__call = function (self, ...)
    		if _IS_MARKET then return end
    		print_raw("\a74a6a9ffpui - ", ...)
    		print_dev(...)
    	end
    })

    --#endregion

    --#region: directory tools

    local dirs = {
    	execute = function (t, path, func)
    		local p, k for _, s in ipairs(path) do
    			k, p, t = s, t, t[s]
    			if t == nil then return end
    		end
    		if p[k] ~= nil then func(p[k], p) end
    	end,
    	replace = function (t, path, value)
    		local p, k for _, s in ipairs(path) do
    			k, p, t = s, t, t[s]
    			if t == nil then return end
    		end
    		p[k] = value
    	end,
    	find = function (t, path)
    		local p, k
    		for _, s in ipairs(path) do
    			k, p, t = s, t, t[s]
    			if type(t) ~= "table" then break end
    		end
    		return p[k]
    	end,
    }

    dirs.pave = function (t, place, path)
    	local p = t for i, v in ipairs(path) do
    		if type(p[v]) == "table" then p = p[v]
    		else p[v] = (i < #path) and {} or place  p = p[v]  end
    	end return t
    end

    dirs.extract = function (t, path)
    	if not path or #path == 0 then return t end
    	local j = dirs.find(t, path)
    	return dirs.pave({}, j, path)
    end

    --#endregion

    local pui, pui_mt, methods_mt = {}, {}, { element = {}, group = {} }
    local tools, elemence = {}, {}
    local config, is_setup = {}, false

    local stringlist

    --
    local dpi = render.get_scale(1)

    -- #endregion
    --

    --
    -- #region : Elements

    --#region: definitions

    local elements = {
    	switch					= { type = "boolean",	arg = 2 },
    	slider					= { type = "number",	arg = 6 },
    	combo					= { type = "string",	arg = 2, variable = true },
    	language				= { type = "string",	arg = 2, variable = true },
    	selectable				= { type = "table",		arg = 2, variable = true },
    	button					= { type = "function",	arg = 3, unsavable = true },
        list					= { type = "number",	arg = 2, variable = true },
        listable				= { type = "table",		arg = 2, variable = true },
        label					= { type = "string",	arg = 1, unsavable = true },
        texture					= { type = "userdata",	arg = 5, unsavable = true },
        image					= { type = "userdata",	arg = 5, unsavable = true },
        hotkey					= { type = "number",	arg = 2 },
        input					= { type = "string",	arg = 2 },
        textbox					= { type = "string",	arg = 2 },
        color_picker			= { type = "userdata",	arg = 2 },
        value					= { type = "any",		arg = 2 },
    	["sol.lua::LuaVarClr"]	= { type = "userdata",	arg = 2 },
    	[""]					= { type = "any",		arg = 2 },
    }

    --#endregion

    --#region: methods parsing

    local __mt = {
    	group = {}, wrp_group = {},
    	element = {}, wrp_element = {},
    	events = {}
    } do
    	local element = ui.find("Miscellaneous", "Main", "Movement", "Air Duck")
        local group = element:parent()

    	local element_keys, group_keys = { "__eq", "__index", "__name", "__type", "color_picker", "create", "disabled", "export", "get", "get_override", "id", "import", "key", "list", "name", "new", "override", "parent", "reset", "set", "set_callback", "tooltip", "type", "unset_callback", "update", "visibility",
    	}, { "__eq", "__index", "__name", "__type", "button", "color_picker", "combo", "create", "disabled", "export", "hotkey", "import", "input", "label", "list", "listable", "name", "parent", "selectable", "slider", "switch", "texture", "value", "visibility", }

    	--

    	for i = 1, #element_keys do
    		local k = element_keys[i]
    		local v = element[k]
    		__mt.element[k], __mt.wrp_element[k] = v, function (self, ...) return v(self.ref, ...) end
    	end

    	for i = 1, #group_keys do
    		local k = group_keys[i]
    		local v = group[k]
    		__mt.group[k], __mt.wrp_group[k] = v, function (self, ...) return v(self.ref, ...) end
    	end
    end

    --#endregion

    --#region: weak tables

    local icons = setmetatable({}, {
        __mode = "k",
        __index = function (self, name)
            local icon = ui.get_icon(name)
    		if #icon == 0 then
    			debug.warning(icon, ("<%s> icon not found"):format(name))
    			return "[?]"
    		end
            self[name] = icon
            return self[name]
        end
    })

    local groups = setmetatable({}, {
    	__mode = "k",
    	__index = function (self, raw)
    		local key, group
    		local kind = type(raw)

    		if kind == "table" then
    			if raw.__name == "pui::group" then return raw.ref end
    			for i = 1, #raw do  raw[i] = tools.format(raw[i])  end

    			key, group = raw[1] .."-".. (raw[2] or ""), ui.create(unpack(raw))
    		elseif kind == "userdata" and raw.__name == "sol.lua::LuaGroup" then
    			key, group = tostring(raw), raw
    		else
    			raw = tools.format(raw)
    			key, group = tostring(raw), ui.create(raw)
    		end

    		self[key] = group

    		return self[key]
    	end
    })

    --#endregion

    -- #endregion
    --

    --
    -- #region : Utils

    --#region: tools

    do
    	local fmethods = {
    		gradients = function (col, text)
    			local colors = {}; for w in string.gmatch(col, "\b%x+") do
    				colors[#colors+1] = color(string.sub(w, 2))
    			end
    			if #colors > 0 then return tools.gradient(text, colors) end
    		end,
    		colors = function (col)
    			-- debug.warning("\ae09334ff\"\\a[...]\"\aDEFAULT is obsolete. Update to \ae09334ff\\b<...>\aDEFAULT and \ae09334ffpui.macros")
    			return pui.colors[col] and ("\a".. pui.colors[col]:to_hex()) or "\aDEFAULT"
    		end,
    		macros = setmetatable({}, {
    			__newindex = function (self, key, value)
    				local kv = type(value)
    		
    				if kv == "string" then
    				elseif kv == "userdata" and value.__name == "sol.ImColor" then
    					value = "\a" .. value:to_hex()
    				else
    					value = tostring(value)
    				end
    		
    				rawset(self, tostring(key), value)
    			end,
    			__index = function (self, key) return rawget(self, key) end
    		})
    	}

    	pui.macros = fmethods.macros

    	tools.format = function (s)
    		if type(s) == "string" then
    			if stringlist then stringlist[s] = true end
    			s = string.gsub(s, "\b<(.-)>", fmethods.macros)
    			s = string.gsub(s, "[\v\r]", { ["\v"] = "\a{Link Active}", ["\r"] = "\aDEFAULT" })
    			s = string.gsub(s, "([\b%x]-)%[(.-)%]", fmethods.gradients)
    			s = string.gsub(s, "\a%[(.-)%]", fmethods.colors)
    			s = string.gsub(s, "\f<(.-)>", icons)
    		end

    		return s
    	end

    	tools.gradient = function (text, colors)
    		local symbols, length = {}, #(text:gsub(".[\128-\191]*", "a"))
    		local s = 1 / (#colors - 1)

    		local i = 0
    		for letter in string.gmatch(text, ".[\128-\191]*") do
    			i = i + 1

    			local weight = i / length
    			local cw = weight / s
    			local j = math.ceil(cw)
    			local w = (cw / j)
    			local L, R = colors[j], colors[j+1]

    			local r = L.r + (R.r - L.r) * w
    			local g = L.g + (R.g - L.g) * w
    			local b = L.b + (R.b - L.b) * w
    			local a = L.a + (R.a - L.a) * w

    			symbols[#symbols+1] = ("\a%02x%02x%02x%02x%s"):format(r, g, b, a, letter)
    		end

    		symbols[#symbols+1] = "\aDEFAULT"

    		return table.concat(symbols)
    	end
    end

    --#endregion

    --#region: elemence

    do
    	elemence.new = function (ref)
    		local this = { ref = ref }
    		--

    		this.__depend = { {}, {} }
    		this[0], this[1] = {
    			type = __mt.element.type(this.ref),
    			events = {}, callbacks = {},
    		}, {}

    		this[0].savable = not elements[this[0].type].unsavable == true
    		--

    		if this[0].type ~= "button" then
    			local v1, v2 = __mt.element.get(this.ref)
    			if v2 ~= nil then
    				this.value = { v1, v2 }
    				__mt.element.set_callback(this.ref, function (self)
    					this.value = { __mt.element.get(self) }
    				end)
    			else
    				this.value = v1
    				__mt.element.set_callback(this.ref, function (self)
    					this.value = __mt.element.get(self)
    				end)
    			end
    		end

    		return setmetatable(this, methods_mt.element)
    	end

    	elemence.group = function (ref)
    		return setmetatable({
    			ref = ref, par = ref:parent(),
    			__depend = { {}, {} }
    		}, methods_mt.group)
    	end

    	elemence.dispense = function (key, ...)
    		local args, ctx = {...}, elements[key]

    		args.n = table.maxn(args)

    		local variable, counter = (ctx and ctx.variable) and type(args[2]) == "string", 1
    		args.req, args.misc = (ctx and not variable) and ctx.arg or args.n, {}

    		for i = 1, args.n do
                local v = args[i]
                local kind = type(v)

    			if i == 2 and ctx.variable and not variable then
    				for j = 1, #v do
    					v[j] = tools.format(v[j])
    				end
    			else
    				args[i] = tools.format(v)
    			end

                if kind == "userdata" and v.__name == "sol.Vector" then  args[i] = v * dpi  end

    			if i > args.req then
    				args.misc[counter], counter = v, counter + 1
    			end
    		end

    		return args
    	end

    	elemence.memorize = function (self, path, location)
    		if type(self) ~= "table" or self.__name ~= "pui::element" or self[0].skipsave then return end

    		location = location or config
    		local main = false
    		if self[0].savable then
    			dirs.pave(location, self.ref, path)
    			main = true
    		end

    		if rawget(self, "color") then
    			local pathc = table.copy(path)
    			pathc[#pathc] = (main and "*" or "") .. path[#path]
    			dirs.pave(location, self.color.ref, pathc)
    		elseif next(self[1]) then
    			local pathc, gear = table.copy(path), {}
    			pathc[#pathc] = (main and "~" or "") .. path[#path]
    			for k, v in next, self[1] do
    				if v[0].savable and not v[0].skipsave then
    					gear[k] = v.ref
    					if rawget(v, "color") then gear["*"..k] = v.color.ref end
    				end
    			end
    			dirs.pave(location, gear, pathc)
    		end
    	end

    	elemence.features = function (self, args)
    		if self[0].type == "image" or self[0].type == "value" then return end

    		local had_child, had_tooltip = false, false

    		for i = 1, table.maxn(args) do
    			local v = args[i]
    			local t = type(v)

    			if not had_child and t == "function" then
    				local c
    				methods_mt.element.create(self)
    				self[1], c = v(self[0].gear, self)
    				if c ~= nil then self[0].gear:depend{self, c} end
    				had_child = true

    			elseif not had_child and (t == "userdata" and v.__name == "sol.ImColor") or (t == "table" and (v[1] and v[1].__name == "sol.ImColor" or v[next(v)] and v[next(v)][1].__name == "sol.ImColor")) then
    				local im = t == "table"
    				local g = im and v[1] or v
    				local d = v[2]

    				methods_mt.element.color_picker(self, g)
    				if d ~= nil then self.color:depend{self, d} end
    				had_child = true

    			elseif not had_tooltip and t == "string" or (t == "table" and type(v[1]) == "string") then
    				__mt.element.tooltip(self.ref, tools.format(v))
    				had_tooltip = true
    			elseif i == 2 and v == false then
    				self[0].skipsave = true
    			end
    		end
    	end

    	--#region: .depend

    	local cases = {
    		combo = function (v)
    			if v[3] == true then
    				return v[1].value ~= v[2]
    			else
    				for i = 2, #v do
    					if v[1].value == v[i] then return true end
    				end
    			end
    			return false
    		end,
    		list = function (v)
    			if v[3] == true then
    				return v[1].value ~= v[2]
    			else
    				for i = 2, #v do
    					if v[1].value == v[i] then return true end
    				end
    			end
    			return false
    		end,
    		selectable = function (v)
    			if v[2] == true then
    				return #v[1].value > 0
    			elseif v[3] == true then
    				return not table.ihas(v[1].value, unpack(v, 2))
    			else
    				return table.ihas(v[1].value, unpack(v, 2))
    			end
    		end,
    		listable = function (v)
    			if v[2] == true then
    				return #v[1].value > 0
    			elseif v[3] == true then
    				return not table.ihas(v[1].value, unpack(v, 2))
    			else
    				return table.ihas(v[1].value, unpack(v, 2))
    			end
    		end,
    		slider = function (v)
    			return v[2] <= v[1].value and v[1].value <= (v[3] or v[2])
    		end,
    	}

    	local depend = function (v)
    		local condition = false

    		if type(v[2]) == "function" then
    			condition = v[2]( v[1] )
    		else
    			local f = cases[v[1][0].type]
    			if f then condition = f(v)
    			else condition = v[1].value == v[2] end
    		end

    		return condition and true or false
    	end

    	elemence.dependant = function (__depend, dependant, disabler)
    		local count = 0

    		for i = 1, #__depend do
    			count = count + ( depend(__depend[i]) and 1 or 0 )
    		end

    		local eligible = count >= #__depend
    		local kind = dependant.__name == "sol.lua::LuaGroup" and "group" or "element"
    		__mt[kind][disabler and "disabled" or "visibility"](dependant, ternary(disabler, not eligible, eligible))
    	end

    	--#endregion
    end

    --#endregion

    -- #endregion
    --


    -- #endregion ------------------------------------------------------------------
    --



    --------------------------------------------------------------------------------
    -- #region :: PUI


    --
    -- #region : pui

    --#region: variables

    pui.version = _PUIVERSION

    pui.colors = {}
    pui.accent, pui.alpha = ui.get_style("Link Active"), ui.get_alpha()
    pui.menu_position, pui.menu_size = ui.get_position(), ui.get_size()

    events.render:set(function ()
    	pui.accent, pui.alpha = ui.get_style("Link Active"), ui.get_alpha()
    	pui.menu_position, pui.menu_size = ui.get_position(), ui.get_size()
    end)

    --#endregion

    --#region: features

    pui.string = tools.format

    pui.create = function (tab, name, align)
    	if type(name) == "table" then
    		local collection = {}
    		for k, v in ipairs(name) do
    			collection[ v[1] or k ] = elemence.group( groups[{tab, v[2], v[3]}] )
    		end
    		return collection
    	else
    		return elemence.group( groups[name and {tab, name, align} or tab] )
    	end
    end

    pui.find = function (...)
    	local arg = {...}
    	local children for i, v in ipairs(arg) do
    		if type(v) == "table" then
    			children, arg[i] = v, nil
    		break end
    	end

    	local found = { ui.find( unpack(arg) ) }

    	for i, v in ipairs(found) do
    		found[i] = elemence[v.__name == "sol.lua::LuaGroup" and "group" or "new"](v)
    	end

    	if found[2] and found[2].ref.__name == "sol.lua::LuaVar" then
    		found[1].color, found[2] = found[2], nil
    	elseif children and found[1] then
    		for k, v in next, children do
    			local path = {...}
    			path[#path] = v
    			found[1][1][k] = pui.find( unpack(path) )
    		end
    	end


    	return found[1]
    end

    pui.sidebar = function (name, icon)
    	name, icon = tools.format(name), icon and tools.format(icon) or nil

    	ui.sidebar(name, icon)
    end

    pui.get_icon = function (name)
    	return icons[name]
    end

    pui.traverse = function (t, f, p)
    	p = p or {}

    	if type(t) == "table" and (t.__name ~= "pui::element" and t.__name ~= "pui::group") and t[#t] ~= "~" then
    		for k, v in next, t do
    			local np = table.copy(p); np[#np+1] = k
    			pui.traverse(v, f, np)
    		end
    	else
    		f(t, p)
    	end
    end

    pui.translate = function (original, translations)
    	original = tools.format(original)
    	for k, v in next, translations or {} do
    		ui.localize(k, original, tools.format(v))
    	end
    	return original
    end

    do -- categories
    	local mt = {
    		create = function (self, name, align)
    			return elemence.group(__mt.group.create(self[1], tools.format(name), align))
    		end
    	}	mt.__index = mt

    	local sidebar = ui.find("Aimbot", "Anti Aim"):parent():parent()
    	local cats = {}

    	pui.category = function (name, tab)
    		name, tab = tostring(tools.format(name)), tostring(tools.format(tab))
    		local ref = contend(ui.find, function () end, name, tab)

    		if not cats[name] then
    			cats[name] = {}
    			if not ref then cats[name][0] = sidebar:create(name) end
    		end
    		if not cats[name][tab] then
    			if ref then cats[name][tab] = ref
    			else cats[name][tab] = cats[name][0]:create(tab) end
    		end

    		return setmetatable({cats[name][tab]}, mt)
    	end
    end

    pui.string_recorder = {
    	open = function () stringlist = {} end,
    	close = function ()
    		if stringlist then
    			local list, count = {}, 0
    			for k, v in next, stringlist do
    				count = count + 1
    				list[count] = k
    			end
    			stringlist = nil
    			return list
    		end
    	end
    }

    --#endregion

    --#region: config system

    do
    	pui.is_loading_config, pui.is_saving_config = false, false

    	local function traverse_b (t, f, p)
    		p = p or {}

    		if type(t) == "table" and t._S == nil then
    			for k, v in next, t do
    				local np = table.copy(p); np[#np+1] = k
    				traverse_b(v, f, np)
    			end
    		else
    			f(t, p)
    		end
    	end

    	local convert = function (t)
    		local new = {}
    		traverse_b(t, function (v, p)
    			if type(v) == "table" and v._S ~= nil then
    				if v._C then
    					local col = table.copy(p)
    					col[#col] = "*" .. col[#col]
    					dirs.pave(new, v._C, col)
    					dirs.pave(new, v._S, p)
    				else
    					local gear = table.copy(v)
    					gear._S = nil
    					for gk, gv in next, gear do
    						if type(gv) == "table" and gv._C then
    							gear["*"..gk], gear[gk] = gv._C, gv._S
    						end
    					end

    					local gearpath = table.copy(p)
    					gearpath[#gearpath] = "~" .. gearpath[#gearpath]
    					dirs.pave(new, gear, gearpath)
    					dirs.pave(new, v._S, p)
    				end
    			else
    				dirs.pave(new, v, p)
    			end
    		end)
    		return new
    	end

    	local locate = function (init, arg)
    		if type(arg[1]) == "table" then
    			local r = {}
    			for i, v in ipairs(arg) do
    				local d = dirs.find(init, v)
    				dirs.pave(r, d, v)
    			end
    			
    			return r
    		else
    			return dirs.extract(init, arg)
    		end
    	end

    	local save = function (location, ...)
    		pui.is_saving_config = true

    		local arg, packed = {...}, {}

    		pui.traverse(locate(location, arg), function (ref, path)
    			local etype = __mt.element.type(ref)
    			local value, value2 = __mt.element[etype == "hotkey" and "key" or "get"](ref)
    			local vtype, v2type = type(value), type(value2)

    			if etype == "color_picker" then
    				if vtype == "table" then
    					value2, v2type = value, vtype
    					value, vtype = __mt.element.list(ref)[1], "string"
    				end

    				if value2 then
    					value = { value }
    					if v2type == "table" then
    						for i = 1, #value2 do
    							value[#value+1] = "#".. value2[i]:to_hex()
    						end
    					else
    						value[2] = "#".. value2:to_hex()
    					end
    					value[#value+1] = "~"
    				else
    					value = "#".. value:to_hex()
    				end
    			elseif vtype == "table" then
    				value[#value+1] = "~"
    			end

    			dirs.pave(packed, value, path)
    		end)

    		pui.is_saving_config = false
    		return packed
    	end
    	local load = function (location, data, ...)
    		if not data then return end

    		local arg, reset = {...}, true
    		if arg[1] == false then table.remove(arg, 1); reset = false end

    		pui.is_loading_config = true

    		local packed = convert(locate(data, arg))
    		pui.traverse(locate(location, arg), function (ref, path)
    			local value = dirs.find(packed, path)

    			local multicolor
    			local vtype, etype = type(value), __mt.element.type(ref)
    			local object = elements[etype] or elements[ref.__name]

    			if etype == "color_picker" then
    				if vtype == "string" and value:sub(1, 1) == "#" then
    					value = color(value)
    					vtype = "userdata"
    				elseif vtype == "table" then
    					value[#value] = nil
    					for i = 2, #value do value[i] = color(value[i]) end
    					multicolor = true
    					vtype = "userdata"
    				end
    			elseif vtype == "table" and value[#value] == "~" then
    				value[#value] = nil
    			end

    			--
    			if not object or (object.type ~= "any" and object.type ~= vtype) then
    				return reset and __mt.element.reset(ref) or nil
    			end

    			pcall(function ()
    				if etype == "hotkey" then
    					__mt.element.key(ref, value)
    				elseif etype == "color_picker" and multicolor then
    					__mt.element.set(ref, value[1])
    					__mt.element.set(ref, value[1], table.range(value, 2))
    				else
    					__mt.element.set(ref, value)
    				end
    			end)
    		end)

    		pui.is_loading_config = false
    	end

    	local package_mt = {
    		__type = "pui::package", __metatable = false,
    		__call = function (self, raw, ...)
    			return (type(raw) == "table" and load or save)(self[0], raw, ...)
    		end,
    		save = function (self, ...) return save(self[0], ...) end,
    		load = function (self, ...) load(self[0], ...) end,
    	}	package_mt.__index = package_mt

    	pui.setup = function (t, isolate)
    		if isolate == true then
    			local package = { [0] = {} }
    			pui.traverse(t, function (r, p) elemence.memorize(r, p, package[0]) end)
    			return setmetatable(package, package_mt)
    		else
    			if is_setup then return debug.warning("config is already setup by this or another script") end
    			pui.traverse(t, elemence.memorize)
    			is_setup = true
    			return t
    		end
    	end

    	pui.save = function (...) return save(config, ...) end
    	pui.load = function (...) load(config, ...) end
    end

    --#endregion

    -- #endregion
    --

    --
    -- #region : methods

    methods_mt.element = {
    	__metatable = false,
    	__type = "pui::element", __name = "pui::element",
    	__tostring = function (self) return string.format("pui::element.%s \"%s\"", self[0].type, self.ref:name()) end,
    	__eq = function (a, b) return __mt.element.__eq(a.ref, b.ref) end,
    	__index = function (self, key)
    		return rawget(methods_mt.element, key) or rawget(__mt.wrp_element, key) or rawget(self[1], key)
    	end,
    	__call = function (self, ...)
    		return (#{...} == 0 and __mt.element.get or __mt.element.set)(self.ref, ...)
    	end,

    	--

    	create = function (self)
    		self[0].gear = self[0].gear or elemence.group(__mt.element.create(self.ref))
    		return self[0].gear
    	end,

    	depend = function (self, ...)
    		local arg = {...}
    		local disabler = arg[1] == true

    		local __depend = self.__depend[disabler and 2 or 1]
    		for i = disabler and 2 or 1, table.maxn(arg) do
    			local v = arg[i]
    			if v then
    				if v.__name == "pui::element" then v = {v, true} end

    				v[0] = false
    				__depend[#__depend+1] = v

    				local check = function () elemence.dependant(__depend, self.ref, disabler) end
    				check()

    				__mt.element.set_callback(v[1].ref, check)
    			end
    		end

    		return self
    	end,

    	--

    	name = function (self, s)
    		if s then	__mt.element.name(self.ref, tools.format(s))
    		else		return __mt.element.name(self.ref) end
    	end,
    	set_name = function (self, s)
    		__mt.element.name(self.ref, tools.format(s))
    	end,
    	get_name = function (self)
    		return __mt.element.name(self.ref)
    	end,

    	type = function (self) return self[0].type end,
    	get_type = function (self) return self[0].type end,

    	list = function (self)
    		return __mt.element.list(self.ref)
    	end,
    	get_list = function (self)
    		return __mt.element.list(self.ref)
    	end,
    	update = function (self, ...)
    		__mt.element.update(self.ref, ...)

    		if self[0].type == "list" or self[0].type == "listable" then
    			local value, list = __mt.element.get(self.ref), __mt.element.list(self.ref)
    			if not list then return end
    			local max = #list
    	
    			if type(value) == "number" then
    				if value > max then
    					__mt.element.set(self.ref, max)
    					self.value = max
    				end
    			else
    				local id = table.ifind(list, value)
    	
    				if id == nil or id > max then
    					__mt.element.set(self.ref, list[max])
    					self.value = list[max]
    				end
    			end
    		end
    	end,

    	tooltip = function (self, t)
    		if t then	__mt.element.tooltip(self.ref, tools.format(t))
    		else		return __mt.element.tooltip(self.ref) end
    	end,
    	set_tooltip = function (self, t)
    		__mt.element.tooltip(self.ref, tools.format(t))
    	end,
    	get_tooltip = function (self)
    		return __mt.element.tooltip(self.ref)
    	end,

    	set_visible = function (self, v)
    		__mt.element.visibility(self.ref, v)
    	end,
    	get_visible = function (self)
    		__mt.element.visibility(self.ref)
    	end,

    	set_disabled = function (self, v)
    		__mt.element.disabled(self.ref, v)
    	end,
    	get_disabled = function (self)
    		__mt.element.disabled(self.ref)
    	end,

    	get_color = function (self)
    		return rawget(self, "color") and self.color.value
    	end,
    	color_picker = function (self, default)
    		self.color = elemence.new(__mt.element.color_picker(self.ref, default))

    		return self.color
    	end,

    	set_event = function (self, event, fn, condition)
    		if condition == nil then condition = true end
    		local fncond, latest = type(condition) == "function", fn

    		self[0].events[fn] = function ()
    			local permission

    			if fncond then permission = condition(self) and true or false
    			else permission = self.value == condition end

    			if latest ~= permission then
    				events[event](fn, permission)
    				latest = permission
    			end
    		end
    		self[0].events[fn]()
    		__mt.element.set_callback(self.ref, self[0].events[fn])
    	end,
    	unset_event = function (self, event, fn)
    		events[event].unset(events[event], fn)
    		__mt.element.unset_callback(self.ref, self[0].events[fn])
    		self[0].events[fn] = nil
    	end,

    	set_callback = function (self, fn, once)
    		self[0].callbacks[fn] = function () fn(self) end
    		__mt.element.set_callback(self.ref, self[0].callbacks[fn], once)
    	end,
    	unset_callback = function (self, fn)
    		if self[0].callbacks[fn] then
    			__mt.element.unset_callback(self.ref, self[0].callbacks[fn])
    			self[0].callbacks[fn] = nil
    		end
    	end,

    	override = function (self, ...)
    		__mt.element.override(self.ref, ...)
    	end,
    	get_override = function (self)
    		return __mt.element.get_override(self.ref)
    	end,
    }

    methods_mt.group = {
    	__name = "pui::group", __metatable = false,
    	__index = function (self, key)
    		return methods_mt.group[key] or (elements[key] and pui_mt.__index(self, key) or __mt.wrp_group[key])
    	end,

    	name = function (self, s, t)
    		local ref = t == true and self.par or self.ref
    		if s then	__mt.group.name(ref, tools.format(s))
    		else		return __mt.group.name(ref) end
    	end,
    	set_name = function (self, s, t)
    		__mt.group.name(t == true and self.par or self.ref, tools.format(s))
    	end,
    	get_name = function (self, t)
    		return __mt.group.name(t == true and self.par or self.ref)
    	end,

    	disabled = function (self, b, t)
    		local ref = t == true and self.par or self.ref
    		if b ~= nil then   __mt.group.disabled(ref, b)
    		else		return __mt.group.disabled(ref) end
    	end,
    	set_disabled = function (self, b, t)
    		__mt.group.disabled(t == true and self.par or self.ref, b and true or false)
    	end,
    	get_disabled = function (self, t)
    		return __mt.group.disabled(t == true and self.par or self.ref)
    	end,

    	set_visible = function (self, b)
    		__mt.group.visibility(self.ref, b and true or false)
    	end,
    	get_visible = function (self)
    		return __mt.group.visibility(self.ref)
    	end,

    	depend = methods_mt.element.depend
    }

    -- #endregion
    --

    --
    -- #region : pui_mt

    do
    	local cached = {} for key in next, elements do
    		cached[key] = function (origin, ...)
    			local is_child = origin.__name == "pui::group"
    			local group = is_child and origin.ref or groups[origin]

    			local args = elemence.dispense(key, ...)
    			local this = elemence.new( __mt.group[key]( group, unpack(args, 1, args.n < args.req and args.n or args.req) ) )

    			elemence.features(this, args.misc)

    			return this
    		end
    	end

    	pui_mt.__metatable = false
    	pui_mt.__name = "pui::basement"
    	pui_mt.__index = function (self, key)
    		if not elements[key] then return ui[key] end
    		return cached[key]
    	end
    end

    -- #endregion
    --


    -- #endregion ------------------------------------------------------------------
    --




    return setmetatable(pui, pui_mt) ---------------------------<  enQ • 1927  >----
end);
local l_base64_0 = __codex_require("neverlose/base64", function()
    local shl, shr, band = bit.lshift, bit.rshift, bit.band
    local char, byte, gsub, sub, format, concat, tostring, error, pairs = string.char, string.byte, string.gsub, string.sub, string.format, table.concat, tostring, error, pairs

    local extract = function(v, from, width)
    	return band(shr(v, from), shl(1, width) - 1)
    end

    local function makeencoder(alphabet)
    	local encoder, decoder = {}, {}
    	for i=1, 65 do
    		local chr = byte(sub(alphabet, i, i)) or 32 -- or ' '
    		if decoder[chr] ~= nil then
    			error('invalid alphabet: duplicate character ' .. tostring(chr), 3)
    		end
    		encoder[i-1] = chr
    		decoder[chr] = i-1
    	end
    	return encoder, decoder
    end

    local encoders, decoders = {}, {}

    encoders['base64'], decoders['base64'] = makeencoder('ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=')
    encoders['base64url'], decoders['base64url'] = makeencoder('ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_')

    local alphabet_mt = {
    	__index = function(tbl, key)
    		if type(key) == 'string' and key:len() == 64 or key:len() == 65 then
    			-- if key is a valid looking base64 alphabet, try to make an encoder/decoder pair from it
    			encoders[key], decoders[key] = makeencoder(key)
    			return tbl[key]
    		end
    	end
    }

    setmetatable(encoders, alphabet_mt)
    setmetatable(decoders, alphabet_mt)

    local function encode(str, encoder)
    	encoder = encoders[encoder or 'base64'] or error('invalid alphabet specified', 2)

    	str = tostring(str)

    	local t, k, n = {}, 1, #str
    	local lastn = n % 3
    	local cache = {}

    	for i = 1, n-lastn, 3 do
    		local a, b, c = byte(str, i, i+2)
    		local v = a*0x10000 + b*0x100 + c
    		local s = cache[v]

    		if not s then
    			s = char(encoder[extract(v,18,6)], encoder[extract(v,12,6)], encoder[extract(v,6,6)], encoder[extract(v,0,6)])
    			cache[v] = s
    		end

    		t[k] = s
    		k = k + 1
    	end

    	if lastn == 2 then
    		local a, b = byte(str, n-1, n)
    		local v = a*0x10000 + b*0x100
    		t[k] = char(encoder[extract(v,18,6)], encoder[extract(v,12,6)], encoder[extract(v,6,6)], encoder[64])
    	elseif lastn == 1 then
    		local v = byte(str, n)*0x10000
    		t[k] = char(encoder[extract(v,18,6)], encoder[extract(v,12,6)], encoder[64], encoder[64])
    	end

    	return concat(t)
    end

    local function decode(b64, decoder)
    	decoder = decoders[decoder or 'base64'] or error('invalid alphabet specified', 2)

    	local pattern = '[^%w%+%/%=]'
    	if decoder then
    		local s62, s63
    		for charcode, b64code in pairs(decoder) do
    			if b64code == 62 then s62 = charcode
    			elseif b64code == 63 then s63 = charcode
    			end
    		end
    		pattern = format('[^%%w%%%s%%%s%%=]', char(s62), char(s63))
    	end

    	b64 = gsub(tostring(b64), pattern, '')

    	local cache = {}
    	local t, k = {}, 1
    	local n = #b64
    	local padding = sub(b64, -2) == '==' and 2 or sub(b64, -1) == '=' and 1 or 0

    	for i = 1, padding > 0 and n-4 or n, 4 do
    		local a, b, c, d = byte(b64, i, i+3)

    		local v0 = a*0x1000000 + b*0x10000 + c*0x100 + d
    		local s = cache[v0]
    		if not s then
    			local v = decoder[a]*0x40000 + decoder[b]*0x1000 + decoder[c]*0x40 + decoder[d]
    			s = char(extract(v,16,8), extract(v,8,8), extract(v,0,8))
    			cache[v0] = s
    		end

    		t[k] = s
    		k = k + 1
    	end

    	if padding == 1 then
    		local a, b, c = byte(b64, n-3, n-1)
    		local v = decoder[a]*0x40000 + decoder[b]*0x1000 + decoder[c]*0x40
    		t[k] = char(extract(v,16,8), extract(v,8,8))
    	elseif padding == 2 then
    		local a, b = byte(b64, n-3, n-2)
    		local v = decoder[a]*0x40000 + decoder[b]*0x1000
    		t[k] = char(extract(v,16,8))
    	end
    	return concat(t)
    end

    return {
    	encode = encode,
    	decode = decode
    }
end);
local l_clipboard_0 = __codex_require("neverlose/clipboard", function()
    local char_array = ffi.typeof 'char[?]'

    local native_GetClipboardTextCount = utils.get_vfunc('vgui2.dll', 'VGUI_System010', 7, 'int(__thiscall*)(void*)')
    local native_SetClipboardText = utils.get_vfunc('vgui2.dll', 'VGUI_System010', 9, 'void(__thiscall*)(void*, const char*, int)')
    local native_GetClipboardText = utils.get_vfunc('vgui2.dll', 'VGUI_System010', 11, 'int(__thiscall*)(void*, int, const char*, int)')

    local function get()
    	local len = native_GetClipboardTextCount()

    	if len > 0 then
    		local char_arr = char_array(len)

    		native_GetClipboardText(0, char_arr, len)
    		return ffi.string(char_arr, len - 1)
    	end
    end

    local function set(...)
    	local text = tostring(table.concat({ ... }))

    	native_SetClipboardText(text, string.len(text))
    end

    return {
    	set = set,
    	get = get
    }
end);
local l_smoothy_0 = __codex_require("neverlose/smoothy", function()
    local native_GetTimescale = utils.get_vfunc('engine.dll', 'VEngineClient014', 91, 'float(__thiscall*)(void*)')

    local to_pairs = {
        vector = { 'x', 'y', 'z' },
        imcolor =  { 'r', 'g', 'b', 'a' }
    }

    local function get_type(value)
        local val_type = type(value)

        if val_type == 'userdata' and value.__type then
            return string.lower(value.__type.name)
        end

        if val_type == 'boolean' then
            value = value and 1 or 0
        end

        return val_type
    end

    local function copy_tables(destination, keysTable, valuesTable)
        valuesTable = valuesTable or keysTable
        local mt = getmetatable(keysTable)

        if mt and getmetatable(destination) == nil then
            setmetatable(destination, mt)
        end

        for k,v in pairs(keysTable) do
            if type(v) == 'table' then
                destination[k] = copy_tables({}, v, valuesTable[k])
            else
                local value = valuesTable[k]

                if type(value) == 'boolean' then
                    value = value and 1 or 0
                end

                destination[k] = value
            end
        end

        return destination
    end

    local function resolve(easing_fn, previous, new, clock, duration)
        if type(new) == 'boolean' then new = new and 1 or 0 end
        if type(previous) == 'boolean' then previous = previous and 1 or 0 end

        local previous = easing_fn(clock, previous, new - previous, duration)

        if type(new) == 'number' then
            if math.abs(new-previous) <= .001 then
                previous = new
            end

            if previous % 1 < .0001 then
                previous = math.floor(previous)
            elseif previous % 1 > .9999 then
                previous = math.ceil(previous)
            end
        end

        return previous
    end

    local function perform_easing(ntype, easing_fn, previous, new, clock, duration)
        if to_pairs[ntype] then
            for _, key in ipairs(to_pairs[ntype]) do
                previous[key] = perform_easing(
                    type(v), easing_fn,
                    previous[key], new[key],
                    clock, duration
                )
            end

            return previous
        end

        if ntype == 'table' then
            for k, v in pairs(new) do
                previous[k] = previous[k] or v
                previous[k] = perform_easing(
                    type(v), easing_fn,
                    previous[k], v,
                    clock, duration
                )
            end

            return previous
        end

        return resolve(easing_fn, previous, new, clock, duration)
    end

    -- Make Smoothy
    local adjusted_speed

    local new = function(default, easing_fn)
        if type(default) == 'boolean' then
            default = default and 1 or 0
        end

        local mt = { }
        local mt_data = {
            value = default or 0,
            easing = easing_fn or function(t, b, c, d)
                return c * t / d + b
            end
        }

        function mt.update(self, duration, value, easing, ignore_adj_speed)
            if type(value) == 'boolean' then
                value = value and 1 or 0
            end

            local clock = globals.frametime / native_GetTimescale()
            local duration = duration or .15
            local value_type = get_type(value)
            local target_type = get_type(self.value)

            assert(value_type == target_type, string.format('type mismatch. expected %s (received %s)', target_type, value_type))

            if self.value == value then
                return value
            end

            if adjusted_speed and ignore_adj_speed ~= true then
                duration = duration * adjusted_speed
            end

            if clock <= 0 or clock >= duration then
                if target_type == 'imcolor' or target_type == 'vector' then
                    self.value = value:clone()
                elseif target_type == 'table' then
                    copy_tables(self.value, value)
                else
                    self.value = value
                end
            else
                local easing = easing or self.easing

                self.value = perform_easing(
                    target_type, easing,
                    self.value, value,
                    clock, duration
                )
            end

            return self.value
        end

        return setmetatable(mt, {
            __metatable = false,
            __call = mt.update,
            __index = mt_data
        })
    end

    local new_interp = function(initial_value)
        return setmetatable({
            previous = initial_value or 0
        }, {
            __call = function(self, new_value, mul)
                local mul = mul or 1
                local tickinterval = globals.tickinterval * mul
                local difference = math.abs(new_value - self.previous)

                if difference > 0 then
                    local clock = globals.frametime / native_GetTimescale()
                    local time = math.min(tickinterval, clock) / tickinterval

                    self.previous = self.previous + time * (new_value - self.previous)
                else
                    self.previous = new_value
                end

                self.previous = (self.previous % 1 < .0001) and 0 or self.previous

                return self.previous
            end
        })
    end

    local set_speed = function(new_speed)
        if new_speed == true then return adjusted_speed or 1 end
        if new_speed == nil then adjusted_speed = nil end

        if type(new_speed) == 'number' and new_speed >= 0 then
            adjusted_speed = new_speed
        end

        return adjusted_speed
    end

    return {
        new = new,
        new_interp = new_interp,
        set_speed = set_speed
    }
end);
local _ = __codex_require("neverlose/inspect", function()
    local function inspect(value, depth, seen)
        depth = depth or 0
        seen = seen or {}

        local kind = type(value)
        if kind ~= "table" then
            if kind == "string" then
                return string.format("%q", value)
            end
            return tostring(value)
        end

        if seen[value] then
            return "<cycle>"
        end

        if depth >= 4 then
            return "{...}"
        end

        seen[value] = true

        local parts = {}
        for key, item in pairs(value) do
            parts[#parts + 1] = "[" .. inspect(key, depth + 1, seen) .. "]=" .. inspect(item, depth + 1, seen)
        end

        seen[value] = nil
        return "{ " .. table.concat(parts, ", ") .. " }"
    end

    return inspect
end);
local l_lambotruck_0 = __codex_require("neverlose/lambotruck", function()
    local function __codex_make_stub()
        local stub = {}
        local mt

        mt = {
            __index = function(_, key)
                if key == "value" then
                    return false
                end
                if key == "text" then
                    return ""
                end
                if key == "name" then
                    return "neverlose/lambotruck"
                end
                if key == "get" then
                    return function(...)
                        return nil
                    end
                end
                if key == "is_open" or key == "has" or key == "contains" then
                    return function(...)
                        return false
                    end
                end
                return stub
            end,
            __newindex = function()
            end,
            __call = function()
                return stub
            end,
            __len = function()
                return 0
            end,
            __pairs = function()
                return next, {}, nil
            end,
            __tostring = function()
                return "neverlose/lambotruck (codex stub)"
            end,
        }

        return setmetatable(stub, mt)
    end

    return __codex_make_stub()
end);
utility_lerp = function(v7, v8, v9)
    return v7 + (v8 - v7) * v9;
end;
local v700 = new_class():struct("globals")({
    current_logo = 0, 
    logo_counter = 0, 
    states = {
        [1] = "stand", 
        [2] = "slow walk", 
        [3] = "run", 
        [4] = "duck", 
        [5] = "jump", 
        [6] = "duck jump", 
        [7] = "duck move"
    }, 
    main_states = {
        [1] = "stand", 
        [2] = "slow walk", 
        [3] = "run", 
        [4] = "duck", 
        [5] = "jump", 
        [6] = "duck jump", 
        [7] = "duck move"
    }, 
    addition_options = {
        [1] = "Warmup AA", 
        [2] = "Round end AA", 
        [3] = "Hide Head", 
        [4] = "Avoid Backstab", 
        [5] = "Fluctuate Fakelag"
    }, 
    hidehead_options = {
        [1] = "Standing", 
        [2] = "Crouch", 
        [3] = "Air Crouch Knife", 
        [4] = "Distance", 
        [5] = "Height Advantage", 
        [6] = "Taser In Air"
    }, 
    troll_aa_options = {
        [1] = "Spin", 
        [2] = "Half Spin"
    }, 
    manual_aa_options = {
        [1] = "Off", 
        [2] = "Left", 
        [3] = "Right", 
        [4] = "Forward"
    }
}):struct("ref")({
    antiaim = {
        enable = ui.find("Aimbot", "Anti Aim", "Angles", "Enabled"), 
        pitch = ui.find("Aimbot", "Anti aim", "Angles", "Pitch"), 
        yaw = ui.find("Aimbot", "Anti aim", "Angles", "Yaw"), 
        hidden = ui.find("Aimbot", "Anti Aim", "Angles", "Yaw", "Hidden"), 
        yaw_offset = ui.find("Aimbot", "Anti aim", "Angles", "Yaw", "Offset"), 
        yaw_target = ui.find("Aimbot", "Anti Aim", "Angles", "Yaw", "Base"), 
        avoid_backstab = ui.find("Aimbot", "Anti Aim", "Angles", "Yaw", "Avoid Backstab"), 
        yaw_modifier = ui.find("Aimbot", "Anti aim", "Angles", "Yaw Modifier"), 
        yaw_modifieramount = ui.find("Aimbot", "Anti aim", "Angles", "Yaw Modifier", "Offset"), 
        body_yaw = ui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw"), 
        body_yaw_options = ui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Options"), 
        leftfake = ui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Left Limit"), 
        rightfake = ui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Right Limit"), 
        inverter = ui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Inverter"), 
        freestanding = ui.find("Aimbot", "Anti Aim", "Angles", "Freestanding"), 
        slowwalk = ui.find("Aimbot", "Anti Aim", "Misc", "Slow Walk"), 
        legmovement = ui.find("Aimbot", "Anti Aim", "Misc", "Leg Movement"), 
        legs = ui.find("Aimbot", "Anti Aim", "Misc", "Leg Movement")
    }, 
    rage = {
        dt = ui.find("Aimbot", "Ragebot", "Main", "Double Tap"), 
        dtlag = ui.find("Aimbot", "Ragebot", "Main", "Double Tap", "Lag Options"), 
        dt_fakelag = ui.find("Aimbot", "Ragebot", "Main", "Double Tap", "Fake Lag Limit"), 
        hs = ui.find("Aimbot", "Ragebot", "Main", "Hide Shots"), 
        hs2 = ui.find("Aimbot", "Ragebot", "Main", "Hide Shots", "Options"), 
        fb = ui.find("Aimbot", "Ragebot", "Safety", "Body Aim"), 
        dmg = ui.find("Aimbot", "Ragebot", "Selection", "Min. Damage"), 
        quickpeek = ui.find("Aimbot", "Ragebot", "Main", "Peek Assist"), 
        teleport = ui.find("Aimbot", "Ragebot", "Main", "Double Tap", "Immediate Teleport"), 
        fakelag = ui.find("Aimbot", "Anti Aim", "Fake Lag", "Limit"), 
        fakelag_enabled = ui.find("Aimbot", "Anti Aim", "Fake Lag", "Enabled"), 
        fd = ui.find("Aimbot", "Anti Aim", "Misc", "Fake Duck"), 
        dormant_aimbot = ui.find("Aimbot", "Ragebot", "Main", "Enabled", "Dormant Aimbot"), 
        safe_point = ui.find("Aimbot", "Ragebot", "Safety", "Safe Points"), 
        ping = ui.find("Miscellaneous", "Main", "Other", "Fake Latency"), 
        hitchance = ui.find("Aimbot", "Ragebot", "Selection", "Hit Chance")
    }, 
    visuals = {
        scope_overlay = ui.find("Visuals", "World", "Main", "Override Zoom", "Scope Overlay"), 
        force_thirdperson = ui.find("Visuals", "World", "Main", "Force Thirdperson")
    }
}):struct("ui")({
    menu = {
        global = {}, 
        aa = {}, 
        vis = {}, 
        misc = {}, 
        cfg = {}, 
        debug = {}
    }, 
    execute = function(v10)
        -- upvalues: l_pui_0 (ref), l_clipboard_0 (ref).
        local v11 = {
            [1] = {
                [1] = "select", 
                [2] = "\nSELECTION"
            }, 
            [2] = {
                [1] = "select2", 
                [2] = "\nSELECTION2", 
                [3] = 1
            }, 
            [3] = {
                [1] = "user_info", 
                [2] = "\nUSER_INFO", 
                [3] = 1
            }, 
            [4] = {
                [1] = "user_settings", 
                [2] = "\nUSER_SETTINGS", 
                [3] = 1
            }, 
            [5] = {
                [1] = "main", 
                [2] = "\nMAIN", 
                [3] = 2
            }, 
            [6] = {
                [1] = "main2", 
                [2] = "", 
                [3] = 1
            }, 
            [7] = {
                [1] = "builder_state", 
                [2] = "\na", 
                [3] = 1
            }, 
            [8] = {
                [1] = "lagcomp", 
                [2] = "\nlagcomp", 
                [3] = 1
            }, 
            [9] = {
                [1] = "other", 
                [2] = "\nMODE", 
                [3] = 1
            }, 
            [10] = {
                [1] = "addon", 
                [2] = "\nEXTRA", 
                [3] = 1
            }, 
            [11] = {
                [1] = "movement", 
                [2] = "\nMOVEMENT", 
                [3] = 2
            }, 
            [12] = {
                [1] = "builder", 
                [2] = "\nBUILDER", 
                [3] = 2
            }, 
            [13] = {
                [1] = "configs", 
                [2] = "\nCONFIGS"
            }, 
            [14] = {
                [1] = "visuals", 
                [2] = "\nVISUALS", 
                [3] = 2
            }, 
            [15] = {
                [1] = "user_interface", 
                [2] = "\nUSER INTERFACE"
            }, 
            [16] = {
                [1] = "overlays", 
                [2] = "\nOVERLAYS"
            }, 
            [17] = {
                [1] = "info", 
                [2] = "\ninfo"
            }, 
            [18] = {
                [1] = "movement", 
                [2] = "\nMOVEMENT"
            }, 
            [19] = {
                [1] = "ragebot", 
                [2] = "\nRAGE BOT"
            }, 
            [20] = {
                [1] = "common", 
                [2] = "\nCOMMON"
            }
        };
        local v12 = l_pui_0.create("\v\f<house>", v11);
        local v13 = l_pui_0.create("\v\f<diagram-project>", v11);
        local v14 = l_pui_0.create("\v\f<gear>", v11);
        v10.menu.global.username = v12.user_info:label("User");
        v10.menu.global.user_button = v12.user_info:button("\v " .. common.get_username() .. " ", nil, true);
        v10.menu.global.version = v12.user_info:label("Build");
        v10.menu.global.version_button = v12.user_info:button("\vLIVE", nil, true);
        v10.menu.global.update = v12.user_info:label("Updated");
        v10.menu.global.update_button = v12.user_info:button("\v" .. common.get_date("%d/%m/%y - %H:%M %p"), nil, true);
        v10.menu.global.sidebar = v12.user_settings:label("Sidebar");
        local v15 = v10.menu.global.sidebar:create();
        v10.menu.global.sidebar_color = v15:label("Color", color(158, 155, 178, 255));
        v10.menu.global.sidebar_text = v15:input("");
        v10.menu.global.sidebar_speed = v15:slider("Speed", 1, 8, 0, 1);
        v10.menu.global.watermark = v12.user_settings:label("Watermark");
        local v16 = v10.menu.global.watermark:create();
        v10.menu.global.watermark_color = v16:label("Color", color(158, 155, 178, 255));
        v10.menu.global.watermark_style = v16:combo("Watermark styles", {
            [1] = "Gingersense", 
            [2] = "Modern", 
            [3] = "Custom"
        });
        v10.menu.global.watermark_text = v16:input(""):depend({
            [1] = nil, 
            [2] = "Custom", 
            [1] = v10.menu.global.watermark_style
        });
        v10.menu.global.watermark_font = v16:slider("Font", 1, 4, 0, 1, function(v17)
            if v17 == 1 then
                return "Default";
            elseif v17 == 2 then
                return "Pixel";
            elseif v17 == 3 then
                return "Console";
            elseif v17 == 4 then
                return "Bold";
            else
                return;
            end;
        end):depend({
            [1] = nil, 
            [2] = "Custom", 
            [1] = v10.menu.global.watermark_style
        });
        v10.menu.global.watermark_gradient = v16:slider("Gradient", 1, 2, 0, 1, function(v18)
            if v18 == 1 then
                return "Off";
            elseif v18 == 2 then
                return "On";
            else
                return;
            end;
        end):depend({
            [1] = nil, 
            [2] = "Custom", 
            [1] = v10.menu.global.watermark_style
        });
        v10.menu.global.watermark_speed = v16:slider("Speed", 1, 8, 0, 1):depend({
            [1] = nil, 
            [2] = 2, 
            [1] = v10.menu.global.watermark_gradient
        }):depend({
            [1] = nil, 
            [2] = "Custom", 
            [1] = v10.menu.global.watermark_style
        });
        v10.menu.global.logs = v12.user_settings:label("Logs");
        local v19 = v10.menu.global.logs:create();
        v10.menu.global.log_prefix = v19:input("");
        v10.menu.aa.state = v13.builder_state:combo("State \v\f<people-group>", v10.globals.main_states);
        v10.menu.aa.states = {};
        for _, v21 in ipairs(v10.globals.main_states) do
            v10.menu.aa.states[v21] = {};
            local v22 = v10.menu.aa.states[v21];
            v22.yaw_additions = v13.builder:label("\v\226\128\162\r Yaw \a00000000[" .. v21 .. "]");
            local v23 = v22.yaw_additions:create();
            v22.yaw_add = v23:slider("Yaw Left" .. "\n" .. v21, -180, 180, -35, 1);
            v22.yaw_add_r = v23:slider("Yaw Right" .. "\n" .. v21, -180, 180, 35, 1);
            v22.yaw_jitter = v13.builder:combo("     \v\f<turn-down-right>\r  Yaw Jitter\n" .. v21, {
                [1] = "Off", 
                [2] = "Offset", 
                [3] = "Center", 
                [4] = "Random", 
                [5] = "Spin", 
                [6] = "Gingerbomber"
            });
            local v24 = v22.yaw_jitter:create();
            v22.yaw_jitter_mode = v24:combo("Mode\n" .. v21, {
                [1] = "Default", 
                [2] = "Custom"
            }):depend({
                [1] = nil, 
                [2] = "Offset", 
                [3] = "Center", 
                [4] = "Random", 
                [5] = "Spin", 
                [1] = v22.yaw_jitter
            });
            v22.yaw_jitter_add = v24:slider("Degree\n" .. v21, -180, 180, 0, 1):depend({
                [1] = nil, 
                [2] = "Offset", 
                [3] = "Center", 
                [4] = "Random", 
                [5] = "Spin", 
                [1] = v22.yaw_jitter
            }):depend({
                [1] = nil, 
                [2] = "Default", 
                [1] = v22.yaw_jitter_mode
            });
            v22.yaw_sliders = v24:slider("Sliders\n as" .. v21, 1, 6, 0, 1):depend({
                [1] = nil, 
                [2] = "Custom", 
                [1] = v22.yaw_jitter_mode
            }):depend({
                [1] = nil, 
                [2] = "Offset", 
                [3] = "Center", 
                [4] = "Random", 
                [5] = "Spin", 
                [1] = v22.yaw_jitter
            });
            for v25 = 1, 6 do
                v22["yaw_jitter_slider" .. v25] = v24:slider("" .. v25 .. "\n" .. v21 .. "\n", -180, 180, 50, 1):depend({
                    [1] = nil, 
                    [2] = nil, 
                    [3] = 10, 
                    [1] = v22.yaw_sliders, 
                    [2] = v25
                }):depend({
                    [1] = nil, 
                    [2] = "Custom", 
                    [1] = v22.yaw_jitter_mode
                }):depend({
                    [1] = nil, 
                    [2] = "Offset", 
                    [3] = "Center", 
                    [4] = "Random", 
                    [5] = "Spin", 
                    [1] = v22.yaw_jitter
                });
            end;
            v22.yaw_jitter_own1 = v24:slider("Min. offset\n" .. v21, -180, 180, 0, 1):depend({
                [1] = nil, 
                [2] = "Gingerbomber", 
                [1] = v22.yaw_jitter
            });
            v22.yaw_jitter_own2 = v24:slider("Max. offset\n" .. v21, -180, 180, 0, 1):depend({
                [1] = nil, 
                [2] = "Gingerbomber", 
                [1] = v22.yaw_jitter
            });
            v22.aa_extra = v13.builder:label("          \v\f<turn-down-right>\r  Additions \a00000000[" .. v21 .. "]");
            local v26 = v22.aa_extra:create();
            v22.delay = v26:switch("Delay\n" .. v21);
            v22.delay_interaction_type = v26:combo("Interaction type\n" .. v21, {
                [1] = "Createmove", 
                [2] = "Net_update"
            }):depend({
                [1] = nil, 
                [2] = true, 
                [1] = v22.delay
            });
            v22.delay_method = v26:combo("Method\n" .. v21, {
                [1] = "Default", 
                [2] = "Random", 
                [3] = "Custom"
            }):depend({
                [1] = nil, 
                [2] = true, 
                [1] = v22.delay
            });
            v22.switch_delay = v26:slider("Timing\n" .. v21, 1, 23, 0, 1, function(v27)
                return v27 .. "t";
            end):depend({
                [1] = nil, 
                [2] = "Default", 
                [1] = v22.delay_method
            }):depend({
                [1] = nil, 
                [2] = true, 
                [1] = v22.delay
            });
            v22.random_delay_value_1 = v26:slider("Min. Timing\n" .. v21, 1, 23, 0, 1, function(v28)
                return v28 .. "t";
            end):depend({
                [1] = nil, 
                [2] = "Random", 
                [1] = v22.delay_method
            }):depend({
                [1] = nil, 
                [2] = true, 
                [1] = v22.delay
            });
            v22.random_delay_value_2 = v26:slider("Max. Timing\n" .. v21, 1, 23, 0, 1, function(v29)
                return v29 .. "t";
            end):depend({
                [1] = nil, 
                [2] = "Random", 
                [1] = v22.delay_method
            }):depend({
                [1] = nil, 
                [2] = true, 
                [1] = v22.delay
            });
            v22.delay_sliders = v26:slider("Sliders\n as" .. v21, 1, 6, 0, 1):depend({
                [1] = nil, 
                [2] = "Custom", 
                [1] = v22.delay_method
            }):depend({
                [1] = nil, 
                [2] = true, 
                [1] = v22.delay
            });
            for v30 = 1, 6 do
                v22["switch_delay_sliders" .. v30] = v26:slider("" .. v30 .. "\n" .. v21 .. "\n", 1, 23, 0, 1):depend({
                    [1] = nil, 
                    [2] = nil, 
                    [3] = 10, 
                    [1] = v22.delay_sliders, 
                    [2] = v30
                }):depend({
                    [1] = nil, 
                    [2] = "Custom", 
                    [1] = v22.delay_method
                }):depend({
                    [1] = nil, 
                    [2] = true, 
                    [1] = v22.delay
                });
            end;
            v22.randomization = v26:slider("Randomization" .. "\n" .. v21, 0, 100, 0, 1, function(v31)
                return v31 .. "%";
            end);
            v22.body_yaw = v13.builder:combo("\v\f<turn-down-right>\r Desync\n" .. v21, {
                [1] = "Off", 
                [2] = "Jitter", 
                [3] = "Random", 
                [4] = "Tick", 
                [5] = "Experimental"
            });
            local v32 = v22.body_yaw:create();
            v22.body_yaw_ticks = v32:slider("Ticks" .. "\n" .. v21, 0, 22, 12, 1, function(v33)
                return v33 .. "t";
            end):depend({
                [1] = nil, 
                [2] = "Tick", 
                [1] = v22.body_yaw
            });
            v22.fakelimit_options = v32:combo("Fakelimit\n" .. v21, {
                [1] = "Default", 
                [2] = "Min-Max", 
                [3] = "Random"
            });
            v22.fakelimit_l = v32:slider("Left" .. "\n" .. v21, 0, 60, 32, 1):depend({
                [1] = nil, 
                [2] = "Default", 
                [1] = v22.fakelimit_options
            });
            v22.fakelimit_r = v32:slider("Right" .. "\n" .. v21, 0, 60, 32, 1):depend({
                [1] = nil, 
                [2] = "Default", 
                [1] = v22.fakelimit_options
            });
            v22.fakelimit_l2 = v32:slider("Min" .. "\n" .. v21, 0, 60, 32, 1):depend({
                [1] = nil, 
                [2] = "Min-Max", 
                [3] = "Random", 
                [1] = v22.fakelimit_options
            });
            v22.fakelimit_r2 = v32:slider("Max" .. "\n" .. v21, 0, 60, 32, 1):depend({
                [1] = nil, 
                [2] = "Min-Max", 
                [3] = "Random", 
                [1] = v22.fakelimit_options
            });
            v22.fakelimit_speed = v32:slider("Speed" .. "\n" .. v21, 0, 12, 5, 1, function(v34)
                return v34 .. "t";
            end):depend({
                [1] = nil, 
                [2] = "Min-Max", 
                [1] = v22.fakelimit_options
            });
            v22.defensive_activation_options = v13.lagcomp:selectable("\v\f<triangle-exclamation>\r Break lc" .. "\n" .. v21, "Weapon switch", "Weapon reload", "Always");
            v22.defensive_disable_option = v13.lagcomp:switch("     \v\f<turn-down-right>\r  Dont override LC on Quickpeek" .. "\n" .. v21, false):depend({
                [1] = nil, 
                [2] = "Always", 
                [1] = v22.defensive_activation_options
            });
            v22.antibruteforce_enable = v13.builder:switch("\v\f<user-ninja>\r Anti-Bruteforce \n" .. v21);
            v22.antibruteforce_modifiers = v22.antibruteforce_enable:create():selectable("Modifiers \n" .. v21, "Fake limit", "Delay", "Modifier"):depend({
                [1] = nil, 
                [2] = true, 
                [1] = v22.antibruteforce_enable
            });
            v22.yaw_headbehindchest = v13.lagcomp:switch("\v\226\128\139\240\159\135\167\226\128\139\226\128\139\240\159\135\170\226\128\139\226\128\139\240\159\135\185\226\128\139\226\128\139\240\159\135\166\226\128\139 \rHead Behind Burger" .. "\n" .. v21, false, "Puts head behind chest when needed to avoid getting resolved");
            v22.cleanrecords = v13.lagcomp:switch("\v\226\128\139\240\159\135\167\226\128\139\226\128\139\240\159\135\170\226\128\139\226\128\139\240\159\135\185\226\128\139\226\128\139\240\159\135\166\226\128\139 \rClear AntiAim Records" .. "\n" .. v21, false);
            v22.cleanrecords_usefakelag = v13.lagcomp:switch("      \v\f<triangle-exclamation>  Choke after defensive" .. "\n" .. v21, false):depend({
                [1] = nil, 
                [2] = true, 
                [1] = v22.cleanrecords
            });
            v22.cleanrecords_random_flick = v13.lagcomp:switch("      \v\f<triangle-exclamation>  Randomly flick" .. "\n" .. v21, false):depend({
                [1] = nil, 
                [2] = true, 
                [1] = v22.cleanrecords
            });
            for _, v36 in pairs(v22) do
                local v37 = {
                    [1] = {
                        [1] = v10.menu.aa.state, 
                        [2] = v21
                    }
                };
                v36:depend(table.unpack(v37));
            end;
        end;
        v10.menu.aa.options = v13.addon:selectable("\v\f<box>\r Options", table.unpack(v10.globals.addition_options));
        local v38 = v10.menu.aa.options:create();
        v10.menu.aa.troll_aa_options = v38:combo("Troll AA", table.unpack(v10.globals.troll_aa_options)):depend({
            [1] = nil, 
            [2] = "Warmup AA", 
            [3] = "Round end AA", 
            [1] = v10.menu.aa.options
        });
        v10.menu.aa.troll_aa_speed = v38:slider("Speed", 1, 10, 0, 1, function(v39)
            return v39 .. "t";
        end):depend({
            [1] = nil, 
            [2] = "Warmup AA", 
            [3] = "Round end AA", 
            [1] = v10.menu.aa.options
        });
        v38 = v10.menu.aa.options:create();
        v10.menu.aa.hidehead_options = v38:selectable("Hide head", table.unpack(v10.globals.hidehead_options)):depend({
            [1] = nil, 
            [2] = "Hide Head", 
            [1] = v10.menu.aa.options
        });
        v10.menu.aa.freestanding = v13.addon:switch("\v\f<arrows-turn-to-dots>\r Freestanding");
        v38 = v10.menu.aa.freestanding:create();
        v10.menu.aa.freestanding_disablers = v38:selectable("Disable conditions", v10.globals.states):depend({
            [1] = nil, 
            [2] = true, 
            [1] = v10.menu.aa.freestanding
        });
        v10.menu.aa.yawmodifier = v38:selectable("Modifier behavior", {
            [1] = "Force Static"
        }):depend({
            [1] = nil, 
            [2] = true, 
            [1] = v10.menu.aa.freestanding
        });
        v10.menu.aa.manual_aa = v13.addon:combo("\v\f<right-left>\r Manual Anti-Aim", v10.globals.manual_aa_options);
        v38 = v10.menu.aa.manual_aa:create();
        v10.menu.aa.static_manual = v38:switch("Force Static");
        v10.menu.aa.airlag = v13.addon:switch("\v\f<wind>\r Airlag");
        v10.menu.cfg.list = v12.main:list("\nsaved_configs", {});
        v10.menu.cfg.list:set_callback(function()
            -- upvalues: v10 (ref)
            v10.config:select_current_config();
        end);
        v10.menu.cfg.name = v12.main:input("Config name -");
        v10.menu.cfg.save = v12.main:button("Save", function()
            -- upvalues: v10 (ref)
            v10.config:save();
        end, true);
        v10.menu.cfg.load = v12.main:button("Load", function()
            -- upvalues: v10 (ref)
            v10.config:load();
        end, true);
        v10.menu.cfg.delete = v12.main:button("Remove", function()
            -- upvalues: v10 (ref)
            v10.config:delete();
        end, true);
        v10.menu.cfg.export = v12.main:button("Export", function()
            -- upvalues: l_clipboard_0 (ref), v10 (ref)
            l_clipboard_0.set(v10.config:export("config"));
        end, true);
        v10.menu.cfg.import = v12.main:button("Import", function()
            -- upvalues: l_clipboard_0 (ref), v10 (ref)
            local v40 = l_clipboard_0.get();
            if v40 and v40 ~= "" then
                v10.config:import(v40, "config");
            end;
        end, true);
        v10.menu.vis.scope_overlay = v14.overlays:switch("\v\f<gun>\r Custom Scope Overlay");
        local v41 = v10.menu.vis.scope_overlay:create();
        v10.menu.vis.scope_overlay_color = v41:label("Color", color(255, 255, 255, 255));
        v10.menu.vis.scope_overlay_line = v41:slider("Line", 0, 200, 50, 1);
        v10.menu.vis.scope_overlay_gap = v41:slider("Gap", 0, 200, 10, 1);
        v10.menu.vis.scope_overlay_rotate = v41:switch("Rotate", false);
        v10.menu.vis.aspect_ratio_enable = v14.visuals:switch("\v\f<image-landscape>\r Aspect Ratio", false);
        local v42 = v10.menu.vis.aspect_ratio_enable:create();
        v10.menu.vis.aspectratio = v42:slider("Aspect Ratio", 0, 200, 0, 0.01);
        v10.menu.vis.extravisual = v14.visuals:label("\v\f<person-rifle>\r Custom Viewmodel");
        local v43 = v10.menu.vis.extravisual:create();
        v10.menu.vis.viewmodel_fov = v43:slider("FOV", 0, 1000, 690, 0.1);
        v10.menu.vis.viewmodel_x = v43:slider("X", -150, 150, 25, 0.1);
        v10.menu.vis.viewmodel_y = v43:slider("Y", -150, 150, 25, 0.1);
        v10.menu.vis.viewmodel_z = v43:slider("Z", -150, 150, 25, 0.1);
        v10.menu.vis.viewmodel_knifehand = v43:switch("Opposite knife hand", false);
        v10.menu.vis.jitter_legs = v14.user_interface:switch("\v\f<person-walking-with-cane>\r Jitter legs", false);
        local v44 = v10.menu.vis.jitter_legs:create();
        v10.menu.vis.jitter_legs_from = v44:slider("From\n", 1, 100, 0, 1, function(v45)
            return v45 / 100 .. "x";
        end):depend({
            [1] = nil, 
            [2] = true, 
            [1] = v10.menu.vis.jitter_legs
        });
        v10.menu.vis.jitter_legs_to = v44:slider("To\n", 1, 100, 0, 1, function(v46)
            return v46 / 100 .. "x";
        end):depend({
            [1] = nil, 
            [2] = true, 
            [1] = v10.menu.vis.jitter_legs
        });
        v10.menu.vis.animations_fall_amount = v14.user_interface:slider("\v\f<person-falling>\r Falling", 1, 100, 50, 1, function(v47)
            return v47 .. "%";
        end);
        v10.menu.vis.animations_lean_amount = v14.user_interface:slider("\v\f<person>\r Leaning", 1, 100, 0, 1, function(v48)
            return v48 .. "%";
        end);
        v10.menu.vis.animations_slide_amount = v14.user_interface:slider("\v\f<person-walking>\r Sliding", 1, 100, 50, 1, function(v49)
            return v49 .. "%";
        end):depend({
            [1] = nil, 
            [2] = false, 
            [1] = v10.menu.vis.jitter_legs
        });
        v10.menu.vis.disable_sleeves = v14.visuals:switch("\v\f<hand>\r Disable Sleeves", false);
        v10.menu.vis.netgraph_enable = v14.visuals:switch("\v\f<wifi>\r Custom Netgraph", false, color(158, 155, 178, 255));
        v10.menu.vis.lagcomp_debug = v14.visuals:switch("\v\f<ban-bug>\r LagComp Box", false);
        v10.menu.vis.dmgindicator = v14.overlays:switch("\v\f<claw-marks>\r Minimum Damage Indicator");
        local v50 = v10.menu.vis.dmgindicator:create();
        v10.menu.vis.dmgindicator_show = v50:switch("Only show when overriding"):depend({
            [1] = nil, 
            [2] = true, 
            [1] = v10.menu.vis.dmgindicator
        });
        v10.menu.vis.manual_arrows = v14.overlays:switch("\v\f<arrows-to-dot>\r Visualize Manual AA", false, color(255, 0, 0, 255));
        v10.menu.vis.hit_marker = v14.overlays:switch("\v\f<crosshairs-simple>\r Hit Marker [Crosshair]", false, color(255, 255, 255, 255));
        v10.menu.vis.kibit_marker = v14.overlays:switch("\v\f<crosshairs-simple>\r Hit Marker [World]", false);
        v10.menu.vis.gingerindicators = v14.overlays:switch("\v\f<burger>\r Happy Meal Indicators", false);
        v10.menu.misc.fakeduck_label = v14.movement:label("\v\f<duck>\r Fakeduck Modifiers");
        v10.menu.misc.no_fall = v14.movement:switch("\v\f<person-falling>\r No Fall Damage", false);
        local v51 = v10.menu.misc.fakeduck_label:create();
        v10.menu.misc.freezetime_fakeduck = v51:switch("Freezetime Fakeduck", false);
        v10.menu.misc.unlock_fakeduck_speed = v51:switch("Override Fakeduck Speed", false);
        v10.menu.misc.disable_cvars = v14.common:switch("\v\f<layer-group>\r Disable Useless Cvars");
        v10.menu.misc.pingspike = v14.common:label("\v\f<signal-stream>\r Unlock Fake Latency");
        local v52 = v10.menu.misc.pingspike:create();
        v10.menu.misc.extended_ping_amount = v52:slider("Fake Latency", 0, 200, 0, nil);
        v10.menu.misc.fast_ladder = v14.movement:switch("\v\f<water-ladder>\r Fast Ladder", false);
        v10.menu.misc.hitlogs_label = v14.common:label("\v\f<calendar-lines-pen>\r Print Events");
        local v53 = v10.menu.misc.hitlogs_label:create();
        v10.menu.misc.hitlog_options = v53:selectable("Log", "Purchases", "Shots", "Nades");
        v10.menu.misc.hitlogs = v53:selectable("Appereance", "On screen", "Console", "Center screen");
        v10.menu.misc.hitlog_color = v53:label("", color(161, 135, 153)):depend({
            [1] = nil, 
            [2] = "On screen", 
            [1] = v10.menu.misc.hitlogs
        }):depend({
            [1] = nil, 
            [2] = "On screen", 
            [1] = v10.menu.misc.hitlogs
        });
        v10.menu.misc.extra_notifications = v14.common:label("\v\f<calendar-xmark>\r Notifications");
        local v54 = v10.menu.misc.extra_notifications:create();
        v10.menu.misc.extra_notification_options = v54:selectable("Display", "Anti-Bruteforce");
        v10.menu.misc.killsay = v14.common:label("\v\f<trash>\r Krejztalk");
        local v55 = v10.menu.misc.killsay:create();
        v10.menu.misc.trashtalk_states = v55:selectable("Krejztalk on", "Kill");
    end, 
    sidebarname = function(v56)
        -- upvalues: l_pui_0 (ref)
        local v57 = {
            [1] = "\240\159\146\128", 
            [2] = "\240\159\152\173", 
            [3] = "\240\159\152\158", 
            [4] = "\240\159\145\191", 
            [5] = "\240\159\171\131"
        };
        local v58 = v56.menu.global.sidebar_color:get_color();
        local l_r_0 = v58.r;
        local l_g_0 = v58.g;
        local l_b_0 = v58.b;
        local l_a_0 = v58.a;
        if v56.globals.current_logo > 5 then
            v56.globals.current_logo = 0;
        end;
        if v56.globals.logo_counter % 125 == 0 then
            v56.globals.current_logo = v56.globals.current_logo + 1;
        end;
        l_pui_0.sidebar(v56.helpers:gradienttext(globals.curtime, v56.menu.global.sidebar_text:get(), l_r_0, l_g_0, l_b_0, l_a_0, 255, 87, 31, 255, v56.menu.global.sidebar_speed:get()), v57[v56.globals.current_logo]);
        v56.globals.logo_counter = v56.globals.logo_counter + 1;
    end
}):struct("config")({
    config_file = "gingersense.txt", 
    storage = {}, 
    default_configs = {
        DEFAULT_pirex = "{gingersense:config}:W3sibG9nX3ByZWZpeCI6IiIsInNpZGViYXJfY29sb3IiOiIjQjZCQUU2RkYiLCJzaWRlYmFyX3NwZWVkIjo0LjAsInNpZGViYXJfdGV4dCI6Imdpbmdpc2Vuc2UgOjMgXl9eIiwid2F0ZXJtYXJrX2NvbG9yIjoiIzlFOUJCMkZGIiwid2F0ZXJtYXJrX2ZvbnQiOjQuMCwid2F0ZXJtYXJrX2dyYWRpZW50IjoyLjAsIndhdGVybWFya19zcGVlZCI6My4wLCJ3YXRlcm1hcmtfc3R5bGUiOiJDdXN0b20iLCJ3YXRlcm1hcmtfdGV4dCI6Imdpbmdpc2Vuc2UgOjMgXl9eIGJZIFBJUkVYICEhISJ9LHsiYWlybGFnIjpmYWxzZSwiZnJlZXN0YW5kaW5nIjpmYWxzZSwiZnJlZXN0YW5kaW5nX2Rpc2FibGVycyI6WyJ+Il0sImhpZGVoZWFkX29wdGlvbnMiOlsifiJdLCJtYW51YWxfYWEiOiJPZmYiLCJvcHRpb25zIjpbIlJvdW5kIGVuZCBBQSIsIkF2b2lkIEJhY2tzdGFiIiwifiJdLCJzdGF0ZSI6ImR1Y2sgbW92ZSIsInN0YXRlcyI6eyJkdWNrIjp7ImFudGlicnV0ZWZvcmNlX2VuYWJsZSI6ZmFsc2UsImFudGlicnV0ZWZvcmNlX21vZGlmaWVycyI6WyJ+Il0sImJvZHlfeWF3IjoiSml0dGVyIiwiYm9keV95YXdfdGlja3MiOjEyLjAsImNsZWFucmVjb3JkcyI6ZmFsc2UsImNsZWFucmVjb3Jkc19yYW5kb21fZmxpY2siOmZhbHNlLCJjbGVhbnJlY29yZHNfdXNlZmFrZWxhZyI6ZmFsc2UsImRlZmVuc2l2ZV9hY3RpdmF0aW9uX29wdGlvbnMiOlsiQWx3YXlzIiwifiJdLCJkZWZlbnNpdmVfZGlzYWJsZV9vcHRpb24iOnRydWUsImRlbGF5Ijp0cnVlLCJkZWxheV9pbnRlcmFjdGlvbl90eXBlIjoiTmV0X3VwZGF0ZSIsImRlbGF5X21ldGhvZCI6IkRlZmF1bHQiLCJkZWxheV9zbGlkZXJzIjoxLjAsImZha2VsaW1pdF9sIjo2MC4wLCJmYWtlbGltaXRfbDIiOjMyLjAsImZha2VsaW1pdF9vcHRpb25zIjoiRGVmYXVsdCIsImZha2VsaW1pdF9yIjo2MC4wLCJmYWtlbGltaXRfcjIiOjMyLjAsImZha2VsaW1pdF9zcGVlZCI6NS4wLCJyYW5kb21fZGVsYXlfdmFsdWVfMSI6NC4wLCJyYW5kb21fZGVsYXlfdmFsdWVfMiI6NC4wLCJyYW5kb21pemF0aW9uIjoyMC4wLCJzd2l0Y2hfZGVsYXkiOjQuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMxIjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMiI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczMiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM0IjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNSI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczYiOjEuMCwieWF3X2FkZCI6LTMwLjAsInlhd19hZGRfciI6MjguMCwieWF3X2hlYWRiZWhpbmRjaGVzdCI6ZmFsc2UsInlhd19qaXR0ZXIiOiJHaW5nZXJib21iZXIiLCJ5YXdfaml0dGVyX2FkZCI6MzAuMCwieWF3X2ppdHRlcl9tb2RlIjoiQ3VzdG9tIiwieWF3X2ppdHRlcl9vd24xIjozNi4wLCJ5YXdfaml0dGVyX293bjIiOi0yNi4wLCJ5YXdfaml0dGVyX3NsaWRlcjEiOjc4LjAsInlhd19qaXR0ZXJfc2xpZGVyMiI6MzUuMCwieWF3X2ppdHRlcl9zbGlkZXIzIjo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjQiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNSI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI2Ijo1MC4wLCJ5YXdfc2xpZGVycyI6Mi4wfSwiZHVjayBqdW1wIjp7ImFudGlicnV0ZWZvcmNlX2VuYWJsZSI6dHJ1ZSwiYW50aWJydXRlZm9yY2VfbW9kaWZpZXJzIjpbIkZha2UgbGltaXQiLCJEZWxheSIsIk1vZGlmaWVyIiwifiJdLCJib2R5X3lhdyI6IkppdHRlciIsImJvZHlfeWF3X3RpY2tzIjozLjAsImNsZWFucmVjb3JkcyI6dHJ1ZSwiY2xlYW5yZWNvcmRzX3JhbmRvbV9mbGljayI6ZmFsc2UsImNsZWFucmVjb3Jkc191c2VmYWtlbGFnIjp0cnVlLCJkZWZlbnNpdmVfYWN0aXZhdGlvbl9vcHRpb25zIjpbIldlYXBvbiBzd2l0Y2giLCJXZWFwb24gcmVsb2FkIiwiQWx3YXlzIiwifiJdLCJkZWZlbnNpdmVfZGlzYWJsZV9vcHRpb24iOnRydWUsImRlbGF5Ijp0cnVlLCJkZWxheV9pbnRlcmFjdGlvbl90eXBlIjoiQ3JlYXRlbW92ZSIsImRlbGF5X21ldGhvZCI6IkRlZmF1bHQiLCJkZWxheV9zbGlkZXJzIjoxLjAsImZha2VsaW1pdF9sIjo2MC4wLCJmYWtlbGltaXRfbDIiOjMyLjAsImZha2VsaW1pdF9vcHRpb25zIjoiRGVmYXVsdCIsImZha2VsaW1pdF9yIjo2MC4wLCJmYWtlbGltaXRfcjIiOjMyLjAsImZha2VsaW1pdF9zcGVlZCI6NS4wLCJyYW5kb21fZGVsYXlfdmFsdWVfMSI6NS4wLCJyYW5kb21fZGVsYXlfdmFsdWVfMiI6OS4wLCJyYW5kb21pemF0aW9uIjo4LjAsInN3aXRjaF9kZWxheSI6Ni4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczEiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMyIjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMyI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczQiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM1IjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNiI6MS4wLCJ5YXdfYWRkIjotMjYuMCwieWF3X2FkZF9yIjozNC4wLCJ5YXdfaGVhZGJlaGluZGNoZXN0IjpmYWxzZSwieWF3X2ppdHRlciI6IkdpbmdlcmJvbWJlciIsInlhd19qaXR0ZXJfYWRkIjotMy4wLCJ5YXdfaml0dGVyX21vZGUiOiJEZWZhdWx0IiwieWF3X2ppdHRlcl9vd24xIjotMjkuMCwieWF3X2ppdHRlcl9vd24yIjozNS4wLCJ5YXdfaml0dGVyX3NsaWRlcjEiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyMiI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXIzIjo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjQiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNSI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI2Ijo1MC4wLCJ5YXdfc2xpZGVycyI6MS4wfSwiZHVjayBtb3ZlIjp7ImFudGlicnV0ZWZvcmNlX2VuYWJsZSI6ZmFsc2UsImFudGlicnV0ZWZvcmNlX21vZGlmaWVycyI6WyJGYWtlIGxpbWl0IiwiRGVsYXkiLCJNb2RpZmllciIsIn4iXSwiYm9keV95YXciOiJKaXR0ZXIiLCJib2R5X3lhd190aWNrcyI6MTIuMCwiY2xlYW5yZWNvcmRzIjp0cnVlLCJjbGVhbnJlY29yZHNfcmFuZG9tX2ZsaWNrIjpmYWxzZSwiY2xlYW5yZWNvcmRzX3VzZWZha2VsYWciOnRydWUsImRlZmVuc2l2ZV9hY3RpdmF0aW9uX29wdGlvbnMiOlsiV2VhcG9uIHN3aXRjaCIsIldlYXBvbiByZWxvYWQiLCJBbHdheXMiLCJ+Il0sImRlZmVuc2l2ZV9kaXNhYmxlX29wdGlvbiI6ZmFsc2UsImRlbGF5Ijp0cnVlLCJkZWxheV9pbnRlcmFjdGlvbl90eXBlIjoiQ3JlYXRlbW92ZSIsImRlbGF5X21ldGhvZCI6IkRlZmF1bHQiLCJkZWxheV9zbGlkZXJzIjoxLjAsImZha2VsaW1pdF9sIjo2MC4wLCJmYWtlbGltaXRfbDIiOjMyLjAsImZha2VsaW1pdF9vcHRpb25zIjoiRGVmYXVsdCIsImZha2VsaW1pdF9yIjo2MC4wLCJmYWtlbGltaXRfcjIiOjMyLjAsImZha2VsaW1pdF9zcGVlZCI6NS4wLCJyYW5kb21fZGVsYXlfdmFsdWVfMSI6MS4wLCJyYW5kb21fZGVsYXlfdmFsdWVfMiI6MS4wLCJyYW5kb21pemF0aW9uIjoxMy4wLCJzd2l0Y2hfZGVsYXkiOjcuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMxIjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMiI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczMiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM0IjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNSI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczYiOjEuMCwieWF3X2FkZCI6LTMyLjAsInlhd19hZGRfciI6NDIuMCwieWF3X2hlYWRiZWhpbmRjaGVzdCI6ZmFsc2UsInlhd19qaXR0ZXIiOiJDZW50ZXIiLCJ5YXdfaml0dGVyX2FkZCI6LTUuMCwieWF3X2ppdHRlcl9tb2RlIjoiRGVmYXVsdCIsInlhd19qaXR0ZXJfb3duMSI6LTI0LjAsInlhd19qaXR0ZXJfb3duMiI6MzUuMCwieWF3X2ppdHRlcl9zbGlkZXIxIjotMTkuMCwieWF3X2ppdHRlcl9zbGlkZXIyIjo0MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjMiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNCI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI1Ijo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjYiOjUwLjAsInlhd19zbGlkZXJzIjoyLjB9LCJqdW1wIjp7ImFudGlicnV0ZWZvcmNlX2VuYWJsZSI6ZmFsc2UsImFudGlicnV0ZWZvcmNlX21vZGlmaWVycyI6WyJ+Il0sImJvZHlfeWF3IjoiVGljayIsImJvZHlfeWF3X3RpY2tzIjo2LjAsImNsZWFucmVjb3JkcyI6dHJ1ZSwiY2xlYW5yZWNvcmRzX3JhbmRvbV9mbGljayI6ZmFsc2UsImNsZWFucmVjb3Jkc191c2VmYWtlbGFnIjpmYWxzZSwiZGVmZW5zaXZlX2FjdGl2YXRpb25fb3B0aW9ucyI6WyJBbHdheXMiLCJ+Il0sImRlZmVuc2l2ZV9kaXNhYmxlX29wdGlvbiI6dHJ1ZSwiZGVsYXkiOnRydWUsImRlbGF5X2ludGVyYWN0aW9uX3R5cGUiOiJOZXRfdXBkYXRlIiwiZGVsYXlfbWV0aG9kIjoiRGVmYXVsdCIsImRlbGF5X3NsaWRlcnMiOjEuMCwiZmFrZWxpbWl0X2wiOjYwLjAsImZha2VsaW1pdF9sMiI6MzIuMCwiZmFrZWxpbWl0X29wdGlvbnMiOiJEZWZhdWx0IiwiZmFrZWxpbWl0X3IiOjYwLjAsImZha2VsaW1pdF9yMiI6MzIuMCwiZmFrZWxpbWl0X3NwZWVkIjo1LjAsInJhbmRvbV9kZWxheV92YWx1ZV8xIjoxLjAsInJhbmRvbV9kZWxheV92YWx1ZV8yIjoxLjAsInJhbmRvbWl6YXRpb24iOjcuMCwic3dpdGNoX2RlbGF5IjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMSI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczIiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMzIjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNCI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczUiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM2IjoxLjAsInlhd19hZGQiOi0yNi4wLCJ5YXdfYWRkX3IiOjIzLjAsInlhd19oZWFkYmVoaW5kY2hlc3QiOmZhbHNlLCJ5YXdfaml0dGVyIjoiR2luZ2VyYm9tYmVyIiwieWF3X2ppdHRlcl9hZGQiOjcuMCwieWF3X2ppdHRlcl9tb2RlIjoiRGVmYXVsdCIsInlhd19qaXR0ZXJfb3duMSI6LTE3LjAsInlhd19qaXR0ZXJfb3duMiI6LTYuMCwieWF3X2ppdHRlcl9zbGlkZXIxIjo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjIiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyMyI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI0Ijo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjUiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNiI6NTAuMCwieWF3X3NsaWRlcnMiOjEuMH0sInJ1biI6eyJhbnRpYnJ1dGVmb3JjZV9lbmFibGUiOmZhbHNlLCJhbnRpYnJ1dGVmb3JjZV9tb2RpZmllcnMiOlsiRmFrZSBsaW1pdCIsIkRlbGF5IiwiTW9kaWZpZXIiLCJ+Il0sImJvZHlfeWF3IjoiSml0dGVyIiwiYm9keV95YXdfdGlja3MiOjEyLjAsImNsZWFucmVjb3JkcyI6ZmFsc2UsImNsZWFucmVjb3Jkc19yYW5kb21fZmxpY2siOmZhbHNlLCJjbGVhbnJlY29yZHNfdXNlZmFrZWxhZyI6ZmFsc2UsImRlZmVuc2l2ZV9hY3RpdmF0aW9uX29wdGlvbnMiOlsiQWx3YXlzIiwifiJdLCJkZWZlbnNpdmVfZGlzYWJsZV9vcHRpb24iOnRydWUsImRlbGF5Ijp0cnVlLCJkZWxheV9pbnRlcmFjdGlvbl90eXBlIjoiTmV0X3VwZGF0ZSIsImRlbGF5X21ldGhvZCI6IkRlZmF1bHQiLCJkZWxheV9zbGlkZXJzIjoyLjAsImZha2VsaW1pdF9sIjo2MC4wLCJmYWtlbGltaXRfbDIiOjMyLjAsImZha2VsaW1pdF9vcHRpb25zIjoiRGVmYXVsdCIsImZha2VsaW1pdF9yIjo2MC4wLCJmYWtlbGltaXRfcjIiOjMyLjAsImZha2VsaW1pdF9zcGVlZCI6NS4wLCJyYW5kb21fZGVsYXlfdmFsdWVfMSI6Ni4wLCJyYW5kb21fZGVsYXlfdmFsdWVfMiI6Ni4wLCJyYW5kb21pemF0aW9uIjoxMC4wLCJzd2l0Y2hfZGVsYXkiOjIuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMxIjo3LjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMiI6OS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczMiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM0IjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNSI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczYiOjEuMCwieWF3X2FkZCI6LTMuMCwieWF3X2FkZF9yIjoxOS4wLCJ5YXdfaGVhZGJlaGluZGNoZXN0IjpmYWxzZSwieWF3X2ppdHRlciI6IkNlbnRlciIsInlhd19qaXR0ZXJfYWRkIjotMTkuMCwieWF3X2ppdHRlcl9tb2RlIjoiQ3VzdG9tIiwieWF3X2ppdHRlcl9vd24xIjoyNC4wLCJ5YXdfaml0dGVyX293bjIiOi0xOS4wLCJ5YXdfaml0dGVyX3NsaWRlcjEiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyMiI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXIzIjo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjQiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNSI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI2Ijo1MC4wLCJ5YXdfc2xpZGVycyI6MS4wfSwic2xvdyB3YWxrIjp7ImFudGlicnV0ZWZvcmNlX2VuYWJsZSI6ZmFsc2UsImFudGlicnV0ZWZvcmNlX21vZGlmaWVycyI6WyJ+Il0sImJvZHlfeWF3IjoiSml0dGVyIiwiYm9keV95YXdfdGlja3MiOjEyLjAsImNsZWFucmVjb3JkcyI6ZmFsc2UsImNsZWFucmVjb3Jkc19yYW5kb21fZmxpY2siOmZhbHNlLCJjbGVhbnJlY29yZHNfdXNlZmFrZWxhZyI6ZmFsc2UsImRlZmVuc2l2ZV9hY3RpdmF0aW9uX29wdGlvbnMiOlsifiJdLCJkZWZlbnNpdmVfZGlzYWJsZV9vcHRpb24iOmZhbHNlLCJkZWxheSI6dHJ1ZSwiZGVsYXlfaW50ZXJhY3Rpb25fdHlwZSI6IkNyZWF0ZW1vdmUiLCJkZWxheV9tZXRob2QiOiJEZWZhdWx0IiwiZGVsYXlfc2xpZGVycyI6MS4wLCJmYWtlbGltaXRfbCI6NjAuMCwiZmFrZWxpbWl0X2wyIjozMi4wLCJmYWtlbGltaXRfb3B0aW9ucyI6IkRlZmF1bHQiLCJmYWtlbGltaXRfciI6NjAuMCwiZmFrZWxpbWl0X3IyIjozMi4wLCJmYWtlbGltaXRfc3BlZWQiOjUuMCwicmFuZG9tX2RlbGF5X3ZhbHVlXzEiOjEuMCwicmFuZG9tX2RlbGF5X3ZhbHVlXzIiOjEuMCwicmFuZG9taXphdGlvbiI6MTIuMCwic3dpdGNoX2RlbGF5Ijo0LjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMSI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczIiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMzIjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNCI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczUiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM2IjoxLjAsInlhd19hZGQiOi0yNi4wLCJ5YXdfYWRkX3IiOjMwLjAsInlhd19oZWFkYmVoaW5kY2hlc3QiOmZhbHNlLCJ5YXdfaml0dGVyIjoiQ2VudGVyIiwieWF3X2ppdHRlcl9hZGQiOjguMCwieWF3X2ppdHRlcl9tb2RlIjoiQ3VzdG9tIiwieWF3X2ppdHRlcl9vd24xIjotMTMuMCwieWF3X2ppdHRlcl9vd24yIjozNS4wLCJ5YXdfaml0dGVyX3NsaWRlcjEiOi0xMy4wLCJ5YXdfaml0dGVyX3NsaWRlcjIiOjQwLjAsInlhd19qaXR0ZXJfc2xpZGVyMyI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI0Ijo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjUiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNiI6NTAuMCwieWF3X3NsaWRlcnMiOjIuMH0sInN0YW5kIjp7ImFudGlicnV0ZWZvcmNlX2VuYWJsZSI6ZmFsc2UsImFudGlicnV0ZWZvcmNlX21vZGlmaWVycyI6WyJ+Il0sImJvZHlfeWF3IjoiVGljayIsImJvZHlfeWF3X3RpY2tzIjoxMy4wLCJjbGVhbnJlY29yZHMiOnRydWUsImNsZWFucmVjb3Jkc19yYW5kb21fZmxpY2siOmZhbHNlLCJjbGVhbnJlY29yZHNfdXNlZmFrZWxhZyI6ZmFsc2UsImRlZmVuc2l2ZV9hY3RpdmF0aW9uX29wdGlvbnMiOlsifiJdLCJkZWZlbnNpdmVfZGlzYWJsZV9vcHRpb24iOmZhbHNlLCJkZWxheSI6dHJ1ZSwiZGVsYXlfaW50ZXJhY3Rpb25fdHlwZSI6Ik5ldF91cGRhdGUiLCJkZWxheV9tZXRob2QiOiJEZWZhdWx0IiwiZGVsYXlfc2xpZGVycyI6MS4wLCJmYWtlbGltaXRfbCI6NjAuMCwiZmFrZWxpbWl0X2wyIjozMi4wLCJmYWtlbGltaXRfb3B0aW9ucyI6IkRlZmF1bHQiLCJmYWtlbGltaXRfciI6NjAuMCwiZmFrZWxpbWl0X3IyIjozMi4wLCJmYWtlbGltaXRfc3BlZWQiOjUuMCwicmFuZG9tX2RlbGF5X3ZhbHVlXzEiOjEuMCwicmFuZG9tX2RlbGF5X3ZhbHVlXzIiOjEuMCwicmFuZG9taXphdGlvbiI6MTAuMCwic3dpdGNoX2RlbGF5IjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMSI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczIiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMzIjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNCI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczUiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM2IjoxLjAsInlhd19hZGQiOi0yNC4wLCJ5YXdfYWRkX3IiOjQxLjAsInlhd19oZWFkYmVoaW5kY2hlc3QiOmZhbHNlLCJ5YXdfaml0dGVyIjoiR2luZ2VyYm9tYmVyIiwieWF3X2ppdHRlcl9hZGQiOjAuMCwieWF3X2ppdHRlcl9tb2RlIjoiRGVmYXVsdCIsInlhd19qaXR0ZXJfb3duMSI6MC4wLCJ5YXdfaml0dGVyX293bjIiOjAuMCwieWF3X2ppdHRlcl9zbGlkZXIxIjo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjIiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyMyI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI0Ijo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjUiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNiI6NTAuMCwieWF3X3NsaWRlcnMiOjEuMH19LCJzdGF0aWNfbWFudWFsIjp0cnVlLCJ0cm9sbF9hYV9vcHRpb25zIjoiU3BpbiIsInRyb2xsX2FhX3NwZWVkIjo0LjAsInlhd21vZGlmaWVyIjpbIkZvcmNlIHN0YXRpYyIsIn4iXX0seyJkaXNhYmxlX2N2YXJzIjp0cnVlLCJleHRlbmRlZF9waW5nX2Ftb3VudCI6MTc2LjAsImV4dHJhX25vdGlmaWNhdGlvbl9vcHRpb25zIjpbIkFudGktQnJ1dGVmb3JjZSIsIn4iXSwiZmFzdF9sYWRkZXIiOnRydWUsImZyZWV6ZXRpbWVfZmFrZWR1Y2siOnRydWUsImhpdGxvZ19jb2xvciI6IiNDQkIxQzNGRiIsImhpdGxvZ19vcHRpb25zIjpbIlB1cmNoYXNlcyIsIlNob3RzIiwiTmFkZXMiLCJ+Il0sImhpdGxvZ3MiOlsiT24gc2NyZWVuIiwiQ29uc29sZSIsIn4iXSwibm9fZmFsbCI6dHJ1ZSwidHJhc2h0YWxrX3N0YXRlcyI6WyJLaWxsIiwifiJdLCJ1bmxvY2tfZmFrZWR1Y2tfc3BlZWQiOnRydWV9LHsiKmhpdF9tYXJrZXIiOiIjQjNCM0IzRkYiLCIqbWFudWFsX2Fycm93cyI6IiM3NDZGQkVGRiIsIipuZXRncmFwaF9lbmFibGUiOiIjOUU5QkIyRkYiLCJhbmltYXRpb25zX2ZhbGxfYW1vdW50IjoxLjAsImFuaW1hdGlvbnNfbGVhbl9hbW91bnQiOjEuMCwiYW5pbWF0aW9uc19zbGlkZV9hbW91bnQiOjEuMCwiYXNwZWN0X3JhdGlvX2VuYWJsZSI6dHJ1ZSwiYXNwZWN0cmF0aW8iOjEzNS4wLCJkaXNhYmxlX3NsZWV2ZXMiOnRydWUsImRtZ2luZGljYXRvciI6dHJ1ZSwiZG1naW5kaWNhdG9yX3Nob3ciOmZhbHNlLCJnaW5nZXJpbmRpY2F0b3JzIjp0cnVlLCJoaXRfbWFya2VyIjp0cnVlLCJqaXR0ZXJfbGVncyI6ZmFsc2UsImppdHRlcl9sZWdzX2Zyb20iOjMxLjAsImppdHRlcl9sZWdzX3RvIjoxLjAsImtpYml0X21hcmtlciI6dHJ1ZSwibGFnY29tcF9kZWJ1ZyI6ZmFsc2UsIm1hbnVhbF9hcnJvd3MiOnRydWUsIm5ldGdyYXBoX2VuYWJsZSI6ZmFsc2UsInNjb3BlX292ZXJsYXkiOnRydWUsInNjb3BlX292ZXJsYXlfY29sb3IiOiIjODU4NTg1RkYiLCJzY29wZV9vdmVybGF5X2dhcCI6ODAuMCwic2NvcGVfb3ZlcmxheV9saW5lIjoyNC4wLCJzY29wZV9vdmVybGF5X3JvdGF0ZSI6dHJ1ZSwidmlld21vZGVsX2ZvdiI6Njk3LjAsInZpZXdtb2RlbF9rbmlmZWhhbmQiOmZhbHNlLCJ2aWV3bW9kZWxfeCI6MTAuMCwidmlld21vZGVsX3kiOjkuMCwidmlld21vZGVsX3oiOjIzLjB9XQ==", 
        Aggressive = "{gingersense:config}:W3sic2lkZWJhcl9jb2xvciI6IiNCNkJBRTZGRiIsInNpZGViYXJfc3BlZWQiOjQuMCwic2lkZWJhcl90ZXh0IjoiZ2luZ2lzZW5zZSA6MyBeX14iLCJ3YXRlcm1hcmtfY29sb3IiOiIjNDUzM0I4RkYiLCJ3YXRlcm1hcmtfZm9udCI6Mi4wLCJ3YXRlcm1hcmtfZ3JhZGllbnQiOjIuMCwid2F0ZXJtYXJrX3NwZWVkIjozLjAsIndhdGVybWFya19zdHlsZSI6IkN1c3RvbSIsIndhdGVybWFya190ZXh0IjoiR0lOR0FOR1VMSUdBTElHVUxJQlVNQlVNIn0seyJmcmVlc3RhbmRpbmciOmZhbHNlLCJmcmVlc3RhbmRpbmdfZGlzYWJsZXJzIjpbIn4iXSwiaGlkZWhlYWRfb3B0aW9ucyI6WyJ+Il0sIm1hbnVhbF9hYSI6Ik9mZiIsIm9wdGlvbnMiOlsiUm91bmQgZW5kIEFBIiwiQXZvaWQgQmFja3N0YWIiLCJ+Il0sInN0YXRlIjoicnVuIiwic3RhdGVzIjp7ImR1Y2siOnsiYW50aWJydXRlZm9yY2VfZW5hYmxlIjpmYWxzZSwiYW50aWJydXRlZm9yY2VfbW9kaWZpZXJzIjpbIn4iXSwiYm9keV95YXciOiJKaXR0ZXIiLCJib2R5X3lhd190aWNrcyI6MTIuMCwiY2xlYW5yZWNvcmRzIjpmYWxzZSwiY2xlYW5yZWNvcmRzX3JhbmRvbV9mbGljayI6ZmFsc2UsImNsZWFucmVjb3Jkc191c2VmYWtlbGFnIjpmYWxzZSwiZGVmZW5zaXZlX2FjdGl2YXRpb25fb3B0aW9ucyI6WyJBbHdheXMiLCJ+Il0sImRlZmVuc2l2ZV9kaXNhYmxlX29wdGlvbiI6dHJ1ZSwiZGVsYXkiOnRydWUsImRlbGF5X2ludGVyYWN0aW9uX3R5cGUiOiJDcmVhdGVtb3ZlIiwiZGVsYXlfbWV0aG9kIjoiRGVmYXVsdCIsImRlbGF5X3NsaWRlcnMiOjEuMCwiZmFrZWxpbWl0X2wiOjYwLjAsImZha2VsaW1pdF9sMiI6MzIuMCwiZmFrZWxpbWl0X29wdGlvbnMiOiJEZWZhdWx0IiwiZmFrZWxpbWl0X3IiOjYwLjAsImZha2VsaW1pdF9yMiI6MzIuMCwiZmFrZWxpbWl0X3NwZWVkIjo1LjAsInJhbmRvbV9kZWxheV92YWx1ZV8xIjo0LjAsInJhbmRvbV9kZWxheV92YWx1ZV8yIjo0LjAsInJhbmRvbWl6YXRpb24iOjIwLjAsInN3aXRjaF9kZWxheSI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczEiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMyIjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMyI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczQiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM1IjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNiI6MS4wLCJ5YXdfYWRkIjotMTYuMCwieWF3X2FkZF9yIjoyMS4wLCJ5YXdfaGVhZGJlaGluZGNoZXN0IjpmYWxzZSwieWF3X2ppdHRlciI6Ik9mZiIsInlhd19qaXR0ZXJfYWRkIjozMC4wLCJ5YXdfaml0dGVyX21vZGUiOiJDdXN0b20iLCJ5YXdfaml0dGVyX293bjEiOjM2LjAsInlhd19qaXR0ZXJfb3duMiI6LTI2LjAsInlhd19qaXR0ZXJfc2xpZGVyMSI6NzguMCwieWF3X2ppdHRlcl9zbGlkZXIyIjozNS4wLCJ5YXdfaml0dGVyX3NsaWRlcjMiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNCI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI1Ijo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjYiOjUwLjAsInlhd19zbGlkZXJzIjoyLjB9LCJkdWNrIGp1bXAiOnsiYW50aWJydXRlZm9yY2VfZW5hYmxlIjp0cnVlLCJhbnRpYnJ1dGVmb3JjZV9tb2RpZmllcnMiOlsiTW9kaWZpZXIiLCJ+Il0sImJvZHlfeWF3IjoiRXhwZXJpbWVudGFsIiwiYm9keV95YXdfdGlja3MiOjMuMCwiY2xlYW5yZWNvcmRzIjpmYWxzZSwiY2xlYW5yZWNvcmRzX3JhbmRvbV9mbGljayI6ZmFsc2UsImNsZWFucmVjb3Jkc191c2VmYWtlbGFnIjpmYWxzZSwiZGVmZW5zaXZlX2FjdGl2YXRpb25fb3B0aW9ucyI6WyJXZWFwb24gc3dpdGNoIiwiV2VhcG9uIHJlbG9hZCIsIkFsd2F5cyIsIn4iXSwiZGVmZW5zaXZlX2Rpc2FibGVfb3B0aW9uIjp0cnVlLCJkZWxheSI6ZmFsc2UsImRlbGF5X2ludGVyYWN0aW9uX3R5cGUiOiJDcmVhdGVtb3ZlIiwiZGVsYXlfbWV0aG9kIjoiRGVmYXVsdCIsImRlbGF5X3NsaWRlcnMiOjEuMCwiZmFrZWxpbWl0X2wiOjYwLjAsImZha2VsaW1pdF9sMiI6MzIuMCwiZmFrZWxpbWl0X29wdGlvbnMiOiJEZWZhdWx0IiwiZmFrZWxpbWl0X3IiOjYwLjAsImZha2VsaW1pdF9yMiI6MzIuMCwiZmFrZWxpbWl0X3NwZWVkIjo1LjAsInJhbmRvbV9kZWxheV92YWx1ZV8xIjoxLjAsInJhbmRvbV9kZWxheV92YWx1ZV8yIjoxLjAsInJhbmRvbWl6YXRpb24iOjAuMCwic3dpdGNoX2RlbGF5IjoxMS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczEiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMyIjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMyI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczQiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM1IjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNiI6MS4wLCJ5YXdfYWRkIjotMjAuMCwieWF3X2FkZF9yIjoyNC4wLCJ5YXdfaGVhZGJlaGluZGNoZXN0IjpmYWxzZSwieWF3X2ppdHRlciI6Ik9mZiIsInlhd19qaXR0ZXJfYWRkIjo4LjAsInlhd19qaXR0ZXJfbW9kZSI6IkRlZmF1bHQiLCJ5YXdfaml0dGVyX293bjEiOi0xNS4wLCJ5YXdfaml0dGVyX293bjIiOjIyLjAsInlhd19qaXR0ZXJfc2xpZGVyMSI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXIyIjo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjMiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNCI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI1Ijo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjYiOjUwLjAsInlhd19zbGlkZXJzIjoxLjB9LCJkdWNrIG1vdmUiOnsiYW50aWJydXRlZm9yY2VfZW5hYmxlIjpmYWxzZSwiYW50aWJydXRlZm9yY2VfbW9kaWZpZXJzIjpbIn4iXSwiYm9keV95YXciOiJFeHBlcmltZW50YWwiLCJib2R5X3lhd190aWNrcyI6MTIuMCwiY2xlYW5yZWNvcmRzIjpmYWxzZSwiY2xlYW5yZWNvcmRzX3JhbmRvbV9mbGljayI6ZmFsc2UsImNsZWFucmVjb3Jkc191c2VmYWtlbGFnIjpmYWxzZSwiZGVmZW5zaXZlX2FjdGl2YXRpb25fb3B0aW9ucyI6WyJBbHdheXMiLCJ+Il0sImRlZmVuc2l2ZV9kaXNhYmxlX29wdGlvbiI6dHJ1ZSwiZGVsYXkiOnRydWUsImRlbGF5X2ludGVyYWN0aW9uX3R5cGUiOiJDcmVhdGVtb3ZlIiwiZGVsYXlfbWV0aG9kIjoiRGVmYXVsdCIsImRlbGF5X3NsaWRlcnMiOjEuMCwiZmFrZWxpbWl0X2wiOjYwLjAsImZha2VsaW1pdF9sMiI6MzIuMCwiZmFrZWxpbWl0X29wdGlvbnMiOiJEZWZhdWx0IiwiZmFrZWxpbWl0X3IiOjYwLjAsImZha2VsaW1pdF9yMiI6MzIuMCwiZmFrZWxpbWl0X3NwZWVkIjo1LjAsInJhbmRvbV9kZWxheV92YWx1ZV8xIjoxLjAsInJhbmRvbV9kZWxheV92YWx1ZV8yIjoxLjAsInJhbmRvbWl6YXRpb24iOjAuMCwic3dpdGNoX2RlbGF5Ijo3LjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMSI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczIiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMzIjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNCI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczUiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM2IjoxLjAsInlhd19hZGQiOi0zMC4wLCJ5YXdfYWRkX3IiOjQwLjAsInlhd19oZWFkYmVoaW5kY2hlc3QiOmZhbHNlLCJ5YXdfaml0dGVyIjoiU3BpbiIsInlhd19qaXR0ZXJfYWRkIjotOC4wLCJ5YXdfaml0dGVyX21vZGUiOiJDdXN0b20iLCJ5YXdfaml0dGVyX293bjEiOi0yNC4wLCJ5YXdfaml0dGVyX293bjIiOjM1LjAsInlhd19qaXR0ZXJfc2xpZGVyMSI6My4wLCJ5YXdfaml0dGVyX3NsaWRlcjIiOjguMCwieWF3X2ppdHRlcl9zbGlkZXIzIjozLjAsInlhd19qaXR0ZXJfc2xpZGVyNCI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI1Ijo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjYiOjUwLjAsInlhd19zbGlkZXJzIjozLjB9LCJqdW1wIjp7ImFudGlicnV0ZWZvcmNlX2VuYWJsZSI6ZmFsc2UsImFudGlicnV0ZWZvcmNlX21vZGlmaWVycyI6WyJ+Il0sImJvZHlfeWF3IjoiSml0dGVyIiwiYm9keV95YXdfdGlja3MiOjYuMCwiY2xlYW5yZWNvcmRzIjpmYWxzZSwiY2xlYW5yZWNvcmRzX3JhbmRvbV9mbGljayI6ZmFsc2UsImNsZWFucmVjb3Jkc191c2VmYWtlbGFnIjpmYWxzZSwiZGVmZW5zaXZlX2FjdGl2YXRpb25fb3B0aW9ucyI6WyJBbHdheXMiLCJ+Il0sImRlZmVuc2l2ZV9kaXNhYmxlX29wdGlvbiI6dHJ1ZSwiZGVsYXkiOmZhbHNlLCJkZWxheV9pbnRlcmFjdGlvbl90eXBlIjoiTmV0X3VwZGF0ZSIsImRlbGF5X21ldGhvZCI6IkRlZmF1bHQiLCJkZWxheV9zbGlkZXJzIjoxLjAsImZha2VsaW1pdF9sIjo2MC4wLCJmYWtlbGltaXRfbDIiOjMyLjAsImZha2VsaW1pdF9vcHRpb25zIjoiRGVmYXVsdCIsImZha2VsaW1pdF9yIjo2MC4wLCJmYWtlbGltaXRfcjIiOjMyLjAsImZha2VsaW1pdF9zcGVlZCI6NS4wLCJyYW5kb21fZGVsYXlfdmFsdWVfMSI6MS4wLCJyYW5kb21fZGVsYXlfdmFsdWVfMiI6MS4wLCJyYW5kb21pemF0aW9uIjowLjAsInN3aXRjaF9kZWxheSI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczEiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMyIjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMyI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczQiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM1IjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNiI6MS4wLCJ5YXdfYWRkIjo3LjAsInlhd19hZGRfciI6Ny4wLCJ5YXdfaGVhZGJlaGluZGNoZXN0IjpmYWxzZSwieWF3X2ppdHRlciI6Ik9mZiIsInlhd19qaXR0ZXJfYWRkIjo3LjAsInlhd19qaXR0ZXJfbW9kZSI6IkRlZmF1bHQiLCJ5YXdfaml0dGVyX293bjEiOi0xNy4wLCJ5YXdfaml0dGVyX293bjIiOi02LjAsInlhd19qaXR0ZXJfc2xpZGVyMSI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXIyIjo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjMiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNCI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI1Ijo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjYiOjUwLjAsInlhd19zbGlkZXJzIjoxLjB9LCJydW4iOnsiYW50aWJydXRlZm9yY2VfZW5hYmxlIjp0cnVlLCJhbnRpYnJ1dGVmb3JjZV9tb2RpZmllcnMiOlsiRGVsYXkiLCJ+Il0sImJvZHlfeWF3IjoiRXhwZXJpbWVudGFsIiwiYm9keV95YXdfdGlja3MiOjEyLjAsImNsZWFucmVjb3JkcyI6dHJ1ZSwiY2xlYW5yZWNvcmRzX3JhbmRvbV9mbGljayI6dHJ1ZSwiY2xlYW5yZWNvcmRzX3VzZWZha2VsYWciOmZhbHNlLCJkZWZlbnNpdmVfYWN0aXZhdGlvbl9vcHRpb25zIjpbIkFsd2F5cyIsIn4iXSwiZGVmZW5zaXZlX2Rpc2FibGVfb3B0aW9uIjp0cnVlLCJkZWxheSI6dHJ1ZSwiZGVsYXlfaW50ZXJhY3Rpb25fdHlwZSI6IkNyZWF0ZW1vdmUiLCJkZWxheV9tZXRob2QiOiJEZWZhdWx0IiwiZGVsYXlfc2xpZGVycyI6Ni4wLCJmYWtlbGltaXRfbCI6NjAuMCwiZmFrZWxpbWl0X2wyIjo1Mi4wLCJmYWtlbGltaXRfb3B0aW9ucyI6Ik1pbi1NYXgiLCJmYWtlbGltaXRfciI6NjAuMCwiZmFrZWxpbWl0X3IyIjo2MC4wLCJmYWtlbGltaXRfc3BlZWQiOjcuMCwicmFuZG9tX2RlbGF5X3ZhbHVlXzEiOjYuMCwicmFuZG9tX2RlbGF5X3ZhbHVlXzIiOjYuMCwicmFuZG9taXphdGlvbiI6MC4wLCJzd2l0Y2hfZGVsYXkiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMxIjo3LjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMiI6OS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczMiOjQuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM0IjoyLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNSI6NS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczYiOjkuMCwieWF3X2FkZCI6LTE2LjAsInlhd19hZGRfciI6MzAuMCwieWF3X2hlYWRiZWhpbmRjaGVzdCI6ZmFsc2UsInlhd19qaXR0ZXIiOiJPZmYiLCJ5YXdfaml0dGVyX2FkZCI6OC4wLCJ5YXdfaml0dGVyX21vZGUiOiJEZWZhdWx0IiwieWF3X2ppdHRlcl9vd24xIjoyNC4wLCJ5YXdfaml0dGVyX293bjIiOi0xOS4wLCJ5YXdfaml0dGVyX3NsaWRlcjEiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyMiI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXIzIjo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjQiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNSI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI2Ijo1MC4wLCJ5YXdfc2xpZGVycyI6MS4wfSwic2xvdyB3YWxrIjp7ImFudGlicnV0ZWZvcmNlX2VuYWJsZSI6ZmFsc2UsImFudGlicnV0ZWZvcmNlX21vZGlmaWVycyI6WyJ+Il0sImJvZHlfeWF3IjoiSml0dGVyIiwiYm9keV95YXdfdGlja3MiOjEyLjAsImNsZWFucmVjb3JkcyI6ZmFsc2UsImNsZWFucmVjb3Jkc19yYW5kb21fZmxpY2siOmZhbHNlLCJjbGVhbnJlY29yZHNfdXNlZmFrZWxhZyI6ZmFsc2UsImRlZmVuc2l2ZV9hY3RpdmF0aW9uX29wdGlvbnMiOlsifiJdLCJkZWZlbnNpdmVfZGlzYWJsZV9vcHRpb24iOmZhbHNlLCJkZWxheSI6dHJ1ZSwiZGVsYXlfaW50ZXJhY3Rpb25fdHlwZSI6IkNyZWF0ZW1vdmUiLCJkZWxheV9tZXRob2QiOiJEZWZhdWx0IiwiZGVsYXlfc2xpZGVycyI6MS4wLCJmYWtlbGltaXRfbCI6NjAuMCwiZmFrZWxpbWl0X2wyIjozMi4wLCJmYWtlbGltaXRfb3B0aW9ucyI6IkRlZmF1bHQiLCJmYWtlbGltaXRfciI6NjAuMCwiZmFrZWxpbWl0X3IyIjozMi4wLCJmYWtlbGltaXRfc3BlZWQiOjUuMCwicmFuZG9tX2RlbGF5X3ZhbHVlXzEiOjEuMCwicmFuZG9tX2RlbGF5X3ZhbHVlXzIiOjEuMCwicmFuZG9taXphdGlvbiI6MTIuMCwic3dpdGNoX2RlbGF5Ijo0LjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMSI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczIiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMzIjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNCI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczUiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM2IjoxLjAsInlhd19hZGQiOi0yNi4wLCJ5YXdfYWRkX3IiOjMwLjAsInlhd19oZWFkYmVoaW5kY2hlc3QiOmZhbHNlLCJ5YXdfaml0dGVyIjoiQ2VudGVyIiwieWF3X2ppdHRlcl9hZGQiOjguMCwieWF3X2ppdHRlcl9tb2RlIjoiQ3VzdG9tIiwieWF3X2ppdHRlcl9vd24xIjotMTMuMCwieWF3X2ppdHRlcl9vd24yIjozNS4wLCJ5YXdfaml0dGVyX3NsaWRlcjEiOi0xMy4wLCJ5YXdfaml0dGVyX3NsaWRlcjIiOjQwLjAsInlhd19qaXR0ZXJfc2xpZGVyMyI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI0Ijo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjUiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNiI6NTAuMCwieWF3X3NsaWRlcnMiOjIuMH0sInN0YW5kIjp7ImFudGlicnV0ZWZvcmNlX2VuYWJsZSI6ZmFsc2UsImFudGlicnV0ZWZvcmNlX21vZGlmaWVycyI6WyJ+Il0sImJvZHlfeWF3IjoiRXhwZXJpbWVudGFsIiwiYm9keV95YXdfdGlja3MiOjEzLjAsImNsZWFucmVjb3JkcyI6ZmFsc2UsImNsZWFucmVjb3Jkc19yYW5kb21fZmxpY2siOmZhbHNlLCJjbGVhbnJlY29yZHNfdXNlZmFrZWxhZyI6ZmFsc2UsImRlZmVuc2l2ZV9hY3RpdmF0aW9uX29wdGlvbnMiOlsifiJdLCJkZWZlbnNpdmVfZGlzYWJsZV9vcHRpb24iOmZhbHNlLCJkZWxheSI6dHJ1ZSwiZGVsYXlfaW50ZXJhY3Rpb25fdHlwZSI6IkNyZWF0ZW1vdmUiLCJkZWxheV9tZXRob2QiOiJEZWZhdWx0IiwiZGVsYXlfc2xpZGVycyI6MS4wLCJmYWtlbGltaXRfbCI6NjAuMCwiZmFrZWxpbWl0X2wyIjozMi4wLCJmYWtlbGltaXRfb3B0aW9ucyI6IkRlZmF1bHQiLCJmYWtlbGltaXRfciI6NjAuMCwiZmFrZWxpbWl0X3IyIjozMi4wLCJmYWtlbGltaXRfc3BlZWQiOjUuMCwicmFuZG9tX2RlbGF5X3ZhbHVlXzEiOjQuMCwicmFuZG9tX2RlbGF5X3ZhbHVlXzIiOjYuMCwicmFuZG9taXphdGlvbiI6MTAuMCwic3dpdGNoX2RlbGF5IjoxMi4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczEiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMyIjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMyI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczQiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM1IjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNiI6MS4wLCJ5YXdfYWRkIjotNDAuMCwieWF3X2FkZF9yIjoxOS4wLCJ5YXdfaGVhZGJlaGluZGNoZXN0IjpmYWxzZSwieWF3X2ppdHRlciI6Ik9mZiIsInlhd19qaXR0ZXJfYWRkIjowLjAsInlhd19qaXR0ZXJfbW9kZSI6IkRlZmF1bHQiLCJ5YXdfaml0dGVyX293bjEiOjI0LjAsInlhd19qaXR0ZXJfb3duMiI6NDYuMCwieWF3X2ppdHRlcl9zbGlkZXIxIjo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjIiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyMyI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI0Ijo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjUiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNiI6NTAuMCwieWF3X3NsaWRlcnMiOjEuMH19LCJ0cm9sbF9hYV9vcHRpb25zIjoiU3BpbiIsInRyb2xsX2FhX3NwZWVkIjo2LjAsInlhd21vZGlmaWVyIjpbIkZvcmNlIHN0YXRpYyIsIn4iXX0seyJkaXNhYmxlX2N2YXJzIjp0cnVlLCJleHRlbmRlZF9waW5nX2Ftb3VudCI6ODQuMCwiZXh0cmFfbm90aWZpY2F0aW9uX29wdGlvbnMiOlsiQW50aS1CcnV0ZWZvcmNlIiwifiJdLCJmYXN0X2xhZGRlciI6dHJ1ZSwiZnJlZXpldGltZV9mYWtlZHVjayI6dHJ1ZSwiaGl0bG9nX2NvbG9yIjoiI0NCQjFDM0ZGIiwiaGl0bG9nX29wdGlvbnMiOlsiUHVyY2hhc2VzIiwiU2hvdHMiLCJOYWRlcyIsIn4iXSwiaGl0bG9ncyI6WyJPbiBzY3JlZW4iLCJDb25zb2xlIiwifiJdLCJub19mYWxsIjp0cnVlLCJ0cmFzaHRhbGtfc3RhdGVzIjpbIktpbGwiLCJ+Il0sInVubG9ja19mYWtlZHVja19zcGVlZCI6dHJ1ZX0seyIqaGl0X21hcmtlciI6IiNCM0IzQjNGRiIsIiptYW51YWxfYXJyb3dzIjoiIzc0NkZCRUZGIiwiKm5ldGdyYXBoX2VuYWJsZSI6IiM5RTlCQjJGRiIsImFuaW1hdGlvbnNfZmFsbF9hbW91bnQiOjcwLjAsImFuaW1hdGlvbnNfbGVhbl9hbW91bnQiOjUxLjAsImFuaW1hdGlvbnNfc2xpZGVfYW1vdW50Ijo1LjAsImFzcGVjdF9yYXRpb19lbmFibGUiOnRydWUsImFzcGVjdHJhdGlvIjoxMzUuMCwiY2xhbnRhZyI6ZmFsc2UsImRpc2FibGVfc2xlZXZlcyI6dHJ1ZSwiZG1naW5kaWNhdG9yIjp0cnVlLCJkbWdpbmRpY2F0b3Jfc2hvdyI6dHJ1ZSwiZ2luZ2VyaW5kaWNhdG9ycyI6dHJ1ZSwiaGl0X21hcmtlciI6dHJ1ZSwiaml0dGVyX2xlZ3MiOmZhbHNlLCJqaXR0ZXJfbGVnc19mcm9tIjozMS4wLCJqaXR0ZXJfbGVnc190byI6NzkuMCwia2liaXRfbWFya2VyIjp0cnVlLCJsYWdjb21wX2RlYnVnIjp0cnVlLCJtYW51YWxfYXJyb3dzIjp0cnVlLCJuZXRncmFwaF9lbmFibGUiOmZhbHNlLCJzY29wZV9vdmVybGF5Ijp0cnVlLCJzY29wZV9vdmVybGF5X2NvbG9yIjoiIzg1ODU4NUZGIiwic2NvcGVfb3ZlcmxheV9nYXAiOjYuMCwic2NvcGVfb3ZlcmxheV9saW5lIjozMy4wLCJzY29wZV9vdmVybGF5X3JvdGF0ZSI6ZmFsc2UsInZpZXdtb2RlbF9mb3YiOjY5Ny4wLCJ2aWV3bW9kZWxfa25pZmVoYW5kIjpmYWxzZSwidmlld21vZGVsX3giOjEwLjAsInZpZXdtb2RlbF95Ijo5LjAsInZpZXdtb2RlbF96IjoyMy4wfV0=", 
        burger_smasher = "{gingersense:config}:W3sic2lkZWJhcl9jb2xvciI6IiM5RTlCQjJGRiIsInNpZGViYXJfdGV4dCI6IlRSQUpZUsOEIiwid2F0ZXJtYXJrX2NvbG9yIjoiIzRBM0FDMkZGIiwid2F0ZXJtYXJrX2ZvbnQiOjIuMCwid2F0ZXJtYXJrX2dyYWRpZW50IjoyLjAsIndhdGVybWFya19zdHlsZSI6IkN1c3RvbSIsIndhdGVybWFya190ZXh0Ijoi0LLRgdC1INGA0YPRgdGB0LrQuNC1INGD0LzRgNGD0YIg0LzRg9GH0LjRgtC10LvRjNC90L7QuSDRgdC80LXRgNGC0YzRjiJ9LHsiZnJlZXN0YW5kaW5nIjpmYWxzZSwiZnJlZXN0YW5kaW5nX2Rpc2FibGVycyI6WyJ+Il0sImhpZGVoZWFkX29wdGlvbnMiOlsifiJdLCJtYW51YWxfYWEiOiJPZmYiLCJvcHRpb25zIjpbIldhcm11cCBBQSIsIlJvdW5kIGVuZCBBQSIsIkF2b2lkIEJhY2tzdGFiIiwifiJdLCJzdGF0ZSI6InJ1biIsInN0YXRlcyI6eyJkdWNrIjp7ImFudGlicnV0ZWZvcmNlX2VuYWJsZSI6ZmFsc2UsImFudGlicnV0ZWZvcmNlX21vZGlmaWVycyI6WyJ+Il0sImJvZHlfeWF3IjoiSml0dGVyIiwiYm9keV95YXdfdGlja3MiOjEyLjAsImNsZWFucmVjb3JkcyI6ZmFsc2UsImNsZWFucmVjb3Jkc19yYW5kb21fZmxpY2siOmZhbHNlLCJjbGVhbnJlY29yZHNfdXNlZmFrZWxhZyI6ZmFsc2UsImRlZmVuc2l2ZV9hY3RpdmF0aW9uX29wdGlvbnMiOlsiQWx3YXlzIiwifiJdLCJkZWxheSI6dHJ1ZSwiZGVsYXlfaW50ZXJhY3Rpb25fdHlwZSI6Ik5ldF91cGRhdGUiLCJkZWxheV9tZXRob2QiOiJEZWZhdWx0IiwiZGVsYXlfc2xpZGVycyI6MS4wLCJmYWtlbGltaXRfbCI6NjAuMCwiZmFrZWxpbWl0X3IiOjYwLjAsInJhbmRvbV9kZWxheV92YWx1ZV8xIjo0LjAsInJhbmRvbV9kZWxheV92YWx1ZV8yIjo0LjAsInJhbmRvbWl6YXRpb24iOjIwLjAsInN3aXRjaF9kZWxheSI6NC4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczEiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMyIjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMyI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczQiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM1IjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNiI6MS4wLCJ5YXdfYWRkIjotNDQuMCwieWF3X2FkZF9yIjoyOC4wLCJ5YXdfaGVhZGJlaGluZGNoZXN0IjpmYWxzZSwieWF3X2ppdHRlciI6IkdpbmdlcmJvbWJlciIsInlhd19qaXR0ZXJfYWRkIjozMC4wLCJ5YXdfaml0dGVyX21vZGUiOiJDdXN0b20iLCJ5YXdfaml0dGVyX293bjEiOjM2LjAsInlhd19qaXR0ZXJfb3duMiI6LTI2LjAsInlhd19qaXR0ZXJfc2xpZGVyMSI6NzguMCwieWF3X2ppdHRlcl9zbGlkZXIyIjozNS4wLCJ5YXdfaml0dGVyX3NsaWRlcjMiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNCI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI1Ijo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjYiOjUwLjAsInlhd19zbGlkZXJzIjoyLjB9LCJkdWNrIGp1bXAiOnsiYW50aWJydXRlZm9yY2VfZW5hYmxlIjp0cnVlLCJhbnRpYnJ1dGVmb3JjZV9tb2RpZmllcnMiOlsiRmFrZSBsaW1pdCIsIkRlbGF5IiwiTW9kaWZpZXIiLCJ+Il0sImJvZHlfeWF3IjoiSml0dGVyIiwiYm9keV95YXdfdGlja3MiOjEyLjAsImNsZWFucmVjb3JkcyI6ZmFsc2UsImNsZWFucmVjb3Jkc19yYW5kb21fZmxpY2siOmZhbHNlLCJjbGVhbnJlY29yZHNfdXNlZmFrZWxhZyI6ZmFsc2UsImRlZmVuc2l2ZV9hY3RpdmF0aW9uX29wdGlvbnMiOlsiQWx3YXlzIiwifiJdLCJkZWxheSI6dHJ1ZSwiZGVsYXlfaW50ZXJhY3Rpb25fdHlwZSI6IkNyZWF0ZW1vdmUiLCJkZWxheV9tZXRob2QiOiJEZWZhdWx0IiwiZGVsYXlfc2xpZGVycyI6MS4wLCJmYWtlbGltaXRfbCI6NjAuMCwiZmFrZWxpbWl0X3IiOjYwLjAsInJhbmRvbV9kZWxheV92YWx1ZV8xIjo1LjAsInJhbmRvbV9kZWxheV92YWx1ZV8yIjo4LjAsInJhbmRvbWl6YXRpb24iOjEwLjAsInN3aXRjaF9kZWxheSI6Ni4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczEiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMyIjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMyI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczQiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM1IjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNiI6MS4wLCJ5YXdfYWRkIjotMjcuMCwieWF3X2FkZF9yIjozNS4wLCJ5YXdfaGVhZGJlaGluZGNoZXN0Ijp0cnVlLCJ5YXdfaml0dGVyIjoiR2luZ2VyYm9tYmVyIiwieWF3X2ppdHRlcl9hZGQiOi0zLjAsInlhd19qaXR0ZXJfbW9kZSI6IkRlZmF1bHQiLCJ5YXdfaml0dGVyX293bjEiOi0zNi4wLCJ5YXdfaml0dGVyX293bjIiOjMwLjAsInlhd19qaXR0ZXJfc2xpZGVyMSI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXIyIjo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjMiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNCI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI1Ijo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjYiOjUwLjAsInlhd19zbGlkZXJzIjoxLjB9LCJkdWNrIG1vdmUiOnsiYW50aWJydXRlZm9yY2VfZW5hYmxlIjpmYWxzZSwiYW50aWJydXRlZm9yY2VfbW9kaWZpZXJzIjpbIn4iXSwiYm9keV95YXciOiJKaXR0ZXIiLCJib2R5X3lhd190aWNrcyI6MTIuMCwiY2xlYW5yZWNvcmRzIjpmYWxzZSwiY2xlYW5yZWNvcmRzX3JhbmRvbV9mbGljayI6ZmFsc2UsImNsZWFucmVjb3Jkc191c2VmYWtlbGFnIjpmYWxzZSwiZGVmZW5zaXZlX2FjdGl2YXRpb25fb3B0aW9ucyI6WyJ+Il0sImRlbGF5Ijp0cnVlLCJkZWxheV9pbnRlcmFjdGlvbl90eXBlIjoiQ3JlYXRlbW92ZSIsImRlbGF5X21ldGhvZCI6IkRlZmF1bHQiLCJkZWxheV9zbGlkZXJzIjoxLjAsImZha2VsaW1pdF9sIjo2MC4wLCJmYWtlbGltaXRfciI6NjAuMCwicmFuZG9tX2RlbGF5X3ZhbHVlXzEiOjEuMCwicmFuZG9tX2RlbGF5X3ZhbHVlXzIiOjEuMCwicmFuZG9taXphdGlvbiI6MC4wLCJzd2l0Y2hfZGVsYXkiOjQuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMxIjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMiI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczMiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM0IjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNSI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczYiOjEuMCwieWF3X2FkZCI6LTMyLjAsInlhd19hZGRfciI6NDEuMCwieWF3X2hlYWRiZWhpbmRjaGVzdCI6ZmFsc2UsInlhd19qaXR0ZXIiOiJDZW50ZXIiLCJ5YXdfaml0dGVyX2FkZCI6LTguMCwieWF3X2ppdHRlcl9tb2RlIjoiRGVmYXVsdCIsInlhd19qaXR0ZXJfb3duMSI6LTI1LjAsInlhd19qaXR0ZXJfb3duMiI6MzAuMCwieWF3X2ppdHRlcl9zbGlkZXIxIjotMTkuMCwieWF3X2ppdHRlcl9zbGlkZXIyIjo0MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjMiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNCI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI1Ijo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjYiOjUwLjAsInlhd19zbGlkZXJzIjoyLjB9LCJqdW1wIjp7ImFudGlicnV0ZWZvcmNlX2VuYWJsZSI6ZmFsc2UsImFudGlicnV0ZWZvcmNlX21vZGlmaWVycyI6WyJ+Il0sImJvZHlfeWF3IjoiSml0dGVyIiwiYm9keV95YXdfdGlja3MiOjEyLjAsImNsZWFucmVjb3JkcyI6dHJ1ZSwiY2xlYW5yZWNvcmRzX3JhbmRvbV9mbGljayI6ZmFsc2UsImNsZWFucmVjb3Jkc191c2VmYWtlbGFnIjpmYWxzZSwiZGVmZW5zaXZlX2FjdGl2YXRpb25fb3B0aW9ucyI6WyJBbHdheXMiLCJ+Il0sImRlbGF5Ijp0cnVlLCJkZWxheV9pbnRlcmFjdGlvbl90eXBlIjoiTmV0X3VwZGF0ZSIsImRlbGF5X21ldGhvZCI6IkRlZmF1bHQiLCJkZWxheV9zbGlkZXJzIjoxLjAsImZha2VsaW1pdF9sIjo2MC4wLCJmYWtlbGltaXRfciI6NjAuMCwicmFuZG9tX2RlbGF5X3ZhbHVlXzEiOjEuMCwicmFuZG9tX2RlbGF5X3ZhbHVlXzIiOjEuMCwicmFuZG9taXphdGlvbiI6Ny4wLCJzd2l0Y2hfZGVsYXkiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMxIjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMiI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczMiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM0IjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNSI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczYiOjEuMCwieWF3X2FkZCI6LTEzLjAsInlhd19hZGRfciI6MjguMCwieWF3X2hlYWRiZWhpbmRjaGVzdCI6ZmFsc2UsInlhd19qaXR0ZXIiOiJDZW50ZXIiLCJ5YXdfaml0dGVyX2FkZCI6LTcuMCwieWF3X2ppdHRlcl9tb2RlIjoiRGVmYXVsdCIsInlhd19qaXR0ZXJfb3duMSI6MC4wLCJ5YXdfaml0dGVyX293bjIiOjAuMCwieWF3X2ppdHRlcl9zbGlkZXIxIjo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjIiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyMyI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI0Ijo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjUiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNiI6NTAuMCwieWF3X3NsaWRlcnMiOjEuMH0sInJ1biI6eyJhbnRpYnJ1dGVmb3JjZV9lbmFibGUiOnRydWUsImFudGlicnV0ZWZvcmNlX21vZGlmaWVycyI6WyJGYWtlIGxpbWl0IiwiRGVsYXkiLCJNb2RpZmllciIsIn4iXSwiYm9keV95YXciOiJKaXR0ZXIiLCJib2R5X3lhd190aWNrcyI6MTIuMCwiY2xlYW5yZWNvcmRzIjpmYWxzZSwiY2xlYW5yZWNvcmRzX3JhbmRvbV9mbGljayI6ZmFsc2UsImNsZWFucmVjb3Jkc191c2VmYWtlbGFnIjpmYWxzZSwiZGVmZW5zaXZlX2FjdGl2YXRpb25fb3B0aW9ucyI6WyJ+Il0sImRlbGF5Ijp0cnVlLCJkZWxheV9pbnRlcmFjdGlvbl90eXBlIjoiQ3JlYXRlbW92ZSIsImRlbGF5X21ldGhvZCI6IlJhbmRvbSIsImRlbGF5X3NsaWRlcnMiOjEuMCwiZmFrZWxpbWl0X2wiOjYwLjAsImZha2VsaW1pdF9yIjo2MC4wLCJyYW5kb21fZGVsYXlfdmFsdWVfMSI6Ni4wLCJyYW5kb21fZGVsYXlfdmFsdWVfMiI6Ni4wLCJyYW5kb21pemF0aW9uIjo5LjAsInN3aXRjaF9kZWxheSI6NC4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczEiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMyIjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMyI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczQiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM1IjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNiI6MS4wLCJ5YXdfYWRkIjotMzEuMCwieWF3X2FkZF9yIjozMS4wLCJ5YXdfaGVhZGJlaGluZGNoZXN0IjpmYWxzZSwieWF3X2ppdHRlciI6IkdpbmdlcmJvbWJlciIsInlhd19qaXR0ZXJfYWRkIjozNi4wLCJ5YXdfaml0dGVyX21vZGUiOiJEZWZhdWx0IiwieWF3X2ppdHRlcl9vd24xIjoyLjAsInlhd19qaXR0ZXJfb3duMiI6LTE3LjAsInlhd19qaXR0ZXJfc2xpZGVyMSI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXIyIjo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjMiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNCI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI1Ijo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjYiOjUwLjAsInlhd19zbGlkZXJzIjoxLjB9LCJzbG93IHdhbGsiOnsiYW50aWJydXRlZm9yY2VfZW5hYmxlIjpmYWxzZSwiYW50aWJydXRlZm9yY2VfbW9kaWZpZXJzIjpbIn4iXSwiYm9keV95YXciOiJPZmYiLCJib2R5X3lhd190aWNrcyI6MTIuMCwiY2xlYW5yZWNvcmRzIjpmYWxzZSwiY2xlYW5yZWNvcmRzX3JhbmRvbV9mbGljayI6ZmFsc2UsImNsZWFucmVjb3Jkc191c2VmYWtlbGFnIjpmYWxzZSwiZGVmZW5zaXZlX2FjdGl2YXRpb25fb3B0aW9ucyI6WyJ+Il0sImRlbGF5IjpmYWxzZSwiZGVsYXlfaW50ZXJhY3Rpb25fdHlwZSI6IkNyZWF0ZW1vdmUiLCJkZWxheV9tZXRob2QiOiJEZWZhdWx0IiwiZGVsYXlfc2xpZGVycyI6MS4wLCJmYWtlbGltaXRfbCI6MzIuMCwiZmFrZWxpbWl0X3IiOjMyLjAsInJhbmRvbV9kZWxheV92YWx1ZV8xIjoxLjAsInJhbmRvbV9kZWxheV92YWx1ZV8yIjoxLjAsInJhbmRvbWl6YXRpb24iOjAuMCwic3dpdGNoX2RlbGF5IjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMSI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczIiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMzIjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNCI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczUiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM2IjoxLjAsInlhd19hZGQiOi0zNS4wLCJ5YXdfYWRkX3IiOjM1LjAsInlhd19oZWFkYmVoaW5kY2hlc3QiOmZhbHNlLCJ5YXdfaml0dGVyIjoiT2ZmIiwieWF3X2ppdHRlcl9hZGQiOjAuMCwieWF3X2ppdHRlcl9tb2RlIjoiRGVmYXVsdCIsInlhd19qaXR0ZXJfb3duMSI6MC4wLCJ5YXdfaml0dGVyX293bjIiOjAuMCwieWF3X2ppdHRlcl9zbGlkZXIxIjo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjIiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyMyI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI0Ijo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjUiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNiI6NTAuMCwieWF3X3NsaWRlcnMiOjEuMH0sInN0YW5kIjp7ImFudGlicnV0ZWZvcmNlX2VuYWJsZSI6ZmFsc2UsImFudGlicnV0ZWZvcmNlX21vZGlmaWVycyI6WyJ+Il0sImJvZHlfeWF3IjoiSml0dGVyIiwiYm9keV95YXdfdGlja3MiOjEyLjAsImNsZWFucmVjb3JkcyI6dHJ1ZSwiY2xlYW5yZWNvcmRzX3JhbmRvbV9mbGljayI6ZmFsc2UsImNsZWFucmVjb3Jkc191c2VmYWtlbGFnIjpmYWxzZSwiZGVmZW5zaXZlX2FjdGl2YXRpb25fb3B0aW9ucyI6WyJ+Il0sImRlbGF5Ijp0cnVlLCJkZWxheV9pbnRlcmFjdGlvbl90eXBlIjoiTmV0X3VwZGF0ZSIsImRlbGF5X21ldGhvZCI6IkRlZmF1bHQiLCJkZWxheV9zbGlkZXJzIjoxLjAsImZha2VsaW1pdF9sIjo2MC4wLCJmYWtlbGltaXRfciI6NjAuMCwicmFuZG9tX2RlbGF5X3ZhbHVlXzEiOjEuMCwicmFuZG9tX2RlbGF5X3ZhbHVlXzIiOjEuMCwicmFuZG9taXphdGlvbiI6MC4wLCJzd2l0Y2hfZGVsYXkiOjUuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnMxIjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzMiI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczMiOjEuMCwic3dpdGNoX2RlbGF5X3NsaWRlcnM0IjoxLjAsInN3aXRjaF9kZWxheV9zbGlkZXJzNSI6MS4wLCJzd2l0Y2hfZGVsYXlfc2xpZGVyczYiOjEuMCwieWF3X2FkZCI6LTI0LjAsInlhd19hZGRfciI6NDEuMCwieWF3X2hlYWRiZWhpbmRjaGVzdCI6ZmFsc2UsInlhd19qaXR0ZXIiOiJPZmYiLCJ5YXdfaml0dGVyX2FkZCI6MC4wLCJ5YXdfaml0dGVyX21vZGUiOiJEZWZhdWx0IiwieWF3X2ppdHRlcl9vd24xIjowLjAsInlhd19qaXR0ZXJfb3duMiI6MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjEiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyMiI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXIzIjo1MC4wLCJ5YXdfaml0dGVyX3NsaWRlcjQiOjUwLjAsInlhd19qaXR0ZXJfc2xpZGVyNSI6NTAuMCwieWF3X2ppdHRlcl9zbGlkZXI2Ijo1MC4wLCJ5YXdfc2xpZGVycyI6MS4wfX0sInRyb2xsX2FhX29wdGlvbnMiOiJTcGluIiwidHJvbGxfYWFfc3BlZWQiOjUuMCwieWF3bW9kaWZpZXIiOlsiRm9yY2Ugc3RhdGljIiwifiJdfSx7ImRpc2FibGVfY3ZhcnMiOnRydWUsImV4dGVuZGVkX3BpbmdfYW1vdW50IjowLjAsImV4dHJhX25vdGlmaWNhdGlvbl9vcHRpb25zIjpbIkFudGktYnJ1dGVmb3JjZSIsIn4iXSwiZmFzdF9sYWRkZXIiOnRydWUsImZyZWV6ZXRpbWVfZmFrZWR1Y2siOnRydWUsImhpdGxvZ19jb2xvciI6IiNDQkIxQzNGRiIsImhpdGxvZ3MiOlsiT24gc2NyZWVuIiwiQ29uc29sZSIsIkNlbnRlciBzY3JlZW4iLCJ+Il0sIm5vX2ZhbGwiOmZhbHNlLCJ0cmFzaHRhbGtfc3RhdGVzIjpbIn4iXSwidW5sb2NrX2Zha2VkdWNrX3NwZWVkIjpmYWxzZX0seyIqaGl0X21hcmtlciI6IiNCM0IzQjNGRiIsIiptYW51YWxfYXJyb3dzIjoiIzc0NkZCRUZGIiwiKm5ldGdyYXBoX2VuYWJsZSI6IiM5RTlCQjJGRiIsImFuaW1hdGlvbnNfZmFsbF9hbW91bnQiOjEuMCwiYW5pbWF0aW9uc19sZWFuX2Ftb3VudCI6MS4wLCJhbmltYXRpb25zX3NsaWRlX2Ftb3VudCI6MS4wLCJhc3BlY3RfcmF0aW9fZW5hYmxlIjp0cnVlLCJhc3BlY3RyYXRpbyI6MTMwLjAsImRpc2FibGVfc2xlZXZlcyI6dHJ1ZSwiZG1naW5kaWNhdG9yIjpmYWxzZSwiZ2luZ2VyaW5kaWNhdG9ycyI6ZmFsc2UsImhpdF9tYXJrZXIiOnRydWUsImppdHRlcl9sZWdzIjp0cnVlLCJqaXR0ZXJfbGVnc19mcm9tIjoxLjAsImppdHRlcl9sZWdzX3RvIjo3My4wLCJraWJpdF9tYXJrZXIiOnRydWUsIm1hbnVhbF9hcnJvd3MiOnRydWUsIm5ldGdyYXBoX2VuYWJsZSI6dHJ1ZSwic2NvcGVfb3ZlcmxheSI6dHJ1ZSwic2NvcGVfb3ZlcmxheV9jb2xvciI6IiM4NTg1ODVGRiIsInNjb3BlX292ZXJsYXlfZ2FwIjo2OS4wLCJzY29wZV9vdmVybGF5X2xpbmUiOjE3LjAsInNjb3BlX292ZXJsYXlfcm90YXRlIjp0cnVlLCJ2aWV3bW9kZWxfZm92Ijo2OTcuMCwidmlld21vZGVsX2tuaWZlaGFuZCI6ZmFsc2UsInZpZXdtb2RlbF94IjoxMC4wLCJ2aWV3bW9kZWxfeSI6OS4wLCJ2aWV3bW9kZWxfeiI6MjMuMH1d"
    }, 
    display_name_map = {}, 
    persist_data = function(_, v64, v65)
        if not v65 or type(v64) ~= "string" then
            return false;
        else
            return files.write(v64, json.stringify(v65));
        end;
    end, 
    retrieve_data = function(_, v67)
        local v68 = files.read(v67);
        return v68 and json.parse(v68) or {};
    end, 
    select_current_config = function(v69)
        local v70 = v69.ui.menu.cfg.list();
        local v71 = 1;
        for v72 in pairs(v69.default_configs) do
            if v70 == v71 or v70 == 0 then
                return v69.ui.menu.cfg.name(v72);
            else
                v71 = v71 + 1;
            end;
        end;
        if next(v69.storage) ~= nil then
            if v70 == v71 then
                return nil;
            else
                v71 = v71 + 1;
            end;
        end;
        for v73 in pairs(v69.storage) do
            if v70 == v71 then
                return v69.ui.menu.cfg.name(v73);
            else
                v71 = v71 + 1;
            end;
        end;
        return nil;
    end, 
    refresh_ui = function(v74)
        local v75 = {};
        v74.display_name_map = {};
        for v76 in pairs(v74.default_configs) do
            local v77 = "\a" .. ui.get_style()["Link Active"]:to_hex() .. "\226\128\162  \aDEFAULT" .. v76;
            table.insert(v75, v77);
            v74.display_name_map[v77] = v76;
        end;
        if next(v74.storage) ~= nil then
            table.insert(v75, "---------------------");
        end;
        for v78 in pairs(v74.storage) do
            table.insert(v75, v78);
            v74.display_name_map[v78] = v78;
        end;
        v74.ui.menu.cfg.list:update(v75);
        v74:persist_data(v74.config_file, v74.storage);
        v74:select_current_config();
        return v74;
    end, 
    initialize = function(v79)
        v79.storage = v79:retrieve_data(v79.config_file) or {};
        v79:refresh_ui();
        return v79;
    end, 
    encode = function(_, v81)
        -- upvalues: l_base64_0 (ref)
        return l_base64_0.encode(json.stringify(v81));
    end, 
    decode = function(_, v83)
        -- upvalues: l_base64_0 (ref)
        return json.parse(l_base64_0.decode(v83));
    end, 
    export_config = function(v84)
        -- upvalues: l_pui_0 (ref)
        return v84:encode((l_pui_0.setup({
            [1] = v84.ui.menu.global, 
            [2] = v84.ui.menu.aa, 
            [3] = v84.ui.menu.misc, 
            [4] = v84.ui.menu.vis
        }, true):save()));
    end, 
    export = function(v85, v86, ...)
        local v87 = "export_" .. v86;
        if not v85[v87] then
            v85.helpers:add_notification("\aff9494ff" .. ui.get_icon("xmark") .. "\affffffff | Invalid export type");
            return nil, "Invalid export type";
        else
            local l_status_0, l_result_0 = pcall(v85[v87], v85, ...);
            if not l_status_0 then
                v85.helpers:add_notification("\aff9494ff" .. ui.get_icon("xmark") .. "\affffffff | Export error");
                print("Export error:", l_result_0);
                return nil;
            else
                v85.helpers:add_notification("\a7583e0ff" .. ui.get_icon("floppy-disk") .. "\affffffff | Config successfully exported");
                return "{gingersense:" .. v86 .. "}:" .. l_result_0;
            end;
        end;
    end, 
    import_config = function(v90, v91)
        -- upvalues: l_pui_0 (ref)
        local v92 = v90:decode(v91);
        l_pui_0.setup({
            [1] = v90.ui.menu.global, 
            [2] = v90.ui.menu.aa, 
            [3] = v90.ui.menu.misc, 
            [4] = v90.ui.menu.vis
        }, true):load(v92);
    end, 
    validate_import = function(_, v94, v95)
        local v96 = v94:match("{gingersense:(.+)}");
        return v96 and v96 == v95;
    end, 
    import = function(v97, v98, v99, ...)
        if not v97:validate_import(v98, v99) then
            v97.helpers:add_notification("\aff9494ff" .. ui.get_icon("xmark") .. "\affffffff | This is not valid gingersense data. 1");
            return error("This is not valid gingersense data. 1");
        else
            local v100 = v98:gsub("{gingersense:" .. v99 .. "}:", "");
            local v101 = "import_" .. v99;
            local l_status_1, l_result_1 = pcall(v97[v101], v97, v100, ...);
            if not l_status_1 then
                print(l_result_1);
                v97.helpers:add_notification("\aff9494ff" .. ui.get_icon("xmark") .. "\affffffff | This is not valid gingersense data. 2");
                return error("This is not valid gingersense data. 2");
            else
                v97.helpers:add_notification("\a7583e0ff" .. ui.get_icon("floppy-disk") .. "\affffffff | Config successfully imported");
                return true;
            end;
        end;
    end, 
    save = function(v104)
        local v105 = v104.ui.menu.cfg.name();
        if not v105:match("%w") then
            v104.helpers:add_notification("\aff9494ff" .. ui.get_icon("xmark") .. "\affffffff | Invalid config name");
            return print("Invalid config name");
        elseif v104.default_configs[v105] then
            v104.helpers:add_notification("\aff9494ff" .. ui.get_icon("xmark") .. "\affffffff | Cannot overwrite default configs");
            return print("Cannot overwrite default config: " .. v105);
        else
            local v106 = v104:export("config");
            v104.storage[v105] = v106;
            v104:refresh_ui();
            v104.helpers:add_notification("\a7583e0ff" .. ui.get_icon("floppy-disk") .. "\affffffff | Config successfully saved");
            return true;
        end;
    end, 
    load = function(v107)
        local v108 = v107.ui.menu.cfg.name();
        local v109 = v107.storage[v108] or v107.default_configs[v108];
        if not v109 then
            v107.helpers:add_notification("\aff9494ff" .. ui.get_icon("xmark") .. "\affffffff | Invalid config name");
            return print("Invalid config name");
        else
            return v107:import(v109, "config");
        end;
    end, 
    delete = function(v110)
        local v111 = v110.ui.menu.cfg.name();
        if v110.default_configs[v111] then
            v110.helpers:add_notification("\aff9494ff" .. ui.get_icon("xmark") .. "\affffffff | Cannot delete default configs");
            return print("Cannot delete default config: " .. v111);
        elseif not v110.storage[v111] then
            v110.helpers:add_notification("\aff9494ff" .. ui.get_icon("xmark") .. "\affffffff | Invalid config name");
            return print("Invalid config name");
        else
            v110.helpers:add_notification("\a7583e0ff" .. ui.get_icon("xmark") .. "\affffffff | Config successfully removed");
            v110.storage[v111] = nil;
            v110:refresh_ui();
            return true;
        end;
    end
}):struct("helpers")({
    distance = 0, 
    tick_work = 0, 
    last_message_time = 0, 
    active_messages = {}, 
    contains = function(_, v113, v114)
        for _, v116 in pairs(v113) do
            if v116 == v114 then
                return true;
            end;
        end;
        return false;
    end, 
    easeInOut = function(_, v118)
        return v118 > 0.5 and 4 * (v118 - 1) ^ 3 + 1 or 4 * v118 ^ 3;
    end, 
    clamp = function(_, v120, v121, v122)
        if v122 < v121 then
            local l_v122_0 = v122;
            v122 = v121;
            v121 = l_v122_0;
        end;
        return math.max(v121, math.min(v122, v120));
    end, 
    in_air = function(_, v125)
        return bit.band(v125.m_fFlags, 1) == 0;
    end, 
    in_duck = function(_, v127)
        return bit.band(v127.m_fFlags, 4) == 4;
    end, 
    get_state = function(v128)
        local v129 = entity.get_local_player();
        local _ = v129.m_fFlags;
        local v131 = v129.m_vecVelocity:length2d();
        local v132 = v128:in_duck(v129) or v128.ref.rage.fd:get();
        if v128:in_air(v129) or v128.antiaim.state.air then
            return v132 and "duck jump" or "jump";
        elseif v131 > 3 and v132 then
            return "duck move";
        elseif v128.ref.antiaim.slowwalk:get() then
            return "slow walk";
        elseif v132 then
            return "duck";
        else
            return v131 > 1.5 and "run" or "stand";
        end;
    end, 
    u8 = function(_, v134)
        local v135 = {};
        local v136 = 0;
        for v137 in string.gmatch(v134, ".[\128-\191]*") do
            v136 = v136 + 1;
            v135[v136] = v137;
        end;
        return v135, v136;
    end, 
    gradienttext = function(v138, _, v140, v141, v142, v143, v144, v145, v146, v147, v148, v149)
        local v150 = "";
        local v151 = globals.realtime * v149 % 2 - 1;
        local v152, v153 = v138:u8(v140);
        for v154 = 1, v153 do
            local v155 = v152[v154];
            local v156 = (v154 - 1) / v153;
            local l_v141_0 = v141;
            local l_v142_0 = v142;
            local l_v143_0 = v143;
            local l_v144_0 = v144;
            local v161 = v156 - v151;
            if v161 >= 0 and v161 <= 1.4 then
                if v161 > 0.7 then
                    v161 = 1.4 - v161;
                end;
                local v162 = v145 - v141;
                local v163 = v146 - v142;
                local v164 = v147 - v143;
                local v165 = v148 - v144;
                l_v141_0 = l_v141_0 + v162 * v161 / 0.8;
                l_v142_0 = l_v142_0 + v163 * v161 / 0.8;
                l_v143_0 = l_v143_0 + v164 * v161 / 0.8;
                l_v144_0 = l_v144_0 + v165 * v161 / 0.8;
            end;
            v150 = v150 .. "\a" .. color(l_v141_0, l_v142_0, l_v143_0, l_v144_0):to_hex() .. v155;
        end;
        return v150;
    end, 
    get_charge = function(_)
        local v167 = entity.get_local_player();
        return globals.tickcount - v167.m_flSimulationTime / globals.tickinterval;
    end, 
    normalize = function(_, v169)
        v169 = (v169 % 360 + 360) % 360;
        return v169 > 180 and v169 - 360 or v169;
    end, 
    vec_closest_point_on_ray = function(_, v171, v172, v173)
        local v174 = v171 - v172;
        local v175 = v173 - v172;
        local v176 = #v175;
        v175.x = v175.x / v176;
        v175.y = v175.y / v176;
        v175.z = v175.z / v176;
        local v177 = v175.x * v174.x + v175.y * v174.y + v175.z * v174.z;
        if v177 < 0 then
            return v172;
        elseif v176 < v177 then
            return v173;
        else
            return vector(v172.x + v175.x * v177, v172.y + v175.y * v177, v172.z + v175.z * v177);
        end;
    end, 
    bullet_impact = function(v178, v179, v180, v181)
        v178.distance = v178:vec_closest_point_on_ray(v179, v180, v181):dist(v179);
        if v178.distance > 55 then
            return;
        else
            v178.tick_work = globals.tickcount;
            return;
        end;
    end, 
    add_notification = function(v182, v183)
        if #v182.active_messages >= 5 then
            table.remove(v182.active_messages, 1);
        end;
        table.insert(v182.active_messages, {
            text = v183, 
            start_time = globals.realtime, 
            expire_time = globals.realtime + 5
        });
        v182.last_message_time = globals.realtime;
    end, 
    extract_hex_colors = function(_, v185)
        local v186 = {};
        local v187 = 1;
        local v188 = "FFFFFF";
        for v189, v190, v191 in v185:gmatch("()%\a([A-Fa-f0-9]+)()") do
            if v190:upper() ~= "FFFFFFFF" then
                if v187 < v189 then
                    table.insert(v186, {
                        color = v188, 
                        text = v185:sub(v187, v189 - 1)
                    });
                end;
                v188 = v190;
                v187 = v191;
            end;
        end;
        if v187 <= #v185 then
            table.insert(v186, {
                color = v188, 
                text = v185:sub(v187)
            });
        end;
        return v186;
    end, 
    render_notifications = function(v192)
        if not globals.is_in_game or #v192.active_messages == 0 then
            return;
        else
            local l_realtime_0 = globals.realtime;
            local v194 = render.screen_size();
            local v195 = v194.x / 2;
            local v196 = v194.y / 1.2 - #v192.active_messages * 10;
            for v197 = #v192.active_messages, 1, -1 do
                if v192.active_messages[v197].expire_time < l_realtime_0 then
                    table.remove(v192.active_messages, v197);
                end;
            end;
            for v198, v199 in ipairs(v192.active_messages) do
                local v200 = 0.5;
                local v201 = 1;
                local v202 = l_realtime_0 - v199.start_time;
                local v203 = v199.expire_time - l_realtime_0;
                local l_text_0 = v199.text;
                local l_x_0 = render.measure_text(3, "c", l_text_0).x;
                local l_l_x_0_0 = l_x_0;
                local v207 = 255;
                local v208 = 0;
                if v202 < v200 then
                    local v209 = v202 / v200;
                    local v210 = 1 - (1 - v209) * (1 - v209);
                    v207 = math.floor(255 * v210);
                    v208 = (1 - v210) * 10;
                elseif v203 < v201 then
                    local v211 = v203 / v201;
                    local v212 = v211 * v211;
                    v207 = math.floor(255 * v212);
                    v208 = (1 - v212) * 10;
                end;
                if v202 < v200 then
                    local v213 = v202 / v200;
                    l_l_x_0_0 = l_x_0 * (1 - (1 - v213) * (1 - v213));
                elseif v203 < v201 then
                    local v214 = v203 / v201;
                    l_l_x_0_0 = l_x_0 * (v214 * v214);
                end;
                local v215 = v196 + (v198 - 1) * 34 + v208;
                local v216 = v195 - l_l_x_0_0 / 2 - 6;
                local v217 = v195 + l_l_x_0_0 / 2 + 6;
                local v218 = v192:extract_hex_colors(v199.text);
                local v219 = 6;
                local v220 = color(v218[1].color);
                local v221 = color(v220.r, v220.g, v220.b, v220.a * (v207 / 255));
                local v222 = 1;
                render.rect(vector(v216 + 1, v215 - 10), vector(v217 - 1, v215 + 13), color(29, 22, 41, 250 * (v207 / 255)), 6, true);
                render.line(vector(v216, v215 - 5), vector(v216, v215 + 9), v221);
                render.line(vector(v217 - 1, v215 - 5), vector(v217 - 1, v215 + 9), v221);
                render.circle_outline(vector(v216 + v219, v215 - 11 + v219), v221, v219, 180, 0.25, v222);
                render.circle_outline(vector(v217 - v219, v215 - 11 + v219), v221, v219, 270, 0.25, v222);
                render.circle_outline(vector(v217 - v219, v215 + 14 - v219), v221, v219, 0, 0.25, v222);
                render.circle_outline(vector(v216 + v219, v215 + 14 - v219), v221, v219, 90, 0.25, v222);
                local v223 = 1;
                if v202 < v200 then
                    local v224 = v202 / v200;
                    v223 = 1 - (1 - v224) * (1 - v224 * 0.95);
                elseif v203 < v201 then
                    local v225 = v203 / v201;
                    v223 = v225 * v225;
                end;
                local v226 = l_x_0 * v223;
                local v227 = v195 - v226 / 2;
                local v228 = v195 + v226 / 2;
                local v229 = v215 - 12;
                local v230 = v215 + 16;
                render.push_clip_rect(vector(v227, v229), vector(v228, v230));
                render.text(3, vector(v195, v215 + 1), color(255, 255, 255, v207), "c", l_text_0);
                render.pop_clip_rect();
            end;
            return;
        end;
    end
}):struct("antiaim")({
    constants = {
        states = {
            [1] = "global", 
            [2] = "stand", 
            [3] = "move", 
            [4] = "slow", 
            [5] = "air", 
            [6] = "duck", 
            [7] = "duck move", 
            [8] = "duck jump"
        }, 
        yaw_options = {
            Spin = 4, 
            Random = 3, 
            Center = 2, 
            Gingerbomber = 5, 
            Offset = 1
        }, 
        body_yaw_options = {
            Experimental = 5, 
            Tick = 4, 
            Jitter = 2, 
            Off = 1, 
            Random = 3
        }, 
        manual_options = {
            Left = 1, 
            Forward = 3, 
            Right = 2
        }, 
        random_buffer = {}, 
        sin_cache = {}
    }, 
    state = {
        counter = 0, 
        round_ended = false, 
        last_rand = 0, 
        inverter_override_ticks = 0, 
        body_yaw_false_ticks = 0, 
        defensive_switch = false, 
        body_yaw_switch = false, 
        body_yaw_side = 0, 
        side = 0, 
        body_yaw_switch_delay = 0, 
        modifier_switch_delay = 0, 
        hold_delay = 0, 
        hold_time = 0, 
        air = false, 
        switch_delay = 0, 
        defensive_after = 0, 
        teleported = false, 
        defensive_state = false, 
        activation_delay = 0, 
        current_safe_yaw = 0, 
        yaw_hold_ticks = 0, 
        current_slider = 1, 
        ab = {
            bruted_last_time = 0, 
            should_swap = {}, 
            time = {}, 
            jitteralgo = {}, 
            fakelimit = {}, 
            delay = {}
        }
    }, 
    init = function(v231)
        for v232 = 0, 3600 do
            v231.constants.sin_cache[v232] = math.sin(v232 * 0.1);
        end;
        for v233 = 1, 100 do
            v231.constants.random_buffer[v233] = math.random(-60, 60);
        end;
        return v231;
    end, 
    run = function(v234, v235)
        v234:apply_anti_aim(v235, (v234:get_aa_settings()));
    end, 
    get_aa_settings = function(v236)
        return v236:parse_settings(v236.ui.menu.aa.states);
    end, 
    reset_antibruteforce = function(v237)
        v237.state.ab.bruted_last_time = 0;
        v237.state.ab.time = {};
        v237.state.ab.jitteralgo = {};
        v237.state.ab.delay = {};
        v237.state.ab.fakelimit = {};
        v237.state.ab.should_swap = {};
    end, 
    shot_detection = function(v238, v239)
        if tick_work == globals.tickcount then
            return;
        elseif not globals.is_connected then
            return;
        elseif not entity.get_local_player():is_alive() then
            return;
        elseif not entity.get(v239.userid, true) then
            return;
        elseif not v239.userid then
            return;
        elseif entity.get(v239.userid, true):is_alive() == false then
            return;
        elseif entity.get(v239.userid, true):is_dormant() then
            return;
        elseif not entity.get(v239.userid, true):is_enemy() then
            return;
        else
            if math.abs(v238.state.ab.bruted_last_time - globals.curtime) > 0.25 then
                local v240 = vector(v239.x, v239.y, v239.z);
                local v241 = entity.get(v239.userid, true):get_eye_position();
                local v242 = entity.get_local_player():get_eye_position();
                local _ = v238.helpers:bullet_impact(v242, v241, v240);
                local v244 = entity.get(v239.userid, true);
                if v238.helpers.distance < 70 then
                    v238.state.ab.bruted_last_time = globals.curtime;
                    v238.state.ab.time[v244] = globals.curtime + 5;
                    v238.state.ab.jitteralgo[v244] = math.random(-12, 14);
                    v238.state.ab.delay[v244] = math.random(-2, 4);
                    v238.state.ab.fakelimit[v244] = math.random(10, 60);
                    v238.state.ab.should_swap[v244] = true;
                    if v238.helpers:contains(v238.ui.menu.misc.extra_notification_options:get(), "Anti-Bruteforce") then
                        v238.helpers:add_notification("\a7583e0ff" .. ui.get_icon("head-side-cough") .. "\affffffff | Anti-Bruteforce updated by ['\a7583e0ff" .. v244:get_name() .. "\affffffff's] shot [\a7583e0ff" .. v238.state.ab.jitteralgo[v244] .. "\affffffff;\a7583e0ff" .. v238.state.ab.fakelimit[v244] .. "\affffffff\194\176;\a7583e0ff" .. v238.state.ab.delay[v244] .. "\afffffffft]");
                    end;
                end;
            end;
            return;
        end;
    end, 
    parse_settings = function(v245, v246)
        local v247 = v245.helpers:get_state();
        local v248 = v245.settings_cache or {};
        v245.settings_cache = v248;
        if type(v246) == "string" then
            return json.parse(v246)[v247];
        else
            for v249 in pairs(v248) do
                v248[v249] = nil;
            end;
            for v250, v251 in pairs(v246[v247]) do
                v248[v250] = v251:get();
            end;
            return v248;
        end;
    end, 
    apply_anti_aim = function(v252, v253, v254)
        local v255 = entity.get_local_player();
        if not v255:is_alive() or not globals.is_in_game then
            v252.state.defensive_after = 0;
            return;
        else
            v252.state.air = v253.in_jump;
            if v252:handle_special_modes(v254) then
                return;
            else
                v252:handle_side_switching(v253, v254);
                local v256, v257 = v252:calculate_offsets(v254);
                local v258, v259, v260 = v252:handle_head_protection(v254, v255, v256, v257);
                if not v260 then
                    v252:apply_basic_settings();
                    v252.ref.antiaim.leftfake:override(v259);
                    v252.ref.antiaim.rightfake:override(v259);
                end;
                local v261 = v252.constants.body_yaw_options[v254.body_yaw] or 1;
                if v261 == 1 then
                    v252.ref.antiaim.inverter:override(v252.state.side == 0);
                    v252.ref.antiaim.body_yaw:override(false);
                elseif v261 == 2 then
                    rage.antiaim:inverter(v252.state.side == 0);
                    v252.ref.antiaim.body_yaw:override(true);
                elseif v261 == 4 then
                    v252.ref.antiaim.inverter:override(v252.state.side == 0);
                    v252.ref.antiaim.body_yaw:override(v252.state.body_yaw_false_ticks % v254.body_yaw_ticks ~= 1);
                elseif v261 == 5 then
                    local v262 = v252.state.side == 0;
                    if v252.state.counter % math.random(6, 8) == 0 then
                        v262 = not v262;
                    end;
                    v252.ref.antiaim.inverter:override(v262);
                    v252.ref.antiaim.body_yaw:override(true);
                else
                    rage.antiaim:inverter(v253.command_number % math.random(3, 7) == 0);
                    v252.ref.antiaim.body_yaw:override(true);
                end;
                if v254.antibruteforce_enable and math.abs(v252.state.ab.bruted_last_time - globals.curtime) > 0.25 then
                    for v263, v264 in next, v252.state.ab.should_swap do
                        if v264 and v252.state.ab.time[v263] - globals.curtime >= 0 then
                            if v252.helpers:contains(v254.antibruteforce_modifiers, "Modifier") then
                                v258 = v258 + v252.state.ab.jitteralgo[v263];
                            end;
                            if v252.helpers:contains(v254.antibruteforce_modifiers, "Fake limit") then
                                v259 = v252.state.ab.fakelimit[v263];
                                break;
                            else
                                break;
                            end;
                        end;
                    end;
                end;
                v252.ref.antiaim.body_yaw_options:override({});
                v252.ref.antiaim.yaw_offset:override(v258);
                v252.ref.antiaim.leftfake:override(v259);
                v252.ref.antiaim.rightfake:override(v259);
                v252:handle_fluctuate_fakelag();
                v252:handle_freestanding();
                v252:handle_manual_aa();
                local v265 = v255:get_player_weapon();
                local v266 = "";
                if v265 ~= nil then
                    v266 = v265:get_classname();
                end;
                if v252.helpers:contains(v254.defensive_activation_options, "Weapon switch") and not v252.ref.rage.fd:get() and v252.ref.rage.dt:get() and v255.m_flNextAttack > globals.curtime then
                    v252.ref.rage.dtlag:override("always on");
                end;
                if v252.helpers:contains(v254.defensive_activation_options, "Weapon reload") and not v252.ref.rage.fd:get() and v252.ref.rage.dt:get() and v265:get_weapon_reload() ~= -1 then
                    v252.ref.rage.dtlag:override("always on");
                end;
                if v252.helpers:contains(v254.defensive_activation_options, "Always") and not v252.ref.rage.fd:get() and v252.ref.rage.dt:get() and (not v254.defensive_disable_option or not v252.ref.rage.quickpeek:get()) then
                    v252.ref.rage.dtlag:override("always on");
                end;
                return;
            end;
        end;
    end, 
    handle_side_switching = function(v267, _, v269)
        local v270 = 0;
        if globals.choked_commands ~= 0 then
            return;
        elseif v269.delay ~= true then
            v267.state.side = 1 - v267.state.side;
            return;
        elseif v269.delay_interaction_type == "Net_update" and globals.choked_commands ~= math.random(0, 1) then
            return;
        else
            v267.state.switch_delay = v267.state.switch_delay + 1;
            if v267.helpers:contains(v269.antibruteforce_modifiers, "Delay") and v269.antibruteforce_enable and math.abs(v267.state.ab.bruted_last_time - globals.curtime) > 0.25 then
                for v271, v272 in next, v267.state.ab.should_swap do
                    if v272 and v267.state.ab.time[v271] - globals.curtime >= 0 then
                        v270 = v267.state.ab.delay[v271];
                        break;
                    end;
                end;
                if v269.switch_delay <= 2 then
                    v270 = math.abs(v270);
                end;
            end;
            if v269.delay_method == "Random" then
                if v267.state.switch_delay >= math.random(v269.random_delay_value_1, v269.random_delay_value_2) + v270 then
                    v267.state.switch_delay = 0;
                    v267.state.side = 1 - v267.state.side;
                end;
            elseif v269.delay_method == "Custom" then
                if not v267.current_slider then
                    v267.current_slider = 1;
                end;
                local v273 = tonumber(v269["switch_delay_sliders" .. tostring(v267.current_slider)]) or 1;
                v273 = math.max(v273, 1);
                if v267.state.switch_delay >= v273 + v270 then
                    v267.state.switch_delay = 0;
                    v267.state.side = v267.state.side == 1 and 0 or 1;
                    v267.current_slider = v267.current_slider + 1;
                    if v267.current_slider > v269.delay_sliders then
                        v267.current_slider = 1;
                    end;
                end;
            elseif v267.state.switch_delay >= v269.switch_delay + v270 then
                v267.state.switch_delay = 0;
                v267.state.side = 1 - v267.state.side;
            end;
            return;
        end;
    end, 
    calculate_offsets = function(v274, v275)
        local v276 = 0;
        local v277 = 0;
        local v278 = v274.constants.yaw_options[v275.yaw_jitter] or 0;
        local l_yaw_jitter_add_0 = v275.yaw_jitter_add;
        if v275.yaw_jitter_mode == "Custom" and v278 ~= 5 then
            if globals.choked_commands == 0 then
                v274.state.modifier_switch_delay = v274.state.modifier_switch_delay + 1;
            end;
            if not v274.current_slider then
                v274.current_slider = 1;
            end;
            local v280 = tonumber(v275["yaw_jitter_slider" .. tostring(v274.current_slider)]) or 1;
            if math.max(v280, 1) <= v274.state.modifier_switch_delay then
                v274.current_slider = v274.current_slider + 1;
                if v274.current_slider > v275.yaw_sliders then
                    v274.current_slider = 1;
                end;
            end;
            l_yaw_jitter_add_0 = v275["yaw_jitter_slider" .. v274.current_slider];
        end;
        local v281 = utils.random_int(0, v275.randomization);
        v276 = v276 + (v274.state.side == 0 and v275.yaw_add + v281 or v275.yaw_add_r + v281);
        if v278 == 1 then
            v274.ref.antiaim.yaw_modifier:override("disabled");
            v274.ref.antiaim.yaw_modifieramount:override(0);
            local v282;
            if v274.state.side ~= 1 or not l_yaw_jitter_add_0 then
                v282 = 0;
            else
                v282 = l_yaw_jitter_add_0;
            end;
            v276 = v276 + v282;
        elseif v278 == 2 then
            v274.ref.antiaim.yaw_modifier:override("disabled");
            v274.ref.antiaim.yaw_modifieramount:override(0);
            v276 = v276 + (v274.state.side == 1 and l_yaw_jitter_add_0 / 2 or -l_yaw_jitter_add_0 / 2);
        elseif v278 == 3 then
            v274.ref.antiaim.yaw_modifier:override("disabled");
            v274.ref.antiaim.yaw_modifieramount:override(0);
            local v283 = math.random(0, l_yaw_jitter_add_0) - l_yaw_jitter_add_0 / 1.5;
            v276 = v276 + v283;
            v274.state.last_rand = v283;
        elseif v278 == 4 then
            v274.ref.antiaim.yaw_modifier:override("spin");
            v274.ref.antiaim.yaw_modifieramount:override(l_yaw_jitter_add_0);
        elseif v278 == 5 then
            local l_yaw_modifier_0 = v274.ref.antiaim.yaw_modifier;
            local l_l_yaw_modifier_0_0 = l_yaw_modifier_0;
            l_yaw_modifier_0 = l_yaw_modifier_0.override;
            local v286;
            if v274.state.counter % math.random(3, 4) == 0 then
                v286 = math.random(0, 6) == 0 and "5-way" or "random";
            else
                v286 = "3-way";
            end;
            l_yaw_modifier_0(l_l_yaw_modifier_0_0, v286);
            v274.ref.antiaim.yaw_modifieramount:override(utils.random_int(v275.yaw_jitter_own1, v275.yaw_jitter_own2));
        else
            v274.ref.antiaim.yaw_modifier:override("disabled");
            v274.ref.antiaim.yaw_modifieramount:override(0);
        end;
        if v275.fakelimit_options == "Default" then
            v277 = v274.state.side == 0 and v275.fakelimit_l or v275.fakelimit_r;
        elseif v275.fakelimit_options == "Min-Max" then
            v277 = math.min(60, v275.fakelimit_l2 + globals.tickcount * v275.fakelimit_speed ^ v274.ui.menu.aa.troll_aa_speed:get() % v275.fakelimit_r2);
        elseif v275.fakelimit_options == "Random" then
            v277 = math.random(v275.fakelimit_l2, v275.fakelimit_r2);
        end;
        if v274.defensive.defensive > 0 then
            v274.state.defensive_state = true;
        end;
        if v274.state.defensive_state and v274.defensive.defensive < 1 and entity.get_threat(true) ~= nil then
            local v287 = globals.tickcount % 7 + 11;
            v274.state.defensive_after = globals.tickcount + v287;
        end;
        if v274.state.defensive_after >= globals.tickcount and v275.cleanrecords then
            local v288 = math.random(-9, 12);
            if v275.cleanrecords_random_flick then
                v288 = globals.tickcount % math.random(15, 16) == 1 and math.random(60, 72) or math.random(-9, 12);
            end;
            v276 = v276 + v288;
            local v289 = entity.get_local_player():get_player_weapon();
            if v275.cleanrecords_usefakelag and v289.m_flNextPrimaryAttack <= globals.curtime then
                v274.ref.rage.dt_fakelag:override(math.random(1, 2));
            end;
            v274.state.defensive_state = false;
        end;
        if globals.choked_commands == 0 then
            v274.state.counter = v274.state.counter + 1;
            v274.state.body_yaw_false_ticks = v274.state.body_yaw_false_ticks + 1;
        end;
        return v276, v277;
    end, 
    apply_basic_settings = function(v290)
        v290.ref.antiaim.enable:override(true);
        v290.ref.antiaim.pitch:override("down");
        v290.ref.antiaim.yaw_target:override("At Target");
        v290.ref.antiaim.yaw:override("Backward");
        v290.ref.antiaim.avoid_backstab:override(v290.helpers:contains(v290.ui.menu.aa.options:get(), "Avoid Backstab"));
    end, 
    handle_head_protection = function(v291, v292, v293, v294, v295)
        if not v292.yaw_headbehindchest or globals.choked_commands >= 3 then
            return v294, v295, false;
        else
            if not v291.state.yaw_hold_ticks then
                v291.state.yaw_hold_ticks = 0;
                v291.state.current_safe_yaw = 0;
                v291.state.activation_delay = 6 + globals.tickcount % 3;
            end;
            local v296 = entity.get_threat(true);
            local v297 = v296 ~= nil;
            local v298 = false;
            if v296 then
                local v299 = v296:get_player_weapon();
                if v299 then
                    v298 = (v299.m_flNextPrimaryAttack or 0) <= globals.curtime + 0.2;
                end;
            end;
            local v300 = (v293.m_flNextAttack or 0) <= globals.curtime;
            local v301 = false;
            if v291.state.activation_delay <= 0 and (v297 or v298) and v300 then
                v301 = true;
                if v291.state.yaw_hold_ticks > 0 then
                    v294 = v291.state.current_safe_yaw;
                    v291.state.yaw_hold_ticks = v291.state.yaw_hold_ticks - 1;
                else
                    local v302 = v293.m_vecVelocity:length2d();
                    local v303 = globals.tickcount % 100 + 1;
                    local v304 = v291.constants.random_buffer[v303] % 11 - 4;
                    v294 = v302 > 5 and v304 or 3 + globals.tickcount % 3;
                    v291.state.current_safe_yaw = v294;
                    v291.state.yaw_hold_ticks = 1 + globals.tickcount % 2;
                    v295 = math.max(v302, 60);
                    v291.ref.antiaim.inverter:override(true);
                    v291.ref.antiaim.body_yaw:override(globals.tickcount % 2 == 0);
                    v291.ref.antiaim.yaw_modifier:override("off");
                    v291.ref.antiaim.yaw_modifieramount:override(0);
                    v291.state.activation_delay = 6 + math.random(1, 9);
                end;
            else
                v291.state.activation_delay = v291.state.activation_delay - 1;
            end;
            return v294, v295, v301;
        end;
    end, 
    handle_special_modes = function(v305, _)
        local v307 = entity.get_local_player();
        if not v307 then
            return;
        else
            if v305.helpers:contains(v305.ui.menu.aa.options:get(), "Warmup AA") then
                local v308 = entity.get_game_rules();
                if v308 and v308.m_bWarmupPeriod then
                    v305.ref.antiaim.pitch:override("Disabled");
                    local _ = 0;
                    local v310 = 0;
                    if v305.ui.menu.aa.troll_aa_options:get() == "Half Spin" then
                        v310 = math.sin(globals.tickcount * (v305.ui.menu.aa.troll_aa_speed:get() / 10)) * 135;
                    else
                        v310 = globals.tickcount * 2 ^ v305.ui.menu.aa.troll_aa_speed:get() % 360;
                    end;
                    v305.ref.antiaim.yaw_offset:override(v310);
                    v305.ref.antiaim.leftfake:override(0);
                    v305.ref.antiaim.rightfake:override(0);
                    v305.ref.antiaim.body_yaw:override(false);
                    v305.ref.antiaim.inverter:override(false);
                    v305.ref.antiaim.hidden:override(false);
                    v305.ref.antiaim.yaw_modifier:override("Offset");
                    v305.ref.antiaim.yaw_modifieramount:override(0);
                    return true;
                end;
            end;
            if v305.state.round_ended and not entity.get_threat(true) and v305.helpers:contains(v305.ui.menu.aa.options:get(), "Round end AA") then
                v305.ref.antiaim.pitch:override("Disabled");
                local _ = 0;
                local v312 = 0;
                if v305.ui.menu.aa.troll_aa_options:get() == "Half Spin" then
                    v312 = math.sin(globals.tickcount * (v305.ui.menu.aa.troll_aa_speed:get() / 10)) * 135;
                else
                    v312 = globals.tickcount * 2 ^ v305.ui.menu.aa.troll_aa_speed:get() % 360;
                end;
                v305.ref.antiaim.yaw_offset:override(v312);
                v305.ref.antiaim.leftfake:override(0);
                v305.ref.antiaim.rightfake:override(0);
                v305.ref.antiaim.inverter:override(false);
                v305.ref.antiaim.hidden:override(false);
                v305.ref.antiaim.body_yaw:override(false);
                v305.ref.antiaim.yaw_modifier:override("Offset");
                v305.ref.antiaim.yaw_modifieramount:override(0);
                return true;
            else
                if v305.helpers:contains(v305.ui.menu.aa.options:get(), "Hide Head") then
                    local v313 = v305.helpers:get_state();
                    local v314 = v307:get_player_weapon();
                    local v315 = v314 and v314:get_classname() or "";
                    local v316 = entity.get_threat();
                    local v317 = v307:get_origin() or {};
                    local v318 = false;
                    local v319 = false;
                    if v316 then
                        local v320 = v316:get_origin();
                        v318 = v320.z - v317.z < -60;
                        v319 = v320.x - v317.x < -1500;
                    end;
                    local v321 = v305.ui.menu.aa.hidehead_options:get();
                    local _ = v305.helpers.contains;
                    local v323;
                    if v305.helpers:contains(v321, "Standing") then
                        v323 = string.find(v313, "stand");
                        if v323 then
                            goto label0;
                        end;
                    end;
                    if (not v305.helpers:contains(v321, "Crouch") or v313 ~= "duck") and (not v305.helpers:contains(v321, "Air Crouch Knife") or v313 ~= "duck jump" or v315 ~= "CKnife") and (not v305.helpers:contains(v321, "Taser In Air") or not string.find(v313, "jump") or v315 ~= "CWeaponTaser") then
                        if not v305.helpers:contains(v321, "Height Advantage") or not v318 then
                            v323 = v305.helpers:contains(v321, "Distance") and v319;
                        else
                            v323 = v318;
                        end;
                    else
                        v323 = true;
                    end;
                    ::label0::;
                    if v323 then
                        v305.ref.antiaim.yaw_offset:override(5);
                        v305.ref.antiaim.yaw_modifier:override("Offset");
                        v305.ref.antiaim.yaw_modifieramount:override(0);
                        v305.ref.antiaim.leftfake:override(0);
                        v305.ref.antiaim.rightfake:override(0);
                        v305.ref.antiaim.inverter:override(false);
                        v305.ref.antiaim.hidden:override(false);
                        return true;
                    end;
                end;
                return false;
            end;
        end;
    end, 
    handle_freestanding = function(v324)
        local v325 = v324.helpers:get_state();
        if v324.ui.menu.aa.freestanding:get() and not v324.helpers:contains(v324.ui.menu.aa.freestanding_disablers:get(), v325) then
            v324.ref.antiaim.freestanding:override(true);
            if v324.helpers:contains(v324.ui.menu.aa.yawmodifier:get(), "Force Static") then
                v324.ref.antiaim.yaw_offset:override(5);
                v324.ref.antiaim.yaw_modifier:override("Offset");
                v324.ref.antiaim.yaw_modifieramount:override(0);
                v324.ref.antiaim.leftfake:override(0);
                v324.ref.antiaim.rightfake:override(0);
                v324.ref.antiaim.inverter:override(false);
                v324.ref.antiaim.hidden:override(false);
            end;
        else
            v324.ref.antiaim.freestanding:override(false);
        end;
    end, 
    handle_manual_aa = function(v326)
        local v327 = v326.ui.menu.aa.manual_aa:get();
        local v328 = v326.constants.manual_options[v327] or 0;
        if v328 == 1 then
            v326.ref.antiaim.yaw_offset:override(-90);
            v326.ref.antiaim.freestanding:override(false);
            v326.ref.antiaim.yaw_target:override("Local view");
            if v326.ui.menu.aa.static_manual:get() then
                v326.ref.antiaim.yaw_modifier:override("Offset");
                v326.ref.antiaim.yaw_modifieramount:override(0);
                v326.ref.antiaim.leftfake:override(0);
                v326.ref.antiaim.rightfake:override(0);
                v326.ref.antiaim.inverter:override(false);
                v326.ref.antiaim.hidden:override(false);
            end;
        elseif v328 == 2 then
            v326.ref.antiaim.yaw_offset:override(90);
            v326.ref.antiaim.freestanding:override(false);
            v326.ref.antiaim.yaw_target:override("Local view");
            if v326.ui.menu.aa.static_manual:get() then
                v326.ref.antiaim.yaw_modifier:override("Offset");
                v326.ref.antiaim.yaw_modifieramount:override(0);
                v326.ref.antiaim.leftfake:override(0);
                v326.ref.antiaim.rightfake:override(0);
                v326.ref.antiaim.inverter:override(false);
                v326.ref.antiaim.hidden:override(false);
            end;
        elseif v328 == 3 then
            v326.ref.antiaim.yaw_offset:override(180);
            v326.ref.antiaim.freestanding:override(false);
            v326.ref.antiaim.yaw_target:override("Local view");
            if v326.ui.menu.aa.static_manual:get() then
                v326.ref.antiaim.yaw_modifier:override("Offset");
                v326.ref.antiaim.yaw_modifieramount:override(0);
                v326.ref.antiaim.leftfake:override(0);
                v326.ref.antiaim.rightfake:override(0);
                v326.ref.antiaim.inverter:override(false);
                v326.ref.antiaim.hidden:override(false);
            end;
        end;
    end, 
    handle_fluctuate_fakelag = function(v329)
        if v329.helpers:contains(v329.ui.menu.aa.options:get(), "Fluctuate Fakelag") and not v329.ref.rage.fd:get() then
            local v330 = 5 + globals.tickcount % 11;
            v329.ref.rage.fakelag:override(globals.tickcount % v330 == 0 and 1 or 14);
        else
            v329.ref.rage.fakelag:override();
        end;
    end, 
    handle_airlag = function(v331, v332)
        if v331.ui.menu.aa.airlag:get() then
            if v331.state.counter % 7 == 0 then
                v332.force_defensive = true;
                rage.exploit:force_teleport();
            end;
            rage.exploit:force_charge();
        end;
    end
}):struct("defensive")({
    cmd = 0, 
    max_tickbase = 0, 
    defensive = 0, 
    on_createmove = function(v333, _)
        local l_m_nTickBase_0 = entity.get_local_player().m_nTickBase;
        if math.abs(l_m_nTickBase_0 - v333.max_tickbase) > 64 then
            v333.max_tickbase = 0;
        end;
        local v336 = 0;
        if v333.max_tickbase < l_m_nTickBase_0 then
            v333.max_tickbase = l_m_nTickBase_0;
        elseif l_m_nTickBase_0 < v333.max_tickbase then
            v336 = math.min(14, math.max(0, v333.max_tickbase - l_m_nTickBase_0 - 1));
        end;
        v333.defensive = v336;
    end
}):struct("mindmg")({
    windows = {
        mouse = {
            down = false, 
            down_duration = 0, 
            clicked = false, 
            pos = vector(), 
            pos_prev = vector(), 
            delta = vector(), 
            clicked_pos = vector()
        }, 
        damage_window = {
            alpha = 0, 
            dragging = false, 
            pos = vector(render.screen_size().x / 2 + 30, render.screen_size().y / 2 - 40), 
            size = vector(), 
            padding = vector(4, 4)
        }
    }, 
    update_mouse = function(v337)
        local l_frametime_0 = globals.frametime;
        local v339 = ui.get_mouse_position();
        local v340 = common.is_button_down(1);
        local l_mouse_0 = v337.windows.mouse;
        l_mouse_0.pos_prev = l_mouse_0.pos;
        l_mouse_0.pos = v339;
        l_mouse_0.delta = l_mouse_0.pos - l_mouse_0.pos_prev;
        l_mouse_0.down = v340;
        l_mouse_0.clicked = v340 and l_mouse_0.down_duration < 0;
        local v342;
        if v340 then
            if l_mouse_0.down_duration < 0 then
                v342 = 0;
                goto label1 --[[  true, true  ]];
            else
                v342 = l_mouse_0.down_duration + l_frametime_0;
                if v342 then
                    goto label1;
                end;
            end;
        end;
        v342 = -1;
        ::label1::;
        l_mouse_0.down_duration = v342;
        if l_mouse_0.clicked then
            l_mouse_0.clicked_pos = l_mouse_0.pos;
        end;
    end, 
    update_dragging = function(v343)
        local l_damage_window_0 = v343.windows.damage_window;
        local l_mouse_1 = v343.windows.mouse;
        if ui.get_alpha() > 0 then
            v343:update_mouse();
            local v346 = l_mouse_1.pos.x >= l_damage_window_0.pos.x and l_mouse_1.pos.x <= l_damage_window_0.pos.x + l_damage_window_0.size.x and l_mouse_1.pos.y >= l_damage_window_0.pos.y and l_mouse_1.pos.y <= l_damage_window_0.pos.y + l_damage_window_0.size.y;
            if l_mouse_1.clicked and v346 then
                l_damage_window_0.dragging = true;
                v343.drag_offset = l_mouse_1.pos - l_damage_window_0.pos;
            end;
            if l_mouse_1.down and l_damage_window_0.dragging then
                l_damage_window_0.pos = l_mouse_1.pos - v343.drag_offset;
                local v347 = render.screen_size();
                l_damage_window_0.pos.x = math.clamp(l_damage_window_0.pos.x, 0, v347.x - l_damage_window_0.size.x);
                l_damage_window_0.pos.y = math.clamp(l_damage_window_0.pos.y, 0, v347.y - l_damage_window_0.size.y);
            end;
            if not l_mouse_1.down then
                l_damage_window_0.dragging = false;
            end;
        end;
        if not l_damage_window_0.dragging then
            v343:save_damage_window_position();
        end;
    end, 
    render_damage_indicator = function(v348)
        local v349 = entity.get_local_player();
        if not v349 or not v349:is_alive() then
            return;
        elseif not v348.ui.menu.vis.dmgindicator:get() then
            return;
        else
            local l_font_0 = font;
            local v351 = l_font_0 == "Small" and 2 or l_font_0 == "Bold" and 4 or 1;
            local v352 = tostring(v348.ref.rage.dmg:get());
            local v353 = render.measure_text(v351, "s", v352) + v348.windows.damage_window.padding * 2 + vector(1, 0);
            v348.windows.damage_window.size = v353;
            if ui.get_alpha() > 0 then
                v348:update_dragging();
            end;
            local v354;
            if ui.get_alpha() > 0 then
                v354 = v348.windows.damage_window.dragging and 0.5 or 1;
            else
                v354 = 0;
            end;
            v348.windows.damage_window.alpha = utility_lerp(v348.windows.damage_window.alpha, v354, 0.05);
            local l_pos_0 = v348.windows.damage_window.pos;
            local v356 = l_pos_0 + v353 * 0.5 + vector(1, 0);
            local v357 = color(200, 200, 200, 228 * v348.windows.damage_window.alpha);
            render.rect_outline(l_pos_0, l_pos_0 + v353, v357, 1, 4);
            local v358 = v348.skeetinds:get(v348.ref.rage.dmg);
            if v348.ui.menu.vis.dmgindicator_show:get() and v358 ~= nil and v358.active or ui.get_alpha() > 0 then
                local v359 = color(200, 200, 200, 228);
                render.text(v351, v356, v359, "cs", v352);
            elseif not v348.ui.menu.vis.dmgindicator_show:get() or v358 ~= nil and v358.active then
                local v360 = color(200, 200, 200, 228);
                render.text(v351, v356, v360, "cs", v352);
            end;
            return;
        end;
    end, 
    save_damage_window_position = function(v361)
        local l_damage_window_1 = v361.windows.damage_window;
        local v363 = {
            x = l_damage_window_1.pos.x, 
            y = l_damage_window_1.pos.y
        };
        local v364 = json.stringify(v363);
        files.write("gingersense_pos.txt", v364);
    end, 
    load_damage_window_position = function(v365)
        local v366 = files.read("gingersense_pos.txt");
        if v366 then
            local v367 = json.parse(v366);
            if v367 and v367.x and v367.y then
                v365.windows.damage_window.pos = vector(v367.x, v367.y);
            end;
        end;
    end, 
    setup = function(v368)
        v368:load_damage_window_position();
        local v369 = files.read("gingersense_pos.txt");
        if v369 == nil then
            v368.configs = {};
            return;
        else
            v368.configs = json.parse(v369);
            v368:save_damage_window_position();
            return;
        end;
    end
}):struct("visuals")({
    has_knife = false, 
    avg_fps = 0, 
    variance = 0, 
    frametimes_index = 0, 
    alpha_smoother = l_smoothy_0.new(0), 
    frametimes = {}, 
    font2 = render.load_font("museo500", 24, "ad"), 
    font = render.load_font("C:\\Windows\\Fonts\\calibrib.ttf", vector(25, 23.5, 0), "a"), 
    render_indicator = function(v370, v371, v372, v373, v374)
        local v375 = v371.x / v371.x + 10;
        local v376 = v371.y / 2 + v374 * 35;
        local v377 = render.measure_text(v370.font, "c", v373);
        local v378 = v377.x + 10;
        local v379 = v377.y + 10;
        local v380 = vector(v375, v376);
        local _ = vector(v375 + v378, v376 * 1.01);
        local _ = vector(v375 + v378 * 0.9, v376);
        local _ = vector(v375, v376 + v379);
        local v384 = vector(v375 + v378, v376 + v379);
        local _ = vector(v375 + v378 * 0.6, v376);
        render.gradient(v380, v384, color(0, 0, 0, 0), color(0, 0, 0, 0), color(0, 0, 0, 30), color(0, 0, 0, 30));
        local v386 = v375 + 6 + v377.x;
        local v387 = v376 + (v379 - v377.y) / 1.9;
        render.text(v370.font, vector(v386, v387), v372, "r", v373);
    end, 
    scope_overlay = function(v388)
        if v388.ui.menu.vis.scope_overlay:get() then
            local v389 = v388.ui.menu.vis.scope_overlay_color:get_color();
            local v390 = entity.get_local_player();
            if not v390 or not v390:is_alive() then
                return;
            elseif not v390.m_bIsScoped then
                return;
            else
                local v391 = v388.alpha_smoother(0.05, v390.m_bIsScoped);
                if v391 == 0 then
                    return;
                else
                    local v392 = v388.ui.menu.vis.scope_overlay_gap:get();
                    if v388.ui.menu.vis.scope_overlay_rotate:get() then
                        v392 = math.max(v392, 20);
                    end;
                    local v393 = v388.ui.menu.vis.scope_overlay_line:get() * 5;
                    local l_v392_0 = v392;
                    local v395 = render.screen_size();
                    local v396 = v395 * 0.5;
                    local v397 = math.floor(v393 * v395.y / 1080);
                    local v398 = math.floor(l_v392_0 * v395.y / 1080);
                    local v399 = v389:clone();
                    local v400 = v389:clone();
                    v399.a = v399.a * v391;
                    v400.a = 0;
                    if v388.ui.menu.vis.scope_overlay_rotate:get() then
                        render.push_rotation(45);
                    end;
                    render.gradient(vector(v396.x, v396.y - v398 + 1), vector(v396.x + 1, v396.y - (v397 - v398)), v399, v399, v400, v400);
                    render.gradient(vector(v396.x, v396.y + v398), vector(v396.x + 1, v396.y + (v397 - v398)), v399, v399, v400, v400);
                    render.gradient(vector(v396.x - v398 + 1, v396.y), vector(v396.x - (v397 - v398), v396.y + 1), v399, v400, v399, v400);
                    render.gradient(vector(v396.x + v398, v396.y), vector(v396.x + (v397 - v398), v396.y + 1), v399, v400, v399, v400);
                    if v388.ui.menu.vis.scope_overlay_rotate:get() then
                        render.pop_rotation();
                    end;
                end;
            end;
        end;
    end, 
    aspectratio_viewmodel = function(v401)
        cvar.sv_competitive_minspec:int(0);
        cvar.viewmodel_fov:float(v401.ui.menu.vis.viewmodel_fov:get() * 0.1);
        cvar.viewmodel_offset_x:float(v401.ui.menu.vis.viewmodel_x:get() * 0.1);
        cvar.viewmodel_offset_y:float(v401.ui.menu.vis.viewmodel_y:get() * 0.1);
        cvar.viewmodel_offset_z:float(v401.ui.menu.vis.viewmodel_z:get() * 0.1);
        cvar.r_aspectratio:float(v401.ui.menu.vis.aspectratio:get() * 0.01);
        if v401.ui.menu.misc.disable_cvars:get() then
            cvar.cl_disable_ragdolls:int(1, true);
            cvar.dsp_slow_cpu:int(1, true);
            cvar.mat_disable_bloom:int(1, true);
            cvar.r_drawparticles:int(1, true);
            cvar.func_break_max_pieces:int(0, true);
            cvar.mat_queue_mode:int(2, true);
            cvar.muzzleflash_light:int(0, true);
            cvar.mat_hdr_enabled:int(0, true);
            cvar.r_eyemove:int(0, true);
            cvar.r_eyegloss:int(0, true);
            cvar.r_shadows:float(0, true);
            cvar.cl_foot_contact_shadows:int(0);
        end;
        if v401.ui.menu.vis.viewmodel_knifehand:get() then
            local v402 = entity.get_local_player();
            if v402 == nil then
                return;
            else
                local v403 = v402:get_player_weapon();
                if v403 == nil then
                    return;
                else
                    local v404 = v403:get_weapon_info();
                    if v404 == nil then
                        return;
                    elseif v404.weapon_type == 0 then
                        if not v401.has_knife then
                            v401.original_hand_value = cvar.cl_righthand:int();
                            cvar.cl_righthand:int(1 - v401.original_hand_value);
                            v401.has_knife = true;
                        end;
                    elseif v401.has_knife then
                        if v401.original_hand_value ~= nil then
                            cvar.cl_righthand:int(v401.original_hand_value);
                        end;
                        v401.has_knife = false;
                        v401.original_hand_value = nil;
                    end;
                end;
            end;
        end;
    end, 
    net_graph = function(v405)
        local v406 = render.screen_size();
        if v405.ui.menu.vis.manual_arrows:get() then
            local v407 = v405.ui.menu.vis.manual_arrows:get_color();
            if v405.ui.menu.aa.manual_aa:get() == "Left" then
                render.text(v405.font2, vector(v406.x / 2 - 40, v406.y / 2 - 13), color(v407.r, v407.g, v407.b, v407.a), "r", "\226\174\156");
            elseif v405.ui.menu.aa.manual_aa:get() == "Right" then
                render.text(v405.font2, vector(v406.x / 2 + 40, v406.y / 2 - 13), color(v407.r, v407.g, v407.b, v407.a), "l", "\226\174\158");
            elseif v405.ui.menu.aa.manual_aa:get() == "Forward" then
                render.text(v405.font2, vector(v406.x / 2, v406.y / 2 - 47), color(v407.r, v407.g, v407.b, v407.a), "c", "⮝");
            end;
        end;
        if globals.is_in_game and v405.ui.menu.vis.netgraph_enable:get() then
            local v408 = 64;
            local v409 = 0.5;
            local l_deviation_0 = utils.net_channel():get_server_info().deviation;
            local l_frame_time_0 = utils.net_channel():get_server_info().frame_time;
            local l_absoluteframetime_0 = globals.absoluteframetime;
            if l_absoluteframetime_0 > 0 then
                v405.frametimes[v405.frametimes_index] = l_absoluteframetime_0;
                v405.frametimes_index = v405.frametimes_index + 1;
                if v408 <= v405.frametimes_index then
                    v405.frametimes_index = 0;
                end;
            end;
            local v413 = 0;
            local v414 = 0;
            local l_frametimes_index_0 = v405.frametimes_index;
            local v416 = nil;
            variance = 0;
            for _ = 0, v408 - 1 do
                l_frametimes_index_0 = l_frametimes_index_0 - 1;
                if l_frametimes_index_0 < 0 then
                    l_frametimes_index_0 = v408 - 1;
                end;
                l_absoluteframetime_0 = v405.frametimes[l_frametimes_index_0] or 0;
                if l_absoluteframetime_0 ~= 0 then
                    v413 = v413 + l_absoluteframetime_0;
                    v414 = v414 + 1;
                    if v416 then
                        variance = math.max(variance, math.abs(l_absoluteframetime_0 - v416));
                    end;
                    v416 = l_absoluteframetime_0;
                    if v409 <= v413 then
                        break;
                    end;
                else
                    break;
                end;
            end;
            if v414 == 0 then
                return 0;
            else
                v413 = v413 / v414;
                local v418 = math.floor(1 / v413) + 0.5;
                if math.abs(v418 - v405.avg_fps) > 5 then
                    v405.avg_fps = v418;
                else
                    v418 = v405.avg_fps;
                end;
                local l_v418_0 = v418;
                local v420 = math.floor(math.min(1000, utils.net_channel().latency[1] * 1000));
                local v421 = v405.ui.menu.vis.netgraph_enable:get_color();
                render.text(1, vector(v406.x / 2 * 1.4, v406.y / 2 * 1.83), v421, "l", string.format("fps:  %d", l_v418_0));
                render.text(1, vector(v406.x / 2 * 1.4 + 60, v406.y / 2 * 1.83), v421, "l", string.format("var:  %.1f", l_deviation_0));
                render.text(1, vector(v406.x / 2 * 1.4 + 120, v406.y / 2 * 1.83), v421, "l", string.format("ping:  %d ms", v420));
                render.text(1, vector(v406.x / 2 * 1.4, v406.y / 2 * 1.83 + 15), v421, "l", "loss:  " .. utils.net_channel().loss[1] .. "%");
                render.text(1, vector(v406.x / 2 * 1.4 + 60, v406.y / 2 * 1.83 + 15), v421, "l", "choke:  " .. math.floor(utils.net_channel().choke[1]) .. "%");
                render.text(1, vector(v406.x / 2 * 1.369, v406.y / 2 * 1.83) + 30, v421, "l", string.format("sv: %.2f +- %.2fms    var: %.3f ms", l_frame_time_0, l_deviation_0, l_deviation_0));
            end;
        end;
    end
}):struct("watermark")({
    windows = {
        watermark = {
            alpha = 0, 
            dragging = false, 
            snap_threshold = 30, 
            pos = vector(render.screen_size().x / 2, render.screen_size().y * 0.98), 
            size = vector(), 
            padding = vector(4, 4)
        }, 
        mouse = {
            down = false, 
            down_duration = 0, 
            clicked = false, 
            pos = vector(), 
            pos_prev = vector(), 
            delta = vector(), 
            clicked_pos = vector()
        }
    }, 
    update_mouse = function(v422)
        local l_frametime_1 = globals.frametime;
        local v424 = ui.get_mouse_position();
        local v425 = common.is_button_down(1);
        local l_mouse_2 = v422.windows.mouse;
        l_mouse_2.pos_prev = l_mouse_2.pos;
        l_mouse_2.pos = v424;
        l_mouse_2.delta = l_mouse_2.pos - l_mouse_2.pos_prev;
        l_mouse_2.down = v425;
        l_mouse_2.clicked = v425 and l_mouse_2.down_duration < 0;
        local v427;
        if v425 then
            if l_mouse_2.down_duration < 0 then
                v427 = 0;
                goto label2 --[[  true, true  ]];
            else
                v427 = l_mouse_2.down_duration + l_frametime_1;
                if v427 then
                    goto label2;
                end;
            end;
        end;
        v427 = -1;
        ::label2::;
        l_mouse_2.down_duration = v427;
        if l_mouse_2.clicked then
            l_mouse_2.clicked_pos = l_mouse_2.pos;
        end;
    end, 
    update_watermark_dragging = function(v428)
        local l_watermark_0 = v428.windows.watermark;
        local l_mouse_3 = v428.windows.mouse;
        local v431 = render.screen_size();
        if ui.get_alpha() > 0 then
            v428:update_mouse();
            local v432 = v428.ui.menu.global.watermark_text:get();
            l_watermark_0.size = render.measure_text(v428.ui.menu.global.watermark_font:get(), nil, v432) + l_watermark_0.padding * 2;
            local v433 = l_mouse_3.pos.x >= l_watermark_0.pos.x - l_watermark_0.size.x / 2 and l_mouse_3.pos.x <= l_watermark_0.pos.x + l_watermark_0.size.x / 2 and l_mouse_3.pos.y >= l_watermark_0.pos.y - l_watermark_0.size.y / 2 and l_mouse_3.pos.y <= l_watermark_0.pos.y + l_watermark_0.size.y / 2;
            if l_mouse_3.clicked and v433 then
                l_watermark_0.dragging = true;
                v428.drag_offset = l_mouse_3.pos - l_watermark_0.pos;
            end;
            if l_mouse_3.down and l_watermark_0.dragging then
                l_watermark_0.pos = l_mouse_3.pos - v428.drag_offset;
                local v434 = {
                    center = vector(v431.x / 2, v431.y * 0.98), 
                    left = vector(10 + l_watermark_0.size.x / 2, v431.y / 2), 
                    right = vector(v431.x - 10 - l_watermark_0.size.x / 2, v431.y / 2)
                };
                local v435 = nil;
                local l_snap_threshold_0 = l_watermark_0.snap_threshold;
                for _, v438 in pairs(v434) do
                    local v439 = (l_watermark_0.pos - v438):length();
                    if v439 < l_snap_threshold_0 then
                        l_snap_threshold_0 = v439;
                        v435 = v438;
                    end;
                end;
                if v435 then
                    l_watermark_0.pos = v435;
                else
                    l_watermark_0.pos.x = math.clamp(l_watermark_0.pos.x, l_watermark_0.size.x / 2, v431.x - l_watermark_0.size.x / 2);
                    l_watermark_0.pos.y = math.clamp(l_watermark_0.pos.y, l_watermark_0.size.y / 2, v431.y - l_watermark_0.size.y / 2);
                end;
            end;
            if not l_mouse_3.down then
                l_watermark_0.dragging = false;
                v428:save_watermark_position();
            end;
        end;
    end, 
    save_watermark_position = function(v440)
        local l_watermark_1 = v440.windows.watermark;
        local v442 = render.screen_size();
        local v443 = {
            center = vector(v442.x / 2, v442.y * 0.98), 
            left = vector(10 + l_watermark_1.size.x / 2, v442.y / 2), 
            right = vector(v442.x - 10 - l_watermark_1.size.x / 2, v442.y / 2)
        };
        local v444 = nil;
        local l_huge_0 = math.huge;
        for v446, v447 in pairs(v443) do
            local v448 = (l_watermark_1.pos - v447):length();
            if v448 < l_huge_0 then
                l_huge_0 = v448;
                v444 = v446;
            end;
        end;
        if l_huge_0 < l_watermark_1.snap_threshold then
            local v449 = {
                preset = v444
            };
            local v450 = json.stringify(v449);
            files.write("watermark_pos.txt", v450);
        else
            local v451 = {
                x = l_watermark_1.pos.x, 
                y = l_watermark_1.pos.y
            };
            local v452 = json.stringify(v451);
            files.write("watermark_pos.txt", v452);
        end;
    end, 
    get_watermark_size = function(v453)
        local v454 = v453.ui.menu.global.watermark_text:get();
        local v455 = v453.ui.menu.global.watermark_font:get();
        return render.measure_text(v455, nil, v454) + v453.windows.watermark.padding * 2;
    end, 
    load_watermark_position = function(v456)
        local v457 = files.read("watermark_pos.txt");
        if v457 then
            local v458 = json.parse(v457);
            if v458 then
                local v459 = render.screen_size();
                local l_watermark_2 = v456.windows.watermark;
                l_watermark_2.size = v456:get_watermark_size();
                if v458.preset then
                    if v458.preset == "center" then
                        l_watermark_2.pos = vector(v459.x / 2, v459.y * 0.98);
                    elseif v458.preset == "left" then
                        l_watermark_2.pos = vector(10 + l_watermark_2.size.x / 2, v459.y / 2);
                    elseif v458.preset == "right" then
                        l_watermark_2.pos = vector(v459.x - 10 - l_watermark_2.size.x / 2, v459.y / 2);
                    end;
                elseif v458.x and v458.y then
                    l_watermark_2.pos = vector(v458.x, v458.y);
                end;
            end;
        end;
    end, 
    render_watermark = function(v461)
        if not v461.ui.menu.global.watermark:get() then
            return;
        else
            if ui.get_alpha() > 0 then
                v461:update_watermark_dragging();
            end;
            local l_watermark_3 = v461.windows.watermark;
            local v463 = render.screen_size();
            local v464;
            if ui.get_alpha() > 0 then
                v464 = l_watermark_3.dragging and 0.5 or 1;
            else
                v464 = 1;
            end;
            l_watermark_3.alpha = utility_lerp(l_watermark_3.alpha, v464, 0.05);
            local v465 = v461.ui.menu.global.watermark_text:get();
            l_watermark_3.size = render.measure_text(v461.ui.menu.global.watermark_font:get(), nil, v465) + l_watermark_3.padding * 2;
            local v466 = "c";
            local v467 = {
                center = vector(v463.x / 2, v463.y * 0.98), 
                left = vector(10 + l_watermark_3.size.x / 2, v463.y / 2), 
                right = vector(v463.x - 10 - l_watermark_3.size.x / 2, v463.y / 2)
            };
            local v468 = nil;
            local l_snap_threshold_1 = l_watermark_3.snap_threshold;
            for v470, v471 in pairs(v467) do
                local v472 = (l_watermark_3.pos - v471):length();
                if v472 < l_snap_threshold_1 then
                    l_snap_threshold_1 = v472;
                    v468 = v470;
                end;
            end;
            local v473 = v461.ui.menu.global.watermark_color:get_color();
            local l_r_1 = v473.r;
            local l_g_1 = v473.g;
            local l_b_1 = v473.b;
            local l_a_1 = v473.a;
            if v461.ui.menu.global.watermark_style:get() == "Custom" then
                if v461.ui.menu.global.watermark_gradient:get() == 2 then
                    render.text(v461.ui.menu.global.watermark_font:get(), l_watermark_3.pos, color(255, 255, 255, 255 * l_watermark_3.alpha), v466, v461.helpers:gradienttext(globals.curtime, v465, l_r_1, l_g_1, l_b_1, l_a_1, 255, 255, 255, 255, v461.ui.menu.global.watermark_speed:get()));
                else
                    render.text(v461.ui.menu.global.watermark_font:get(), l_watermark_3.pos, color(l_r_1, l_g_1, l_b_1, l_a_1 * l_watermark_3.alpha), v466, v465);
                end;
            elseif v461.ui.menu.global.watermark_style:get() == "Gingersense" then
                render.text(1, l_watermark_3.pos, color(222, 107, 62, 205 * l_watermark_3.alpha), v466, "G I N G E R " .. v461.helpers:gradienttext(globals.curtime, "S E N S E", l_r_1, l_g_1, l_b_1, l_a_1, 112, 112, 112, 205, 1) .. " \ac44545ff[LIVE]");
            else
                render.text(3, l_watermark_3.pos, color(l_r_1, l_g_1, l_b_1, l_a_1 * l_watermark_3.alpha), v466, "GINGER" .. v461.helpers:gradienttext(globals.curtime, "SENSE", 205, 205, 205, 205, 112, 112, 112, 205, 1) .. " \ac44545ff[LIVE]");
            end;
            if l_watermark_3.dragging or ui.get_alpha() > 0 then
                render.rect_outline(l_watermark_3.pos - vector(l_watermark_3.size.x / 2, l_watermark_3.size.y / 2), l_watermark_3.pos + vector(l_watermark_3.size.x / 2, l_watermark_3.size.y / 2), color(200, 200, 200, 100 * l_watermark_3.alpha), 1, 4);
                if l_watermark_3.dragging then
                    for _, v479 in pairs(v467) do
                        local v480 = (l_watermark_3.pos - v479):length() < l_watermark_3.snap_threshold and color(100, 255, 100, 150) or color(200, 200, 200, 50);
                        render.rect_outline(v479 - vector(l_watermark_3.size.x / 2, l_watermark_3.size.y / 2), v479 + vector(l_watermark_3.size.x / 2, l_watermark_3.size.y / 2), v480, 1, 4);
                    end;
                end;
            end;
            return;
        end;
    end, 
    setup = function(v481)
        v481.windows.watermark.size = v481:get_watermark_size();
        v481:load_watermark_position();
    end
}):struct("hitmarker")({
    duration = 0, 
    draw = function(v482)
        if not globals.is_in_game or v482.duration <= 0 or v482.ui.menu.vis.hit_marker:get() == false then
            return;
        else
            local v483 = 1;
            if v482.duration < 0.25 then
                v483 = v482.duration * 4;
            end;
            local v484 = v482.ui.menu.vis.hit_marker:get_color();
            local v485 = render.screen_size() * 0.5;
            local v486 = 10;
            local v487 = 5;
            render.line(vector(v485.x - v486, v485.y - v486), vector(v485.x - v487, v485.y - v487), color(v484.r, v484.g, v484.b, v484.a * v483));
            render.line(vector(v485.x + v486, v485.y - v486), vector(v485.x + v487, v485.y - v487), color(v484.r, v484.g, v484.b, v484.a * v483));
            render.line(vector(v485.x + v486, v485.y + v486), vector(v485.x + v487, v485.y + v487), color(v484.r, v484.g, v484.b, v484.a * v483));
            render.line(vector(v485.x - v486, v485.y + v486), vector(v485.x - v487, v485.y + v487), color(v484.r, v484.g, v484.b, v484.a * v483));
            v482.duration = math.max(v482.duration - globals.frametime, 0);
            return;
        end;
    end, 
    process_hurt_event = function(v488, v489)
        local v490 = entity.get_local_player();
        local v491 = entity.get(v489.userid, true);
        local v492 = entity.get(v489.attacker, true);
        if v491 == v490 or v492 ~= v490 then
            return;
        else
            v488.duration = 0.5;
            return;
        end;
    end
}):struct("misc")({
    ladder_status = false, 
    current_tick = 0, 
    freezetime_fakeduck = function(v493, v494)
        local l_m_bFreezePeriod_0 = entity.get_game_rules().m_bFreezePeriod;
        if entity.get_local_player() == nil then
            return;
        else
            if l_m_bFreezePeriod_0 and v493.ref.rage.fd:get() and v493.ui.menu.misc.freezetime_fakeduck:get() then
                if v493.ref.rage.dt:get() then
                    v493.ref.rage.dt:override(false);
                else
                    v493.ref.rage.dt:override();
                end;
                if v493.ref.rage.hs:get() then
                    v493.ref.rage.hs:override(false);
                else
                    v493.ref.rage.hs:override();
                end;
                if globals.choked_commands >= 7 then
                    v494.send_packet = false;
                    v494.in_duck = true;
                else
                    v494.send_packet = false;
                    v494.in_duck = false;
                end;
            else
                v493.ref.rage.hs:override();
                v493.ref.rage.dt:override();
            end;
            return;
        end;
    end, 
    trace_fall = function(_, v497, v498)
        local v499 = math.pi * 2;
        local v500 = v499 / 8;
        if entity.get_local_player() ~= nil then
            local v501 = entity.get_local_player():get_origin();
            for v502 = 0, v499, v500 do
                local v503 = math.sin(v502);
                local v504 = math.cos(v502);
                local v505 = v501.x + v504 * 10;
                local v506 = v501.y + v503 * 10;
                local v507 = vector(v505, v506, v501.z);
                local v508 = v507:clone();
                v508.z = v508.z - v498;
                if utils.trace_line(v507, v508, v497).fraction ~= 1 then
                    return true;
                end;
            end;
        end;
        return false;
    end, 
    no_fall_damage = function(v509, v510)
        local v511 = entity.get_local_player();
        if v509.ui.menu.misc.no_fall:get() then
            if v511 == nil then
                return;
            elseif v511.m_vecVelocity.z >= -500 then
                state = false;
                return;
            else
                if v509:trace_fall(v511, 15) then
                    state = false;
                elseif v509:trace_fall(v511, 75) then
                    state = true;
                end;
                v510.in_duck = state;
            end;
        end;
    end, 
    unlock_fakeduck_speed = function(v512, v513)
        if not v512.ui.menu.misc.unlock_fakeduck_speed:get() then
            return;
        elseif v512.ref.rage.fd:get() == false then
            return;
        else
            local v514 = entity.get_local_player();
            if v514 == nil then
                return;
            else
                local v515 = vector(v513.forwardmove, v513.sidemove);
                v515:normalize();
                if math.abs(v514.m_vecVelocity.y) > 10 then
                    local v516 = 150;
                    v513.forwardmove = v515.x * v516;
                    v513.sidemove = v515.y * v516;
                end;
                return;
            end;
        end;
    end, 
    animations = function(v517)
        -- upvalues: l_lambotruck_0 (ref)
        local v518 = entity.get_local_player();
        if v518 == nil then
            return;
        else
            v518.m_flPoseParameter[6] = v517.ui.menu.vis.animations_fall_amount:get() / 100;
            v518.m_flPoseParameter[0] = v517.ui.menu.vis.animations_slide_amount:get() / 40;
            if v517.ui.menu.vis.jitter_legs:get() then
                v518.m_flPoseParameter[0] = globals.tickcount % math.random(4, 16) >= 2 and v517.ui.menu.vis.jitter_legs_from:get() or v517.ui.menu.vis.jitter_legs_to:get() * 3 / (globals.tickcount % 8 >= 1 and 400 or 100);
                v517.ref.antiaim.legs:override(math.random(0, 7) == 0 and "walking" or "sliding");
            else
                v517.ref.antiaim.legs:override();
            end;
            l_lambotruck_0.animation.overlay(v518[0], 12).m_flWeight = v517.ui.menu.vis.animations_lean_amount:get() / 100;
            return;
        end;
    end, 
    fake_latency = function(v519, _)
        local v521 = entity.get_local_player();
        local l_sv_maxunlag_0 = cvar.sv_maxunlag;
        local l_ping_0 = v519.ref.rage.ping;
        if v519.ui.menu.misc.extended_ping_amount:get() > 100 then
            if v521 == nil then
                return;
            else
                l_ping_0:override((v519.ui.menu.misc.extended_ping_amount:get()));
                l_sv_maxunlag_0:float(0.4, true);
            end;
        else
            l_ping_0:override(nil);
            l_sv_maxunlag_0:float(0.2, true);
        end;
    end, 
    fast_ladder = function(v524, v525)
        local v526 = entity.get_local_player();
        if (v526.m_MoveType == 9 and common.is_button_down(87) or v524.misc.ladder_status) and v524.ui.menu.misc.fast_ladder:get() then
            v525.view_angles.y = math.floor(v525.view_angles.y + 0.5);
            v525.roll = 0;
            if v525.view_angles.x < 45 then
                v525.view_angles.x = 89;
                v525.in_moveright = 1;
                v525.in_moveleft = 0;
                v525.in_forward = 0;
                v525.in_back = 1;
                if v525.sidemove == 0 then
                    v525.view_angles.y = v525.view_angles.y + 90;
                elseif v525.sidemove < 0 then
                    v525.view_angles.y = v525.view_angles.y + 150;
                elseif v525.sidemove > 0 then
                    v525.view_angles.y = v525.view_angles.y + 30;
                end;
            end;
        elseif (v526.m_MoveType == 9 and common.is_button_down(83) or v524.misc.ladder_status) and v524.ui.menu.misc.fast_ladder:get() then
            v525.view_angles.y = math.floor(v525.view_angles.y + 0.5);
            v525.roll = 0;
            if v525.view_angles.x < 45 then
                v525.view_angles.x = 89;
                v525.in_moveright = 0;
                v525.in_moveleft = 1;
                v525.in_forward = 1;
                v525.in_back = 0;
                if v525.sidemove == 0 then
                    v525.view_angles.y = v525.view_angles.y + 90;
                elseif v525.sidemove < 0 then
                    v525.view_angles.y = v525.view_angles.y + 150;
                elseif v525.sidemove > 0 then
                    v525.view_angles.y = v525.view_angles.y + 30;
                end;
            end;
        end;
    end
}):struct("killsay")({
    words = {
        [1] = "FUCKING SON OF WHORE DONT KNOW MAP", 
        [2] = "RIGHT NOW RANDOMS CRYING TO KING GG", 
        [3] = "IM THE KING ONLY YOU CAN DO IS SUCK MY DICK LIKE YOUR MOTHER EZ MAPA", 
        [4] = "OWNED BY KREJZ", 
        [5] = "syn jebanej dziwki najebalem ci 1000x razy bocie tylko 2vs1 umiesz i sie wtedy cieszysz realscore 9:0", 
        [6] = "SYN KURWY 0WR SRAM CI NA MATKE NIE ZNASZ MAPY I WCHODZISZ NA POCIAG NA 2X2", 
        [7] = "DOGSHIT OWNED 10000000000000000000X", 
        [8] = "SUCK MY DICK LIKE YOUR MOTHER", 
        [9] = "No skill he dont know map XDD", 
        [10] = "BEGG ME FOR ATTENTION LIKE DOG", 
        [11] = "He dont know maps like bank,st_marc and overpass", 
        [12] = "He thinking he is better than me but losing always on 1x1", 
        [13] = "THATS ONLY YOU CAN DO FUCKING RETARD", 
        [14] = "IM YOUR BO$$", 
        [15] = "IM KING GO SUCK MY COCK", 
        [16] = "I DONT HAVE LVL 2 LIKE YOU BOT", 
        [17] = "CUZ YOU ARE FANN OF ME AND NEXIN", 
        [18] = "HOW CAN I LOSE VS AMORIM (WHO?)", 
        [19] = "1000-1 FOR ME GG", 
        [20] = "YOUR PERSON CANT BE REAL", 
        [21] = "ME VS ALL IDIOTS", 
        [22] = "TY MASZ KURWO 0WR", 
        [23] = "BTW 1000-0 FOR ME", 
        [24] = "IM JUST YOUR KING TO TYLE", 
        [25] = "1 \240\157\150\178\240\157\150\171\240\157\150\160\240\157\150\175 \240\157\150\181\240\157\150\178 \240\157\150\179\240\157\150\160\240\157\150\175\240\157\150\178\240\157\150\180 = 9:0", 
        [26] = "I  dont give you attention anymore son of whore and fann", 
        [27] = "FANN STOP JERKING TO MY PERSON", 
        [28] = "WAL SOBIE DALEJ DO MNIE", 
        [29] = "IM BETTER THAN YOU AND YOUR ALL FRIENDS SUCK MY DICK", 
        [30] = "I DONT GIVE YOU ATTENTION FUCKING MORON", 
        [31] = "You were jerking off to the fact that I won on nubbers w your config", 
        [32] = "EVERY MAP FOR KREJZ X NEXIN KINGS = THOSE WHO KNOWS", 
        [33] = "Benyaa 0wr son of whore typing shit everytime and he is biggest fan of krejz = THOSE WHO KNOWS", 
        [34] = "IM KING I OWNED YOU LIKE 100000000000000000000000X ON ALL GAMEMODES", 
        [35] = "TAPSU AND LAEN, = THOSE WHO KNOW", 
        [36] = "Do you know that you can get sued for this?", 
        [37] = "0WR OWNED BY KREJZ KING", 
        [38] = "SO FUCKING FUNNY DOGSHIT", 
        [39] = "Im better than kamel", 
        [40] = "Tapsu father have 0wr", 
        [41] = "REALITY AND TAPSU TWO DOGS 0WR = THOSE WHO KNOW", 
        [42] = "ME = 6LVL BOSS"
    }, 
    death_words = {
        [1] = "hhhhh free?", 
        [2] = "50\226\130\172 PC?", 
        [3] = "my grandma plays better", 
        [4] = "im afk bot", 
        [5] = "clueless player", 
        [6] = "random luck, congrats", 
        [7] = "im playing with monitor off", 
        [8] = "even vanino has better aim", 
        [9] = "0 iq play", 
        [10] = "u paid for that kill?", 
        [11] = "im trolling, u still bad", 
        [12] = "enjoy win vs bot", 
        [13] = "im lagging, noob", 
        [14] = "ur aim is like my 5yo cousin", 
        [15] = "i let u win, np", 
        [16] = "im playing with feet", 
        [17] = "ur so bad it\226\128\153s funny", 
        [18] = "enjoy silver rank", 
        [19] = "i was texting, u still almost lost", 
        [20] = "even my dog plays better", 
        [21] = "im not even trying", 
        [22] = "ur crosshair placement is tragic", 
        [23] = "free kill for bot", 
        [24] = "u got lucky, relax", 
        [25] = "enjoy ur 1 win of the day", 
        [26] = "i was alt-tabbed, chill", 
        [27] = "ur movement is like a drunk zombie", 
        [28] = "my cat stepped on keyboard, u still almost lost"
    }, 
    trashtalk = function(v527, v528)
        local v529 = entity.get_local_player();
        if v527.helpers:contains(v527.ui.menu.misc.trashtalk_states:get(), "Kill") then
            if v528.userid == v528.attacker then
                return;
            elseif v529 == entity.get(v528.attacker, true) then
                utils.execute_after(math.random(0, 0), function()
                    -- upvalues: v527 (ref)
                    utils.console_exec("say \"" .. v527.words[math.random(1, #v527.words)] .. "\"");
                end);
            end;
        end;
    end, 
    death_say = function(v530, v531)
        local v532 = entity.get_local_player();
        if v530.helpers:contains(v530.ui.menu.misc.trashtalk_states:get(), "Death") and entity.get(v531.userid, true) == v532 then
            utils.execute_after(math.random(0, 0), function()
                -- upvalues: v530 (ref)
                utils.console_exec("say \"" .. v530.words[math.random(1, #v530.death_words)] .. "\"");
            end);
        end;
    end
}):struct("hitlogs")({
    hitgroup_str = {
        [0] = "generic", 
        [1] = "head", 
        [2] = "chest", 
        [3] = "stomach", 
        [4] = "left arm", 
        [5] = "right arm", 
        [6] = "left leg", 
        [7] = "right leg", 
        [8] = "neck", 
        [9] = "generic", 
        [10] = "gear"
    }, 
    main = function(v533, v534)
        local _ = entity.get_local_player();
        local v536 = entity.get(v534.target);
        local l_damage_0 = v534.damage;
        local l_wanted_damage_0 = v534.wanted_damage;
        local v539 = v533.hitgroup_str[v534.wanted_hitgroup];
        local l_hitchance_0 = v534.hitchance;
        local l_state_0 = v534.state;
        local l_backtrack_0 = v534.backtrack;
        local v543 = v534.spread or 0;
        if not v536 then
            return;
        else
            local l_m_iHealth_0 = v536.m_iHealth;
            local v545 = v533.hitgroup_str[v534.hitgroup];
            local v546 = v533.ui.menu.misc.hitlog_color:get_color():to_hex();
            local v547 = "d65151ff";
            if v533.helpers:contains(v533.ui.menu.misc.hitlog_options:get(), "Shots") then
                if l_state_0 == nil then
                    local v548 = string.format("\a9994ffff" .. ui.get_icon("crosshairs") .. "\affffffff | Hit \a9994ffff%s\affffffff in the \a9994ffff%s\affffffff for \a9994ffff%d\affffffff(%.f) damage (hp: \a9994ffff%d\affffffff) (bt: \a9994ffff%s\affffffff)", v536:get_name(), v545, l_damage_0, l_wanted_damage_0, l_m_iHealth_0, l_backtrack_0);
                    if v533.helpers:contains(v533.ui.menu.misc.hitlogs:get(), "On screen") then
                        print_dev(("\affffffff\a" .. v546 .. v533.ui.menu.global.log_prefix:get() .. "\affffffff Hit \a" .. v546 .. "%s\affffffff's \a" .. v546 .. "%s\affffffff for \a" .. v546 .. "%d\affffffff(%.f) damage (hp: %d) (bt: \a" .. v546 .. "%s\affffffff) (spread: \a" .. v546 .. "%.2f\194\176\affffffff)"):format(v536:get_name(), v545, l_damage_0, l_wanted_damage_0, l_m_iHealth_0, l_backtrack_0, v543));
                    end;
                    if v533.helpers:contains(v533.ui.menu.misc.hitlogs:get(), "Console") then
                        print_raw(("\affffffff\a" .. v546 .. v533.ui.menu.global.log_prefix:get() .. "\affffffff Hit \a" .. v546 .. "%s\affffffff's \a" .. v546 .. "%s\affffffff for \a" .. v546 .. "%d\affffffff(%.f) damage (hp: %d) (bt: \a" .. v546 .. "%s\affffffff) (spread: \a" .. v546 .. "%.2f\194\176\affffffff)"):format(v536:get_name(), v545, l_damage_0, l_wanted_damage_0, l_m_iHealth_0, l_backtrack_0, v543));
                    end;
                    if v533.helpers:contains(v533.ui.menu.misc.hitlogs:get(), "Center screen") then
                        v533.helpers:add_notification(v548);
                    end;
                else
                    local v549 = string.format("\aff9494ff" .. ui.get_icon("circle-xmark") .. "\affffffff | Missed \aff9494ff%s\affffffff in the \aff9494ff%s\affffffff due to \aff9494ff%s\affffffff (hc: \aff9494ff%.f\affffffff) (damage: \aff9494ff%.f\affffffff) (bt: \aff9494ff%.f\affffffff)", v536:get_name(), v539, l_state_0, l_hitchance_0, l_wanted_damage_0, l_backtrack_0);
                    if v533.helpers:contains(v533.ui.menu.misc.hitlogs:get(), "On screen") then
                        print_dev(("\affffffff\a" .. v547 .. v533.ui.menu.global.log_prefix:get() .. "\affffffff Missed \a" .. v547 .. "%s\affffffff's \a" .. v547 .. "%s\affffffff due to \a" .. v547 .. "%s\affffffff (hc: \a" .. v547 .. "%.f\affffffff) (damage: \a" .. v547 .. "%.f\affffffff) (bt: \a" .. v547 .. "%.f\affffffff) (spread: \a" .. v547 .. "%.2f\194\176\affffffff)"):format(v536:get_name(), v539, l_state_0, l_hitchance_0, l_wanted_damage_0, l_backtrack_0, v543));
                    end;
                    if v533.helpers:contains(v533.ui.menu.misc.hitlogs:get(), "Console") then
                        print_raw(("\affffffff\a" .. v547 .. v533.ui.menu.global.log_prefix:get() .. "\affffffff Missed \a" .. v547 .. "%s\affffffff's \a" .. v547 .. "%s\affffffff due to \a" .. v547 .. "%s\affffffff (hc: \a" .. v547 .. "%.f\affffffff) (damage: \a" .. v547 .. "%.f\affffffff) (bt: \a" .. v547 .. "%.f\affffffff) (spread: \a" .. v547 .. "%.2f\194\176\affffffff)"):format(v536:get_name(), v539, l_state_0, l_hitchance_0, l_wanted_damage_0, l_backtrack_0, v543));
                    end;
                    if v533.helpers:contains(v533.ui.menu.misc.hitlogs:get(), "Center screen") then
                        v533.helpers:add_notification(v549);
                    end;
                end;
            end;
            return;
        end;
    end, 
    on_grenades = function(v550, v551)
        local v552 = entity.get(v551.userid, true);
        local v553 = entity.get_local_player();
        if v553 == nil then
            return;
        elseif not v552:is_enemy() then
            return;
        else
            local v554 = entity.get(v551.attacker, true);
            local v555 = v550.ui.menu.misc.hitlog_color:get_color():to_hex();
            if v550.helpers:contains(v550.ui.menu.misc.hitlog_options:get(), "Nades") and v554 == v553 then
                if v551.weapon == "hegrenade" then
                    if v550.helpers:contains(v550.ui.menu.misc.hitlogs:get(), "On screen") then
                        print_dev(("\affffffff\a" .. v555 .. v550.ui.menu.global.log_prefix:get() .. "\affffffff Naded \a" .. v555 .. "%s\affffffff (hp: \a" .. v555 .. "%d\affffffff)\a" .. v555 .. "\affffffff for damage\a" .. v555 .. " %s"):format(v552:get_name(), v551.health, v551.dmg_health));
                    end;
                    if v550.helpers:contains(v550.ui.menu.misc.hitlogs:get(), "Console") then
                        print_raw(("\affffffff\a" .. v555 .. v550.ui.menu.global.log_prefix:get() .. "\affffffff Naded \a" .. v555 .. "%s\affffffff (hp: \a" .. v555 .. "%d\affffffff)\a" .. v555 .. "\affffffff for damage\a" .. v555 .. " %s"):format(v552:get_name(), v551.health, v551.dmg_health));
                    end;
                elseif v551.weapon == "inferno" then
                    if v550.helpers:contains(v550.ui.menu.misc.hitlogs:get(), "On screen") then
                        print_dev(("\affffffff\a" .. v555 .. v550.ui.menu.global.log_prefix:get() .. "\affffffff Burned \a" .. v555 .. "%s\affffffff (hp: \a" .. v555 .. "%d\affffffff)\a" .. v555 .. "\affffffff for damage\a" .. v555 .. " %s"):format(v552:get_name(), v551.health, v551.dmg_health));
                    end;
                    if v550.helpers:contains(v550.ui.menu.misc.hitlogs:get(), "Console") then
                        print_raw(("\affffffff\a" .. v555 .. v550.ui.menu.global.log_prefix:get() .. "\affffffff Burned \a" .. v555 .. "%s\affffffff (hp: \a" .. v555 .. "%d\affffffff)\a" .. v555 .. "\affffffff for damage\a" .. v555 .. " %s"):format(v552:get_name(), v551.health, v551.dmg_health));
                    end;
                end;
            end;
            return;
        end;
    end, 
    on_item_purchase = function(v556, v557)
        local v558 = entity.get(v557.userid, true);
        if not v558:is_enemy() then
            return;
        else
            local v559 = v558:get_name();
            local l_weapon_0 = v557.weapon;
            local v561 = v556.ui.menu.misc.hitlog_color:get_color():to_hex();
            if v556.helpers:contains(v556.ui.menu.misc.hitlog_options:get(), "Purchases") then
                if l_weapon_0 == "weapon_unknown" then
                    l_weapon_0 = "weapon_revolver";
                end;
                if v556.helpers:contains(v556.ui.menu.misc.hitlogs:get(), "On screen") then
                    print_dev(string.format("\affffffff\a" .. v561 .. v556.ui.menu.global.log_prefix:get() .. "\affffffff \a" .. v561 .. "%s\a" .. "\affffffff bought \a" .. v561 .. "%s", v559, l_weapon_0));
                end;
                if v556.helpers:contains(v556.ui.menu.misc.hitlogs:get(), "Console") then
                    print_raw(string.format("\affffffff\a" .. v561 .. v556.ui.menu.global.log_prefix:get() .. "\affffffff \a" .. v561 .. "%s\a" .. "\affffffff bought \a" .. v561 .. "%s", v559, l_weapon_0));
                end;
            end;
            return;
        end;
    end
}):struct("cross_marker")({
    markers = {}, 
    draw_marker = function(_, v563, v564, v565, v566, v567)
        local v568 = render.world_to_screen(v563);
        if not v568 then
            return;
        else
            local v569 = v566 * 0.5;
            local v570 = v565 + v569;
            local v571 = vector(v568.x - v569, v568.y - v570);
            local v572 = vector(v568.x + v569, v568.y + v570);
            local v573 = vector(v568.x - v570, v568.y - v569);
            local v574 = vector(v568.x + v570, v568.y + v569);
            local v575 = v564.Vertical:clone();
            local v576 = v564.Horizontal:clone();
            v575.a = v575.a * v567;
            v576.a = v576.a * v567;
            render.rect(v571, v572, v575);
            render.rect(v573, v574, v576);
            return;
        end;
    end, 
    update_markers = function(v577)
        local l_realtime_1 = globals.realtime;
        for v579 = #v577.markers, 1, -1 do
            if v577.markers[v579].expire_time < l_realtime_1 then
                table.remove(v577.markers, v579);
            end;
        end;
    end, 
    render = function(v580)
        if not globals.is_in_game or not v580.ui.menu.vis.kibit_marker:get() then
            return;
        else
            local v581 = {
                thickness = 2, 
                size = 4, 
                colors = {
                    Vertical = color(0, 255, 0, 255), 
                    Horizontal = color(0, 255, 255, 255)
                }
            };
            v580:update_markers();
            for _, v583 in ipairs(v580.markers) do
                local v584 = v583.expire_time - globals.realtime;
                local v585 = v584 < 0.7 and v584 / 0.7 or 1;
                v580:draw_marker(v583.position, v581.colors, v581.size, v581.thickness, v585);
            end;
            return;
        end;
    end, 
    add_marker = function(v586, v587)
        table.insert(v586.markers, {
            position = v587.aim, 
            expire_time = globals.realtime + 3
        });
    end, 
    clear_markers = function(v588)
        v588.markers = {};
    end
}):struct("skeetinds")({
    lookup = {}, 
    update = function(v589)
        local v590 = ui.get_binds();
        for v591 in pairs(v589.lookup) do
            v589.lookup[v591] = nil;
        end;
        for v592 = 1, #v590 do
            local v593 = v590[v592];
            local v594 = v593.reference:id();
            v589.lookup[v594] = v593;
        end;
    end, 
    get = function(v595, v596)
        if v596 == nil then
            return nil;
        else
            return v595.lookup[v596:id()];
        end;
    end, 
    setup = function(v597)
        v597.font = render.load_font("C:\\Windows\\Fonts\\calibrib.ttf", vector(25, 23.5, 0), "a");
        v597.bomb_icon = render.load_image_from_file("materials\\panorama\\images\\icons\\ui\\bomb_c4.svg", vector(32, 32));
        v597.draw_queue = {};
    end, 
    clear_queue = function(v598)
        for v599 = 1, #v598.draw_queue do
            v598.draw_queue[v599] = nil;
        end;
    end, 
    add_indicator = function(v600, v601, v602, v603, v604)
        local v605 = render.measure_text(v600.font, nil, v602);
        local v606 = render.screen_size();
        v605.y = v605.y + 8;
        local v607 = next(v600.draw_queue) == nil and v606.y - (v606.y - 380) / 2 or v600.draw_queue[#v600.draw_queue].offset - 8 - v605.y;
        table.insert(v600.draw_queue, {
            text = v602, 
            color = v601, 
            offset = v607, 
            text_size = v605, 
            progress = v603, 
            icon = v604
        });
    end, 
    draw_shadow = function(_, v609, v610)
        local v611 = (v609 + v610) / 2;
        local v612 = color(0, 0, 0, 0);
        local v613 = color(0, 0, 0, 50);
        render.gradient(v609, vector(v611.x, v610.y), v612, v613, v612, v613);
        render.gradient(v610, vector(v611.x, v609.y), v612, v613, v612, v613);
    end, 
    draw_indicators = function(v614)
        for v615 = 1, #v614.draw_queue do
            local v616 = v614.draw_queue[v615];
            local v617 = vector(3, v616.offset);
            local v618 = v617 + vector(24, 4);
            v614:draw_shadow(v617, v617 + v616.text_size + vector(50, 0));
            if v616.icon then
                render.texture(v614.bomb_icon, v617 + vector(24, (v616.text_size.y - 29) / 2), vector(32, 29), v616.color);
                v618.x = v618.x + 37;
            end;
            render.text(v614.font, v618, v616.color, nil, v616.text);
            if v616.progress then
                local v619 = v618 + vector(v616.text_size.x + 15, v616.text_size.y / 2 - 5);
                render.circle_outline(v619, color(0, 0, 0, 255), 10, 0, 1, 5);
                render.circle_outline(v619, color(255, 255, 255, 200), 10, 0, v616.progress, 3);
            end;
        end;
    end, 
    update_indicators = function(v620, _)
        local v622 = entity.get_local_player();
        if not v622 or not v622:is_alive() then
            return;
        else
            local v623 = v620:get(v620.ref.rage.dmg);
            local v624 = v620:get(v620.ref.rage.hitchance);
            if v620.ref.rage.dt:get() and not v620.ref.rage.fd:get() then
                v620:add_indicator(rage.exploit:get() == 1 and color(255, 255, 255, 200) or color(255, 0, 50, 200), "DT");
            end;
            if v620.ref.rage.dormant_aimbot:get_override() or v620.ref.rage.dormant_aimbot:get() then
                v620:add_indicator(color(255, 255, 255, 200), "DA");
            end;
            if v620.ref.rage.fd:get() then
                v620:add_indicator(color(255, 255, 255, 200), "DUCK");
            end;
            if v620.ref.rage.safe_point:get() == "Force" then
                v620:add_indicator(color(255, 255, 255, 200), "SAFE");
            end;
            if v620.ref.rage.fb:get() == "Force" then
                v620:add_indicator(color(255, 255, 255, 200), "BAIM");
            end;
            if v623 ~= nil and v623.active then
                v620:add_indicator(color(255, 255, 255, 200), "DMG");
            end;
            if v624 ~= nil and v624.active then
                v620:add_indicator(color(255, 255, 255, 200), "H1TCHANCE");
            end;
            if v620.ref.rage.hs:get() and not v620.ref.rage.fd:get() and not v620.ref.rage.dt:get() then
                v620:add_indicator(color(255, 255, 255, 200), "OSAA");
            end;
            if v620.ref.antiaim.freestanding:get() or v620.ref.antiaim.freestanding:get_override() then
                v620:add_indicator(color(255, 255, 255, 200), "FS");
            end;
            if v620.ref.rage.ping:get() > 0 or v620.ref.rage.ping:get_override() then
                local v625 = utils.net_channel();
                if v625 then
                    local v626 = math.clamp(v625.latency[0] + v625.latency[1], 0.001, 0.2);
                    local v627 = math.clamp(v620.ref.rage.ping:get() * 0.001 + v625.avg_latency[1], 0.001, 0.2);
                    local v628 = math.clamp(v626 / v627, 0, 1);
                    v620:add_indicator(v628 < 0.5 and color(250, 234, 232):lerp(color(213, 197, 84), v628 * 2) or color(213, 197, 84):lerp(color(143, 194, 21), (v628 - 0.5) * 2), "PING");
                end;
            end;
            local v629 = entity.get_game_rules();
            if v629 and v629.m_bBombPlanted then
                local v630 = entity.get_entities("CPlantedC4")[1];
                if v630 and v630.m_bBombTicking and not v630.m_bBombDefused then
                    local v631 = v630.m_flC4Blow - globals.curtime;
                    if v631 > 0 then
                        v620:add_indicator(color(255, 255, 255, 200), string.format("%s - %.1fs", v630.m_nBombSite == 1 and "B" or "A", v631), nil, true);
                    end;
                end;
            end;
            return;
        end;
    end, 
    on_paint = function(v632, v633)
        if not globals.is_in_game or not v632.ui.menu.vis.gingerindicators:get() then
            return;
        else
            v632:clear_queue();
            v632:update_indicators(v633);
            v632:draw_indicators();
            return;
        end;
    end
}):struct("lagcomp")({
    defensive_ticks = 0, 
    max_tickbase = 0, 
    sv_gravity = cvar.sv_gravity, 
    sv_jump_impulse = cvar.sv_jump_impulse, 
    sim_ticks = {}, 
    net_data = {}, 
    esp_data = {}, 
    backtrack_data = {}, 
    last_valid_positions = {}, 
    extrapolate = function(v634, v635, v636, v637)
        local l_tickinterval_0 = globals.tickinterval;
        local v639 = v634.sv_gravity:float() * l_tickinterval_0;
        local v640 = v634.sv_jump_impulse:float() * l_tickinterval_0;
        local l_v636_0 = v636;
        local l_v636_1 = v636;
        local l_m_vecVelocity_0 = v635.m_vecVelocity;
        local v644 = l_m_vecVelocity_0.z > 0 and -v639 or v640;
        for _ = 1, v637 do
            l_v636_1 = l_v636_0;
            l_v636_0 = vector(l_v636_0.x + l_m_vecVelocity_0.x * l_tickinterval_0, l_v636_0.y + l_m_vecVelocity_0.y * l_tickinterval_0, l_v636_0.z + (l_m_vecVelocity_0.z + v644) * l_tickinterval_0);
            if utils.trace_line(l_v636_1, l_v636_0).fraction <= 0.99 then
                return l_v636_1;
            end;
        end;
        return l_v636_0;
    end, 
    get_players = function(_, v647)
        local l_m_iObserverMode_0 = v647.m_iObserverMode;
        if l_m_iObserverMode_0 == 0 or l_m_iObserverMode_0 == 1 or l_m_iObserverMode_0 == 2 or l_m_iObserverMode_0 == 6 then
            return entity.get_players(true, true);
        else
            local v649 = {};
            if l_m_iObserverMode_0 == 4 or l_m_iObserverMode_0 == 5 then
                local l_m_iTeamNum_0 = v647.m_hObserverTarget.m_iTeamNum;
                for _, v652 in pairs(entity.get_player(false, true)) do
                    if v652 ~= v647 and v652.m_iTeamNum ~= l_m_iTeamNum_0 then
                        table.insert(v649, v652);
                    end;
                end;
            end;
            return v649;
        end;
    end, 
    update_tickbase = function(v653, _)
        local v655 = entity.get_local_player();
        if not v655 then
            return;
        else
            local l_m_nTickBase_1 = v655.m_nTickBase;
            if math.abs(l_m_nTickBase_1 - v653.max_tickbase) > 64 then
                v653.max_tickbase = 0;
            end;
            if v653.max_tickbase < l_m_nTickBase_1 then
                v653.max_tickbase = l_m_nTickBase_1;
                v653.defensive_ticks = 0;
            elseif l_m_nTickBase_1 < v653.max_tickbase then
                v653.defensive_ticks = math.min(14, math.max(0, v653.max_tickbase - l_m_nTickBase_1 - 1));
            end;
            return;
        end;
    end, 
    draw = function(v657)
        local v658 = color(64, 139, 237, 200);
        local v659 = color(255, 40, 0, 200);
        local v660 = entity.get_local_player();
        if not v660 or not v660:is_alive() then
            return;
        elseif #v657:get_players(v660) == 0 then
            return;
        else
            for v661, v662 in pairs(v657.net_data) do
                local v663 = entity.get(v661);
                if v663 and v663:is_alive() and v663:is_enemy() then
                    if v662.lagcomp or v662.tickbase then
                        local l_predicted_origin_0 = v662.predicted_origin;
                        if v662.tickbase and v657.last_valid_positions[v661] then
                            l_predicted_origin_0 = v657.last_valid_positions[v661];
                        end;
                        local v665 = l_predicted_origin_0 + v663.m_vecMins;
                        local v666 = l_predicted_origin_0 + v663.m_vecMaxs;
                        local v667 = {
                            vector(v665.x, v665.y, v665.z), 
                            vector(v665.x, v666.y, v665.z), 
                            vector(v666.x, v666.y, v665.z), 
                            vector(v666.x, v665.y, v665.z), 
                            vector(v665.x, v665.y, v666.z), 
                            vector(v665.x, v666.y, v666.z), 
                            vector(v666.x, v666.y, v666.z), 
                            vector(v666.x, v665.y, v666.z)
                        };
                        local v668 = {
                            [1] = {
                                [1] = 0, 
                                [2] = 1
                            }, 
                            [2] = {
                                [1] = 1, 
                                [2] = 2
                            }, 
                            [3] = {
                                [1] = 2, 
                                [2] = 3
                            }, 
                            [4] = {
                                [1] = 3, 
                                [2] = 0
                            }, 
                            [5] = {
                                [1] = 5, 
                                [2] = 6
                            }, 
                            [6] = {
                                [1] = 6, 
                                [2] = 7
                            }, 
                            [7] = {
                                [1] = 1, 
                                [2] = 4
                            }, 
                            [8] = {
                                [1] = 4, 
                                [2] = 8
                            }, 
                            [9] = {
                                [1] = 0, 
                                [2] = 4
                            }, 
                            [10] = {
                                [1] = 1, 
                                [2] = 5
                            }, 
                            [11] = {
                                [1] = 2, 
                                [2] = 6
                            }, 
                            [12] = {
                                [1] = 3, 
                                [2] = 7
                            }, 
                            [13] = {
                                [1] = 5, 
                                [2] = 8
                            }, 
                            [14] = {
                                [1] = 7, 
                                [2] = 8
                            }, 
                            [15] = {
                                [1] = 3, 
                                [2] = 4
                            }
                        };
                        for v669, v670 in ipairs(v668) do
                            if v669 == 1 then
                                local v671 = v663:get_origin();
                                local v672 = render.world_to_screen(v665);
                                local v673 = render.world_to_screen(v671);
                                if v672 and v673 then
                                    render.line(v672, v673, v658);
                                end;
                            end;
                            local v674 = v667[v670[1]];
                            local v675 = v667[v670[2]];
                            if v674 and v675 then
                                local v676 = render.world_to_screen(v674);
                                local v677 = render.world_to_screen(v675);
                                if v676 and v677 then
                                    render.line(v676, v677, v658);
                                end;
                            end;
                        end;
                    end;
                    local v678 = v663:get_bbox();
                    if v678 and v678.pos1 and v678.pos2 and v678.alpha then
                        local v679 = 0;
                        if v657.esp_data[v661] > 0 then
                            v657.esp_data[v661] = v657.esp_data[v661] - globals.frametime * 2;
                            v657.esp_data[v661] = v657.esp_data[v661] < 0 and 0 or v657.esp_data[v661];
                            v679 = v657.esp_data[v661];
                        end;
                        local v680 = v662.tickbase or v657.esp_data[v661] > 0;
                        local l_lagcomp_0 = v662.lagcomp;
                        if not v680 or v662.lagcomp then
                            v679 = v678.alpha;
                        end;
                        local v682 = {
                            [0] = "", 
                            [1] = "LAGCOMP BREAKER", 
                            [2] = ui.get_icon("triangle-exclamation") .. " DEFENSIVE"
                        };
                        if v678.alpha > 0 then
                            local v683 = v663:get_name() == "" and -8 or 0;
                            local v684 = v678.pos2.x - v678.pos1.x;
                            local v685 = vector(v678.pos1.x + v684 / 2, v678.pos1.y - 18 + v683);
                            local v686 = v659:clone();
                            v686.a = v686.a * v679;
                            local v687 = v682[v680 and 2 or l_lagcomp_0 and 1 or 0];
                            render.text(1, v685, v686, "c", v687);
                        end;
                    end;
                end;
            end;
            return;
        end;
    end, 
    net_update = function(v688)
        if not entity.get_local_player() then
            return;
        else
            local v689 = entity.get_players(true, true);
            for _, v691 in ipairs(v689) do
                local v692 = v691:get_index();
                local v693 = v688.sim_ticks[v692];
                if v691:is_dormant() or not v691:is_alive() then
                    v688.sim_ticks[v692] = nil;
                    v688.net_data[v692] = nil;
                    v688.esp_data[v692] = nil;
                    v688.backtrack_data[v692] = nil;
                    v688.last_valid_positions[v692] = nil;
                else
                    local l_m_vecOrigin_0 = v691.m_vecOrigin;
                    local v695 = to_ticks(v691.m_flSimulationTime);
                    if not v688.backtrack_data[v692] then
                        v688.backtrack_data[v692] = {};
                    end;
                    table.insert(v688.backtrack_data[v692], 1, {
                        tick = v695, 
                        origin = l_m_vecOrigin_0
                    });
                    if #v688.backtrack_data[v692] > 14 then
                        table.remove(v688.backtrack_data[v692]);
                    end;
                    if v688.defensive_ticks <= 0 then
                        v688.last_valid_positions[v692] = l_m_vecOrigin_0;
                    end;
                    if v693 then
                        local v696 = v695 - v693.tick;
                        if v696 < 0 or v696 > 0 and v696 <= 64 then
                            local v697 = (l_m_vecOrigin_0 - v693.origin):length2dsqr();
                            local v698 = v688.defensive_ticks > 0 and v696 < 0;
                            local l_l_m_vecOrigin_0_0 = l_m_vecOrigin_0;
                            if v698 and v688.last_valid_positions[v692] then
                                l_l_m_vecOrigin_0_0 = v688.last_valid_positions[v692];
                            elseif v696 > 0 then
                                l_l_m_vecOrigin_0_0 = v688:extrapolate(v691, l_m_vecOrigin_0, v696 - 1);
                            end;
                            if v698 then
                                v688.esp_data[v692] = 1;
                            end;
                            v688.net_data[v692] = {
                                tick = v696 - 1, 
                                origin = l_m_vecOrigin_0, 
                                predicted_origin = l_l_m_vecOrigin_0_0, 
                                tickbase = v698, 
                                lagcomp = v697 > 4096
                            };
                        end;
                    end;
                    if not v688.esp_data[v692] then
                        v688.esp_data[v692] = 0;
                    end;
                    v688.sim_ticks[v692] = {
                        tick = v695, 
                        origin = l_m_vecOrigin_0
                    };
                end;
            end;
            return;
        end;
    end
});
for _, v712 in ipairs({
    [1] = {
        [1] = "load", 
        [2] = function()
            -- upvalues: v700 (ref)
            v700.ui:execute();
            v700.config:initialize();
            v700.antiaim:init();
            v700.mindmg:setup();
            v700.skeetinds:setup();
            v700.watermark:setup();
            v700.helpers:add_notification("\ac96826ff" .. ui.get_icon("burger") .. " \affffffff| Welcome ['\ac96826ff" .. common.get_username() .. "\affffffff'] build \ac96826fflive");
            if v700.ui.menu.global.watermark_text:get() == "" then
                v700.ui.menu.global.watermark_text:set("gingersense");
            end;
            if v700.ui.menu.global.sidebar_text:get() == "" then
                v700.ui.menu.global.sidebar_text:set("gingersense");
            end;
            if v700.ui.menu.global.log_prefix:get() == "" then
                v700.ui.menu.global.log_prefix:set("gingersense");
            end;
        end
    }, 
    [2] = {
        [1] = "post_update_clientside_animation", 
        [2] = function()
            -- upvalues: v700 (ref)
            v700.misc:animations();
        end
    }, 
    [3] = {
        [1] = "item_purchase", 
        [2] = function(v701)
            -- upvalues: v700 (ref)
            v700.hitlogs:on_item_purchase(v701);
        end
    }, 
    [4] = {
        [1] = "aim_ack", 
        [2] = function(v702)
            -- upvalues: v700 (ref)
            v700.hitlogs:main(v702);
            v700.cross_marker:add_marker(v702);
        end
    }, 
    [5] = {
        [1] = "render", 
        [2] = function()
            -- upvalues: v700 (ref)
            v700.skeetinds:update();
            v700.visuals:scope_overlay();
            v700.visuals:aspectratio_viewmodel();
            v700.visuals:net_graph();
            if v700.ui.menu.vis.lagcomp_debug:get() then
                v700.lagcomp:draw();
            end;
            v700.watermark:render_watermark();
            v700.mindmg:render_damage_indicator();
            v700.helpers:render_notifications();
            v700.hitmarker:draw();
            v700.cross_marker:render();
            v700.skeetinds:on_paint();
            if ui.get_alpha() > 0 then
                v700.ui:sidebarname();
            end;
        end
    }, 
    [6] = {
        [1] = "player_death", 
        [2] = function(v703)
            -- upvalues: v700 (ref)
            v700.killsay:trashtalk(v703);
            v700.killsay:death_say(v703);
        end
    }, 
    [7] = {
        [1] = "player_hurt", 
        [2] = function(v704)
            -- upvalues: v700 (ref)
            v700.hitlogs:on_grenades(v704);
            v700.hitmarker:process_hurt_event(v704);
        end
    }, 
    [8] = {
        [1] = "level_init", 
        [2] = function()
            -- upvalues: v700 (ref)
            v700.antiaim.state.defensive_after = false;
            v700.antiaim.state.defensive_after = 0;
            v700.antiaim.state.round_ended = false;
            if v700.helpers:contains(v700.ui.menu.misc.extra_notification_options:get(), "Anti-Bruteforce") then
                v700.helpers:add_notification("\a7583e0ff" .. ui.get_icon("power-off") .. "\affffffff | Anti-Bruteforce resetted due to ['\a7583e0fflevel init\affffffff']");
            end;
            v700.antiaim:reset_antibruteforce();
        end
    }, 
    [9] = {
        [1] = "draw_model", 
        [2] = function(v705)
            -- upvalues: v700 (ref)
            local v706 = entity.get_local_player();
            if not v706 or not v706:is_alive() or not v700.ui.menu.vis.disable_sleeves:get() then
                return;
            else
                return not v705.name:find("sleeve");
            end;
        end
    }, 
    [10] = {
        [1] = "bullet_impact", 
        [2] = function(v707)
            -- upvalues: v700 (ref)
            v700.antiaim:shot_detection(v707);
        end
    }, 
    [11] = {
        [1] = "createmove", 
        [2] = function(v708)
            -- upvalues: v700 (ref)
            v700.ref.rage.dt:override();
            v700.ref.rage.hs:override();
            v700.ref.rage.dt_fakelag:override();
            v700.ref.rage.dtlag:override();
            v700.defensive:on_createmove(v708);
            v700.antiaim:handle_airlag(v708);
            v700.antiaim:run(v708);
            if v700.ui.menu.vis.lagcomp_debug:get() then
                v700.lagcomp:update_tickbase(v708);
            end;
            v700.misc:no_fall_damage(v708);
            v700.misc:freezetime_fakeduck(v708);
            v700.misc:fake_latency(v708);
            v700.misc:fast_ladder(v708);
        end
    }, 
    [12] = {
        [1] = "createmove_run", 
        [2] = function(v709)
            -- upvalues: v700 (ref)
            v700.misc:unlock_fakeduck_speed(v709);
            local v710 = entity.get_local_player();
            if v710:is_alive() then
                if v710.m_MoveType == 9 and common.is_button_down(87) then
                    v700.misc.ladder_status = true;
                else
                    v700.misc.ladder_status = false;
                end;
            else
                v700.misc.ladder_status = false;
            end;
        end
    }, 
    [13] = {
        [1] = "round_end", 
        [2] = function()
            -- upvalues: v700 (ref)
            v700.antiaim.state.round_ended = true;
            v700.antiaim.state.defensive_after = 0;
            if v700.helpers:contains(v700.ui.menu.misc.extra_notification_options:get(), "Anti-Bruteforce") then
                v700.helpers:add_notification("\a7583e0ff" .. ui.get_icon("power-off") .. "\affffffff | Anti-Bruteforce resetted due to ['\a7583e0ffround end\affffffff']");
            end;
            v700.antiaim:reset_antibruteforce();
        end
    }, 
    [14] = {
        [1] = "net_update_end", 
        [2] = function()
            -- upvalues: v700 (ref)
            if v700.ui.menu.vis.lagcomp_debug:get() then
                v700.lagcomp:net_update();
            end;
        end
    }, 
    [15] = {
        [1] = "round_start", 
        [2] = function()
            -- upvalues: v700 (ref)
            v700.antiaim.state.round_ended = false;
            v700.antiaim.state.defensive_after = 0;
            v700.antiaim:reset_antibruteforce();
        end
    }
}) do
    if v712[1] == "load" then
        v712[2]();
    else
        events[v712[1]]:set(v712[2]);
    end;
end;