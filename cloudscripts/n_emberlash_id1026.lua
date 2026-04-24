-- do not edit library sections 

local l_common_0 = common;
local l_db_0 = db;
local l_entity_0 = entity;
local l_render_0 = render;
local l_events_0 = events;
local l_math_0 = math;
l_math_0.lerp = function(v7, v8, v9)
    v9 = l_math_0.clamp(v9, 0, 1);
    return v7 + (v8 - v7) * v9;
end;


local v10 = (function()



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
end)();

-- v11 = ffi (built-in)
local v11 = ffi;

 
local v12 = (function()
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
end)();


local v13 = (function()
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
end)();


local v14 = (function()

local r0_0 = cvar.sv_maxunlag
local r1_0 = ffi.cast("uint32_t*", utils.opcode_scan("engine.dll", "03 05 ? ? ? ? 83 CF 10", 2))
local r2_0 = ffi.cast("uint32_t*", utils.opcode_scan("engine.dll", "2B 05 ? ? ? ? 03 05 ? ? ? ? 83 CF 10", 2))
local function r3_0(r0_34, r1_34)
  local r2_34 = {
    [#r0_34 + 1] = r1_34,
  }
  for r6_34, r7_34 in pairs(r0_34) do
    if r7_34 ~= nil then
      r2_34[#r0_34 + 1] = r7_34
    end
  end
  return r2_34
end
local r4_0 = nil
(function()
  local r0_29 = {}
  r4_0 = {
    register = function(r0_33)
      assert(type(r0_33) == "function", "callback has to be a function")
      local r1_33 = false
      for r5_33, r6_33 in pairs(r0_29) do
        if r6_33 == r0_33 then
          r1_33 = true
          break
        end
      end
      if r1_33 then
        error("the function callback is already registered", 3)
      end
      table.insert(r0_29, r0_33)
    end,
    unregister = function(r0_32)
      assert(type(r0_32) == "function", "callback has to be a function")
      for r4_32, r5_32 in pairs(r0_29) do
        if r5_32 == r0_32 then
          table.remove(r0_29, r4_32)
          return true
        end
      end
      return false
    end,
    fire_callback = function(...)
      local r0_30 = false
      for r4_30, r5_30 in ipairs(r0_29) do
        local r6_30, r7_30 = pcall(r5_30, ...)
        if r6_30 == true and r7_30 == true then
          r0_30 = true
          break
        end
      end
      return r0_30
    end,
    get_list = function()
      return r0_29
    end,
  }
end)()
local r5_0 = new_class():struct("lagrecord")({
  local_player_tickbase = 0,
  estimated_tickbase = 0,
  data = {},
  purge = function(r0_28, r1_28)
    if r1_28 == nil then
      r0_28.estimated_tickbase = 0
      r0_28.local_player_tickbase = 0
      r0_28.data = {}
      return 
    end
    r0_28.data[r1_28:get_index()] = {}
  end,
  track_time = function(r0_27, r1_27)
    r0_27.estimated_tickbase = globals.estimated_tickbase
    if r1_27.choked_commands == 0 then
      r0_27.local_player_tickbase = entity.get_local_player().m_nTickBase
    end
  end,
  get_server_time = function(r0_26, r1_26)
    local r2_26 = globals.client_tick + globals.clock_offset
    local r3_26 = r1_0
    if r3_26 ~= nil then
      r3_26 = r2_0
      if r3_26 ~= nil then
        r3_26 = r1_0[0] - r2_0[0]
        local r4_26 = math.floor(globals.tickinterval / 1) / 8
        if 0 < r3_26 and r3_26 < r4_26 then
          r2_26 = r2_26 + r3_26
        end
      end
    end
    
    if r1_26 ~= true then
      r3_26 = to_time(r2_26)
      if not r3_26 then
        r3_26 = r2_26
      end
    else
      r3_26 = r2_26
    end
    return r3_26
  end,
  get_player_time = function(r0_25, r1_25, r2_25)
    local r3_25 = assert
    local r4_25 = nil
    
    if r1_25 ~= nil then
      r4_25 = r1_25.get_simulation_time ~= nil
    else
      r4_25 = false
    end
    r3_25(r4_25, "invalid player")
    if r1_25 == entity.get_local_player() then
      r3_25 = r0_25.local_player_tickbase
      
      if r2_25 ~= true then
        r4_25 = to_time(r3_25)
        if not r4_25 then
          r4_25 = r3_25
        end
      else
        r4_25 = r3_25
      end
      return r4_25
    end
    r3_25 = r1_25:get_simulation_time().current
    
    if r2_25 == true then
      r4_25 = r0_25:to_ticks(r3_25)
      if not r4_25 then
        r4_25 = r3_25
      end
    else
      r4_25 = r3_25
    end
    return r4_25
  end,
  get_dead_time = function(r0_24, r1_24)
    local r4_24 = to_time(r0_24.estimated_tickbase) - utils.net_channel().latency[0] - r0_0:float()
    local r5_24 = nil
    
    if r1_24 == true then
      r5_24 = to_ticks(r4_24)
      if not r5_24 then
        r5_24 = r4_24
      end
    else
      r5_24 = r4_24
    end
    return r5_24
  end,
  verify_records = function(r0_23, r1_23, r2_23)
    if r1_23 == nil or r1_23.records == nil or r1_23.localdata == nil then
      return 
    end
    local r3_23 = r1_23.records
    local r4_23 = r1_23.localdata
    local r5_23 = r3_23[1]
    if r5_23 then
      r5_23 = r3_23[1].origin
    end
    local r6_23 = r4_23.allow_updates
    for r10_23, r11_23 in ipairs(r3_23) do
      local r12_23 = r10_23 ~= 1
      if r6_23 == false then
        r12_23 = true
      end
      if is_alive == false then
        rawset(r3_23, r10_23, nil)
      elseif r12_23 == true and r5_23 then
        if r11_23.simulation_time <= r2_23 then
          rawset(r3_23, r10_23, nil)
        elseif r5_23:distsqr(r11_23.origin) > 4096 then
          for r16_23 = 2, #r0_23, 1 do
            rawset(r3_23, r16_23, nil)
          end
          break
        end
      end
    end
  end,
  on_net_update = function(r0_22, r1_22, r2_22, r3_22)
    local r4_22 = assert
    local r5_22 = nil
    
    if r1_22 ~= nil then
      r5_22 = r1_22.get_simulation_time ~= nil
    else
      r5_22 = false
    end
    r4_22(r5_22, "invalid player")
    r4_22 = r1_22:get_index()
    r5_22 = r1_22:get_origin()
    local r6_22 = r1_22:is_alive()
    local r7_22 = r0_22.data
    local r8_22 = r0_22.data[r4_22]
    if not r8_22 then
      r8_22 = new_class():struct("records")({}):struct("localdata")({
        allow_updates = false,
        cycle = 0,
        last_animated_simulation = 0,
        updated_this_frame = false,
        no_entry = vector(),
      })
    end
    r7_22[r4_22] = r8_22
    r7_22 = r0_22.data[r4_22]
    r8_22 = r7_22.records
    local r9_22 = r7_22.localdata
    local r10_22 = r0_22:get_player_time(r1_22)
    r9_22.allow_updates = r4_0.fire_callback(r1_22)
    r9_22.updated_this_frame = false
    if r9_22.allow_updates ~= false and r6_22 ~= false and r1_22:is_dormant() ~= true then
      local r11_22 = r8_22[1]
      
      if r11_22 then
        r11_22 = math.max(0, to_ticks(r8_22[1].simulation_time - r10_22))
        if not r11_22 then
          r11_22 = 0
        end
      else
        r11_22 = 0
      end
      if 0 < r11_22 and r9_22.no_entry.x == 0 then
        r9_22.no_entry.y = r11_22
      elseif r11_22 <= 0 then
        r9_22.no_entry.y = 0
      end
      local r12_22 = r8_22[1]
      
      if r12_22 then
        r12_22 = math.max(0, r2_22 - r8_22[1].tick - 1)
        if not r12_22 then
          r12_22 = 0
        end
      else
        r12_22 = 0
      end
      r9_22.cycle = r12_22
      r9_22.no_entry.x = r11_22
      r9_22.last_animated_simulation = r10_22
      if not r8_22[1] or r10_22 > r8_22[1].simulation_time then
        r9_22.updated_this_frame = true
        r12_22 = rawset
        local r13_22 = r7_22
        local r14_22 = "records"
        local r15_22 = r3_0
        local r16_22 = r8_22
        local r17_22 = {
          tick = r2_22,
          shifting = to_ticks(r10_22) - r2_22 - 1,
        }
        local r18_22 = math.clamp
        local r19_22 = r8_22[1]
        
        if r19_22 then
          r19_22 = r2_22 - r8_22[1].tick - 1
          if not r19_22 then
            r19_22 = 0
          end
        else
          r19_22 = 0
        end
        r17_22.elapsed = r18_22(r19_22, 0, 72)
        r18_22 = math.clamp
        r19_22 = r8_22[1]
        
        if r19_22 then
          r19_22 = to_ticks(r10_22 - r8_22[1].simulation_time) - 1
          if not r19_22 then
            r19_22 = 0
          end
        else
          r19_22 = 0
        end
        r17_22.choked = r18_22(r19_22, 0, 72)
        r17_22.origin = r5_22
        r18_22 = r8_22[1]
        
        if r18_22 then
          r18_22 = r8_22[1].origin
          if not r18_22 then
            r18_22 = r5_22
          end
        else
          r18_22 = r5_22
        end
        r17_22.origin_old = r18_22
        r17_22.simulation_time = r10_22
        r18_22 = r8_22[1]
        
        if r18_22 then
          r18_22 = r8_22[1].simulation_time
          if not r18_22 then
            r18_22 = r10_22
          end
        else
          r18_22 = r10_22
        end
        r17_22.simulation_time_old = r18_22
        r17_22.angles = r1_22:get_angles()
        r17_22.eye_position = r1_22:get_eye_position()
        r17_22.volume = {
          r1_22.m_vecMins,
          r1_22.m_vecMaxs
        }
        r12_22(r13_22, r14_22, r15_22(r16_22, r17_22))
        events.entity_update:call({
          tick = r2_22,
          index = r4_22,
          entity = r1_22,
        })
      end
    end
    r0_22:verify_records(r7_22, r3_22)
  end,
}):struct("output")({
  get_player_idx = function(r0_21, ...)
    local r1_21 = {
      ...
    }
    if #r0_21 == 0 then
      local r2_21 = entity.get_local_player()
      if r2_21 == nil then
        return 
      end
      return r2_21:get_index()
    else
      local r2_21 = r1_21[1]
      local r3_21 = type(r2_21)
      if r2_21 == nil or r3_21 == "nil" then
        return 
      end
      if r3_21 == "userdata" and r2_21.get_index then
        return r2_21:get_index()
      end
      if r3_21 == "userdata" or r3_21 == "cdata" or r3_21 == "number" then
        local r4_21 = entity.get(r2_21)
        if r4_21 == nil then
          return 
        end
        return r4_21:get_index()
      else
        return nil
      end
    end
  end,
  get_player_data = function(r0_20, ...)
    local r1_20 = r0_20:get_player_idx(...)
    if r1_20 == nil then
      return 
    end
    local r2_20 = r0_20.lagrecord.data[r1_20]
    if r2_20 == nil or r2_20.localdata == nil or r2_20.records == nil then
      return 
    end
    return r2_20
  end,
  get_all = function(r0_19, ...)
    local r1_19 = r0_19:get_player_data(...)
    if r1_19 == nil then
      return 
    end
    return r1_19.records
  end,
  get_record = function(r0_18, ...)
    local r1_18 = r0_18:get_player_data(...)
    if r1_18 == nil then
      return 
    end
    local r2_18 = r1_18.records
    local r3_18 = ({
      ...
    })[2]
    if not r3_18 then
      r3_18 = 1
    end
    return r2_18[r3_18]
  end,
  get_snapshot = function(r0_17, ...)
    local r1_17 = r0_17:get_player_data(...)
    if r1_17 == nil then
      return 
    end
    local r2_17 = ({
      ...
    })[2]
    if not r2_17 then
      r2_17 = 1
    end
    local r3_17 = r1_17.records[r2_17]
    if r3_17 == nil then
      return 
    end
    return {
      id = r2_17,
      tick = r3_17.tick,
      updated_this_frame = r1_17.localdata.updated_this_frame,
      origin = {
        angles = r3_17.angles,
        volume = r3_17.volume,
        current = r3_17.origin,
        previous = r3_17.origin_old,
        change = r3_17.origin:distsqr(r3_17.origin_old),
      },
      simulation_time = {
        animated = r1_17.localdata.last_animated_simulation,
        current = r3_17.simulation_time,
        previous = r3_17.simulation_time_old,
        change = r3_17.simulation_time - r3_17.simulation_time_old,
      },
      command = {
        elapsed = r3_17.elapsed,
        choke = r3_17.choked,
        cycle = r1_17.localdata.cycle,
        shifting = r3_17.shifting,
        no_entry = r1_17.localdata.no_entry,
      },
    }, r3_17
  end,
  get_server_time = function(r0_16, ...)
    return r0_16.lagrecord:get_server_time(...)
  end,
})
events.level_init:set(function()
  r5_0.lagrecord:purge()
end)
events.createmove:set(function(r0_14)
  r5_0.lagrecord:track_time(r0_14)
end)
events.net_update_end:set(function()
  local r0_12 = r5_0.lagrecord
  local r1_12 = entity.get_local_player()
  local r2_12 = r0_12:get_server_time(true)
  local r3_12 = r0_12:get_dead_time(false)
  if r1_12 == nil or globals.is_in_game == false then
    r0_12:purge()
    return 
  else
    if r1_12:is_alive() == false then
      r0_12.estimated_tickbase = globals.client_tick + globals.clock_offset
    end
    entity.get_players(false, true, function(r0_13)
      r0_12:on_net_update(r0_13, r2_12, r3_12)
    end)
    return 
  end
end)
local r6_0 = {
  set_update_callback = function(...)
    return r4_0.register(...)
  end,
  unset_update_callback = function(...)
    return r4_0.unregister(...)
  end,
  get_player_data = function(...)
    return r5_0.output:get_player_data(...)
  end,
  get_all = function(...)
    return r5_0.output:get_all(...)
  end,
  get_record = function(...)
    return r5_0.output:get_record(...)
  end,
  get_snapshot = function(...)
    return r5_0.output:get_snapshot(...)
  end,
  get_server_time = function(...)
    return r5_0.output:get_server_time(...)
  end,
}
local function r7_0()
  return bit.lshift(utils.random_int(65535, math.huge), 64)
end
local r8_0 = nil
r8_0 = r7_0
events.render:set(function()
  r8_0 = r7_0()
end)
return setmetatable({}, {
  __metatable = false,
  __pow = function(r0_2, r1_2)
    local r2_2 = r8_0
    if r2_2 == r1_2 then
      r2_2 = r6_0
    else
      r2_2 = false
    end
    local r3_2 = r2_2
    if not r3_2 then
      r3_2 = error("security measurement failure", 2)
    end
    return r3_2
  end,
  __index = function(r0_1, r1_1)
    local r2_1 = nil
    if r1_1 == "SIGNED" then
      r2_1 = r8_0
    else
      r2_1 = false
    end
    local r3_1 = r2_1
    if not r3_1 then
      r3_1 = error("security measurement failure", 2)
    end
    return r3_1
  end,
})

end)();

v14 = v14 ^ v14.SIGNED;

local v15 = {};
local v16 = {};
local v17 = {};
local v18 = l_db_0.emberlash_lilith_thingy or {
    build = "Renewed"
};
local v19 = 3;

local v22 = {
    script = "Emberlash", 
    version = "v0.0.2", 
    build = v18.build, 
    level = v19, 
    username = l_common_0.get_username() == "lordmouse" and "developer" or l_common_0.get_username(), 
    tab = {
        main = v10.create("\v\f<house>", {
            [1] = {
                [1] = "select", 
                [2] = "\v\f<list-radio>\r  \a{Text Preview}\226\128\162  \v\f<hand-pointer> \nTab Section", 
                [3] = 1
            }, 
            [2] = {
                [1] = "user", 
                [2] = "\nUser Section", 
                [3] = 1
            }, 
            [3] = {
                [1] = "user_t", 
                [2] = "\nUser Section #2", 
                [3] = 1
            }, 
            [4] = {
                [1] = "visuals", 
                [2] = "\nVisuals", 
                [3] = 1
            }, 
            [5] = {
                [1] = "select_t", 
                [2] = "\nTab Section #2", 
                [3] = 1
            }, 
            [6] = {
                [1] = "widgets", 
                [2] = "\nWidgets", 
                [3] = 1
            }, 
            [7] = {
                [1] = "misc", 
                [2] = "\nMiscellaneous", 
                [3] = 1
            }, 
            [8] = {
                [1] = "stat", 
                [2] = "\v\f<chart-simple>\r  \a{Text Preview}\226\128\162  \v\f<diagram-project> \nStatistics", 
                [3] = 2
            }, 
            [9] = {
                [1] = "wip", 
                [2] = "\nWork In Progress", 
                [3] = 2
            }, 
            [10] = {
                [1] = "info", 
                [2] = "\nInformation", 
                [3] = 2
            }, 
            [11] = {
                [1] = "configuration", 
                [2] = "\nConfiguration", 
                [3] = 2
            }, 
            [12] = {
                [1] = "select_th", 
                [2] = "\v\f<brush>\r  \a{Text Preview}\226\128\162  \v\f<palette> \nTab Section #3", 
                [3] = 2
            }, 
            [13] = {
                [1] = "accent", 
                [2] = "\nAccent Color", 
                [3] = 2
            }, 
            [14] = {
                [1] = "widgets_t", 
                [2] = "\nWidgets #2", 
                [3] = 2
            }, 
            [15] = {
                [1] = "visualstwo", 
                [2] = "\nVisuals #2", 
                [3] = 2
            }, 
            [16] = {
                [1] = "visualsthree", 
                [2] = "\nVisuals #3", 
                [3] = 2
            }, 
            [17] = {
                [1] = "misctwo", 
                [2] = "\v\f<wave-triangle>\r  \a{Text Preview}\226\128\162  \v\f<user-vneck> \nMiscellaneous #2", 
                [3] = 2
            }, 
            [18] = {
                [1] = "miscthree", 
                [2] = "\nMiscellaneous #3", 
                [3] = 2
            }
        }), 
        features = v10.create("\v\f<certificate>", {
            [1] = {
                [1] = "select", 
                [2] = "\v\f<location-crosshairs>\r  \a{Text Preview}\226\128\162  \v\f<family> \nTab Section #2", 
                [3] = 1
            }, 
            [2] = {
                [1] = "aim", 
                [2] = "\nAimbot", 
                [3] = 1
            }, 
            [3] = {
                [1] = "settings", 
                [2] = "\nSettings", 
                [3] = 1
            }, 
            [4] = {
                [1] = "defensive_s", 
                [2] = "\nDefensive Settings", 
                [3] = 1
            }, 
            [5] = {
                [1] = "other", 
                [2] = "\nOther", 
                [3] = 1
            }, 
            [6] = {
                [1] = "preset", 
                [2] = "\v\f<group-arrows-rotate>\r  \a{Text Preview}\226\128\162  \v\f<arrows-rotate> \nPreset", 
                [3] = 2
            }, 
            [7] = {
                [1] = "presets", 
                [2] = "\nPresets", 
                [3] = 2
            }, 
            [8] = {
                [1] = "builder", 
                [2] = "\nBuilder", 
                [3] = 2
            }, 
            [9] = {
                [1] = "yaw", 
                [2] = "\nYaw", 
                [3] = 2
            }, 
            [10] = {
                [1] = "modifier", 
                [2] = "\nModifier", 
                [3] = 2
            }, 
            [11] = {
                [1] = "body_yaw", 
                [2] = "\nBody Yaw", 
                [3] = 2
            }, 
            [12] = {
                [1] = "defensive", 
                [2] = "\nDefensive", 
                [3] = 2
            }, 
            [13] = {
                [1] = "settings_t", 
                [2] = " \nSettings #2", 
                [3] = 2
            }
        })
    }, 
    lock = function(v20)
        return v20
    end
};
local v23 = {
    rage = {
        main = {
            enabled = v10.find("Aimbot", "Ragebot", "Main", "Enabled", {
                dormant = "Dormant Aimbot"
            }), 
            doubletap = v10.find("Aimbot", "Ragebot", "Main", "Double Tap", {
                options = "Lag Options", 
                limit = "Fake Lag Limit"
            }), 
            hideshots = v10.find("Aimbot", "Ragebot", "Main", "Hide Shots", {
                options = "Options"
            })
        }, 
        selection = {
            hitchance = v10.find("Aimbot", "Ragebot", "Selection", "Hit Chance"), 
            damage = v10.find("Aimbot", "Ragebot", "Selection", "Min. Damage")
        }, 
        safety = {
            force_safety = v10.find("Aimbot", "Ragebot", "Safety", "Safe Points"), 
            force_baim = v10.find("Aimbot", "Ragebot", "Safety", "Body Aim")
        }, 
        misc = {
            fakeduck = v10.find("Aimbot", "Anti Aim", "Misc", "Fake Duck"), 
            slowwalk = v10.find("Aimbot", "Anti Aim", "Misc", "Slow Walk")
        }
    }, 
    aa = {
        angles = {
            enabled = v10.find("Aimbot", "Anti Aim", "Angles", "Enabled"), 
            pitch = v10.find("Aimbot", "Anti Aim", "Angles", "Pitch"), 
            yaw = v10.find("Aimbot", "Anti Aim", "Angles", "Yaw", {
                base = "Base", 
                hidden = "Hidden", 
                offset = "Offset", 
                avoid_backstab = "Avoid Backstab"
            }), 
            yaw_modifier = v10.find("Aimbot", "Anti Aim", "Angles", "Yaw Modifier", {
                offset = "Offset"
            }), 
            body_yaw = v10.find("Aimbot", "Anti Aim", "Angles", "Body Yaw", {
                right_limit = "Right Limit", 
                options = "Options", 
                left_limit = "Left Limit", 
                inverter = "Inverter", 
                freestanding = "Freestanding"
            }), 
            freestanding = v10.find("Aimbot", "Anti Aim", "Angles", "Freestanding", {
                disable_yaw_mod = "Disable Yaw Modifiers", 
                body = "Body Freestanding"
            }), 
            extended_angles = v10.find("Aimbot", "Anti Aim", "Angles", "Extended Angles", {
                roll = "Extended Roll", 
                pitch = "Extended Pitch"
            })
        }, 
        fakelag = {
            enabled = v10.find("Aimbot", "Anti Aim", "Fake Lag", "Enabled"), 
            limit = v10.find("Aimbot", "Anti Aim", "Fake Lag", "Limit"), 
            variability = v10.find("Aimbot", "Anti Aim", "Fake Lag", "Variability")
        }
    }, 
    visuals = {
        override_zoom = v10.find("Visuals", "World", "Main", "Override Zoom", {
            overlay = "Scope Overlay"
        })
    }, 
    misc = {
        windows = v10.find("Miscellaneous", "Main", "Other", "Windows"), 
        log_events = v10.find("Miscellaneous", "Main", "Other", "Log Events"), 
        fake_latency = v10.find("Miscellaneous", "Main", "Other", "Fake Latency"), 
        air_strafe = v10.find("Miscellaneous", "Main", "Movement", "Air Strafe"), 
        strafe_assist = v10.find("Miscellaneous", "Main", "Movement", "Strafe Assist"), 
        leg = v10.find("Aimbot", "Anti Aim", "Misc", "Leg Movement")
    }
};
l_events_0.shutdown(function()
    -- upvalues: v10 (ref), v23 (ref)
    v10.traverse(v23, function(v24)
        v24:override();
        v24:disabled(false);
    end);
end);
local v25 = {};
v16.is_on_ground = false;
v16.ticks = -1;
v16.invert_state = false;
v16.last_tick = 0;
v16.def_invert_state = false;
v16.def_last_tick = 0;
v15.helpers = {
    y = 0, 
    x = 0, 
    key_alpha = 0, 
    alphadva = 0, 
    alpha = 0, 
    rgba_to_hex = function(v26, v27, v28, v29)
        return string.format("%.2x%.2x%.2x%.2x", v26, v27, v28, v29);
    end, 
    lerp = function(v30, v31, v32, v33)
        -- upvalues: v25 (ref), l_math_0 (ref)
        if v25[v30] == nil then
            v25[v30] = v31;
        end;
        local v34 = v25[v30] + (v31 - v25[v30]) * globals.absoluteframetime * (v32 or 8) * 1;
        v25[v30] = l_math_0.abs(v31 - v34) < (v33 or 0.005) and v31 or v34;
        return v25[v30];
    end, 
    get_state = function()
        -- upvalues: l_entity_0 (ref), v16 (ref), v17 (ref), v23 (ref)
        local v35 = l_entity_0.get_local_player();
        if not v35:is_alive() then
            return "Global";
        else
            local v36 = v35.m_vecVelocity:length2d();
            v16.ticks = v35.m_hGroundEntity ~= nil and v16.ticks + 1 or 0;
            local l_v16_0 = v16;
            local l_v16_1 = v16;
            local v39 = v16.ticks > 8;
            l_v16_1.ground_tick = v16.is_on_ground;
            l_v16_0.is_on_ground = v39;
            if v17.manual.work() == 1 then
                return "Manual Left";
            elseif v17.manual.work() == 2 then
                return "Manual Right";
            elseif not v16.is_on_ground or bit.band(v35.m_fFlags, 1) == 0 then
                return v35.m_flDuckAmount == 1 and "Aerobic+" or "Aerobic";
            elseif v35.m_flDuckAmount == 1 or v23.rage.misc.fakeduck:get() then
                return v36 > 1.5 and "Sneaking" or "Crouching";
            else
                if v36 > 1.5 then
                    l_v16_0 = v23.rage.misc.slowwalk:get() and "Walking" or "Running";
                else
                    l_v16_0 = "Standing";
                end;
                return l_v16_0;
            end;
        end;
    end, 
    get_freestand_direction = function(v40)
        -- upvalues: l_render_0 (ref), l_math_0 (ref)
        local v41 = {
            last_side = 0, 
            side = 1, 
            hit_side = 0, 
            last_hit = 0
        };
        if not v40 or not v40:is_alive() then
            return;
        else
            local l_curtime_0 = globals.curtime;
            if v41.hit_side ~= 0 and l_curtime_0 - v41.last_hit > 5 then
                v41.last_side = 0;
                v41.last_hit = 0;
                v41.hit_side = 0;
            end;
            local v43 = v40:get_eye_position();
            local v44 = l_render_0.camera_angles();
            local v45 = {
                left = 0, 
                right = 0
            };
            local v46 = 15;
            local _ = 256;
            for v48 = v44.y - 120, v44.y + 120, v46 do
                if v48 ~= v44.y then
                    local v49 = l_math_0.rad(v48);
                    local v50 = v43.x + 256 * l_math_0.cos(v49);
                    local v51 = v43.y + 256 * l_math_0.sin(v49);
                    local l_z_0 = v43.z;
                    local v53 = utils.trace_line(v43, vector(v50, v51, l_z_0), v40, nil, 1);
                    local v54 = v48 < v44.y and "left" or "right";
                    v45[v54] = v45[v54] + v53.fraction;
                end;
            end;
            v41.side = v45.left < v45.right and -1 or 1;
            if v41.side == v41.last_side then
                return;
            else
                v41.last_side = v41.side;
                if v41.hit_side ~= 0 then
                    v41.side = v41.hit_side;
                end;
                return v41.side;
            end;
        end;
    end
};
local function v58()
    return {
        tick_offset = 0, 
        side = 0, 
        last_tick = 0, 
        switch = function(v55, v56)
            local l_tickcount_0 = globals.tickcount;
            if l_tickcount_0 == v55.last_tick then
                v55.tick_offset = v55.tick_offset + 1;
                l_tickcount_0 = l_tickcount_0 + v55.tick_offset;
            else
                v55.tick_offset = 0;
            end;
            if v55.last_tick + v56 < l_tickcount_0 and globals.choked_commands == 0 then
                v55.side = v55.side == 0 and 1 or 0;
                v55.last_tick = l_tickcount_0;
            end;
            if l_tickcount_0 < v55.last_tick then
                v55.last_tick = l_tickcount_0;
            end;
            return v55.side;
        end
    };
end;
v10.colors.red = color(255, 0, 0);
v10.colors.orange = color(255, 162, 63);
v10.colors.yellow = color(255, 241, 25);
v22.select = {
    tab = v22.tab.main.select:list("\nSelect Tab", {
        [1] = "\v\f<user>\r     User", 
        [2] = "\v\f<paintbrush>\r    Visuals", 
        [3] = "\v\f<brackets-curly>\r     Miscellaneous"
    }), 
    tab_second = v22.tab.main.select_t:list("\nSelect Tab #2", {
        [1] = "\v\f<circle-info>\r    Information", 
        [2] = "\v\f<gear>\r    Configuration"
    }), 
    tab_third = v22.tab.main.select_th:list("\nSelect Tab #3", {
        [1] = "\v\f<paintbrush-pencil>\r    Theme", 
        [2] = "\v\f<chart-bar>\r     Elements"
    })
};
local function v59()
    -- upvalues: v22 (ref)
    if v22.select.tab:get() == 1 then
        v22.select.tab:update({
            [1] = "\a{Link Active}" .. ui.get_icon("user") .. "\aDEFAULT     User", 
            [2] = ui.get_icon("paintbrush") .. "    Visuals", 
            [3] = ui.get_icon("brackets-curly") .. "    Miscellaneous"
        });
    elseif v22.select.tab:get() == 2 then
        v22.select.tab:update({
            [1] = ui.get_icon("user") .. "     User", 
            [2] = "\a{Link Active}" .. ui.get_icon("paintbrush") .. "\aDEFAULT    Visuals", 
            [3] = ui.get_icon("brackets-curly") .. "    Miscellaneous"
        });
    elseif v22.select.tab:get() == 3 then
        v22.select.tab:update({
            [1] = ui.get_icon("user") .. "     User", 
            [2] = ui.get_icon("paintbrush") .. "    Visuals", 
            [3] = "\a{Link Active}" .. ui.get_icon("brackets-curly") .. "\aDEFAULT    Miscellaneous"
        });
    end;
end;
v22.select.tab:set_event("render", v59, function(_)
    return true;
end);
local function v61()
    -- upvalues: v22 (ref)
    if v22.select.tab_second:get() == 1 then
        v22.select.tab_second:update({
            [1] = "\a{Link Active}" .. ui.get_icon("circle-info") .. "\aDEFAULT    Information", 
            [2] = ui.get_icon("gear") .. "    Configuration"
        });
    elseif v22.select.tab_second:get() == 2 then
        v22.select.tab_second:update({
            [1] = ui.get_icon("circle-info") .. "    Information", 
            [2] = "\a{Link Active}" .. ui.get_icon("gear") .. "\aDEFAULT    Configuration"
        });
    end;
end;
v22.select.tab_second:set_event("render", v61, function(_)
    return true;
end);
local function v63()
    -- upvalues: v22 (ref)
    if v22.select.tab_third:get() == 1 then
        v22.select.tab_third:update({
            [1] = "\a{Link Active}" .. ui.get_icon("paintbrush-pencil") .. "\aDEFAULT    Theme", 
            [2] = ui.get_icon("chart-bar") .. "     Elements"
        });
    elseif v22.select.tab_third:get() == 2 then
        v22.select.tab_third:update({
            [1] = ui.get_icon("paintbrush-pencil") .. "    Theme", 
            [2] = "\a{Link Active}" .. ui.get_icon("chart-bar") .. "\aDEFAULT     Elements"
        });
    end;
end;
v22.select.tab_third:set_event("render", v63, function(_)
    return true;
end);
v59 = l_db_0.emberlash_stats_show or {
    loaded = 0, 
    played = 0, 
    killed = 0, 
    last_system_time = {
        hour = 0, 
        second = 0, 
        minute = 0
    }
};
(function()
    -- upvalues: l_common_0 (ref), v59 (ref)
    local v65 = l_common_0.get_system_time();
    local l_hours_0 = v65.hours;
    local l_minutes_0 = v65.minutes;
    local l_seconds_0 = v65.seconds;
    v59.last_system_time = {
        hour = l_hours_0, 
        minute = l_minutes_0, 
        second = l_seconds_0
    };
end)();
v59.loaded = v59.loaded + 1;
v22.user = {
    name = v22.tab.main.user:label("\v\f<id-badge>\r    " .. v22.username), 
    build = v22.tab.main.user:label("\v\f<code-merge>\r    " .. v22.version .. " \v" .. v22.build .. "\r"), 
    lilith_ad = v22.tab.main.stat:button("    Get a better experience using \vLilith\r dlc!    ", function()
        panorama.CSGOHud.SteamOverlayAPI.OpenExternalBrowserURL("https://neverlose.cc/market/item?id=ezPW2X");
    end, true), 
    statistics = v22.tab.main.stat:label("\f<ellipsis>", function(v69)
        -- upvalues: v59 (ref)
        return {
            killed = v69:label("\v\f<skull-crossbones>\r  Killed"), 
            killed_button = v69:button("\v" .. v59.killed, nil, true), 
            played = v69:label("\v\f<clock>\r  Played"), 
            played_button = v69:button("\v0 hours", nil, true), 
            loaded = v69:label("\v\f<hourglass-clock>\r  Loaded"), 
            loaded_button = v69:button("\v" .. v59.loaded .. " times", nil, true)
        };
    end)
};
v63 = function(v70)
    -- upvalues: l_math_0 (ref)
    local v71 = l_math_0.floor(v70 / 86400);
    local v72 = l_math_0.floor(v70 % 86400 / 3600);
    local _ = l_math_0.floor(v70 % 3600 / 60);
    local _ = v70 % 60;
    if v71 == 1 then
        return string.format("%d day", v71);
    elseif v71 > 1 then
        return string.format("%d days", v71);
    elseif v72 == 1 then
        return string.format("%d hour", v72);
    else
        return string.format("%d hours", v72);
    end;
end;
l_events_0.player_death:set(function(v75)
    -- upvalues: l_entity_0 (ref), v59 (ref)
    if l_entity_0.get_local_player() == l_entity_0.get(v75.attacker, true) then
        v59.killed = v59.killed + 1;
    end;
end);
l_events_0.render:set(function()
    -- upvalues: l_common_0 (ref), v59 (ref), v63 (ref), v22 (ref)
    local v76 = l_common_0.get_system_time();
    local l_hours_1 = v76.hours;
    local l_minutes_1 = v76.minutes;
    local l_seconds_1 = v76.seconds;
    local v80 = (l_hours_1 - v59.last_system_time.hour) * 3600 + (l_minutes_1 - v59.last_system_time.minute) * 60 + (l_seconds_1 - v59.last_system_time.second);
    if v80 < 0 then
        v80 = v80 + 86400;
    end;
    v59.played = v59.played + v80;
    v59.last_system_time = {
        hour = l_hours_1, 
        minute = l_minutes_1, 
        second = l_seconds_1
    };
    local v81 = v63(v59.played);
    v22.user.statistics.played_button:name("\v" .. v81);
    v22.user.statistics.killed_button:name("\v" .. v59.killed);
end);
l_events_0.shutdown:set(function()
    -- upvalues: l_db_0 (ref), v59 (ref)
    l_db_0.emberlash_stats_show = v59;
end);
v22.info = {
    wip = v22.tab.main.wip:label(" \a[yellow]\f<triangle-exclamation>\r   \v" .. v22.script .. "\r is under development and some features may not work as intended or may be disabled."), 
    discord = v22.tab.main.info:button("                    \v\f<discord>   Our \vDiscord\r Server                    ", function()
        panorama.CSGOHud.SteamOverlayAPI.OpenExternalBrowserURL("https://discord.gg/RrkzRkKKz8");
    end, true), 
    other = {
        socials = v22.tab.main.info:slider("Our \vTeam\r Socials", 1, 2, 1, 1, function(v82)
            if v82 == 1 then
                return "Mephissa";
            elseif v82 == 2 then
                return "Lordmouse";
            else
                return;
            end;
        end), 
        powrot = {
            youtube = v22.tab.main.info:button("          \aFF1717FF\f<youtube>\r          ", function()
                panorama.CSGOHud.SteamOverlayAPI.OpenExternalBrowserURL("https://www.youtube.com/channel/UCv2FBX_mRN7GudNZUucDA6A");
            end, true, "mephissa YouTube Channel."), 
            discord = v22.tab.main.info:button("         \v\f<discord>\r         ", function()
                panorama.CSGOHud.SteamOverlayAPI.OpenExternalBrowserURL("https://discord.com/users/1000715903324934275");
            end, true, "mephissa Discord."), 
            config = v22.tab.main.info:button("          \v\f<user-secret>\r          ", function()
                panorama.CSGOHud.SteamOverlayAPI.OpenExternalBrowserURL("https://en.neverlose.cc/market/item?id=8LkVNj");
            end, true, "mephissa Neverlose Configuration.")
        }, 
        lordmouse = {
            youtube = v22.tab.main.info:button("          \aFF1717FF\f<youtube>\r          ", function()
                panorama.CSGOHud.SteamOverlayAPI.OpenExternalBrowserURL("https://www.youtube.com/@lordmouse");
            end, true, "lordmouse YouTube Channel."), 
            discord = v22.tab.main.info:button("         \v\f<discord>\r         ", function()
                panorama.CSGOHud.SteamOverlayAPI.OpenExternalBrowserURL("https://discord.com/users/194356262207488000");
            end, true, "lordmouse Discord."), 
            config = v22.tab.main.info:button("          \v\f<face-zany>\r          ", function()
                panorama.CSGOHud.SteamOverlayAPI.OpenExternalBrowserURL("https://en.neverlose.cc/market/item?id=gvietM");
            end, true, "lordmouse Neverlose Configuration.")
        }
    }
};
local v83 = {
    db = l_db_0.emberlash_configuration_list_999666112 or {}
};
v83.db.config = v83.db.config or {
    [1] = {
        [1] = nil, 
        [2] = "W3siQWVyb2JpYyI6eyJib2R5X3lhdyI6dHJ1ZSwiZW5hYmxlIjp0cnVlLCJtb2RpZmllciI6IkRpc2FibGVkIiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjotMTkuMCwib2Zmc2V0X3IiOjI2LjAsIm9mZnNldF9yYW5kb21pemF0aW9uIjoxMy4wLCJ5YXdfdHlwZSI6IkxlZnQgJiBSaWdodCIsIn5ib2R5X3lhdyI6eyJmcmVlc3RhbmRpbmciOiJPZmYiLCJpbnZlcnRlciI6ZmFsc2UsImxlZnRfbGltaXQiOjYwLjAsIm1vZGUiOiJKaXR0ZXIiLCJvcHRpb25zIjpbIn4iXSwicmlnaHRfbGltaXQiOjYwLjB9LCJ+bW9kaWZpZXIiOnsibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjU1LjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9yIjowLjAsInJhbmRvbWl6YXRpb24iOjEzLjB9LCJ+eWF3X3R5cGUiOnsiYmFzZSI6IkF0IFRhcmdldCIsImRlbGF5Ijp0cnVlLCJ0aW1lIjo3LjB9fSwiQWVyb2JpYysiOnsiYm9keV95YXciOnRydWUsImVuYWJsZSI6dHJ1ZSwibW9kaWZpZXIiOiJEaXNhYmxlZCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6LTUuMCwib2Zmc2V0X3IiOjcuMCwib2Zmc2V0X3JhbmRvbWl6YXRpb24iOjAuMCwieWF3X3R5cGUiOiJPZmZzZXQiLCJ+Ym9keV95YXciOnsiZnJlZXN0YW5kaW5nIjoiT2ZmIiwiaW52ZXJ0ZXIiOmZhbHNlLCJsZWZ0X2xpbWl0Ijo2MC4wLCJtb2RlIjoiU3RhdGljIiwib3B0aW9ucyI6WyJ+Il0sInJpZ2h0X2xpbWl0Ijo2MC4wfSwifm1vZGlmaWVyIjp7Im1vZGUiOiJDeWNsaW5nIiwib2Zmc2V0IjotNDMuMCwib2Zmc2V0X2wiOi04LjAsIm9mZnNldF9yIjoxMS4wLCJyYW5kb21pemF0aW9uIjowLjB9LCJ+eWF3X3R5cGUiOnsiYmFzZSI6IkF0IFRhcmdldCIsImRlbGF5IjpmYWxzZSwidGltZSI6MjEuMH19LCJDcm91Y2hpbmciOnsiYm9keV95YXciOnRydWUsImVuYWJsZSI6dHJ1ZSwibW9kaWZpZXIiOiJEaXNhYmxlZCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6LTM5LjAsIm9mZnNldF9yIjozOS4wLCJvZmZzZXRfcmFuZG9taXphdGlvbiI6OC4wLCJ5YXdfdHlwZSI6IkxlZnQgJiBSaWdodCIsIn5ib2R5X3lhdyI6eyJmcmVlc3RhbmRpbmciOiJPZmYiLCJpbnZlcnRlciI6ZmFsc2UsImxlZnRfbGltaXQiOjYwLjAsIm1vZGUiOiJKaXR0ZXIiLCJvcHRpb25zIjpbIlJhbmRvbWl6ZSBKaXR0ZXIiLCJ+Il0sInJpZ2h0X2xpbWl0Ijo2MC4wfSwifm1vZGlmaWVyIjp7Im1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0Ijo0OS4wLCJvZmZzZXRfbCI6MC4wLCJvZmZzZXRfciI6MC4wLCJyYW5kb21pemF0aW9uIjowLjB9LCJ+eWF3X3R5cGUiOnsiYmFzZSI6IkF0IFRhcmdldCIsImRlbGF5IjpmYWxzZSwidGltZSI6MS4wfX0sIkZha2UgTGFnIjp7ImJvZHlfeWF3IjpmYWxzZSwiZW5hYmxlIjpmYWxzZSwibW9kaWZpZXIiOiJEaXNhYmxlZCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6MC4wLCJvZmZzZXRfciI6MC4wLCJvZmZzZXRfcmFuZG9taXphdGlvbiI6MC4wLCJ5YXdfdHlwZSI6Ik9mZnNldCIsIn5ib2R5X3lhdyI6eyJmcmVlc3RhbmRpbmciOiJPZmYiLCJpbnZlcnRlciI6ZmFsc2UsImxlZnRfbGltaXQiOjYwLjAsIm1vZGUiOiJTdGF0aWMiLCJvcHRpb25zIjpbIn4iXSwicmlnaHRfbGltaXQiOjYwLjB9LCJ+bW9kaWZpZXIiOnsibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjAuMCwib2Zmc2V0X2wiOjAuMCwib2Zmc2V0X3IiOjAuMCwicmFuZG9taXphdGlvbiI6MC4wfSwifnlhd190eXBlIjp7ImJhc2UiOiJMb2NhbCBWaWV3IiwiZGVsYXkiOmZhbHNlLCJ0aW1lIjoxLjB9fSwiRnJlZXN0YW5kaW5nIjp7ImJvZHlfeWF3Ijp0cnVlLCJlbmFibGUiOmZhbHNlLCJtb2RpZmllciI6IkRpc2FibGVkIiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9yIjowLjAsIm9mZnNldF9yYW5kb21pemF0aW9uIjowLjAsInlhd190eXBlIjoiT2Zmc2V0IiwifmJvZHlfeWF3Ijp7ImZyZWVzdGFuZGluZyI6Ik9mZiIsImludmVydGVyIjpmYWxzZSwibGVmdF9saW1pdCI6NjAuMCwibW9kZSI6IlN0YXRpYyIsIm9wdGlvbnMiOlsifiJdLCJyaWdodF9saW1pdCI6NjAuMH0sIn5tb2RpZmllciI6eyJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6MC4wLCJvZmZzZXRfciI6MC4wLCJyYW5kb21pemF0aW9uIjowLjB9LCJ+eWF3X3R5cGUiOnsiYmFzZSI6IkxvY2FsIFZpZXciLCJkZWxheSI6ZmFsc2UsInRpbWUiOjEuMH19LCJHbG9iYWwiOnsiYm9keV95YXciOnRydWUsImVuYWJsZSI6ZmFsc2UsIm1vZGlmaWVyIjoiRGlzYWJsZWQiLCJvZmZzZXQiOjAuMCwib2Zmc2V0X2wiOjAuMCwib2Zmc2V0X3IiOjAuMCwib2Zmc2V0X3JhbmRvbWl6YXRpb24iOjAuMCwieWF3X3R5cGUiOiJPZmZzZXQiLCJ+Ym9keV95YXciOnsiZnJlZXN0YW5kaW5nIjoiT2ZmIiwiaW52ZXJ0ZXIiOmZhbHNlLCJsZWZ0X2xpbWl0Ijo2MC4wLCJtb2RlIjoiU3RhdGljIiwib3B0aW9ucyI6WyJ+Il0sInJpZ2h0X2xpbWl0Ijo2MC4wfSwifm1vZGlmaWVyIjp7Im1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9yIjowLjAsInJhbmRvbWl6YXRpb24iOjAuMH0sIn55YXdfdHlwZSI6eyJiYXNlIjoiTG9jYWwgVmlldyIsImRlbGF5IjpmYWxzZSwidGltZSI6MS4wfX0sIk1hbnVhbCBMZWZ0Ijp7ImJvZHlfeWF3IjpmYWxzZSwiZW5hYmxlIjpmYWxzZSwibW9kaWZpZXIiOiJEaXNhYmxlZCIsIm9mZnNldCI6LTkwLjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9yIjowLjAsIm9mZnNldF9yYW5kb21pemF0aW9uIjowLjAsInlhd190eXBlIjoiT2Zmc2V0IiwifmJvZHlfeWF3Ijp7ImZyZWVzdGFuZGluZyI6Ik9mZiIsImludmVydGVyIjpmYWxzZSwibGVmdF9saW1pdCI6NjAuMCwibW9kZSI6IlN0YXRpYyIsIm9wdGlvbnMiOlsifiJdLCJyaWdodF9saW1pdCI6NjAuMH0sIn5tb2RpZmllciI6eyJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6MC4wLCJvZmZzZXRfciI6MC4wLCJyYW5kb21pemF0aW9uIjowLjB9LCJ+eWF3X3R5cGUiOnsiYmFzZSI6IkxvY2FsIFZpZXciLCJkZWxheSI6ZmFsc2UsInRpbWUiOjEuMH19LCJNYW51YWwgUmlnaHQiOnsiYm9keV95YXciOmZhbHNlLCJlbmFibGUiOmZhbHNlLCJtb2RpZmllciI6IkRpc2FibGVkIiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9yIjowLjAsIm9mZnNldF9yYW5kb21pemF0aW9uIjowLjAsInlhd190eXBlIjoiT2Zmc2V0IiwifmJvZHlfeWF3Ijp7ImZyZWVzdGFuZGluZyI6Ik9mZiIsImludmVydGVyIjpmYWxzZSwibGVmdF9saW1pdCI6NjAuMCwibW9kZSI6IlN0YXRpYyIsIm9wdGlvbnMiOlsifiJdLCJyaWdodF9saW1pdCI6NjAuMH0sIn5tb2RpZmllciI6eyJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6MC4wLCJvZmZzZXRfciI6MC4wLCJyYW5kb21pemF0aW9uIjowLjB9LCJ+eWF3X3R5cGUiOnsiYmFzZSI6IkxvY2FsIFZpZXciLCJkZWxheSI6ZmFsc2UsInRpbWUiOjEuMH19LCJSdW5uaW5nIjp7ImJvZHlfeWF3Ijp0cnVlLCJlbmFibGUiOnRydWUsIm1vZGlmaWVyIjoiRGlzYWJsZWQiLCJvZmZzZXQiOjAuMCwib2Zmc2V0X2wiOi0zNy4wLCJvZmZzZXRfciI6NDEuMCwib2Zmc2V0X3JhbmRvbWl6YXRpb24iOjcuMCwieWF3X3R5cGUiOiJMZWZ0ICYgUmlnaHQiLCJ+Ym9keV95YXciOnsiZnJlZXN0YW5kaW5nIjoiT2ZmIiwiaW52ZXJ0ZXIiOmZhbHNlLCJsZWZ0X2xpbWl0Ijo2MC4wLCJtb2RlIjoiSml0dGVyIiwib3B0aW9ucyI6WyJ+Il0sInJpZ2h0X2xpbWl0Ijo2MC4wfSwifm1vZGlmaWVyIjp7Im1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0IjozMy4wLCJvZmZzZXRfbCI6MC4wLCJvZmZzZXRfciI6MC4wLCJyYW5kb21pemF0aW9uIjowLjB9LCJ+eWF3X3R5cGUiOnsiYmFzZSI6IkF0IFRhcmdldCIsImRlbGF5IjpmYWxzZSwidGltZSI6MTcuMH19LCJTbmVha2luZyI6eyJib2R5X3lhdyI6dHJ1ZSwiZW5hYmxlIjp0cnVlLCJtb2RpZmllciI6IkRpc2FibGVkIiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjotMTkuMCwib2Zmc2V0X3IiOjI5LjAsIm9mZnNldF9yYW5kb21pemF0aW9uIjo4LjAsInlhd190eXBlIjoiTGVmdCAmIFJpZ2h0IiwifmJvZHlfeWF3Ijp7ImZyZWVzdGFuZGluZyI6Ik9mZiIsImludmVydGVyIjpmYWxzZSwibGVmdF9saW1pdCI6NjAuMCwibW9kZSI6IkppdHRlciIsIm9wdGlvbnMiOlsiUmFuZG9taXplIEppdHRlciIsIn4iXSwicmlnaHRfbGltaXQiOjYwLjB9LCJ+bW9kaWZpZXIiOnsibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjQ5LjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9yIjowLjAsInJhbmRvbWl6YXRpb24iOjAuMH0sIn55YXdfdHlwZSI6eyJiYXNlIjoiQXQgVGFyZ2V0IiwiZGVsYXkiOmZhbHNlLCJ0aW1lIjoxLjB9fSwiU3RhbmRpbmciOnsiYm9keV95YXciOnRydWUsImVuYWJsZSI6dHJ1ZSwibW9kaWZpZXIiOiJEaXNhYmxlZCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6LTE5LjAsIm9mZnNldF9yIjozMi4wLCJvZmZzZXRfcmFuZG9taXphdGlvbiI6MC4wLCJ5YXdfdHlwZSI6IkxlZnQgJiBSaWdodCIsIn5ib2R5X3lhdyI6eyJmcmVlc3RhbmRpbmciOiJPZmYiLCJpbnZlcnRlciI6ZmFsc2UsImxlZnRfbGltaXQiOjYwLjAsIm1vZGUiOiJKaXR0ZXIiLCJvcHRpb25zIjpbIn4iXSwicmlnaHRfbGltaXQiOjYwLjB9LCJ+bW9kaWZpZXIiOnsibW9kZSI6IkN5Y2xpbmciLCJvZmZzZXQiOjExLjAsIm9mZnNldF9sIjotODIuMCwib2Zmc2V0X3IiOi02MC4wLCJyYW5kb21pemF0aW9uIjo4LjB9LCJ+eWF3X3R5cGUiOnsiYmFzZSI6IkF0IFRhcmdldCIsImRlbGF5IjpmYWxzZSwidGltZSI6MS4wfX0sIldhbGtpbmciOnsiYm9keV95YXciOnRydWUsImVuYWJsZSI6dHJ1ZSwibW9kaWZpZXIiOiJEaXNhYmxlZCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6LTEyLjAsIm9mZnNldF9yIjoxNS4wLCJvZmZzZXRfcmFuZG9taXphdGlvbiI6MC4wLCJ5YXdfdHlwZSI6IkxlZnQgJiBSaWdodCIsIn5ib2R5X3lhdyI6eyJmcmVlc3RhbmRpbmciOiJPZmYiLCJpbnZlcnRlciI6ZmFsc2UsImxlZnRfbGltaXQiOjYwLjAsIm1vZGUiOiJKaXR0ZXIiLCJvcHRpb25zIjpbIn4iXSwicmlnaHRfbGltaXQiOjYwLjB9LCJ+bW9kaWZpZXIiOnsibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjU1LjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9yIjowLjAsInJhbmRvbWl6YXRpb24iOjEzLjB9LCJ+eWF3X3R5cGUiOnsiYmFzZSI6IkF0IFRhcmdldCIsImRlbGF5Ijp0cnVlLCJ0aW1lIjo0NS4wfX19LHsiQWVyb2JpYyI6eyJlbmFibGUiOmZhbHNlLCJmb3JjZV9kZWZlbnNpdmUiOmZhbHNlLCJwaXRjaCI6dHJ1ZSwieWF3Ijp0cnVlLCJ+Zm9yY2VfZGVmZW5zaXZlIjp7Im1vZGUiOiJBbHdheXMgT24iLCJ3b3JrIjp0cnVlfSwifnBpdGNoIjp7ImN5Y2xpbmdfbW9kZSI6IkJhc2ljIiwibW9kZSI6IlN3YXkiLCJvZmZzZXQiOjg5LjAsIm9mZnNldF8yIjo4OS4wLCJyYW5kb21pemF0aW9uIjo3LjAsInRpbWUiOjguMH0sIn55YXciOnsiZGVsYXkiOmZhbHNlLCJtb2RlIjoiU3BpbiIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6LTQxLjAsIm9mZnNldF9vdGhlciI6MTgwLjAsIm9mZnNldF9yIjo3OS4wLCJyYW5kb21pemF0aW9uIjozNC4wLCJ0aW1lIjo0NS4wLCJ0aW1lX290aGVyIjo3LjAsInl0eXBlIjoiTGVmdCAmIFJpZ2h0In19LCJBZXJvYmljKyI6eyJlbmFibGUiOnRydWUsImZvcmNlX2RlZmVuc2l2ZSI6dHJ1ZSwicGl0Y2giOnRydWUsInlhdyI6dHJ1ZSwifmZvcmNlX2RlZmVuc2l2ZSI6eyJtb2RlIjoiQWx3YXlzIE9uIiwid29yayI6dHJ1ZX0sIn5waXRjaCI6eyJjeWNsaW5nX21vZGUiOiJCYXNpYyIsIm1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0Ijo4OS4wLCJvZmZzZXRfMiI6NC4wLCJyYW5kb21pemF0aW9uIjowLjAsInRpbWUiOjUuMH0sIn55YXciOnsiZGVsYXkiOnRydWUsIm1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjotNDYuMCwib2Zmc2V0X290aGVyIjoxODAuMCwib2Zmc2V0X3IiOi00Ni4wLCJyYW5kb21pemF0aW9uIjowLjAsInRpbWUiOjQ1LjAsInRpbWVfb3RoZXIiOjUuMCwieXR5cGUiOiJMZWZ0ICYgUmlnaHQifX0sIkNyb3VjaGluZyI6eyJlbmFibGUiOnRydWUsImZvcmNlX2RlZmVuc2l2ZSI6ZmFsc2UsInBpdGNoIjp0cnVlLCJ5YXciOnRydWUsIn5mb3JjZV9kZWZlbnNpdmUiOnsibW9kZSI6IkFsd2F5cyBPbiIsIndvcmsiOnRydWV9LCJ+cGl0Y2giOnsiY3ljbGluZ19tb2RlIjoiQmFzaWMiLCJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6LTMzLjAsIm9mZnNldF8yIjo0Ni4wLCJyYW5kb21pemF0aW9uIjowLjAsInRpbWUiOjE4LjB9LCJ+eWF3Ijp7ImRlbGF5Ijp0cnVlLCJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6MTgwLjAsIm9mZnNldF9vdGhlciI6MTgwLjAsIm9mZnNldF9yIjotMTcwLjAsInJhbmRvbWl6YXRpb24iOjIwLjAsInRpbWUiOjIuMCwidGltZV9vdGhlciI6NS4wLCJ5dHlwZSI6IkxlZnQgJiBSaWdodCJ9fSwiRmFrZSBMYWciOnsiZW5hYmxlIjpmYWxzZSwiZm9yY2VfZGVmZW5zaXZlIjpmYWxzZSwicGl0Y2giOmZhbHNlLCJ5YXciOmZhbHNlLCJ+Zm9yY2VfZGVmZW5zaXZlIjp7Im1vZGUiOiJPbiBQZWVrIiwid29yayI6ZmFsc2V9LCJ+cGl0Y2giOnsiY3ljbGluZ19tb2RlIjoiQmFzaWMiLCJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfMiI6MC4wLCJyYW5kb21pemF0aW9uIjowLjAsInRpbWUiOjEuMH0sIn55YXciOnsiZGVsYXkiOmZhbHNlLCJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6MC4wLCJvZmZzZXRfb3RoZXIiOjEuMCwib2Zmc2V0X3IiOjAuMCwicmFuZG9taXphdGlvbiI6MC4wLCJ0aW1lIjoxLjAsInRpbWVfb3RoZXIiOjEuMCwieXR5cGUiOiJPZmZzZXQifX0sIkZyZWVzdGFuZGluZyI6eyJlbmFibGUiOnRydWUsImZvcmNlX2RlZmVuc2l2ZSI6ZmFsc2UsInBpdGNoIjp0cnVlLCJ5YXciOnRydWUsIn5mb3JjZV9kZWZlbnNpdmUiOnsibW9kZSI6Ik9uIFBlZWsiLCJ3b3JrIjpmYWxzZX0sIn5waXRjaCI6eyJjeWNsaW5nX21vZGUiOiJCYXNpYyIsIm1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0IjowLjAsIm9mZnNldF8yIjowLjAsInJhbmRvbWl6YXRpb24iOjI2LjAsInRpbWUiOjEuMH0sIn55YXciOnsiZGVsYXkiOmZhbHNlLCJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6MTgwLjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9vdGhlciI6MS4wLCJvZmZzZXRfciI6MC4wLCJyYW5kb21pemF0aW9uIjoyNC4wLCJ0aW1lIjoxLjAsInRpbWVfb3RoZXIiOjEuMCwieXR5cGUiOiJPZmZzZXQifX0sIkdsb2JhbCI6eyJlbmFibGUiOnRydWUsImZvcmNlX2RlZmVuc2l2ZSI6ZmFsc2UsInBpdGNoIjp0cnVlLCJ5YXciOnRydWUsIn5mb3JjZV9kZWZlbnNpdmUiOnsibW9kZSI6IkFsd2F5cyBPbiIsIndvcmsiOmZhbHNlfSwifnBpdGNoIjp7ImN5Y2xpbmdfbW9kZSI6IkJhc2ljIiwibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjAuMCwib2Zmc2V0XzIiOjAuMCwicmFuZG9taXphdGlvbiI6MC4wLCJ0aW1lIjoxLjB9LCJ+eWF3Ijp7ImRlbGF5IjpmYWxzZSwibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjAuMCwib2Zmc2V0X2wiOjAuMCwib2Zmc2V0X290aGVyIjoxLjAsIm9mZnNldF9yIjowLjAsInJhbmRvbWl6YXRpb24iOjAuMCwidGltZSI6MS4wLCJ0aW1lX290aGVyIjoxLjAsInl0eXBlIjoiT2Zmc2V0In19LCJNYW51YWwgTGVmdCI6eyJlbmFibGUiOmZhbHNlLCJmb3JjZV9kZWZlbnNpdmUiOmZhbHNlLCJwaXRjaCI6ZmFsc2UsInlhdyI6ZmFsc2UsIn5mb3JjZV9kZWZlbnNpdmUiOnsibW9kZSI6Ik9uIFBlZWsiLCJ3b3JrIjpmYWxzZX0sIn5waXRjaCI6eyJjeWNsaW5nX21vZGUiOiJCYXNpYyIsIm1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0IjowLjAsIm9mZnNldF8yIjowLjAsInJhbmRvbWl6YXRpb24iOjAuMCwidGltZSI6MS4wfSwifnlhdyI6eyJkZWxheSI6ZmFsc2UsIm1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9vdGhlciI6MS4wLCJvZmZzZXRfciI6MC4wLCJyYW5kb21pemF0aW9uIjowLjAsInRpbWUiOjEuMCwidGltZV9vdGhlciI6MS4wLCJ5dHlwZSI6Ik9mZnNldCJ9fSwiTWFudWFsIFJpZ2h0Ijp7ImVuYWJsZSI6ZmFsc2UsImZvcmNlX2RlZmVuc2l2ZSI6ZmFsc2UsInBpdGNoIjpmYWxzZSwieWF3IjpmYWxzZSwifmZvcmNlX2RlZmVuc2l2ZSI6eyJtb2RlIjoiT24gUGVlayIsIndvcmsiOmZhbHNlfSwifnBpdGNoIjp7ImN5Y2xpbmdfbW9kZSI6IkJhc2ljIiwibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjAuMCwib2Zmc2V0XzIiOjAuMCwicmFuZG9taXphdGlvbiI6MC4wLCJ0aW1lIjoxLjB9LCJ+eWF3Ijp7ImRlbGF5IjpmYWxzZSwibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjAuMCwib2Zmc2V0X2wiOjAuMCwib2Zmc2V0X290aGVyIjoxLjAsIm9mZnNldF9yIjowLjAsInJhbmRvbWl6YXRpb24iOjAuMCwidGltZSI6MS4wLCJ0aW1lX290aGVyIjoxLjAsInl0eXBlIjoiT2Zmc2V0In19LCJSdW5uaW5nIjp7ImVuYWJsZSI6ZmFsc2UsImZvcmNlX2RlZmVuc2l2ZSI6ZmFsc2UsInBpdGNoIjpmYWxzZSwieWF3IjpmYWxzZSwifmZvcmNlX2RlZmVuc2l2ZSI6eyJtb2RlIjoiT24gUGVlayIsIndvcmsiOmZhbHNlfSwifnBpdGNoIjp7ImN5Y2xpbmdfbW9kZSI6IkJhc2ljIiwibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjAuMCwib2Zmc2V0XzIiOjAuMCwicmFuZG9taXphdGlvbiI6MC4wLCJ0aW1lIjoxLjB9LCJ+eWF3Ijp7ImRlbGF5IjpmYWxzZSwibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjAuMCwib2Zmc2V0X2wiOjAuMCwib2Zmc2V0X290aGVyIjoxLjAsIm9mZnNldF9yIjowLjAsInJhbmRvbWl6YXRpb24iOjAuMCwidGltZSI6MS4wLCJ0aW1lX290aGVyIjoxLjAsInl0eXBlIjoiT2Zmc2V0In19LCJTbmVha2luZyI6eyJlbmFibGUiOnRydWUsImZvcmNlX2RlZmVuc2l2ZSI6ZmFsc2UsInBpdGNoIjp0cnVlLCJ5YXciOnRydWUsIn5mb3JjZV9kZWZlbnNpdmUiOnsibW9kZSI6IkFsd2F5cyBPbiIsIndvcmsiOnRydWV9LCJ+cGl0Y2giOnsiY3ljbGluZ19tb2RlIjoiUmVzZXQiLCJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6LTEwLjAsIm9mZnNldF8yIjowLjAsInJhbmRvbWl6YXRpb24iOjEwMC4wLCJ0aW1lIjo5LjB9LCJ+eWF3Ijp7ImRlbGF5Ijp0cnVlLCJtb2RlIjoiRnJlZXN0YW5kIiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjotOTAuMCwib2Zmc2V0X290aGVyIjo3MC4wLCJvZmZzZXRfciI6OTAuMCwicmFuZG9taXphdGlvbiI6MjAuMCwidGltZSI6MzUuMCwidGltZV9vdGhlciI6My4wLCJ5dHlwZSI6IkxlZnQgJiBSaWdodCJ9fSwiU3RhbmRpbmciOnsiZW5hYmxlIjp0cnVlLCJmb3JjZV9kZWZlbnNpdmUiOmZhbHNlLCJwaXRjaCI6dHJ1ZSwieWF3IjpmYWxzZSwifmZvcmNlX2RlZmVuc2l2ZSI6eyJtb2RlIjoiQWx3YXlzIE9uIiwid29yayI6dHJ1ZX0sIn5waXRjaCI6eyJjeWNsaW5nX21vZGUiOiJCYXNpYyIsIm1vZGUiOiJTd2F5Iiwib2Zmc2V0IjotODkuMCwib2Zmc2V0XzIiOjUyLjAsInJhbmRvbWl6YXRpb24iOjEwMC4wLCJ0aW1lIjo0NS4wfSwifnlhdyI6eyJkZWxheSI6ZmFsc2UsIm1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9vdGhlciI6MS4wLCJvZmZzZXRfciI6MC4wLCJyYW5kb21pemF0aW9uIjowLjAsInRpbWUiOjEuMCwidGltZV9vdGhlciI6MS4wLCJ5dHlwZSI6Ik9mZnNldCJ9fSwiV2Fsa2luZyI6eyJlbmFibGUiOnRydWUsImZvcmNlX2RlZmVuc2l2ZSI6ZmFsc2UsInBpdGNoIjp0cnVlLCJ5YXciOnRydWUsIn5mb3JjZV9kZWZlbnNpdmUiOnsibW9kZSI6IkFsd2F5cyBPbiIsIndvcmsiOnRydWV9LCJ+cGl0Y2giOnsiY3ljbGluZ19tb2RlIjoiQmFzaWMiLCJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfMiI6MC4wLCJyYW5kb21pemF0aW9uIjowLjAsInRpbWUiOjEuMH0sIn55YXciOnsiZGVsYXkiOnRydWUsIm1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjotNzUuMCwib2Zmc2V0X290aGVyIjoxLjAsIm9mZnNldF9yIjo5NS4wLCJyYW5kb21pemF0aW9uIjo2LjAsInRpbWUiOjIuMCwidGltZV9vdGhlciI6MS4wLCJ5dHlwZSI6IkxlZnQgJiBSaWdodCJ9fX0seyJkZWZlbnNpdmUiOnsiZmFrZV9mbGljayI6ZmFsc2UsIn5mYWtlX2ZsaWNrIjp7ImZyZWVzdGFuZCI6ZmFsc2UsIm1vZGUiOiJGYXN0In19LCJzZXR0aW5ncyI6eyJhdXRvX2JyZWFrX2xjIjpmYWxzZSwiZmFzdF9sYWRkZXIiOnRydWUsImxhZ19leHBsb2l0IjpmYWxzZSwibWFudWFsIjp7ImZvcndhcmQiOjAuMCwibGVmdCI6OTAuMCwibV9yZXNldCI6MC4wLCJtb2RlIjoiQmFzaWMiLCJyaWdodCI6NjcuMH0sInNhZmVfaGVhZCI6dHJ1ZSwifnNhZmVfaGVhZCI6eyJkZWZlbnNpdmUiOmZhbHNlLCJ3b3JrIjpbMS4wLCJ+Il19fX0seyJhaW1ib3QiOnsiYWlfcGVlayI6ZmFsc2UsImRlZmVuc2l2ZV9yZXNvIjpmYWxzZSwiZG9ybWFudF9haW1ib3QiOmZhbHNlLCJwcmVkaWN0IjpmYWxzZX0sIm1pc2MiOnsiYW5pbWF0aW9ucyI6dHJ1ZSwiYXV0b19uYWRlX3JlbGVhc2UiOmZhbHNlLCJjbGFudGFnIjpmYWxzZSwic3VwZXJfdG9zcyI6dHJ1ZSwidHJhc2h0YWxrIjpmYWxzZSwidW5sb2NrX3BpbmciOmZhbHNlLCJ+YW5pbWF0aW9ucyI6eyJhaXIiOjMuMCwiZXh0cmEiOlsxLjAsIn4iXSwiZ3JvdW5kIjo0LjB9LCJ+dHJhc2h0YWxrIjp7IndvcmsiOlsifiJdfX0sInNlbGVjdCI6eyJ0YWIiOjEuMH0sInZpc3VhbHMiOnsiYW5pbWF0ZWRfem9vbSI6dHJ1ZSwiYXJyb3dzIjp0cnVlLCJhc3BlY3QiOmZhbHNlLCJjcm9zc2hhaXIiOmZhbHNlLCJjdXN0b21fc2NvcGUiOnRydWUsImhpdG1hcmtlciI6ZmFsc2UsIm1pbl9kbWciOnRydWUsInNpZGVfaW5kaWNhdG9ycyI6ZmFsc2UsInZpZXdtb2RlbCI6dHJ1ZSwifmFuaW1hdGVkX3pvb20iOnsiZm92IjoxNS4wLCJzcGVlZCI6MTIuMH0sIn5hcnJvd3MiOnsic3R5bGUiOiJNb2Rlcm4ifSwifmFzcGVjdCI6eyJyYXRpbyI6MTY1LjB9LCJ+Y3Jvc3NoYWlyIjp7InN0eWxlIjoiRGVmYXVsdCJ9LCJ+Y3VzdG9tX3Njb3BlIjp7ImV4Y2x1ZGUiOlsifiJdLCJnYXAiOjUuMCwibGVuZ3RoIjo0MC4wfSwifm1pbl9kbWciOnsic3R5bGUiOiJPbiBIb3RrZXkifSwifnNpZGVfaW5kaWNhdG9ycyI6eyJlbGVtZW50cyI6WyJ+Il0sInN0eWxlIjoiQ1M6R08ifSwifnZpZXdtb2RlbCI6eyJmb3YiOjcxLjAsIngiOi0xMC4wLCJ5IjotNTIuMCwieiI6MC4wfX0sIndpZGdldHMiOnsiZXZlbnRfbG9nZ2VyIjp7Imx0eXBlIjpbMS4wLDIuMCwifiJdfSwic2VsZWN0IjpbMS4wLDIuMCwzLjAsNC4wLCJ+Il0sIndhdGVybWFyayI6eyJlbGVtZW50cyI6WyJ+Il0sIm5pY2tuYW1lIjoiTmV2ZXJsb3NlIiwicG9zaXRpb24iOiJVcHBlci1SaWdodCJ9fX0seyJjb2xvciI6WyJHcmFkaWVudCIsIiM3RkZGRDQ2MyIsIiM5NDdGRkZGRiIsIiNGRjdGQUFGRiIsIiNGRjRDODhGRiIsIn4iXSwic3R5bGUiOiJEZWZhdWx0In1d", 
        [1] = ui.get_icon("money-bill") .. "    Mephissa"
    }
};
v83.db.menu = v83.db.menu or {
    [1] = ui.get_icon("money-bill") .. "    Mephissa"
};
v83.db.config[1][2] = "W3siQWVyb2JpYyI6eyJib2R5X3lhdyI6dHJ1ZSwiZW5hYmxlIjp0cnVlLCJtb2RpZmllciI6IkRpc2FibGVkIiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjotMTkuMCwib2Zmc2V0X3IiOjI2LjAsIm9mZnNldF9yYW5kb21pemF0aW9uIjoxMy4wLCJ5YXdfdHlwZSI6IkxlZnQgJiBSaWdodCIsIn5ib2R5X3lhdyI6eyJmcmVlc3RhbmRpbmciOiJPZmYiLCJpbnZlcnRlciI6ZmFsc2UsImxlZnRfbGltaXQiOjYwLjAsIm1vZGUiOiJKaXR0ZXIiLCJvcHRpb25zIjpbIn4iXSwicmlnaHRfbGltaXQiOjYwLjB9LCJ+bW9kaWZpZXIiOnsibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjU1LjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9yIjowLjAsInJhbmRvbWl6YXRpb24iOjEzLjB9LCJ+eWF3X3R5cGUiOnsiYmFzZSI6IkF0IFRhcmdldCIsImRlbGF5Ijp0cnVlLCJ0aW1lIjo3LjB9fSwiQWVyb2JpYysiOnsiYm9keV95YXciOnRydWUsImVuYWJsZSI6dHJ1ZSwibW9kaWZpZXIiOiJEaXNhYmxlZCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6LTUuMCwib2Zmc2V0X3IiOjcuMCwib2Zmc2V0X3JhbmRvbWl6YXRpb24iOjAuMCwieWF3X3R5cGUiOiJPZmZzZXQiLCJ+Ym9keV95YXciOnsiZnJlZXN0YW5kaW5nIjoiT2ZmIiwiaW52ZXJ0ZXIiOmZhbHNlLCJsZWZ0X2xpbWl0Ijo2MC4wLCJtb2RlIjoiU3RhdGljIiwib3B0aW9ucyI6WyJ+Il0sInJpZ2h0X2xpbWl0Ijo2MC4wfSwifm1vZGlmaWVyIjp7Im1vZGUiOiJDeWNsaW5nIiwib2Zmc2V0IjotNDMuMCwib2Zmc2V0X2wiOi04LjAsIm9mZnNldF9yIjoxMS4wLCJyYW5kb21pemF0aW9uIjowLjB9LCJ+eWF3X3R5cGUiOnsiYmFzZSI6IkF0IFRhcmdldCIsImRlbGF5IjpmYWxzZSwidGltZSI6MjEuMH19LCJDcm91Y2hpbmciOnsiYm9keV95YXciOnRydWUsImVuYWJsZSI6dHJ1ZSwibW9kaWZpZXIiOiJEaXNhYmxlZCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6LTM5LjAsIm9mZnNldF9yIjozOS4wLCJvZmZzZXRfcmFuZG9taXphdGlvbiI6OC4wLCJ5YXdfdHlwZSI6IkxlZnQgJiBSaWdodCIsIn5ib2R5X3lhdyI6eyJmcmVlc3RhbmRpbmciOiJPZmYiLCJpbnZlcnRlciI6ZmFsc2UsImxlZnRfbGltaXQiOjYwLjAsIm1vZGUiOiJKaXR0ZXIiLCJvcHRpb25zIjpbIlJhbmRvbWl6ZSBKaXR0ZXIiLCJ+Il0sInJpZ2h0X2xpbWl0Ijo2MC4wfSwifm1vZGlmaWVyIjp7Im1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0Ijo0OS4wLCJvZmZzZXRfbCI6MC4wLCJvZmZzZXRfciI6MC4wLCJyYW5kb21pemF0aW9uIjowLjB9LCJ+eWF3X3R5cGUiOnsiYmFzZSI6IkF0IFRhcmdldCIsImRlbGF5IjpmYWxzZSwidGltZSI6MS4wfX0sIkZha2UgTGFnIjp7ImJvZHlfeWF3IjpmYWxzZSwiZW5hYmxlIjpmYWxzZSwibW9kaWZpZXIiOiJEaXNhYmxlZCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6MC4wLCJvZmZzZXRfciI6MC4wLCJvZmZzZXRfcmFuZG9taXphdGlvbiI6MC4wLCJ5YXdfdHlwZSI6Ik9mZnNldCIsIn5ib2R5X3lhdyI6eyJmcmVlc3RhbmRpbmciOiJPZmYiLCJpbnZlcnRlciI6ZmFsc2UsImxlZnRfbGltaXQiOjYwLjAsIm1vZGUiOiJTdGF0aWMiLCJvcHRpb25zIjpbIn4iXSwicmlnaHRfbGltaXQiOjYwLjB9LCJ+bW9kaWZpZXIiOnsibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjAuMCwib2Zmc2V0X2wiOjAuMCwib2Zmc2V0X3IiOjAuMCwicmFuZG9taXphdGlvbiI6MC4wfSwifnlhd190eXBlIjp7ImJhc2UiOiJMb2NhbCBWaWV3IiwiZGVsYXkiOmZhbHNlLCJ0aW1lIjoxLjB9fSwiRnJlZXN0YW5kaW5nIjp7ImJvZHlfeWF3Ijp0cnVlLCJlbmFibGUiOmZhbHNlLCJtb2RpZmllciI6IkRpc2FibGVkIiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9yIjowLjAsIm9mZnNldF9yYW5kb21pemF0aW9uIjowLjAsInlhd190eXBlIjoiT2Zmc2V0IiwifmJvZHlfeWF3Ijp7ImZyZWVzdGFuZGluZyI6Ik9mZiIsImludmVydGVyIjpmYWxzZSwibGVmdF9saW1pdCI6NjAuMCwibW9kZSI6IlN0YXRpYyIsIm9wdGlvbnMiOlsifiJdLCJyaWdodF9saW1pdCI6NjAuMH0sIn5tb2RpZmllciI6eyJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6MC4wLCJvZmZzZXRfciI6MC4wLCJyYW5kb21pemF0aW9uIjowLjB9LCJ+eWF3X3R5cGUiOnsiYmFzZSI6IkxvY2FsIFZpZXciLCJkZWxheSI6ZmFsc2UsInRpbWUiOjEuMH19LCJHbG9iYWwiOnsiYm9keV95YXciOnRydWUsImVuYWJsZSI6ZmFsc2UsIm1vZGlmaWVyIjoiRGlzYWJsZWQiLCJvZmZzZXQiOjAuMCwib2Zmc2V0X2wiOjAuMCwib2Zmc2V0X3IiOjAuMCwib2Zmc2V0X3JhbmRvbWl6YXRpb24iOjAuMCwieWF3X3R5cGUiOiJPZmZzZXQiLCJ+Ym9keV95YXciOnsiZnJlZXN0YW5kaW5nIjoiT2ZmIiwiaW52ZXJ0ZXIiOmZhbHNlLCJsZWZ0X2xpbWl0Ijo2MC4wLCJtb2RlIjoiU3RhdGljIiwib3B0aW9ucyI6WyJ+Il0sInJpZ2h0X2xpbWl0Ijo2MC4wfSwifm1vZGlmaWVyIjp7Im1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9yIjowLjAsInJhbmRvbWl6YXRpb24iOjAuMH0sIn55YXdfdHlwZSI6eyJiYXNlIjoiTG9jYWwgVmlldyIsImRlbGF5IjpmYWxzZSwidGltZSI6MS4wfX0sIk1hbnVhbCBMZWZ0Ijp7ImJvZHlfeWF3IjpmYWxzZSwiZW5hYmxlIjpmYWxzZSwibW9kaWZpZXIiOiJEaXNhYmxlZCIsIm9mZnNldCI6LTkwLjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9yIjowLjAsIm9mZnNldF9yYW5kb21pemF0aW9uIjowLjAsInlhd190eXBlIjoiT2Zmc2V0IiwifmJvZHlfeWF3Ijp7ImZyZWVzdGFuZGluZyI6Ik9mZiIsImludmVydGVyIjpmYWxzZSwibGVmdF9saW1pdCI6NjAuMCwibW9kZSI6IlN0YXRpYyIsIm9wdGlvbnMiOlsifiJdLCJyaWdodF9saW1pdCI6NjAuMH0sIn5tb2RpZmllciI6eyJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6MC4wLCJvZmZzZXRfciI6MC4wLCJyYW5kb21pemF0aW9uIjowLjB9LCJ+eWF3X3R5cGUiOnsiYmFzZSI6IkxvY2FsIFZpZXciLCJkZWxheSI6ZmFsc2UsInRpbWUiOjEuMH19LCJNYW51YWwgUmlnaHQiOnsiYm9keV95YXciOmZhbHNlLCJlbmFibGUiOmZhbHNlLCJtb2RpZmllciI6IkRpc2FibGVkIiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9yIjowLjAsIm9mZnNldF9yYW5kb21pemF0aW9uIjowLjAsInlhd190eXBlIjoiT2Zmc2V0IiwifmJvZHlfeWF3Ijp7ImZyZWVzdGFuZGluZyI6Ik9mZiIsImludmVydGVyIjpmYWxzZSwibGVmdF9saW1pdCI6NjAuMCwibW9kZSI6IlN0YXRpYyIsIm9wdGlvbnMiOlsifiJdLCJyaWdodF9saW1pdCI6NjAuMH0sIn5tb2RpZmllciI6eyJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6MC4wLCJvZmZzZXRfciI6MC4wLCJyYW5kb21pemF0aW9uIjowLjB9LCJ+eWF3X3R5cGUiOnsiYmFzZSI6IkxvY2FsIFZpZXciLCJkZWxheSI6ZmFsc2UsInRpbWUiOjEuMH19LCJSdW5uaW5nIjp7ImJvZHlfeWF3Ijp0cnVlLCJlbmFibGUiOnRydWUsIm1vZGlmaWVyIjoiRGlzYWJsZWQiLCJvZmZzZXQiOjAuMCwib2Zmc2V0X2wiOi0zNy4wLCJvZmZzZXRfciI6NDEuMCwib2Zmc2V0X3JhbmRvbWl6YXRpb24iOjcuMCwieWF3X3R5cGUiOiJMZWZ0ICYgUmlnaHQiLCJ+Ym9keV95YXciOnsiZnJlZXN0YW5kaW5nIjoiT2ZmIiwiaW52ZXJ0ZXIiOmZhbHNlLCJsZWZ0X2xpbWl0Ijo2MC4wLCJtb2RlIjoiSml0dGVyIiwib3B0aW9ucyI6WyJ+Il0sInJpZ2h0X2xpbWl0Ijo2MC4wfSwifm1vZGlmaWVyIjp7Im1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0IjozMy4wLCJvZmZzZXRfbCI6MC4wLCJvZmZzZXRfciI6MC4wLCJyYW5kb21pemF0aW9uIjowLjB9LCJ+eWF3X3R5cGUiOnsiYmFzZSI6IkF0IFRhcmdldCIsImRlbGF5IjpmYWxzZSwidGltZSI6MTcuMH19LCJTbmVha2luZyI6eyJib2R5X3lhdyI6dHJ1ZSwiZW5hYmxlIjp0cnVlLCJtb2RpZmllciI6IkRpc2FibGVkIiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjotMTkuMCwib2Zmc2V0X3IiOjI5LjAsIm9mZnNldF9yYW5kb21pemF0aW9uIjo4LjAsInlhd190eXBlIjoiTGVmdCAmIFJpZ2h0IiwifmJvZHlfeWF3Ijp7ImZyZWVzdGFuZGluZyI6Ik9mZiIsImludmVydGVyIjpmYWxzZSwibGVmdF9saW1pdCI6NjAuMCwibW9kZSI6IkppdHRlciIsIm9wdGlvbnMiOlsiUmFuZG9taXplIEppdHRlciIsIn4iXSwicmlnaHRfbGltaXQiOjYwLjB9LCJ+bW9kaWZpZXIiOnsibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjQ5LjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9yIjowLjAsInJhbmRvbWl6YXRpb24iOjAuMH0sIn55YXdfdHlwZSI6eyJiYXNlIjoiQXQgVGFyZ2V0IiwiZGVsYXkiOmZhbHNlLCJ0aW1lIjoxLjB9fSwiU3RhbmRpbmciOnsiYm9keV95YXciOnRydWUsImVuYWJsZSI6dHJ1ZSwibW9kaWZpZXIiOiJEaXNhYmxlZCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6LTE5LjAsIm9mZnNldF9yIjozMi4wLCJvZmZzZXRfcmFuZG9taXphdGlvbiI6MC4wLCJ5YXdfdHlwZSI6IkxlZnQgJiBSaWdodCIsIn5ib2R5X3lhdyI6eyJmcmVlc3RhbmRpbmciOiJPZmYiLCJpbnZlcnRlciI6ZmFsc2UsImxlZnRfbGltaXQiOjYwLjAsIm1vZGUiOiJKaXR0ZXIiLCJvcHRpb25zIjpbIn4iXSwicmlnaHRfbGltaXQiOjYwLjB9LCJ+bW9kaWZpZXIiOnsibW9kZSI6IkN5Y2xpbmciLCJvZmZzZXQiOjExLjAsIm9mZnNldF9sIjotODIuMCwib2Zmc2V0X3IiOi02MC4wLCJyYW5kb21pemF0aW9uIjo4LjB9LCJ+eWF3X3R5cGUiOnsiYmFzZSI6IkF0IFRhcmdldCIsImRlbGF5IjpmYWxzZSwidGltZSI6MS4wfX0sIldhbGtpbmciOnsiYm9keV95YXciOnRydWUsImVuYWJsZSI6dHJ1ZSwibW9kaWZpZXIiOiJEaXNhYmxlZCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6LTEyLjAsIm9mZnNldF9yIjoxNS4wLCJvZmZzZXRfcmFuZG9taXphdGlvbiI6MC4wLCJ5YXdfdHlwZSI6IkxlZnQgJiBSaWdodCIsIn5ib2R5X3lhdyI6eyJmcmVlc3RhbmRpbmciOiJPZmYiLCJpbnZlcnRlciI6ZmFsc2UsImxlZnRfbGltaXQiOjYwLjAsIm1vZGUiOiJKaXR0ZXIiLCJvcHRpb25zIjpbIn4iXSwicmlnaHRfbGltaXQiOjYwLjB9LCJ+bW9kaWZpZXIiOnsibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjU1LjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9yIjowLjAsInJhbmRvbWl6YXRpb24iOjEzLjB9LCJ+eWF3X3R5cGUiOnsiYmFzZSI6IkF0IFRhcmdldCIsImRlbGF5Ijp0cnVlLCJ0aW1lIjo0NS4wfX19LHsiQWVyb2JpYyI6eyJlbmFibGUiOmZhbHNlLCJmb3JjZV9kZWZlbnNpdmUiOmZhbHNlLCJwaXRjaCI6dHJ1ZSwieWF3Ijp0cnVlLCJ+Zm9yY2VfZGVmZW5zaXZlIjp7Im1vZGUiOiJBbHdheXMgT24iLCJ3b3JrIjp0cnVlfSwifnBpdGNoIjp7ImN5Y2xpbmdfbW9kZSI6IkJhc2ljIiwibW9kZSI6IlN3YXkiLCJvZmZzZXQiOjg5LjAsIm9mZnNldF8yIjo4OS4wLCJyYW5kb21pemF0aW9uIjo3LjAsInRpbWUiOjguMH0sIn55YXciOnsiZGVsYXkiOmZhbHNlLCJtb2RlIjoiU3BpbiIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6LTQxLjAsIm9mZnNldF9vdGhlciI6MTgwLjAsIm9mZnNldF9yIjo3OS4wLCJyYW5kb21pemF0aW9uIjozNC4wLCJ0aW1lIjo0NS4wLCJ0aW1lX290aGVyIjo3LjAsInl0eXBlIjoiTGVmdCAmIFJpZ2h0In19LCJBZXJvYmljKyI6eyJlbmFibGUiOnRydWUsImZvcmNlX2RlZmVuc2l2ZSI6dHJ1ZSwicGl0Y2giOnRydWUsInlhdyI6dHJ1ZSwifmZvcmNlX2RlZmVuc2l2ZSI6eyJtb2RlIjoiQWx3YXlzIE9uIiwid29yayI6dHJ1ZX0sIn5waXRjaCI6eyJjeWNsaW5nX21vZGUiOiJCYXNpYyIsIm1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0Ijo4OS4wLCJvZmZzZXRfMiI6NC4wLCJyYW5kb21pemF0aW9uIjowLjAsInRpbWUiOjUuMH0sIn55YXciOnsiZGVsYXkiOnRydWUsIm1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjotNDYuMCwib2Zmc2V0X290aGVyIjoxODAuMCwib2Zmc2V0X3IiOi00Ni4wLCJyYW5kb21pemF0aW9uIjowLjAsInRpbWUiOjQ1LjAsInRpbWVfb3RoZXIiOjUuMCwieXR5cGUiOiJMZWZ0ICYgUmlnaHQifX0sIkNyb3VjaGluZyI6eyJlbmFibGUiOnRydWUsImZvcmNlX2RlZmVuc2l2ZSI6ZmFsc2UsInBpdGNoIjp0cnVlLCJ5YXciOnRydWUsIn5mb3JjZV9kZWZlbnNpdmUiOnsibW9kZSI6IkFsd2F5cyBPbiIsIndvcmsiOnRydWV9LCJ+cGl0Y2giOnsiY3ljbGluZ19tb2RlIjoiQmFzaWMiLCJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6LTMzLjAsIm9mZnNldF8yIjo0Ni4wLCJyYW5kb21pemF0aW9uIjowLjAsInRpbWUiOjE4LjB9LCJ+eWF3Ijp7ImRlbGF5Ijp0cnVlLCJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6MTgwLjAsIm9mZnNldF9vdGhlciI6MTgwLjAsIm9mZnNldF9yIjotMTcwLjAsInJhbmRvbWl6YXRpb24iOjIwLjAsInRpbWUiOjIuMCwidGltZV9vdGhlciI6NS4wLCJ5dHlwZSI6IkxlZnQgJiBSaWdodCJ9fSwiRmFrZSBMYWciOnsiZW5hYmxlIjpmYWxzZSwiZm9yY2VfZGVmZW5zaXZlIjpmYWxzZSwicGl0Y2giOmZhbHNlLCJ5YXciOmZhbHNlLCJ+Zm9yY2VfZGVmZW5zaXZlIjp7Im1vZGUiOiJPbiBQZWVrIiwid29yayI6ZmFsc2V9LCJ+cGl0Y2giOnsiY3ljbGluZ19tb2RlIjoiQmFzaWMiLCJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfMiI6MC4wLCJyYW5kb21pemF0aW9uIjowLjAsInRpbWUiOjEuMH0sIn55YXciOnsiZGVsYXkiOmZhbHNlLCJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfbCI6MC4wLCJvZmZzZXRfb3RoZXIiOjEuMCwib2Zmc2V0X3IiOjAuMCwicmFuZG9taXphdGlvbiI6MC4wLCJ0aW1lIjoxLjAsInRpbWVfb3RoZXIiOjEuMCwieXR5cGUiOiJPZmZzZXQifX0sIkZyZWVzdGFuZGluZyI6eyJlbmFibGUiOnRydWUsImZvcmNlX2RlZmVuc2l2ZSI6ZmFsc2UsInBpdGNoIjp0cnVlLCJ5YXciOnRydWUsIn5mb3JjZV9kZWZlbnNpdmUiOnsibW9kZSI6Ik9uIFBlZWsiLCJ3b3JrIjpmYWxzZX0sIn5waXRjaCI6eyJjeWNsaW5nX21vZGUiOiJCYXNpYyIsIm1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0IjowLjAsIm9mZnNldF8yIjowLjAsInJhbmRvbWl6YXRpb24iOjI2LjAsInRpbWUiOjEuMH0sIn55YXciOnsiZGVsYXkiOmZhbHNlLCJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6MTgwLjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9vdGhlciI6MS4wLCJvZmZzZXRfciI6MC4wLCJyYW5kb21pemF0aW9uIjoyNC4wLCJ0aW1lIjoxLjAsInRpbWVfb3RoZXIiOjEuMCwieXR5cGUiOiJPZmZzZXQifX0sIkdsb2JhbCI6eyJlbmFibGUiOnRydWUsImZvcmNlX2RlZmVuc2l2ZSI6ZmFsc2UsInBpdGNoIjp0cnVlLCJ5YXciOnRydWUsIn5mb3JjZV9kZWZlbnNpdmUiOnsibW9kZSI6IkFsd2F5cyBPbiIsIndvcmsiOmZhbHNlfSwifnBpdGNoIjp7ImN5Y2xpbmdfbW9kZSI6IkJhc2ljIiwibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjAuMCwib2Zmc2V0XzIiOjAuMCwicmFuZG9taXphdGlvbiI6MC4wLCJ0aW1lIjoxLjB9LCJ+eWF3Ijp7ImRlbGF5IjpmYWxzZSwibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjAuMCwib2Zmc2V0X2wiOjAuMCwib2Zmc2V0X290aGVyIjoxLjAsIm9mZnNldF9yIjowLjAsInJhbmRvbWl6YXRpb24iOjAuMCwidGltZSI6MS4wLCJ0aW1lX290aGVyIjoxLjAsInl0eXBlIjoiT2Zmc2V0In19LCJNYW51YWwgTGVmdCI6eyJlbmFibGUiOmZhbHNlLCJmb3JjZV9kZWZlbnNpdmUiOmZhbHNlLCJwaXRjaCI6ZmFsc2UsInlhdyI6ZmFsc2UsIn5mb3JjZV9kZWZlbnNpdmUiOnsibW9kZSI6Ik9uIFBlZWsiLCJ3b3JrIjpmYWxzZX0sIn5waXRjaCI6eyJjeWNsaW5nX21vZGUiOiJCYXNpYyIsIm1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0IjowLjAsIm9mZnNldF8yIjowLjAsInJhbmRvbWl6YXRpb24iOjAuMCwidGltZSI6MS4wfSwifnlhdyI6eyJkZWxheSI6ZmFsc2UsIm1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9vdGhlciI6MS4wLCJvZmZzZXRfciI6MC4wLCJyYW5kb21pemF0aW9uIjowLjAsInRpbWUiOjEuMCwidGltZV9vdGhlciI6MS4wLCJ5dHlwZSI6Ik9mZnNldCJ9fSwiTWFudWFsIFJpZ2h0Ijp7ImVuYWJsZSI6ZmFsc2UsImZvcmNlX2RlZmVuc2l2ZSI6ZmFsc2UsInBpdGNoIjpmYWxzZSwieWF3IjpmYWxzZSwifmZvcmNlX2RlZmVuc2l2ZSI6eyJtb2RlIjoiT24gUGVlayIsIndvcmsiOmZhbHNlfSwifnBpdGNoIjp7ImN5Y2xpbmdfbW9kZSI6IkJhc2ljIiwibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjAuMCwib2Zmc2V0XzIiOjAuMCwicmFuZG9taXphdGlvbiI6MC4wLCJ0aW1lIjoxLjB9LCJ+eWF3Ijp7ImRlbGF5IjpmYWxzZSwibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjAuMCwib2Zmc2V0X2wiOjAuMCwib2Zmc2V0X290aGVyIjoxLjAsIm9mZnNldF9yIjowLjAsInJhbmRvbWl6YXRpb24iOjAuMCwidGltZSI6MS4wLCJ0aW1lX290aGVyIjoxLjAsInl0eXBlIjoiT2Zmc2V0In19LCJSdW5uaW5nIjp7ImVuYWJsZSI6ZmFsc2UsImZvcmNlX2RlZmVuc2l2ZSI6ZmFsc2UsInBpdGNoIjpmYWxzZSwieWF3IjpmYWxzZSwifmZvcmNlX2RlZmVuc2l2ZSI6eyJtb2RlIjoiT24gUGVlayIsIndvcmsiOmZhbHNlfSwifnBpdGNoIjp7ImN5Y2xpbmdfbW9kZSI6IkJhc2ljIiwibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjAuMCwib2Zmc2V0XzIiOjAuMCwicmFuZG9taXphdGlvbiI6MC4wLCJ0aW1lIjoxLjB9LCJ+eWF3Ijp7ImRlbGF5IjpmYWxzZSwibW9kZSI6IkRlZmF1bHQiLCJvZmZzZXQiOjAuMCwib2Zmc2V0X2wiOjAuMCwib2Zmc2V0X290aGVyIjoxLjAsIm9mZnNldF9yIjowLjAsInJhbmRvbWl6YXRpb24iOjAuMCwidGltZSI6MS4wLCJ0aW1lX290aGVyIjoxLjAsInl0eXBlIjoiT2Zmc2V0In19LCJTbmVha2luZyI6eyJlbmFibGUiOnRydWUsImZvcmNlX2RlZmVuc2l2ZSI6ZmFsc2UsInBpdGNoIjp0cnVlLCJ5YXciOnRydWUsIn5mb3JjZV9kZWZlbnNpdmUiOnsibW9kZSI6IkFsd2F5cyBPbiIsIndvcmsiOnRydWV9LCJ+cGl0Y2giOnsiY3ljbGluZ19tb2RlIjoiUmVzZXQiLCJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6LTEwLjAsIm9mZnNldF8yIjowLjAsInJhbmRvbWl6YXRpb24iOjEwMC4wLCJ0aW1lIjo5LjB9LCJ+eWF3Ijp7ImRlbGF5Ijp0cnVlLCJtb2RlIjoiRnJlZXN0YW5kIiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjotOTAuMCwib2Zmc2V0X290aGVyIjo3MC4wLCJvZmZzZXRfciI6OTAuMCwicmFuZG9taXphdGlvbiI6MjAuMCwidGltZSI6MzUuMCwidGltZV9vdGhlciI6My4wLCJ5dHlwZSI6IkxlZnQgJiBSaWdodCJ9fSwiU3RhbmRpbmciOnsiZW5hYmxlIjp0cnVlLCJmb3JjZV9kZWZlbnNpdmUiOmZhbHNlLCJwaXRjaCI6dHJ1ZSwieWF3IjpmYWxzZSwifmZvcmNlX2RlZmVuc2l2ZSI6eyJtb2RlIjoiQWx3YXlzIE9uIiwid29yayI6dHJ1ZX0sIn5waXRjaCI6eyJjeWNsaW5nX21vZGUiOiJCYXNpYyIsIm1vZGUiOiJTd2F5Iiwib2Zmc2V0IjotODkuMCwib2Zmc2V0XzIiOjUyLjAsInJhbmRvbWl6YXRpb24iOjEwMC4wLCJ0aW1lIjo0NS4wfSwifnlhdyI6eyJkZWxheSI6ZmFsc2UsIm1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9vdGhlciI6MS4wLCJvZmZzZXRfciI6MC4wLCJyYW5kb21pemF0aW9uIjowLjAsInRpbWUiOjEuMCwidGltZV9vdGhlciI6MS4wLCJ5dHlwZSI6Ik9mZnNldCJ9fSwiV2Fsa2luZyI6eyJlbmFibGUiOnRydWUsImZvcmNlX2RlZmVuc2l2ZSI6ZmFsc2UsInBpdGNoIjp0cnVlLCJ5YXciOnRydWUsIn5mb3JjZV9kZWZlbnNpdmUiOnsibW9kZSI6IkFsd2F5cyBPbiIsIndvcmsiOnRydWV9LCJ+cGl0Y2giOnsiY3ljbGluZ19tb2RlIjoiQmFzaWMiLCJtb2RlIjoiRGVmYXVsdCIsIm9mZnNldCI6MC4wLCJvZmZzZXRfMiI6MC4wLCJyYW5kb21pemF0aW9uIjowLjAsInRpbWUiOjEuMH0sIn55YXciOnsiZGVsYXkiOnRydWUsIm1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjotNzUuMCwib2Zmc2V0X290aGVyIjoxLjAsIm9mZnNldF9yIjo5NS4wLCJyYW5kb21pemF0aW9uIjo2LjAsInRpbWUiOjIuMCwidGltZV9vdGhlciI6MS4wLCJ5dHlwZSI6IkxlZnQgJiBSaWdodCJ9fX0seyJkZWZlbnNpdmUiOnsiZmFrZV9mbGljayI6ZmFsc2UsIn5mYWtlX2ZsaWNrIjp7ImZyZWVzdGFuZCI6ZmFsc2UsIm1vZGUiOiJGYXN0In19LCJzZXR0aW5ncyI6eyJhdXRvX2JyZWFrX2xjIjpmYWxzZSwiZmFzdF9sYWRkZXIiOnRydWUsImxhZ19leHBsb2l0IjpmYWxzZSwibWFudWFsIjp7ImZvcndhcmQiOjAuMCwibGVmdCI6OTAuMCwibV9yZXNldCI6MC4wLCJtb2RlIjoiQmFzaWMiLCJyaWdodCI6NjcuMH0sInNhZmVfaGVhZCI6dHJ1ZSwifnNhZmVfaGVhZCI6eyJkZWZlbnNpdmUiOmZhbHNlLCJ3b3JrIjpbMS4wLCJ+Il19fX0seyJhaW1ib3QiOnsiYWlfcGVlayI6ZmFsc2UsImRlZmVuc2l2ZV9yZXNvIjpmYWxzZSwiZG9ybWFudF9haW1ib3QiOmZhbHNlLCJwcmVkaWN0IjpmYWxzZX0sIm1pc2MiOnsiYW5pbWF0aW9ucyI6dHJ1ZSwiYXV0b19uYWRlX3JlbGVhc2UiOmZhbHNlLCJjbGFudGFnIjpmYWxzZSwic3VwZXJfdG9zcyI6dHJ1ZSwidHJhc2h0YWxrIjpmYWxzZSwidW5sb2NrX3BpbmciOmZhbHNlLCJ+YW5pbWF0aW9ucyI6eyJhaXIiOjMuMCwiZXh0cmEiOlsxLjAsIn4iXSwiZ3JvdW5kIjo0LjB9LCJ+dHJhc2h0YWxrIjp7IndvcmsiOlsifiJdfX0sInNlbGVjdCI6eyJ0YWIiOjEuMH0sInZpc3VhbHMiOnsiYW5pbWF0ZWRfem9vbSI6dHJ1ZSwiYXJyb3dzIjp0cnVlLCJhc3BlY3QiOmZhbHNlLCJjcm9zc2hhaXIiOmZhbHNlLCJjdXN0b21fc2NvcGUiOnRydWUsImhpdG1hcmtlciI6ZmFsc2UsIm1pbl9kbWciOnRydWUsInNpZGVfaW5kaWNhdG9ycyI6ZmFsc2UsInZpZXdtb2RlbCI6dHJ1ZSwifmFuaW1hdGVkX3pvb20iOnsiZm92IjoxNS4wLCJzcGVlZCI6MTIuMH0sIn5hcnJvd3MiOnsic3R5bGUiOiJNb2Rlcm4ifSwifmFzcGVjdCI6eyJyYXRpbyI6MTY1LjB9LCJ+Y3Jvc3NoYWlyIjp7InN0eWxlIjoiRGVmYXVsdCJ9LCJ+Y3VzdG9tX3Njb3BlIjp7ImV4Y2x1ZGUiOlsifiJdLCJnYXAiOjUuMCwibGVuZ3RoIjo0MC4wfSwifm1pbl9kbWciOnsic3R5bGUiOiJPbiBIb3RrZXkifSwifnNpZGVfaW5kaWNhdG9ycyI6eyJlbGVtZW50cyI6WyJ+Il0sInN0eWxlIjoiQ1M6R08ifSwifnZpZXdtb2RlbCI6eyJmb3YiOjcxLjAsIngiOi0xMC4wLCJ5IjotNTIuMCwieiI6MC4wfX0sIndpZGdldHMiOnsiZXZlbnRfbG9nZ2VyIjp7Imx0eXBlIjpbMS4wLDIuMCwifiJdfSwic2VsZWN0IjpbMS4wLDIuMCwzLjAsNC4wLCJ+Il0sIndhdGVybWFyayI6eyJlbGVtZW50cyI6WyJ+Il0sIm5pY2tuYW1lIjoiTmV2ZXJsb3NlIiwicG9zaXRpb24iOiJVcHBlci1SaWdodCJ9fX0seyJjb2xvciI6WyJHcmFkaWVudCIsIiM3RkZGRDQ2MyIsIiM5NDdGRkZGRiIsIiNGRjdGQUFGRiIsIiNGRjRDODhGRiIsIn4iXSwic3R5bGUiOiJEZWZhdWx0In1d";
v15.config = {
    update_value = function(v84)
        -- upvalues: v83 (ref)
        local v85 = "\a{Link Active}" .. v83.db.config[v84][1];
        for v86, v87 in ipairs(v83.db.config) do
            v83.db.menu[v86] = v87[1];
        end;
        v83.db.menu[v84] = v85;
    end, 
    create = function(v88)
        -- upvalues: v83 (ref), l_common_0 (ref), l_db_0 (ref)
        if type(v88) ~= "string" then
            return;
        elseif v88 == nil or v88 == "" or v88 == " " then
            return;
        else
            for v89 = #v83.db.menu, 1, -1 do
                if v83.db.menu[v89] == v88 then
                    l_common_0.add_notify("emberlash", "Change config name.");
                    return;
                end;
            end;
            local v90 = {
                [1] = nil, 
                [2] = "", 
                [1] = v88
            };
            table.insert(v83.db.config, v90);
            table.insert(v83.db.menu, v88);
            l_db_0.emberlash_configuration_list_999666112 = v83.db;
            return;
        end;
    end, 
    save = function(v91)
        -- upvalues: l_common_0 (ref), v83 (ref), v13 (ref), l_db_0 (ref)
        if v91 == 1 then
            l_common_0.add_notify("emberlash", "You can't save this config.");
            return;
        else
            local v92 = v83.setup:save();
            v83.db.config[v91][2] = v13.encode(json.stringify(v92));
            cvar.play:call("ambient\\tones\\elev1");
            l_db_0.emberlash_configuration_list_999666112 = v83.db;
            return;
        end;
    end, 
    load = function(v93)
        -- upvalues: v83 (ref), l_common_0 (ref), v13 (ref)
        if v83.db.config[v93][2] == nil or v83.db.config[v93][2] == "" then
            l_common_0.add_notify("emberlash", "Your config is empty.");
            return;
        elseif #v83.db.config < v93 then
            print(string.format("error[data_base[%s]]", v93));
            return;
        else
            v83.setup:load(json.parse(v13.decode(v83.db.config[v93][2])));
            cvar.play:call("ambient\\tones\\elev1");
            return;
        end;
    end, 
    load_aa = function(v94)
        -- upvalues: v83 (ref), l_common_0 (ref), v13 (ref)
        if v83.db.config[v94][2] == nil or v83.db.config[v94][2] == "" then
            l_common_0.add_notify("emberlash", "Your config is empty.");
            return;
        elseif #v83.db.config < v94 then
            print(string.format("error[data_base[%s]]", v94));
            return;
        else
            v83.setup:load(json.parse(v13.decode(v83.db.config[v94][2])), 1);
            v83.setup:load(json.parse(v13.decode(v83.db.config[v94][2])), 2);
            return;
        end;
    end, 
    delete = function(v95)
        -- upvalues: l_common_0 (ref), v83 (ref), l_db_0 (ref)
        if v95 == 1 then
            l_common_0.add_notify("emberlash", "You can't delete this config.");
            return;
        else
            local v96 = v83.db.config[v95][1];
            for v97 = #v83.db.config, 1, -1 do
                if v83.db.config[v97][1] == v96 then
                    table.remove(v83.db.config, v97);
                    table.remove(v83.db.menu, v97);
                end;
            end;
            l_db_0.emberlash_configuration_list_999666112 = v83.db;
            return;
        end;
    end
};
v22.configuration = {
    create = v22.tab.main.configuration:button("\v\f<folder-plus>", function()
        -- upvalues: v15 (ref), v22 (ref), v83 (ref)
        v15.config.create(v22.configuration.name:get());
        v22.configuration.list:update(v83.db.menu);
    end, true, "Create Config."), 
    import = v22.tab.main.configuration:button("\v\f<file-import>", function()
        -- upvalues: v22 (ref), l_common_0 (ref), v83 (ref), v13 (ref), v12 (ref)
        if v22.configuration.list:get() == 1 then
            l_common_0.add_notify("emberlash", "You can't import in that config.");
            return;
        else
            v83.setup:load(json.parse(v13.decode(v12.get())));
            cvar.play:call("ambient\\tones\\elev1");
            return;
        end;
    end, true, "Import Config."), 
    name = v22.tab.main.configuration:input("\nInput", l_common_0.get_config_name()), 
    list = v22.tab.main.configuration:list("\nConfiguration List", v83.db.menu), 
    load = v22.tab.main.configuration:button("\v\f<loader>", function()
        -- upvalues: v22 (ref), v15 (ref), v83 (ref), l_common_0 (ref)
        local v98 = v22.configuration.list:get();
        if v98 then
            v15.config.update_value(v98);
            v15.config.load(v98);
            v22.configuration.list:update(v83.db.menu);
        else
            l_common_0.add_notify("emberlash", "No config selected to load.");
        end;
    end, true, "Load Config."), 
    load_aa = v22.tab.main.configuration:button("\v\f<shield>", function()
        -- upvalues: v22 (ref), v15 (ref), l_common_0 (ref), v83 (ref)
        local v99 = v22.configuration.list:get();
        if v99 then
            v15.config.load_aa(v99);
            l_common_0.add_notify("emberlash", "Successfully loaded anti-aim from selected config.");
            v22.configuration.list:update(v83.db.menu);
        else
            l_common_0.add_notify("emberlash", "No config selected to load.");
        end;
    end, false, "Load AA Only."), 
    save = v22.tab.main.configuration:button("\v\f<floppy-disk>", function()
        -- upvalues: v22 (ref), v15 (ref), l_common_0 (ref)
        local v100 = v22.configuration.list:get();
        if v100 then
            v15.config.save(v100);
        else
            l_common_0.add_notify("emberlash", "No config selected to save.");
        end;
    end, true, "Save Config."), 
    export = v22.tab.main.configuration:button("\v\f<file-export>", function()
        -- upvalues: v22 (ref), l_common_0 (ref), v12 (ref), v13 (ref), v83 (ref)
        if v22.configuration.list:get() == 1 then
            l_common_0.add_notify("emberlash", "You can't export this config.");
            return;
        else
            v12.set(v13.encode(json.stringify(v83.setup:save())));
            cvar.play:call("ambient\\tones\\elev1");
            return;
        end;
    end, true, "Export Config."), 
    delete = v22.tab.main.configuration:button("\v\f<trash>", function()
        -- upvalues: v22 (ref), v15 (ref), v83 (ref), l_common_0 (ref)
        local v101 = v22.configuration.list:get();
        if v101 then
            v15.config.delete(v101);
            v22.configuration.list:update(v83.db.menu);
        else
            l_common_0.add_notify("emberlash", "No config selected to delete.");
        end;
    end, true, "Delete Config.")
};
v22.accent = {
    color = v22.tab.main.accent:color_picker("\v\f<droplet>\r    Accent Color", {
        Gradient = {
            color(127, 255, 212, 255), 
            color(148, 127, 255, 255), 
            color(255, 127, 170, 255), 
            color(255, 76, 136, 255)
        }, 
        Rainbow = {
            color(222, 200, 255, 255)
        }, 
        ["\208\161ustom"] = {
            color(222, 200, 255, 255)
        }
    }), 
    style = v22.tab.main.accent:combo("Style", {
        [1] = "Default", 
        [2] = "Modern"
    })
};
v22.accent.style:disabled(false);
v22.features = {
    select = {
        tab = v22.tab.features.select:list("\nSelect Tab #2", {
            [1] = "\v\f<wave-sine>\r    Aimbot", 
            [2] = "\v\f<bars-sort>\r      Settings", 
            [3] = "\v\f<transporter>\r     Defensive"
        })
    }, 
    aimbot = {
        predict = v22.tab.features.aim:switch("\v\f<backward>\r   Predict Enemies"), 
        defensive_reso = v22.tab.features.aim:switch("\v\f<gun-squirt>\r   Defensive Resolver", false, function(v102)
            return {
                select = v102:selectable("\nWork On", {
                    [1] = "Pitch", 
                    [2] = "Yaw"
                })
            }, true;
        end), 
        dormant_aimbot = v22.tab.features.aim:switch("\v\f<crosshairs>\r   Dormant Aimbot"), 
        ai_peek = v22.tab.features.aim:switch("\v\f<face-glasses>\r   AI Peek")
    }, 
    widgets = {
        select = v22.tab.main.widgets_t:listable("\nWidgets", {
            [1] = "\v\f<copyright>\r   Watermark", 
            [2] = "\v\f<message>\r   Event Logger", 
            [3] = "\v\f<ban-bug>\r   Debug Panel", 
            [4] = "\v\f<brake-warning>\r   Grenade Warning"
        }), 
        watermark = v22.tab.main.widgets:label("Watermark", false, function(v103)
            return {
                position = v103:combo("\nWatermark Position", {
                    [1] = "Upper-Right", 
                    [2] = "Bottom-Right", 
                    [3] = "Bottom"
                }), 
                elements = v103:listable("\nWatermark Elements", {
                    [1] = "Nickname", 
                    [2] = "Frames Per Second", 
                    [3] = "Ping", 
                    [4] = "Tickrate", 
                    [5] = "Time"
                }), 
                nickname = v103:combo("\nWatermark Nickname", {
                    [1] = "Neverlose", 
                    [2] = "Steam", 
                    [3] = "Custom"
                })
            };
        end), 
        event_logger = v22.tab.main.widgets:label("Event Logger", false, function(v104)
            return {
                ltype = v104:listable("\nLogging Type", {
                    [1] = "Upper-Left", 
                    [2] = "In Console"
                })
            };
        end)
    }, 
    visuals = {
        crosshair = v22.tab.main.visuals:switch("\v\f<triangle>\r   Crosshair", false, function(v105)
            return {
                style = v105:combo("\nCrosshair Style", {
                    [1] = "Default", 
                    [2] = "Modern", 
                    [3] = "Predict"
                })
            }, true;
        end), 
        custom_scope = v22.tab.main.visuals:switch("\v\f<grip-lines>\r   Scope", false, function(v106)
            return {
                gap = v106:slider("\nGap", 0, 100, 10, 1, "x"), 
                length = v106:slider("\nLength", 6, 200, 11, 1, "w"), 
                exclude = v106:selectable("Exclude Scope Lines", {
                    [1] = "Left", 
                    [2] = "Right", 
                    [3] = "Upper", 
                    [4] = "Bottom"
                })
            }, true;
        end), 
        min_dmg = v22.tab.main.visuals:switch("\v\f<raindrops>\r   Damage", false, function(v107)
            return {
                style = v107:combo("\nDamage Style", {
                    [1] = "On Hotkey", 
                    [2] = "Always On"
                })
            }, true;
        end), 
        arrows = v22.tab.main.visuals:switch("\v\f<arrows-left-right>\r   Arrows", false, function(v108)
            return {
                style = v108:combo("\nManual Style", {
                    [1] = "Default", 
                    [2] = "Modern"
                })
            }, true;
        end), 
        animated_zoom = v22.tab.main.visuals:switch("\v\f<magnifying-glass>\r   Animated Zoom", false, function(v109)
            return {
                fov = v109:slider("\nZoom FOV", 5, 70, 10, 1, "%"), 
                speed = v109:slider("\v\f<timer>\r   Speed", 6, 24, 12, 1, "ms")
            }, true;
        end), 
        aspect = v22.tab.main.visuals:switch("\v\f<expand-wide>\r   Aspect Ratio", false, function(v110)
            return {
                ratio = v110:slider("\nRatio", 80, 200, 178, 0.01, "x")
            }, true;
        end), 
        viewmodel = v22.tab.main.visuals:switch("\v\f<street-view>\r   Viewmodel", false, function(v111)
            return {
                fov = v111:slider("\nViewmodel FOV", 0, 120, 68, 1, function(v112)
                    if v112 == 68 then
                        return "Default";
                    else
                        return;
                    end;
                end), 
                x = v111:slider("\nViewmodel X", -100, 100, 0, 0.1, function(v113)
                    if v113 == 0 then
                        return "Center";
                    else
                        return v113 * 0.1 .. "u";
                    end;
                end), 
                y = v111:slider("\nViewmodel Y", -100, 100, 0, 0.1, function(v114)
                    if v114 == 0 then
                        return "Center";
                    else
                        return v114 * 0.1 .. "u";
                    end;
                end), 
                z = v111:slider("\nViewmodel Z", -100, 100, 0, 0.1, function(v115)
                    if v115 == 0 then
                        return "Center";
                    else
                        return v115 * 0.1 .. "u";
                    end;
                end)
            }, true;
        end), 
        side_indicators = v22.tab.main.visualstwo:switch("\v\f<eye-evil>   Lilith\r Indicators", false, function(v116)
            return {
                style = v116:combo("\nIndicators Style", {
                    [1] = "CS:GO", 
                    [2] = "CS2"
                }), 
                elements = v116:listable("\nSelect Indicators", {
                    [1] = "Double Tap", 
                    [2] = "Hide Shots", 
                    [3] = "Ping Spike", 
                    [4] = "Minimum Damage Override", 
                    [5] = "Freestanding", 
                    [6] = "Dormant Aimbot", 
                    [7] = "Force Safe Point", 
                    [8] = "Force Body Aim", 
                    [9] = "Hit Rate"
                })
            }, true;
        end), 
        hitmarker = v22.tab.main.visualstwo:switch("\v\f<sparkles>\r   Hitmarker", false)
    }, 
    misc = {
        unlock_ping = v22.tab.main.misc:slider("\v\f<wifi>\r   Fake Latency", 0, 200, 0, nil, "ms"), 
        super_toss = v22.tab.main.misc:switch("\v\f<feather>\r   Super Toss"), 
        auto_nade_release = v22.tab.main.misc:switch("\v\f<lasso-sparkles>\r   Automatic Grenade Release", false, function(v117)
            return {
                hp = v117:slider("\nHP Release", 1, 90, 10, nil, "hp")
            }, true;
        end), 
        clantag = v22.tab.main.misctwo:switch("\v\f<user-tag>\r   Clan Tag Spammer"), 
        trashtalk = v22.tab.main.misctwo:switch("\v\f<comments>\r   Trash Talk", false, function(v118)
            return {
                work = v118:selectable("\nType", {
                    [1] = "On Kill", 
                    [2] = "On Death"
                })
            }, true;
        end), 
        animations = v22.tab.main.miscthree:switch("\v\f<bone-break>\r   Animations", false, function(v119)
            return {
                ground = v119:list("On Ground", {
                    [1] = "Disabled", 
                    [2] = "Static", 
                    [3] = "Jitter", 
                    [4] = "Alternative Jitter", 
                    [5] = "Allah"
                }), 
                air = v119:list("In Air", {
                    [1] = "Disabled", 
                    [2] = "Static", 
                    [3] = "Jitter", 
                    [4] = "Allah"
                }), 
                extra = v119:listable("Extra Animations", {
                    [1] = "Body Lean", 
                    [2] = "Zero Pitch On Landing"
                })
            }, true;
        end)
    }
};
local function v120()
    -- upvalues: v22 (ref)
    if v22.features.select.tab:get() == 1 then
        v22.features.select.tab:update({
            [1] = "\a{Link Active}" .. ui.get_icon("wave-sine") .. "\aDEFAULT    Aimbot", 
            [2] = ui.get_icon("bars-sort") .. "      Settings", 
            [3] = ui.get_icon("transporter") .. "     Defensive"
        });
    elseif v22.features.select.tab:get() == 2 then
        v22.features.select.tab:update({
            [1] = ui.get_icon("wave-sine") .. "    Aimbot", 
            [2] = "\a{Link Active}" .. ui.get_icon("bars-sort") .. "\aDEFAULT      Settings", 
            [3] = ui.get_icon("transporter") .. "     Defensive"
        });
    elseif v22.features.select.tab:get() == 3 then
        v22.features.select.tab:update({
            [1] = ui.get_icon("wave-sine") .. "    Aimbot", 
            [2] = ui.get_icon("bars-sort") .. "      Settings", 
            [3] = "\a{Link Active}" .. ui.get_icon("transporter") .. "\aDEFAULT     Defensive"
        });
    end;
end;
v22.features.select.tab:set_event("render", v120, function(_)
    return true;
end);
v22.antiaim = {
    settings = {
        manual = v22.tab.features.settings:label("\v\f<people-arrows>\r   Manual Yaw Base", false, function(v122)
            return {
                mode = v122:combo("Hotkey Mode", {
                    [1] = "Basic", 
                    [2] = "Fast"
                }), 
                left = v122:hotkey("\v\f<left>\r   Left"), 
                right = v122:hotkey("\v\f<right>\r   Right"), 
                forward = v122:hotkey("\v\f<up>\r   Forward"), 
                m_reset = v122:hotkey("\v\f<trash-can-arrow-up>\r   Reset")
            };
        end), 
        safe_head = v22.tab.features.settings:switch("\v\f<helmet-safety>\r   Safe Head", false, function(v123)
            return {
                work = v123:listable("\nWork", {
                    [1] = "On Knife", 
                    [2] = "On Zeus", 
                    [3] = "On Height Advantage"
                }), 
                defensive = v123:switch("\v\f<shield-exclamation>\r   Defensive")
            }, true;
        end), 
        fast_ladder = v22.tab.features.settings:switch("\v\f<water-ladder>\r   Fast Ladder"), 
        auto_break_lc = v22.tab.features.settings:switch("\v\f<bolt-auto>\r   Automatic Discharge"), 
        lag_exploit = v22.tab.features.settings:switch("\v\f<head-side-virus>\r   Air Lag Exploit")
    }, 
    defensive = {
        fake_flick = v22.tab.features.defensive_s:switch("\v\f<face-awesome>\r   Fake Flick", false, function(v124)
            return {
                mode = v124:combo("Mode", {
                    [1] = "Fast", 
                    [2] = "Slow"
                }), 
                freestand = v124:switch("Freestand Inverter")
            };
        end, "This Exploit Is \a[red]Bannable\r On \a[orange]Unmatched!")
    }
};
v22.features.aimbot.predict:disabled(false);
v22.lock(v22.features.aimbot.defensive_reso);
v22.features.aimbot.dormant_aimbot:disabled(false);
v22.features.aimbot.ai_peek:disabled(false);
v22.features.widgets.watermark:disabled(false);
v22.features.visuals.crosshair:disabled(false);
v22.features.visuals.hitmarker:disabled(false);
v22.features.misc.auto_nade_release:disabled(false);
v22.antiaim.settings.auto_break_lc:disabled(false);
v22.lock(v22.antiaim.defensive.fake_flick);
v10.traverse({
    [1] = v22.user
}, function(v125)
    -- upvalues: v22 (ref)
    v125:depend({
        [1] = nil, 
        [2] = 1, 
        [1] = v22.select.tab
    });
end);
v22.user.lilith_ad:depend({
    [1] = v22.user.lilith_ad, 
    [2] = function()
        -- upvalues: v22 (ref)
        return v22.build == "Renewed" or nil;
    end
});
v22.info.wip:depend({
    [1] = nil, 
    [2] = 1, 
    [1] = v22.select.tab
}, {
    [1] = nil, 
    [2] = 1, 
    [1] = v22.select.tab_second
});
v22.info.discord:depend({
    [1] = nil, 
    [2] = 1, 
    [1] = v22.select.tab
});
v10.traverse({
    [1] = v22.info.other
}, function(v126)
    -- upvalues: v22 (ref)
    v126:depend({
        [1] = nil, 
        [2] = 1, 
        [1] = v22.select.tab
    }, {
        [1] = nil, 
        [2] = 1, 
        [1] = v22.select.tab_second
    });
end);
v10.traverse({
    [1] = v22.info.other.powrot
}, function(v127)
    -- upvalues: v22 (ref)
    v127:depend({
        [1] = nil, 
        [2] = 1, 
        [1] = v22.info.other.socials
    });
end);
v10.traverse({
    [1] = v22.info.other.lordmouse
}, function(v128)
    -- upvalues: v22 (ref)
    v128:depend({
        [1] = nil, 
        [2] = 2, 
        [1] = v22.info.other.socials
    });
end);
v10.traverse({
    [1] = v22.configuration
}, function(v129)
    -- upvalues: v22 (ref)
    v129:depend({
        [1] = nil, 
        [2] = 1, 
        [1] = v22.select.tab
    }, {
        [1] = nil, 
        [2] = 2, 
        [1] = v22.select.tab_second
    });
end);
v22.select.tab_second:depend({
    [1] = nil, 
    [2] = 1, 
    [1] = v22.select.tab
});
v10.traverse({
    [1] = v22.features.aimbot
}, function(v130)
    -- upvalues: v22 (ref)
    v130:depend({
        [1] = nil, 
        [2] = 1, 
        [1] = v22.features.select.tab
    });
end);
v10.traverse({
    [1] = v22.antiaim.settings
}, function(v131)
    -- upvalues: v22 (ref)
    v131:depend({
        [1] = nil, 
        [2] = 2, 
        [1] = v22.features.select.tab
    });
end);
v10.traverse({
    [1] = v22.antiaim.defensive
}, function(v132)
    -- upvalues: v22 (ref)
    v132:depend({
        [1] = nil, 
        [2] = 3, 
        [1] = v22.features.select.tab
    });
end);
v22.select.tab_third:depend({
    [1] = nil, 
    [2] = 2, 
    [1] = v22.select.tab
});
v10.traverse({
    [1] = v22.accent, 
    [2] = v22.features.widgets
}, function(v133)
    -- upvalues: v22 (ref)
    v133:depend({
        [1] = nil, 
        [2] = 2, 
        [1] = v22.select.tab
    }, {
        [1] = nil, 
        [2] = 1, 
        [1] = v22.select.tab_third
    });
end);
v22.features.widgets.watermark:depend({
    [1] = nil, 
    [2] = 1, 
    [1] = v22.features.widgets.select
});
v22.features.widgets.event_logger:depend({
    [1] = nil, 
    [2] = 2, 
    [1] = v22.features.widgets.select
});
v10.traverse({
    [1] = v22.features.visuals
}, function(v134)
    -- upvalues: v22 (ref)
    v134:depend({
        [1] = nil, 
        [2] = 2, 
        [1] = v22.select.tab
    }, {
        [1] = nil, 
        [2] = 2, 
        [1] = v22.select.tab_third
    });
end);
v10.traverse({
    [1] = v22.features.misc
}, function(v135)
    -- upvalues: v22 (ref)
    v135:depend({
        [1] = nil, 
        [2] = 3, 
        [1] = v22.select.tab
    });
end);
v17.conditions = {
    [1] = "Global", 
    [2] = "Standing", 
    [3] = "Running", 
    [4] = "Walking", 
    [5] = "Crouching", 
    [6] = "Sneaking", 
    [7] = "Aerobic", 
    [8] = "Aerobic+", 
    [9] = "Manual Left", 
    [10] = "Manual Right", 
    [11] = "Fake Lag", 
    [12] = "Freestanding"
};
v17.state = "Global";
v22.conditions = {};
v22.defensive = {};
v17.builder = {
    preset = v22.tab.features.preset:list("\nMode", {
        [1] = " \v\f<person-seat>\r     Builder", 
        [2] = "\v\f<stars>\r     Presets"
    }), 
    state = v22.tab.features.builder:combo(" \v\f<person-walking>\r    Condition", v17.conditions, false, function(v136)
        -- upvalues: v10 (ref), v22 (ref), v17 (ref), v12 (ref), v13 (ref)
        return {
            copy = v136:button("    \f<copy>   Copy    ", function()
                -- upvalues: v10 (ref), v22 (ref), v17 (ref), v12 (ref), v13 (ref)
                local v137 = v10.setup(v22.conditions[v17.builder.state:get()], true);
                if v22.features.select.tab:get() == 3 then
                    v137 = v10.setup(v22.defensive[v17.builder.state:get()], true);
                end;
                v12.set(v13.encode(json.stringify(v137.save(v137))));
                cvar.play:call("ambient\\tones\\elev1");
            end, true), 
            paste = v136:button("    \f<paste>   Paste    ", function()
                -- upvalues: v10 (ref), v22 (ref), v17 (ref), v13 (ref), v12 (ref)
                local v138 = v10.setup(v22.conditions[v17.builder.state:get()], true);
                if v22.features.select.tab:get() == 3 then
                    v138 = v10.setup(v22.defensive[v17.builder.state:get()], true);
                end;
                v138.load(v138, json.parse(v13.decode(v12.get())));
                cvar.play:call("ambient\\tones\\elev1");
            end, true), 
            reset = v136:button("    \aFF3B3BFF\f<trash>   Reset    ", function()
                -- upvalues: v10 (ref), v22 (ref), v17 (ref), v13 (ref)
                local v139 = v10.setup(v22.conditions[v17.builder.state:get()], true);
                local v140 = "eyJib2R5X3lhdyI6ZmFsc2UsImVuYWJsZSI6ZmFsc2UsIm1vZGlmaWVyIjoiRGlzYWJsZWQiLCJvZmZzZXQiOjAuMCwib2Zmc2V0X2wiOjAuMCwib2Zmc2V0X3IiOjAuMCwib2Zmc2V0X3JhbmRvbWl6YXRpb24iOjAuMCwieWF3X3R5cGUiOiJPZmZzZXQiLCJ+Ym9keV95YXciOnsiZnJlZXN0YW5kaW5nIjoiT2ZmIiwibGVmdF9saW1pdCI6NjAuMCwib3B0aW9ucyI6WyJ+Il0sInJpZ2h0X2xpbWl0Ijo2MC4wfSwifm1vZGlmaWVyIjp7Im1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0IjowLjAsInJhbmRvbWl6YXRpb24iOjAuMH0sIn55YXdfdHlwZSI6eyJiYXNlIjoiTG9jYWwgVmlldyIsImRlbGF5IjpmYWxzZSwidGltZSI6MS4wfX0=";
                if v22.features.select.tab:get() == 3 then
                    v139 = v10.setup(v22.defensive[v17.builder.state:get()], true);
                    v140 = "eyJlbmFibGUiOmZhbHNlLCJmb3JjZV9kZWZlbnNpdmUiOmZhbHNlLCJwaXRjaCI6ZmFsc2UsInlhdyI6ZmFsc2UsIn5mb3JjZV9kZWZlbnNpdmUiOnsibW9kZSI6Ik9uIFBlZWsiLCJ3b3JrIjpmYWxzZX0sIn5waXRjaCI6eyJjeWNsaW5nX21vZGUiOiJCYXNpYyIsIm1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0IjowLjAsIm9mZnNldF8yIjowLjAsInJhbmRvbWl6YXRpb24iOjAuMCwidGltZSI6MS4wfSwifnlhdyI6eyJkZWxheSI6ZmFsc2UsIm1vZGUiOiJEZWZhdWx0Iiwib2Zmc2V0IjowLjAsIm9mZnNldF9sIjowLjAsIm9mZnNldF9yIjowLjAsInJhbmRvbWl6YXRpb24iOjAuMCwidGltZSI6MS4wLCJ5dHlwZSI6Ik9mZnNldCJ9fQ==";
                end;
                v139.load(v139, json.parse(v13.decode(v140)));
                cvar.play:call("ambient\\tones\\elev1");
            end, true)
        };
    end)
};
v17.preset = {
    coming_soon = v22.tab.features.presets:list("\nPresets", {
        [1] = "\f<file-exclamation>   Coming Soon..."
    })
};
v120 = function()
    -- upvalues: v17 (ref)
    if v17.builder.preset:get() == 1 then
        v17.builder.preset:update({
            [1] = "\a{Link Active} " .. ui.get_icon("person-seat") .. "\aDEFAULT     Builder", 
            [2] = ui.get_icon("stars") .. "     Presets"
        });
    elseif v17.builder.preset:get() == 2 then
        v17.builder.preset:update({
            [1] = " " .. ui.get_icon("person-seat") .. "     Builder", 
            [2] = "\a{Link Active}" .. ui.get_icon("stars") .. "\aDEFAULT     Presets"
        });
    end;
end;
v17.builder.preset:set_event("render", v120, function(_)
    return true;
end);
for _, v143 in ipairs(v17.conditions) do
    do
        local l_v143_0 = v143;
        v22.conditions[l_v143_0] = {
            enable = v22.tab.features.builder:switch("\v\f<toggle-on>    " .. l_v143_0), 
            yaw_type = v22.tab.features.yaw:combo("\v\f<arrows-repeat>\r    Type\n" .. l_v143_0, {
                [1] = "Offset", 
                [2] = "Left & Right"
            }, false, function(v145)
                -- upvalues: l_v143_0 (ref)
                return {
                    base = v145:combo("Base\n" .. l_v143_0, {
                        [1] = "Local View", 
                        [2] = "At Target"
                    }), 
                    delay = v145:switch("\v\f<calendar-clock>\r   Delay\n" .. l_v143_0), 
                    time = v145:slider("\v\f<timer>\r   Time\n" .. l_v143_0, 1, 45, 1, nil, "ms")
                };
            end), 
            offset = v22.tab.features.yaw:slider("\v\f<arrow-up>\r      Offset\n" .. l_v143_0, -180, 180, 0, nil, "\194\176"), 
            offset_l = v22.tab.features.yaw:slider("\v\f<arrow-left>\r     Left Offset\n" .. l_v143_0, -180, 180, 0, nil, "\194\176"), 
            offset_r = v22.tab.features.yaw:slider("\v\f<arrow-right>\r     Right Offset\n" .. l_v143_0, -180, 180, 0, nil, "\194\176"), 
            offset_randomization = v22.tab.features.yaw:slider("\v\f<shuffle>\r     Randomization\n" .. l_v143_0, 0, 100, 0, nil, "%"), 
            modifier = v22.tab.features.modifier:combo("\v\f<arrows-up-down-left-right>\r     Modifier\n" .. l_v143_0, {
                [1] = "Disabled", 
                [2] = "Center", 
                [3] = "Offset", 
                [4] = "Ways"
            }, false, function(v146)
                -- upvalues: l_v143_0 (ref)
                return {
                    mode = v146:combo("Mode\n" .. l_v143_0, {
                        [1] = "Default", 
                        [2] = "Switch", 
                        [3] = "Cycling"
                    }), 
                    ways = v146:slider("\v\f<square-this-way-up>\r   Ways\n" .. l_v143_0, 3, 7, 3, nil, "w"), 
                    offset = v146:slider("\v\f<arrows-turn-to-dots>\r   Offset\n" .. l_v143_0, -180, 180, 0, nil, "\194\176"), 
                    offset_l = v146:slider("\v\f<arrow-left>\r   Left Offset\n" .. l_v143_0, -180, 180, 0, nil, "\194\176"), 
                    offset_r = v146:slider("\v\f<arrow-right>\r   Right Offset\n" .. l_v143_0, -180, 180, 0, nil, "\194\176"), 
                    randomization = v146:slider("\v\f<shuffle>\r   Randomization\n" .. l_v143_0, 0, 100, 0, nil, "%")
                };
            end), 
            body_yaw = v22.tab.features.body_yaw:switch("\v\f<person-rays>\r     Body Yaw\n" .. l_v143_0, false, function(v147)
                -- upvalues: l_v143_0 (ref)
                return {
                    mode = v147:combo("Mode\n" .. l_v143_0, {
                        [1] = "Static", 
                        [2] = "Jitter"
                    }), 
                    inverter = v147:switch("\v\f<right-left>\r   Inverter\n" .. l_v143_0), 
                    left_limit = v147:slider("\v\f<arrow-left-to-line>\r   Left Limit\n" .. l_v143_0, 0, 60, 60, nil, "\194\176"), 
                    right_limit = v147:slider("\v\f<arrow-right-to-line>\r   Right Limit\n" .. l_v143_0, 0, 60, 60, nil, "\194\176"), 
                    options = v147:selectable("Options\n" .. l_v143_0, {
                        [1] = "Avoid Overlap", 
                        [2] = "Anti Bruteforce"
                    }), 
                    freestanding = v147:combo("Freestanding\n" .. l_v143_0, {
                        [1] = "Off", 
                        [2] = "Peek Fake", 
                        [3] = "Peek Real"
                    })
                }, true;
            end)
        };
        local l_enable_0 = v22.conditions[l_v143_0].enable;
        do
            local l_l_enable_0_0 = l_enable_0;
            l_l_enable_0_0:set_callback(function(v150)
                -- upvalues: l_l_enable_0_0 (ref), l_v143_0 (ref)
                local v151 = v150.value and "toggle-on" or "toggle-off";
                l_l_enable_0_0:name("\v\f<" .. v151 .. ">    " .. l_v143_0);
            end);
            v22.defensive[l_v143_0] = {
                force_defensive = v22.tab.features.builder:switch("\v\f<shield-halved>\r    Force Defensive\n" .. l_v143_0, false, function(v152)
                    -- upvalues: l_v143_0 (ref)
                    return {
                        work = v152:switch("\v\f<eye-slash>\r   Work On Hide Shots\n" .. l_v143_0), 
                        mode = v152:combo("Mode\n" .. l_v143_0, {
                            [1] = "On Peek", 
                            [2] = "Always On"
                        })
                    }, true;
                end), 
                enable = v22.tab.features.builder:switch("\v\f<toggle-on>    " .. l_v143_0 .. "\r Defensive"), 
                pitch = v22.tab.features.defensive:switch("\v\f<face-hand-peeking>\r    Pitch", false, function(v153)
                    -- upvalues: l_v143_0 (ref)
                    return {
                        mode = v153:combo("Mode\n" .. l_v143_0, {
                            [1] = "Default", 
                            [2] = "Switch", 
                            [3] = "Cycling", 
                            [4] = "Sway", 
                            [5] = "Generation"
                        }), 
                        cycling_mode = v153:combo("\nCycling Mode\n" .. l_v143_0, {
                            [1] = "Basic", 
                            [2] = "Reset"
                        }), 
                        offset = v153:slider("\nOffset\n" .. l_v143_0, -89, 89, 0, nil, "\194\176"), 
                        offset_2 = v153:slider("\nOffset #2\n" .. l_v143_0, -89, 89, 0, nil, "\194\176"), 
                        time = v153:slider("\v\f<timer>\r   Time\n" .. l_v143_0, 1, 45, 1, nil, "ms"), 
                        randomization = v153:slider("\v\f<shuffle>\r   Randomization\n" .. l_v143_0, 0, 100, 0, nil, "%")
                    }, true;
                end), 
                yaw = v22.tab.features.defensive:switch(" \v\f<face-hand-yawn>\r     Yaw", false, function(v154)
                    -- upvalues: l_v143_0 (ref)
                    return {
                        mode = v154:combo("Mode\n" .. l_v143_0, {
                            [1] = "Default", 
                            [2] = "Spin", 
                            [3] = "Distortion", 
                            [4] = "Freestand", 
                            [5] = "Breaker"
                        }), 
                        ytype = v154:combo("Type\n" .. l_v143_0, {
                            [1] = "Offset", 
                            [2] = "Left & Right"
                        }), 
                        delay = v154:switch("\v\f<calendar-clock>\r   Delay\n" .. l_v143_0), 
                        time = v154:slider("\v\f<timer>\r   Time\n" .. l_v143_0, 1, 45, 1, nil, "ms"), 
                        time_other = v154:slider("\v\f<timer>\r   Time\n Other" .. l_v143_0, 1, 45, 1, nil, "ms"), 
                        offset = v154:slider("\nOffset\n" .. l_v143_0, -180, 180, 0, nil, "\194\176"), 
                        offset_other = v154:slider("\nOffset\n Other" .. l_v143_0, 1, 180, 1, nil, "\194\176"), 
                        offset_l = v154:slider("\nLeft Offset\n" .. l_v143_0, -180, 180, 0, nil, "\194\176"), 
                        offset_r = v154:slider("\nRight Offset\n" .. l_v143_0, -180, 180, 0, nil, "\194\176"), 
                        randomization = v154:slider("\v\f<shuffle>\r   Randomization\n" .. l_v143_0, 0, 100, 0, nil, "%")
                    }, true;
                end)
            };
            local l_enable_1 = v22.defensive[l_v143_0].enable;
            l_enable_1:set_callback(function(v156)
                -- upvalues: l_enable_1 (ref), l_v143_0 (ref)
                local v157 = v156.value and "toggle-on" or "toggle-off";
                l_enable_1:name("\v\f<" .. v157 .. ">    " .. l_v143_0 .. "\r Defensive");
            end);
        end;
    end;
end;
v10.traverse(v17.preset, function(v158)
    -- upvalues: v17 (ref)
    v158:depend({
        [1] = nil, 
        [2] = 2, 
        [1] = v17.builder.preset
    });
end);
v120 = {
    [1] = nil, 
    [2] = 1, 
    [1] = v17.builder.preset
};
v17.builder.state:depend(v120);
for v159, v160 in ipairs(v17.conditions) do
    local v161 = v22.conditions[v160];
    local v162 = {
        [1] = nil, 
        [2] = 3, 
        [3] = true, 
        [1] = v22.features.select.tab
    };
    local v163 = {
        [1] = v17.builder.state, 
        [2] = v160
    };
    local v164 = {
        [1] = nil, 
        [2] = "Global", 
        [3] = true, 
        [1] = v17.builder.state
    };
    do
        local l_v159_0 = v159;
        do
            local l_v161_0 = v161;
            local v167 = {
                [1] = l_v161_0.enable, 
                [2] = function()
                    -- upvalues: l_v159_0 (ref), l_v161_0 (ref)
                    if l_v159_0 == 1 then
                        return true;
                    else
                        return l_v161_0.enable:get();
                    end;
                end
            };
            l_v161_0.enable:depend(v162, v120, v163, v164);
            l_v161_0.yaw_type:depend(v162, v120, v163, v167);
            l_v161_0.yaw_type.time:depend(v162, v120, v163, v167, {
                [1] = nil, 
                [2] = true, 
                [1] = l_v161_0.yaw_type.delay
            });
            l_v161_0.offset:depend(v162, v120, v163, v167, {
                [1] = nil, 
                [2] = "Offset", 
                [1] = l_v161_0.yaw_type
            });
            l_v161_0.offset_l:depend(v162, v120, v163, v167, {
                [1] = nil, 
                [2] = "Left & Right", 
                [1] = l_v161_0.yaw_type
            });
            l_v161_0.offset_r:depend(v162, v120, v163, v167, {
                [1] = nil, 
                [2] = "Left & Right", 
                [1] = l_v161_0.yaw_type
            });
            l_v161_0.offset_randomization:depend(v162, v120, v163, v167);
            l_v161_0.modifier:depend(v162, v120, v163, v167);
            l_v161_0.modifier.mode:depend(v162, v120, v163, v167, {
                [1] = nil, 
                [2] = "Disabled", 
                [3] = true, 
                [1] = l_v161_0.modifier
            });
            l_v161_0.modifier.ways:depend(v162, v120, v163, v167, {
                [1] = nil, 
                [2] = "Disabled", 
                [3] = true, 
                [1] = l_v161_0.modifier
            }, {
                [1] = nil, 
                [2] = "Ways", 
                [1] = l_v161_0.modifier
            });
            l_v161_0.modifier.offset:depend(v162, v120, v163, v167, {
                [1] = nil, 
                [2] = "Disabled", 
                [3] = true, 
                [1] = l_v161_0.modifier
            }, {
                [1] = nil, 
                [2] = "Default", 
                [1] = l_v161_0.modifier.mode
            });
            l_v161_0.modifier.offset_l:depend(v162, v120, v163, v167, {
                [1] = nil, 
                [2] = "Disabled", 
                [3] = true, 
                [1] = l_v161_0.modifier
            }, {
                [1] = nil, 
                [2] = "Default", 
                [3] = true, 
                [1] = l_v161_0.modifier.mode
            });
            l_v161_0.modifier.offset_r:depend(v162, v120, v163, v167, {
                [1] = nil, 
                [2] = "Disabled", 
                [3] = true, 
                [1] = l_v161_0.modifier
            }, {
                [1] = nil, 
                [2] = "Default", 
                [3] = true, 
                [1] = l_v161_0.modifier.mode
            });
            l_v161_0.modifier.randomization:depend(v162, v120, v163, v167, {
                [1] = nil, 
                [2] = "Disabled", 
                [3] = true, 
                [1] = l_v161_0.modifier
            });
            l_v161_0.body_yaw:depend(v162, v120, v163, v167);
            l_v161_0.body_yaw.inverter:depend(v162, v120, v163, v167, {
                [1] = nil, 
                [2] = "Static", 
                [1] = l_v161_0.body_yaw.mode
            });
            local v168 = v22.defensive[v160];
            local v169 = {
                [1] = nil, 
                [2] = 3, 
                [1] = v22.features.select.tab
            };
            local v170 = {
                [1] = nil, 
                [2] = "Fake Lag", 
                [3] = true, 
                [1] = v17.builder.state
            };
            v168.force_defensive:depend(v169, v120, v163, v170);
            v168.enable:depend(v169, v120, v163, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.force_defensive
            }, v170);
            v168.pitch:depend(v169, v120, v163, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.force_defensive
            }, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.enable
            }, v170);
            v168.pitch.cycling_mode:depend(v169, v120, v163, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.force_defensive
            }, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.enable
            }, {
                [1] = nil, 
                [2] = "Cycling", 
                [1] = v168.pitch.mode
            }, v170);
            v168.pitch.offset_2:depend(v169, v120, v163, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.force_defensive
            }, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.enable
            }, {
                [1] = v168.pitch.mode, 
                [2] = function()
                    -- upvalues: v168 (ref)
                    if v168.pitch.mode:get() == "Default" or v168.pitch.mode:get() == "Sway" then
                        return false;
                    else
                        return true;
                    end;
                end
            }, v170);
            v168.pitch.time:depend(v169, v120, v163, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.force_defensive
            }, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.enable
            }, {
                [1] = v168.pitch.mode, 
                [2] = function()
                    -- upvalues: v168 (ref)
                    if v168.pitch.mode:get() == "Default" or v168.pitch.mode:get() == "Generation" then
                        return false;
                    else
                        return true;
                    end;
                end
            }, v170);
            v168.pitch.randomization:depend(v169, v120, v163, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.force_defensive
            }, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.enable
            }, {
                [1] = nil, 
                [2] = "Generation", 
                [3] = true, 
                [1] = v168.pitch.mode
            }, v170);
            v168.yaw:depend(v169, v120, v163, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.force_defensive
            }, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.enable
            }, v170);
            v168.yaw.ytype:depend(v169, v120, v163, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.force_defensive
            }, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.enable
            }, {
                [1] = v168.yaw.mode, 
                [2] = function()
                    -- upvalues: v168 (ref)
                    if v168.yaw.mode:get() == "Distortion" or v168.yaw.mode:get() == "Spin" or v168.yaw.mode:get() == "Freestand" then
                        return false;
                    else
                        return true;
                    end;
                end
            }, v170, {
                [1] = nil, 
                [2] = "Breaker", 
                [3] = true, 
                [1] = v168.yaw.mode
            });
            v168.yaw.delay:depend(v169, v120, v163, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.force_defensive
            }, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.enable
            }, {
                [1] = nil, 
                [2] = "Left & Right", 
                [1] = v168.yaw.ytype
            }, {
                [1] = v168.yaw.mode, 
                [2] = function()
                    -- upvalues: v168 (ref)
                    if v168.yaw.mode:get() == "Distortion" or v168.yaw.mode:get() == "Spin" or v168.yaw.mode:get() == "Freestand" then
                        return false;
                    else
                        return true;
                    end;
                end
            }, v170, {
                [1] = nil, 
                [2] = "Breaker", 
                [3] = true, 
                [1] = v168.yaw.mode
            });
            v168.yaw.time:depend(v169, v120, v163, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.force_defensive
            }, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.enable
            }, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.yaw.delay
            }, {
                [1] = nil, 
                [2] = "Left & Right", 
                [1] = v168.yaw.ytype
            }, {
                [1] = v168.yaw.mode, 
                [2] = function()
                    -- upvalues: v168 (ref)
                    if v168.yaw.mode:get() == "Distortion" or v168.yaw.mode:get() == "Spin" or v168.yaw.mode:get() == "Freestand" then
                        return false;
                    else
                        return true;
                    end;
                end
            }, v170, {
                [1] = nil, 
                [2] = "Breaker", 
                [3] = true, 
                [1] = v168.yaw.mode
            });
            v168.yaw.time_other:depend(v169, v120, v163, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.force_defensive
            }, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.enable
            }, {
                [1] = v168.yaw.mode, 
                [2] = function()
                    -- upvalues: v168 (ref)
                    if v168.yaw.mode:get() == "Distortion" or v168.yaw.mode:get() == "Spin" then
                        return true;
                    else
                        return false;
                    end;
                end
            }, v170, {
                [1] = nil, 
                [2] = "Breaker", 
                [3] = true, 
                [1] = v168.yaw.mode
            });
            v168.yaw.offset:depend(v169, v120, v163, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.force_defensive
            }, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.enable
            }, {
                [1] = nil, 
                [2] = "Offset", 
                [1] = v168.yaw.ytype
            }, {
                [1] = v168.yaw.mode, 
                [2] = function()
                    -- upvalues: v168 (ref)
                    if v168.yaw.mode:get() == "Distortion" or v168.yaw.mode:get() == "Spin" or v168.yaw.mode:get() == "Freestand" then
                        return false;
                    else
                        return true;
                    end;
                end
            }, v170, {
                [1] = nil, 
                [2] = "Breaker", 
                [3] = true, 
                [1] = v168.yaw.mode
            });
            v168.yaw.offset_other:depend(v169, v120, v163, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.force_defensive
            }, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.enable
            }, {
                [1] = v168.yaw.mode, 
                [2] = function()
                    -- upvalues: v168 (ref)
                    if v168.yaw.mode:get() == "Distortion" or v168.yaw.mode:get() == "Spin" or v168.yaw.mode:get() == "Freestand" then
                        return true;
                    else
                        return false;
                    end;
                end
            }, v170, {
                [1] = nil, 
                [2] = "Breaker", 
                [3] = true, 
                [1] = v168.yaw.mode
            });
            v168.yaw.offset_l:depend(v169, v120, v163, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.force_defensive
            }, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.enable
            }, {
                [1] = nil, 
                [2] = "Left & Right", 
                [1] = v168.yaw.ytype
            }, {
                [1] = v168.yaw.mode, 
                [2] = function()
                    -- upvalues: v168 (ref)
                    if v168.yaw.mode:get() == "Distortion" or v168.yaw.mode:get() == "Spin" or v168.yaw.mode:get() == "Freestand" then
                        return false;
                    else
                        return true;
                    end;
                end
            }, v170, {
                [1] = nil, 
                [2] = "Breaker", 
                [3] = true, 
                [1] = v168.yaw.mode
            });
            v168.yaw.offset_r:depend(v169, v120, v163, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.force_defensive
            }, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.enable
            }, {
                [1] = nil, 
                [2] = "Left & Right", 
                [1] = v168.yaw.ytype
            }, {
                [1] = v168.yaw.mode, 
                [2] = function()
                    -- upvalues: v168 (ref)
                    if v168.yaw.mode:get() == "Distortion" or v168.yaw.mode:get() == "Spin" or v168.yaw.mode:get() == "Freestand" then
                        return false;
                    else
                        return true;
                    end;
                end
            }, v170, {
                [1] = nil, 
                [2] = "Breaker", 
                [3] = true, 
                [1] = v168.yaw.mode
            });
            v168.yaw.randomization:depend(v169, v120, v163, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.force_defensive
            }, {
                [1] = nil, 
                [2] = true, 
                [1] = v168.enable
            }, v170, {
                [1] = nil, 
                [2] = "Breaker", 
                [3] = true, 
                [1] = v168.yaw.mode
            });
        end;
    end;
end;
v17.manual_tick = 0;
v17.manual = {
    work = function()
        -- upvalues: v22 (ref), v17 (ref)
        local l_value_0 = v22.antiaim.settings.manual.mode.value;
        if l_value_0 == "Basic" or l_value_0 == "Fast" then
            v17.selected_manual = v17.selected_manual or 0;
            local l_tickcount_1 = globals.tickcount;
            local function v175(v173, v174)
                -- upvalues: v22 (ref), l_value_0 (ref), v17 (ref), l_tickcount_1 (ref)
                if v22.antiaim.settings.manual[v173]:get() and (l_value_0 == "Basic" and not v17[v173 .. "_pressed"] or l_value_0 == "Fast" and v17.manual_tick < l_tickcount_1 - 11) then
                    v17.selected_manual = v17.selected_manual == v174 and 0 or v174;
                    v17.manual_tick = l_tickcount_1;
                end;
                v17[v173 .. "_pressed"] = v22.antiaim.settings.manual[v173]:get();
            end;
            v175("left", 1);
            v175("right", 2);
            v175("forward", 3);
            if v22.antiaim.settings.manual.m_reset:get() and not v17.reset_pressed then
                v17.selected_manual = 0;
            end;
            v17.reset_pressed = v22.antiaim.settings.manual.m_reset:get();
            return v17.selected_manual;
        else
            return;
        end;
    end
};
v14.set_update_callback(function(v176)
    -- upvalues: l_entity_0 (ref)
    if v176 == l_entity_0.get_local_player() then
        return true;
    else
        return;
    end;
end);
v120 = v58();
local v177 = v58();
do
    local l_v120_0, l_v177_0 = v120, v177;
    v17.work = {
        standard = {
            way = 1, 
            cycle = 0, 
            enable = function()
                -- upvalues: v23 (ref)
                v23.aa.angles.enabled:override(true);
                v23.aa.angles.pitch:override("Down");
                v23.aa.angles.yaw:override("Backward");
                v23.aa.angles.yaw.avoid_backstab:override(true);
                v23.rage.main.doubletap.options:override();
                v23.rage.main.hideshots.options:override();
                v23.aa.angles.yaw.hidden:override(false);
                v23.aa.angles.yaw_modifier:override("Disabled");
                v23.aa.angles.yaw_modifier.offset:override(0);
            end, 
            start = function()
                -- upvalues: v17 (ref), v15 (ref), v22 (ref), v23 (ref), l_v120_0 (ref), l_math_0 (ref)
                v17.state = v15.helpers.get_state();
                if not v22.conditions[v17.state].enable.value then
                    v17.state = "Global";
                end;
                if v22.conditions["Fake Lag"].enable.value then
                    if (v23.rage.main.doubletap:get() or v23.rage.main.hideshots:get()) and not v23.rage.misc.fakeduck:get() then
                        v17.state = v17.state;
                    else
                        v17.state = "Fake Lag";
                    end;
                end;
                if v22.conditions.Freestanding.enable.value and v23.aa.angles.freestanding:get() then
                    v17.state = "Freestanding";
                end;
                local v180 = v22.conditions[v17.state].yaw_type.delay.value and v22.conditions[v17.state].yaw_type.time.value or 1;
                local v181 = l_v120_0:switch(v180);
                local v182 = 0;
                if v22.conditions[v17.state].yaw_type.value == "Left & Right" then
                    v182 = v181 == 1 and v22.conditions[v17.state].offset_l.value or v22.conditions[v17.state].offset_r.value;
                else
                    v182 = v22.conditions[v17.state].offset.value;
                end;
                if v22.conditions[v17.state].offset_randomization.value > 0 then
                    v182 = v182 + utils.random_int(-v22.conditions[v17.state].offset_randomization.value, v22.conditions[v17.state].offset_randomization.value) / 2;
                end;
                if v22.conditions[v17.state].modifier.value ~= "Disabled" then
                    if v22.conditions[v17.state].modifier.value == "Offset" then
                        if v181 == 1 then
                            v182 = v22.conditions[v17.state].modifier.offset.value;
                        end;
                    elseif v22.conditions[v17.state].modifier.value == "Center" then
                        v182 = v182 + (v181 == 1 and -v22.conditions[v17.state].modifier.offset.value / 2 or v22.conditions[v17.state].modifier.offset.value / 2);
                    elseif v22.conditions[v17.state].modifier.value == "Ways" then
                        local v183 = l_math_0.clamp(v22.conditions[v17.state].modifier.ways.value, 3, 7);
                        v17.work.standard.way = v17.work.standard.way % v183 + 1;
                        local v184 = (v17.work.standard.way - 1) / (v183 - 1);
                        v182 = l_math_0.lerp(-v22.conditions[v17.state].modifier.offset.value, v22.conditions[v17.state].modifier.offset.value, v184);
                    end;
                    if v22.conditions[v17.state].modifier.mode.value == "Switch" then
                        v182 = v182 + (v181 == 1 and v22.conditions[v17.state].modifier.offset_l.value / 2 or v22.conditions[v17.state].modifier.offset_r.value / 2);
                    elseif v22.conditions[v17.state].modifier.mode.value == "Cycling" then
                        if v17.work.standard.increase and v17.work.standard.cycle >= v22.conditions[v17.state].modifier.offset_r.value then
                            v17.work.standard.increase = false;
                        elseif not v17.work.standard.increase and v17.work.standard.cycle <= v22.conditions[v17.state].modifier.offset_l.value then
                            v17.work.standard.increase = true;
                        end;
                        v17.work.standard.cycle = v17.work.standard.cycle + (v17.work.standard.increase and 6 or -6);
                        v182 = v17.work.standard.cycle + v182;
                    end;
                    if v22.conditions[v17.state].modifier.randomization.value > 0 then
                        v182 = v182 + utils.random_int(-v22.conditions[v17.state].modifier.randomization.value, v22.conditions[v17.state].modifier.randomization.value) / 2;
                    end;
                end;
                local v185 = {
                    [1] = -90, 
                    [2] = 90, 
                    [3] = 180
                };
                local v186 = v17.manual.work();
                if not v22.conditions["Manual Left"].enable.value and v186 == 1 or not v22.conditions["Manual Right"].enable.value and v186 == 2 then
                    v182 = v185[v186];
                elseif v186 == 3 then
                    v182 = v185[v186];
                end;
                if v186 >= 1 and v186 <= 3 then
                    v23.aa.angles.freestanding:override(false);
                else
                    v23.aa.angles.freestanding:override();
                end;
                v23.aa.angles.yaw.base:override(v22.conditions[v17.state].yaw_type.base.value);
                v23.aa.angles.yaw.offset:override(v182);
                v23.aa.angles.body_yaw:override(v22.conditions[v17.state].body_yaw.value);
                if v22.conditions[v17.state].body_yaw.mode.value == "Jitter" then
                    v23.aa.angles.body_yaw.inverter:override(v181 == 1);
                    v23.aa.angles.body_yaw.left_limit:override(v181 == 1 and v22.conditions[v17.state].body_yaw.left_limit.value or -v22.conditions[v17.state].body_yaw.left_limit.value);
                    v23.aa.angles.body_yaw.right_limit:override(v181 == 1 and -v22.conditions[v17.state].body_yaw.right_limit.value or v22.conditions[v17.state].body_yaw.right_limit.value);
                else
                    v23.aa.angles.body_yaw.inverter:override(v22.conditions[v17.state].body_yaw.inverter.value);
                    v23.aa.angles.body_yaw.left_limit:override(v22.conditions[v17.state].body_yaw.left_limit.value);
                    v23.aa.angles.body_yaw.right_limit:override(v22.conditions[v17.state].body_yaw.right_limit.value);
                end;
                v23.aa.angles.body_yaw.options:override(v22.conditions[v17.state].body_yaw.options.value);
                v23.aa.angles.body_yaw.freestanding:override(v22.conditions[v17.state].body_yaw.freestanding.value);
                if not v22.conditions["Manual Left"].enable.value and v186 == 1 or not v22.conditions["Manual Right"].enable.value and v186 == 2 then
                    v23.aa.angles.yaw.base:override("Local View");
                    v23.aa.angles.yaw_modifier:override("Off");
                    v23.aa.angles.body_yaw:override(true);
                    v23.aa.angles.body_yaw.inverter:override(false);
                    v23.aa.angles.body_yaw.options:override("");
                elseif v186 == 3 then
                    v23.aa.angles.yaw.base:override("Local View");
                    v23.aa.angles.yaw_modifier:override("Off");
                    v23.aa.angles.body_yaw:override(true);
                    v23.aa.angles.body_yaw.inverter:override(false);
                    v23.aa.angles.body_yaw.options:override("");
                end;
            end
        }, 
        defensive = {
            sway = 0, 
            cycle = 0, 
            start = function()
                -- upvalues: v17 (ref), v15 (ref), v23 (ref), v22 (ref), l_entity_0 (ref), v14 (ref), l_math_0 (ref), l_v177_0 (ref)
                v17.state = v15.helpers.get_state();
                if v17.manual.work() == 3 or not v23.rage.main.doubletap:get() and not v23.rage.main.hideshots:get() or v23.rage.misc.fakeduck:get() then
                    return;
                else
                    if not v22.defensive[v17.state].enable.value then
                        v17.state = "Global";
                    end;
                    if v22.defensive.Freestanding.enable.value and v23.aa.angles.freestanding:get() then
                        v17.state = "Freestanding";
                    end;
                    if not v22.defensive[v17.state].force_defensive.value then
                        return;
                    else
                        if v22.defensive[v17.state].force_defensive.mode:get() == "On Peek" and v23.rage.main.doubletap:get() then
                            v23.rage.main.doubletap.options:override("On Peek");
                        elseif v22.defensive[v17.state].force_defensive.mode:get() == "Always On" and v23.rage.main.doubletap:get() then
                            v23.rage.main.doubletap.options:override("Always On");
                        end;
                        if v22.defensive[v17.state].force_defensive.work:get() and v23.rage.main.hideshots:get() then
                            v23.rage.main.hideshots.options:override("Break LC");
                        end;
                        if not v22.defensive[v17.state].enable.value then
                            return;
                        else
                            local v187 = l_entity_0.get_local_player();
                            local v188 = v14.get_snapshot(v187);
                            if v188 == nil then
                                return;
                            else
                                local l_no_entry_0 = v188.command.no_entry;
                                v23.aa.angles.yaw.hidden:override(true);
                                local v190 = 0;
                                if v22.defensive[v17.state].pitch.value then
                                    if l_no_entry_0.x == 0 then
                                        v17.work.defensive.generated = nil;
                                    end;
                                    if v22.defensive[v17.state].pitch.mode.value == "Default" then
                                        v190 = v22.defensive[v17.state].pitch.offset.value;
                                    elseif v22.defensive[v17.state].pitch.mode.value == "Switch" then
                                        local l_value_1 = v22.defensive[v17.state].pitch.time.value;
                                        local v192 = l_math_0.floor(l_math_0.floor(1 / globals.tickinterval) / l_value_1);
                                        v190 = l_math_0.floor(globals.tickcount / v192) % 2 == 0 and v22.defensive[v17.state].pitch.offset.value or v22.defensive[v17.state].pitch.offset_2.value;
                                    elseif v22.defensive[v17.state].pitch.mode.value == "Cycling" then
                                        if v22.defensive[v17.state].pitch.cycling_mode.value == "Reset" then
                                            if v17.work.defensive.cycle >= v22.defensive[v17.state].pitch.offset_2.value then
                                                v17.work.defensive.cycle = v22.defensive[v17.state].pitch.offset.value;
                                            else
                                                v17.work.defensive.cycle = v17.work.defensive.cycle + v22.defensive[v17.state].pitch.time.value;
                                            end;
                                        else
                                            if v17.work.defensive.increase and v17.work.defensive.cycle >= v22.defensive[v17.state].pitch.offset_2.value then
                                                v17.work.defensive.increase = false;
                                            elseif not v17.work.defensive.increase and v17.work.defensive.cycle <= v22.defensive[v17.state].pitch.offset.value then
                                                v17.work.defensive.increase = true;
                                            end;
                                            v17.work.defensive.cycle = v17.work.defensive.cycle + (v17.work.defensive.increase and v22.defensive[v17.state].pitch.time.value or -v22.defensive[v17.state].pitch.time.value);
                                        end;
                                        v190 = v17.work.defensive.cycle;
                                    elseif v22.defensive[v17.state].pitch.mode.value == "Sway" then
                                        v17.work.defensive.sway = v17.work.defensive.sway + v22.defensive[v17.state].pitch.time.value * 0.2 * globals.frametime;
                                        v190 = l_math_0.sin(v17.work.defensive.sway) * v22.defensive[v17.state].pitch.offset.value;
                                    elseif v22.defensive[v17.state].pitch.mode.value == "Generation" then
                                        if l_no_entry_0.x > 0 and v17.work.defensive.generated == nil then
                                            v17.work.defensive.generated = utils.random_int(v22.defensive[v17.state].pitch.offset.value, v22.defensive[v17.state].pitch.offset_2.value);
                                        end;
                                        v190 = v17.work.defensive.generated or 89;
                                    end;
                                    if v22.defensive[v17.state].pitch.randomization.value > 0 and v22.defensive[v17.state].pitch.mode.value ~= "Generation" then
                                        v190 = v190 + l_math_0.ceil(utils.random_int(-v22.defensive[v17.state].pitch.randomization.value, v22.defensive[v17.state].pitch.randomization.value) / 2);
                                    end;
                                    rage.antiaim:override_hidden_pitch(l_math_0.clamp(v190, -89, 89));
                                end;
                                local v193 = 0;
                                if v22.defensive[v17.state].yaw.value then
                                    local v194 = v22.defensive[v17.state].yaw.ytype.value == "Left & Right" and v22.defensive[v17.state].yaw.delay.value and v22.defensive[v17.state].yaw.time.value or 1;
                                    local v195 = l_v177_0:switch(v194);
                                    if v22.defensive[v17.state].yaw.mode.value == "Default" then
                                        if v22.defensive[v17.state].yaw.ytype.value == "Left & Right" then
                                            v193 = v195 == 1 and v22.defensive[v17.state].yaw.offset_l.value or v22.defensive[v17.state].yaw.offset_r.value;
                                        else
                                            v193 = v22.defensive[v17.state].yaw.offset.value;
                                        end;
                                    elseif v22.defensive[v17.state].yaw.mode.value == "Spin" then
                                        if l_no_entry_0.x > 0 then
                                            local v196 = v22.defensive[v17.state].yaw.time_other.value * 90;
                                            local l_value_2 = v22.defensive[v17.state].yaw.offset_other.value;
                                            local v198 = globals.curtime * v196;
                                            v193 = -l_math_0.fmod(v198, l_value_2 * 2) + l_value_2;
                                        end;
                                    elseif v22.defensive[v17.state].yaw.mode.value == "Distortion" then
                                        local v199 = globals.curtime * v22.defensive[v17.state].yaw.time_other.value;
                                        local l_value_3 = v22.defensive[v17.state].yaw.offset_other.value;
                                        v193 = l_math_0.sin(v199) * l_value_3;
                                    elseif v22.defensive[v17.state].yaw.mode.value == "Freestand" then
                                        local l_value_4 = v22.defensive[v17.state].yaw.offset_other.value;
                                        v193 = v15.helpers.get_freestand_direction(v187) == 1 and -l_value_4 or l_value_4;
                                    elseif v22.defensive[v17.state].yaw.mode.value == "Breaker" then
                                        local v202 = l_math_0.random(-15, 15);
                                        local v203 = l_entity_0.get_local_player();
                                        local v204 = l_entity_0.get_threat();
                                        v17.work.defensive.direction = v17.work.defensive.direction or 1;
                                        if l_math_0.random(0, 1) == 1 then
                                            v17.work.defensive.direction = -v17.work.defensive.direction;
                                        end;
                                        if v204 and v204:is_alive() then
                                            local l_y_0 = v204:get_angles().y;
                                            local l_y_1 = v203:get_angles().y;
                                            local v207 = l_math_0.normalize_yaw(l_y_0 - l_y_1);
                                            v193 = l_math_0.map(v207, -180, 180, -180, 180) * v17.work.defensive.direction + l_math_0.random(-50, 50);
                                        else
                                            v193 = l_math_0.random(-180, 180) * v17.work.defensive.direction;
                                        end;
                                        v193 = l_math_0.clamp(v193 + v202, -180, 180);
                                    end;
                                    if v22.defensive[v17.state].yaw.randomization.value > 0 and v22.defensive[v17.state].yaw.mode.value ~= "Breaker" then
                                        v193 = v193 + l_math_0.ceil(utils.random_int(-v22.defensive[v17.state].yaw.randomization.value, v22.defensive[v17.state].yaw.randomization.value) / 2);
                                    end;
                                    rage.antiaim:override_hidden_yaw_offset(l_math_0.clamp(v193, -180, 180));
                                else
                                    rage.antiaim:override_hidden_yaw_offset(0);
                                end;
                                return;
                            end;
                        end;
                    end;
                end;
            end
        }
    };
    v17.call = function()
        -- upvalues: l_entity_0 (ref), v17 (ref)
        if not l_entity_0.get_local_player():is_alive() or v17.builder.preset:get() == 2 then
            return;
        else
            v17.work.standard.enable();
            v17.work.standard.start();
            v17.work.defensive.start();
            return;
        end;
    end;
    l_events_0.createmove(v17.call);
    v17.additions = {
        work = function(v208)
            -- upvalues: v17 (ref), v15 (ref), v22 (ref), v23 (ref), l_entity_0 (ref), v16 (ref), l_math_0 (ref)
            v17.state = v15.helpers.get_state();
            if v22.conditions["Fake Lag"].enable.value then
                if (v23.rage.main.doubletap:get() or v23.rage.main.hideshots:get()) and not v23.rage.misc.fakeduck:get() then
                    v17.state = v17.state;
                else
                    v17.state = "Fake Lag";
                end;
            end;
            if v22.conditions.Freestanding.enable.value and v23.aa.angles.freestanding:get() then
                v17.state = "Freestanding";
            end;
            local v209 = l_entity_0.get_local_player();
            if v22.antiaim.settings.safe_head.value then
                local v210 = v209:get_player_weapon();
                local v211 = v210 and v210:get_classname();
                if v210 and v211 then
                    local v212 = {
                        CKnife = 1, 
                        CWeaponTaser = 2
                    };
                    local v213 = v17.state == "Aerobic+" or v17.state == "Fake Lag" and not v16.ground_tick;
                    local v214 = v209:get_origin();
                    local v215 = l_entity_0.get_threat();
                    local v216 = 0;
                    if v215 then
                        local v217 = v215:get_origin();
                        v216 = l_math_0.ceil(v214.z - v217.z);
                    end;
                    for _, _ in pairs(v212) do
                        if v213 and (v212[v211] and v22.antiaim.settings.safe_head.work:get(v212[v211]) or v216 > 100 and v22.antiaim.settings.safe_head.work:get(3)) then
                            if v22.antiaim.settings.safe_head.defensive.value and (v23.rage.main.doubletap:get() or v23.rage.main.hideshots:get()) then
                                v23.rage.main.doubletap.options:override("Always On");
                                v23.rage.main.hideshots.options:override("Break LC");
                                v23.aa.angles.body_yaw:override(true);
                                v23.aa.angles.body_yaw.inverter:override(true);
                                v23.aa.angles.body_yaw.options:override("");
                                v23.aa.angles.body_yaw.freestanding:override("Off");
                                v23.aa.angles.yaw.hidden:override(true);
                                rage.antiaim:override_hidden_pitch(0);
                                rage.antiaim:override_hidden_yaw_offset(180);
                            else
                                v23.rage.main.doubletap.options:override("On Peek");
                                v23.rage.main.hideshots.options:override("Favor Fire Rate");
                                v23.aa.angles.body_yaw:override(false);
                            end;
                            v23.aa.angles.yaw.offset:override(0);
                            v23.aa.angles.yaw.base:override("At Target");
                            v23.aa.angles.yaw_modifier:override("Disabled");
                        end;
                    end;
                end;
            end;
            if v22.antiaim.settings.fast_ladder.value then
                if not v209 or v209.m_MoveType ~= 9 then
                    return;
                else
                    for _, v221 in pairs({
                        [1] = 43, 
                        [2] = 44, 
                        [3] = 45, 
                        [4] = 46, 
                        [5] = 47, 
                        [6] = 48
                    }) do
                        if v209:get_player_weapon():get_weapon_index() == v221 then
                            return;
                        end;
                    end;
                    if v208.sidemove == 0 then
                        v208.view_angles.y = v208.view_angles.y + 60;
                    end;
                    if v208.in_forward and v208.sidemove < 0 then
                        v208.view_angles.y = v208.view_angles.y + 110;
                    end;
                    if v208.in_back and v208.sidemove > 0 then
                        v208.view_angles.y = v208.view_angles.y + 110;
                    end;
                    v208.in_moveleft = v208.in_back;
                    v208.in_moveright = v208.in_forward;
                    if v208.view_angles.x < 0 then
                        v208.view_angles.x = -60;
                    end;
                end;
            end;
        end
    };
    l_events_0.createmove(v17.additions.work);
end;
v120 = {
    defensive_data = {}
};
v120.defensive = function(_)
    -- upvalues: v22 (ref), l_entity_0 (ref), v14 (ref), v120 (ref), l_math_0 (ref)
    if not v22.features.aimbot.defensive_reso.value then
        return;
    else
        local v223 = l_entity_0.get_local_player();
        if not v223 or not v223:is_alive() then
            return;
        else
            for _, v225 in pairs(l_entity_0.get_players(true)) do
                local v226 = v14.get_snapshot(v225);
                if v226 and v225:is_alive() and not v225:is_bot() and v225:get_index() ~= v223:get_index() then
                    local v227 = v225:get_index();
                    if not v120.defensive_data[v227] then
                        v120.defensive_data[v227] = {
                            pitch_resolved = false, 
                            ticks_without_change = 0, 
                            yaw_resolved = false, 
                            previous_angles = {
                                y = 0, 
                                x = 0, 
                                valid = false
                            }, 
                            last_delta = {
                                x = 0, 
                                y = 0
                            }
                        };
                    end;
                    local v228 = v120.defensive_data[v227];
                    local v229 = v225:get_anim_state();
                    local v230 = {
                        x = v229.eye_pitch, 
                        y = v229.eye_yaw
                    };
                    if v22.features.aimbot.defensive_reso.select:get("Pitch") then
                        if v228.previous_angles.valid then
                            local v231 = v230.x - v228.previous_angles.x;
                            local v232 = l_math_0.abs(v231 - v228.last_delta.x);
                            v228.last_delta.x = v231;
                            if l_math_0.abs(v231) <= 1 then
                                v228.ticks_without_change = v228.ticks_without_change + 1;
                            else
                                v228.ticks_without_change = 0;
                            end;
                            if v226.command.no_entry.x > 0 then
                                if l_math_0.abs(v231) > 15 or v232 > 15 and v228.ticks_without_change > 2 then
                                    local v233 = v228.previous_angles.x + v231;
                                    v225.m_flPoseParameter[12] = v233;
                                    v228.pitch_resolved = true;
                                else
                                    v228.pitch_resolved = false;
                                end;
                            end;
                        end;
                        v228.previous_angles.x = v230.x;
                    end;
                    if v22.features.aimbot.defensive_reso.select:get("Yaw") then
                        if v228.previous_angles.valid then
                            local v234 = l_math_0.normalize_yaw(v230.y - v228.previous_angles.y);
                            local v235 = l_math_0.abs(v234 - v228.last_delta.y);
                            v228.last_delta.y = v234;
                            if l_math_0.abs(v234) <= 1 then
                                v228.ticks_without_change = v228.ticks_without_change + 1;
                            else
                                v228.ticks_without_change = 0;
                            end;
                            if v226.command.no_entry.y > 0 then
                                if l_math_0.abs(v234) > 15 or v235 > 15 and v228.ticks_without_change > 2 then
                                    local v236 = l_math_0.normalize_yaw(v228.previous_angles.y + v234);
                                    v225.m_flPoseParameter[11] = v236;
                                    v228.yaw_resolved = true;
                                else
                                    v228.yaw_resolved = false;
                                end;
                            end;
                        end;
                        v228.previous_angles.y = v230.y;
                    end;
                    v228.previous_angles.valid = true;
                end;
            end;
            return;
        end;
    end;
end;
v14.set_update_callback(function(v237)
    -- upvalues: l_entity_0 (ref)
    for _, v239 in pairs(l_entity_0.get_players(true)) do
        if v237 == v239 then
            return true;
        end;
    end;
end);
l_events_0.post_update_clientside_animation(v120.defensive);
v177 = esp.enemy:new_text("Defensive Pitch Resolved", "P:RESOLVED", function(v240)
    -- upvalues: v120 (ref)
    local v241 = v120.defensive_data[v240];
    if v241 and v241.pitch_resolved then
        return "P:RESOLVED";
    else
        return;
    end;
end);
local _ = esp.enemy:new_text("Defensive Yaw Resolved", "Y:RESOLVED", function(v242)
    -- upvalues: v120 (ref)
    local v243 = v120.defensive_data[v242];
    if v243 and v243.yaw_resolved then
        return "Y:RESOLVED";
    else
        return;
    end;
end);
local v247 = {
    air_lag = function(v245)
        -- upvalues: v22 (ref), l_entity_0 (ref), v16 (ref)
        if not v22.antiaim.settings.lag_exploit.value then
            return;
        else
            local _ = l_entity_0.get_local_player();
            if v16.ground_tick then
                return;
            else
                if globals.tickcount % 10 then
                    v245.force_defensive = true;
                    rage.exploit:force_teleport();
                else
                    rage.exploit:allow_charge(true);
                    rage.exploit:force_charge();
                end;
                return;
            end;
        end;
    end
};
l_events_0.createmove(v247.air_lag);
v247.flick = function(v248)
    -- upvalues: v22 (ref), l_entity_0 (ref), v16 (ref), v23 (ref), v15 (ref)
    if not v22.antiaim.defensive.fake_flick.value then
        return;
    else
        local v249 = l_entity_0.get_local_player();
        if not v16.ground_tick then
            return;
        else
            v23.rage.main.doubletap.options:override("Always On");
            v23.rage.main.hideshots.options:override("Break LC");
            v23.aa.angles.yaw.offset:override(0);
            v23.aa.angles.yaw.base:override("At Target");
            v23.aa.angles.yaw_modifier:override("Off");
            v23.aa.angles.body_yaw.inverter:override(false);
            v23.aa.angles.body_yaw.options:override("");
            v23.aa.angles.body_yaw.freestanding:override("Off");
            if v248.in_speed then
                local v250;
                if v22.antiaim.defensive.fake_flick.freestand.value then
                    v250 = v15.helpers.get_freestand_direction(v249) == 1 and -90 or 90;
                else
                    v250 = -90;
                end;
                if v22.antiaim.defensive.fake_flick.mode.value == "Fast" then
                    v23.aa.angles.yaw.hidden:override(true);
                    rage.antiaim:override_hidden_pitch(89);
                    rage.antiaim:override_hidden_yaw_offset(v250);
                    v248.force_defensive = v248.command_number % 7 == 0;
                elseif v22.antiaim.defensive.fake_flick.mode.value == "Slow" then
                    v23.aa.angles.yaw.hidden:override(true);
                    rage.antiaim:override_hidden_pitch(utils.random_int(-6, 6));
                    rage.antiaim:override_hidden_yaw_offset(v250);
                end;
            end;
            return;
        end;
    end;
end;
l_events_0.createmove(v247.flick);
v247.break_leg = function(_)
    -- upvalues: v22 (ref), v23 (ref), l_entity_0 (ref)
    if not v22.antiaim.defensive.fake_flick.value then
        v23.misc.leg:override();
        return;
    else
        l_entity_0.get_local_player().m_flPoseParameter[9] = 0;
        v23.misc.leg:override("Walking");
        return;
    end;
end;
l_events_0.post_update_clientside_animation(v247.break_leg);
local function _(v252, v253)
    if v253 < #v252 then
        return string.sub(v252, 1, v253) .. "...";
    else
        return v252;
    end;
end;
local function v264()
    -- upvalues: v22 (ref), l_math_0 (ref)
    local v255, v256 = v22.accent.color:get();
    if v255 == "Rainbow" then
        local v257 = globals.realtime % 1;
        local v258 = color():as_hsv(v257, 1, 1):clone();
        v22.accent.color:set("Rainbow", {
            [1] = v258
        });
        return v258;
    elseif v255 == "Gradient" then
        local l_v256_0 = v256;
        local v260 = #l_v256_0;
        if v260 < 2 then
            return l_v256_0[1];
        else
            local v261 = globals.realtime * 0.5;
            local v262 = l_math_0.floor(v261) % v260 + 1;
            local v263 = v261 % 1;
            return l_v256_0[v262]:lerp(l_v256_0[v262 % v260 + 1], v263);
        end;
    elseif v255 == "\208\161ustom" then
        return v256;
    else
        return color(255, 255, 255, 255);
    end;
end;
local function v267(v265, v266)
    return v265:clone():alpha_modulate(v266);
end;
local v273 = {
    always_on = function(_)
        -- upvalues: l_render_0 (ref), v264 (ref), v15 (ref), v22 (ref), v267 (ref)
        if not globals.is_connected then
            return;
        else
            local v269 = l_render_0.screen_size().x / 128;
            local v270 = l_render_0.screen_size().y / 2 - 20;
            local v271 = v264();
            v15.helpers.alpha = v15.helpers.lerp("always_on_watermark", (not not v22.features.visuals.crosshair.value or v22.features.widgets.select:get(1)) and 0 or 255, 12);
            local v272 = v267(v271, v15.helpers.alpha);
            l_render_0.text(1, vector(v269, v270), v272, nil, v22.script .. " " .. v22.build .. "\a" .. v15.helpers.rgba_to_hex(255, 255, 255, 255) .. " / " .. v22.username);
            return;
        end;
    end
};
l_events_0.render(v273.always_on);
v273.watermark = function(_)
    -- upvalues: v15 (ref), v22 (ref), v23 (ref), l_render_0 (ref), v264 (ref), v267 (ref), v17 (ref)
    v15.helpers.alpha = v15.helpers.lerp("watermark", v22.features.widgets.select:get(1) and 255 or 0, 12);
    if v15.helpers.alpha <= 1 then
        v23.misc.windows:override();
        return;
    else
        local v275 = v23.misc.windows:get();
        local v276 = {};
        for _, v278 in ipairs(v275) do
            if v278 ~= "Watermark" then
                table.insert(v276, v278);
            end;
        end;
        v23.misc.windows:override(table.unpack(v276));
        local v279, v280 = v22.accent.color:get();
        local v281 = l_render_0.screen_size().x - 10;
        local v282 = 10;
        local v283 = v279 == "Gradient" and unpack(v280).a or v280.a;
        local v284 = v264();
        local v285 = v267(v284, v15.helpers.alpha);
        local v286 = v267(v284, 0);
        local _ = v22.username;
        v17.watermark_text = l_render_0.measure_text(1, "r", v22.script .. " " .. v22.build).x;
        l_render_0.rect(vector(v281 - v17.watermark_text - 15, v282 + 25), vector(v281, v282), color(0, v283 * (v15.helpers.alpha / 255)), 4, true);
        l_render_0.push_clip_rect(vector(v281 - v17.watermark_text - 15, v282), vector(v281, v282 + 7));
        l_render_0.rect_outline(vector(v281 - v17.watermark_text - 15, v282 + 25), vector(v281, v282), v285, 3, 4, true);
        l_render_0.pop_clip_rect();
        l_render_0.push_clip_rect(vector(v281 - v17.watermark_text - 15, v282 + 7), vector(v281, v282 + 17));
        l_render_0.gradient(vector(v281 - v17.watermark_text - 15, v282 + 17), vector(v281 - v17.watermark_text - 13, v282), v286, v286, v285, v285);
        l_render_0.gradient(vector(v281 - 2, v282 + 17), vector(v281, v282), v286, v286, v285, v285);
        l_render_0.pop_clip_rect();
        l_render_0.text(1, vector(v281 - 7, v282 + 6), v285, "r", v22.script .. " " .. v22.build);
        return;
    end;
end;
l_events_0.render(v273.watermark);
local v288 = 0;
local v289 = 0;
local v290 = {};
local v291 = {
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
};
l_events_0.aim_fire(function(v292)
    hitchance = v292.hitchance;
    bt = v292.backtrack;
end);
l_events_0.render(function()
    -- upvalues: v23 (ref), v22 (ref)
    v23.misc.log_events:override();
    if not v22.features.widgets.select:get(2) then
        return;
    else
        v23.misc.log_events:override("0");
        return;
    end;
end);
l_events_0.aim_ack(function(v293)
    -- upvalues: v289 (ref), v288 (ref)
    if v293.state ~= nil then
        v289 = v289 + 1;
    else
        v288 = v288 + 1;
        v289 = v289 + 1;
    end;
end);
do
    local l_v291_0 = v291;
    v290.hurt = function(_, v296)
        -- upvalues: v22 (ref), l_entity_0 (ref), v264 (ref), l_v291_0 (ref), l_math_0 (ref)
        if not v22.features.widgets.select:get(2) then
            return;
        else
            local v297 = l_entity_0.get_local_player();
            local v298 = l_entity_0.get(v296.attacker, true);
            local l_weapon_0 = v296.weapon;
            local v300 = "hit";
            if l_weapon_0 == "hegrenade" then
                v300 = "naded";
            elseif l_weapon_0 == "inferno" then
                v300 = "burned";
            elseif l_weapon_0 == "knife" then
                v300 = "knifed";
            end;
            local v301 = v264();
            if v297 == v298 then
                local v302 = l_entity_0.get(v296.userid, true):get_name();
                local v303 = l_v291_0[v296.hitgroup];
                if v22.features.widgets.event_logger.ltype:get("Upper-Left") then
                    if v300 == "hit" then
                        print_dev(("hit \a%s%s\aDEFAULT in the \a%s%s\aDEFAULT for \a%s%d\aDEFAULT damage / hp remaining - \a%s%d\aDEFAULT [hc: %s%% / bt: %st]"):format(v301:to_hex(), v302:lower(), v301:to_hex(), v303, v301:to_hex(), v296.dmg_health, v301:to_hex(), v296.health, l_math_0.ceil(hitchance), bt));
                    else
                        print_dev(("%s \a%s%s\aDEFAULT for \a%s%d\aDEFAULT damage / hp remaining - \a%s%d\aDEFAULT"):format(v300, v301:to_hex(), v302:lower(), v301:to_hex(), v296.dmg_health, v301:to_hex(), v296.health));
                    end;
                end;
                if v22.features.widgets.event_logger.ltype:get("In Console") then
                    if v300 == "hit" then
                        print_raw(("\a%s%s \194\187\aDEFAULT hit \a%s%s\aDEFAULT in the \a%s%s\aDEFAULT for \a%s%d\aDEFAULT damage / hp remaining - \a%s%d\aDEFAULT [hc: %s%% / bt: %st]"):format(v301:to_hex(), v22.script:lower(), v301:to_hex(), v302:lower(), v301:to_hex(), v303, v301:to_hex(), v296.dmg_health, v301:to_hex(), v296.health, l_math_0.ceil(hitchance), bt));
                    else
                        print_raw(("\a%s%s \194\187\aDEFAULT %s \a%s%s\aDEFAULT for \a%s%d\aDEFAULT damage / hp remaining - \a%s%d\aDEFAULT"):format(v301:to_hex(), v22.script:lower(), v300, v301:to_hex(), v302:lower(), v301:to_hex(), v296.dmg_health, v301:to_hex(), v296.health));
                    end;
                end;
            end;
            return;
        end;
    end;
    l_events_0.player_hurt(function(v304)
        -- upvalues: v290 (ref)
        v290:hurt(v304);
    end);
    v290.miss = function(_, v306)
        -- upvalues: v22 (ref), l_entity_0 (ref), l_v291_0 (ref), v15 (ref), v264 (ref), l_math_0 (ref)
        if not v22.features.widgets.select:get(2) then
            return;
        else
            local _ = l_entity_0.get_local_player();
            if v306.state ~= nil then
                local v308 = v306.target:get_name();
                local v309 = l_v291_0[v306.wanted_hitgroup];
                local v310 = v15.helpers.rgba_to_hex(255, 0, 50, 255);
                if v306.state == "spread" or v306.state == "prediction error" then
                    v310 = v15.helpers.rgba_to_hex(255, 205, 0, 255);
                end;
                local v311 = v264();
                if v22.features.widgets.event_logger.ltype:get("Upper-Left") then
                    print_dev(("missed \a%s%s\aDEFAULT in the \a%s%s\aDEFAULT due to \a%s%s\aDEFAULT / estimated damage - \a%s%d\aDEFAULT [hc: %s%% / bt: %st]"):format(v310, v308:lower(), v310, v309, v310, v306.state, v310, v306.wanted_damage, l_math_0.ceil(v306.hitchance), v306.backtrack));
                end;
                if v22.features.widgets.event_logger.ltype:get("In Console") then
                    print_raw(("\a%s%s \194\187\aDEFAULT missed \a%s%s\aDEFAULT in the \a%s%s\aDEFAULT due to \a%s%s\aDEFAULT / estimated damage - \a%s%d\aDEFAULT [hc: %s%% / bt: %st]"):format(v311:to_hex(), v22.script:lower(), v310, v308:lower(), v310, v309, v310, v306.state, v310, v306.wanted_damage, l_math_0.ceil(v306.hitchance), v306.backtrack));
                end;
            end;
            return;
        end;
    end;
    l_events_0.aim_ack(function(v312)
        -- upvalues: v290 (ref)
        v290:miss(v312);
    end);
end;
v14.set_update_callback(function(v313)
    -- upvalues: l_entity_0 (ref)
    if v313 == l_entity_0.get_local_player() then
        return true;
    else
        return;
    end;
end);
v291 = {
    last_simtime = 0, 
    state = false, 
    origin = vector(0, 0, 0)
};
local function v317()
    -- upvalues: l_entity_0 (ref), v291 (ref)
    local v314 = l_entity_0.get_local_player();
    local v315 = v314:get_origin();
    local v316 = to_ticks(v314.m_flSimulationTime);
    if v316 - v291.last_simtime > 0 then
        if v291.origin:length() > 0 then
            v291.state = (v291.origin - v315):length2dsqr() > 4096;
        end;
        v291.origin = v315;
        v291.last_simtime = v316;
    end;
    return v291.state;
end;
local v318 = {
    counter = 0, 
    font = l_render_0.load_font("Verdana", 12, "a")
};
v318.panel = function(_)
    -- upvalues: v15 (ref), v22 (ref), l_entity_0 (ref), v14 (ref), v317 (ref), v318 (ref), l_render_0 (ref), v17 (ref)
    v15.helpers.alpha = v15.helpers.lerp("alpha_dbg", v22.features.widgets.select:get(3) and 255 or 0, 12);
    if v15.helpers.alpha == 0 then
        return;
    else
        local v320 = l_entity_0.get_local_player();
        if not v320 or not v320:is_alive() then
            return;
        else
            local v321 = v14.get_snapshot(v320);
            if v321 == nil then
                return;
            else
                local l_no_entry_1 = v321.command.no_entry;
                local v323 = v317();
                if l_no_entry_1.x then
                    if v318.last_defensive_x ~= nil and v318.last_defensive_x < l_no_entry_1.y and l_no_entry_1.x == l_no_entry_1.y then
                        v318.counter = v318.counter + 1;
                        v318.last_update_time = globals.realtime;
                    end;
                    if l_no_entry_1.x == 0 and v318.last_update_time ~= nil and globals.realtime - v318.last_update_time > 0.7 then
                        v318.counter = 0;
                        v318.last_update_time = nil;
                    end;
                    v318.last_defensive_x = l_no_entry_1.x;
                end;
                local l_x_0 = l_render_0.screen_size().x;
                local v325 = 10;
                if v22.features.widgets.select:get(1) then
                    local v326 = l_render_0.screen_size().x - v17.watermark_text * 1.3;
                    v325 = 10;
                    l_x_0 = v326;
                end;
                local v327 = 0;
                local function v332(v328, v329, v330, v331)
                    -- upvalues: l_render_0 (ref), v318 (ref), l_x_0 (ref), v325 (ref), v327 (ref), v15 (ref)
                    if v328 then
                        l_render_0.text(v318.font, vector(l_x_0 - 10, v325 + v327), v331 or color(240, v15.helpers.alpha), "r", v329 .. " -> " .. v330);
                        v327 = v327 + 13;
                    end;
                end;
                v332(v321.command.choke > 0, "choked_commands", v321.command.choke);
                v332(v321.command.shifting < 0, "shifted_ticks", v321.command.shifting);
                v332(v323, "lag_comp_broken", tostring(v323));
                v332(l_no_entry_1.x > 0, "defensive_cur", l_no_entry_1.x);
                v332(l_no_entry_1.y > 0, "defensive_max", l_no_entry_1.y);
                v332(v318.counter > 0, "defensive_cycles", v318.counter, color(255, 100, 100, v15.helpers.alpha));
                return;
            end;
        end;
    end;
end;
l_events_0.render(v318.panel);
local v333 = {};
local v334 = {};
local v335 = l_render_0.load_font("Calibri", 12, "adb");
local function v338(v336, v337)
    -- upvalues: l_math_0 (ref)
    v336.expire = v337.expire_time;
    v336.max_left_seconds = l_math_0.max(v336.max_left_seconds, v337.expire_time - globals.curtime);
    v336.vec = v337.entity:get_name() == "CInferno" and v337.entity:get_origin() or v337.closest_point;
    v336.close = v337.closest_point;
    v336.icon = v337.icon;
    v336.damage = v337.damage;
    v336.type = v337.type;
end;
local function v340(v339)
    return {
        expire = v339.expire_time, 
        max_left_seconds = v339.expire_time - globals.curtime, 
        vec = v339.entity:get_name() == "CInferno" and v339.entity:get_origin() or v339.closest_point, 
        close = v339.closest_point, 
        icon = v339.icon, 
        damage = v339.damage, 
        type = v339.type
    };
end;
do
    local l_v334_0, l_v335_0, l_v338_0, l_v340_0 = v334, v335, v338, v340;
    v333.update = function(v345)
        -- upvalues: l_v334_0 (ref), l_v340_0 (ref), l_v338_0 (ref)
        local v346 = v345.entity:get_index();
        if not l_v334_0[v346] then
            l_v334_0[v346] = l_v340_0(v345);
        else
            l_v338_0(l_v334_0[v346], v345);
        end;
        return false;
    end;
    v22.features.widgets.select:set_event("grenade_warning", v333.update, function(v347)
        return v347:get(4);
    end);
    local v348 = l_render_0.load_image_from_file("materials/panorama/images/icons/equipment/inferno.svg");
    v333.render = function()
        -- upvalues: l_v334_0 (ref), l_entity_0 (ref), l_render_0 (ref), v264 (ref), v348 (ref), v267 (ref), l_v335_0 (ref)
        for v349, v350 in pairs(l_v334_0) do
            local v351 = v350.expire - globals.curtime;
            if l_entity_0.get_local_player():is_alive() and v351 >= 0 and l_entity_0.get_local_player():get_origin():dist2d(v350.close) * 0.063 < 33 then
                local v352 = v351 / v350.max_left_seconds;
                local v353 = v350.vec:to_screen();
                local v354, _, v356 = l_render_0.get_offscreen(v350.vec, 1, true);
                if v356 then
                    v353 = v354;
                end;
                local v357 = v264();
                local v358 = 30;
                local v359 = v350.type == "Molly" and v348 or v350.icon;
                local l_damage_0 = v350.damage;
                local v361 = v350.type == "Molly" and v353 - vector(14, 20) or v353 - vector(7, 20);
                l_render_0.circle_gradient(v353, color(0, 100), v267(v357, 140), v358, 0, 1);
                l_render_0.circle_outline(v353, v357, v358 - 1, 360, v352, 3);
                l_render_0.texture(v359, v361, v357);
                if v350.type == "Molly" then
                    l_render_0.text(l_v335_0, v353 + vector(0, 16), color(200, 255), "c", string.format("%d", l_entity_0.get_local_player():get_origin():dist2d(v350.close) * 0.063));
                else
                    l_render_0.text(l_v335_0, v353 + vector(0, 16), color(200, 255), "c", l_damage_0);
                end;
            else
                l_v334_0[v349] = nil;
            end;
        end;
    end;
    v22.features.widgets.select:set_event("render", v333.render, function(v362)
        return v362:get(4);
    end);
end;
v334 = {
    render = function(_)
        -- upvalues: v22 (ref), v23 (ref), l_entity_0 (ref), v264 (ref), v15 (ref), v267 (ref), l_render_0 (ref)
        if not v22.features.visuals.custom_scope.value then
            return v23.visuals.override_zoom.overlay:override();
        else
            local v364 = l_entity_0.get_local_player();
            if not v364 or not v364:is_alive() then
                return;
            else
                v23.visuals.override_zoom.overlay:override("Remove All");
                local v365 = v264();
                v15.helpers.alpha = v15.helpers.lerp("alpha_zoom", v364.m_bIsScoped and 1 or 0, 8, 0.1);
                local v366 = v267(v365, 255 * v15.helpers.alpha);
                local v367 = v267(v365, 0);
                local v368 = l_render_0.screen_size().x / 2;
                local v369 = l_render_0.screen_size().y / 2;
                local v370 = v22.features.visuals.custom_scope.length.value * v15.helpers.alpha;
                local v371 = v22.features.visuals.custom_scope.gap.value * v15.helpers.alpha;
                if not v22.features.visuals.custom_scope.exclude:get("Left") then
                    l_render_0.gradient(vector(v368 - v371 - v370, v369 - 1), vector(v368 - v371, v369 + 1), v367, v366, v367, v366);
                end;
                if not v22.features.visuals.custom_scope.exclude:get("Right") then
                    l_render_0.gradient(vector(v368 + v371, v369 - 1), vector(v368 + v371 + v370, v369 + 1), v366, v367, v366, v367);
                end;
                if not v22.features.visuals.custom_scope.exclude:get("Upper") then
                    l_render_0.gradient(vector(v368 - 1, v369 - v371 - v370), vector(v368 + 1, v369 - v371), v367, v367, v366, v366);
                end;
                if not v22.features.visuals.custom_scope.exclude:get("Bottom") then
                    l_render_0.gradient(vector(v368 - 1, v369 + v371), vector(v368 + 1, v369 + v371 + v370), v366, v366, v367, v367);
                end;
                return;
            end;
        end;
    end
};
l_events_0.render(v334.render);
v335 = {
    damage = function(_)
        -- upvalues: l_entity_0 (ref), v15 (ref), v22 (ref), v23 (ref), l_render_0 (ref), l_math_0 (ref)
        local v373 = l_entity_0.get_local_player();
        if not v373 or not v373:is_alive() then
            return;
        else
            v15.helpers.alpha = v15.helpers.lerp("alpha_mindmg", v22.features.visuals.min_dmg.value and v22.features.visuals.min_dmg.style.value == "Always On" and 255 or 0, 12);
            v15.helpers.alphadva = v15.helpers.lerp("alpha_mindmg_2", v22.features.visuals.min_dmg.value and v22.features.visuals.min_dmg.style.value == "On Hotkey" and 255 or 0, 12);
            local v374 = false;
            local v375 = ui.get_binds();
            for v376 = 1, #v375 do
                local v377 = v375[v376];
                if v377.name == v23.rage.selection.damage:name() and v377.active then
                    v374 = true;
                end;
            end;
            local v378 = l_render_0.screen_size().x / 2 + 3;
            local v379 = l_render_0.screen_size().y / 2.055;
            if v15.helpers.alpha > 0 then
                v15.helpers.key_alpha = v15.helpers.lerp("animate_mindmg", v374 and v23.rage.selection.damage:get() - 0.1 or v23.rage.selection.damage:get(), 16);
                if l_math_0.ceil(v15.helpers.key_alpha) == -0 then
                    v15.helpers.key_alpha = 0;
                end;
                l_render_0.text(1, vector(v378, v379), color(255, v15.helpers.alpha), nil, l_math_0.ceil(v15.helpers.key_alpha));
            elseif v15.helpers.alphadva > 0 then
                v15.helpers.key_alpha = v15.helpers.lerp("animate_mindmg_2", v374 and 1 or 0, 12);
                l_render_0.text(1, vector(v378, v379), color(255, v15.helpers.alphadva * v15.helpers.key_alpha), nil, v23.rage.selection.damage:get());
            end;
            return;
        end;
    end
};
l_events_0.render(v335.damage);
v15.helpers.arrows = 0;
v335.arrows_font = l_render_0.load_font("Verdana", 24, "ad");
v335.arrows_font_2 = l_render_0.load_font("Calibri", 24, "abd");
v335.arrows = function(_)
    -- upvalues: v15 (ref), v22 (ref), l_entity_0 (ref), v264 (ref), l_render_0 (ref), v17 (ref), v267 (ref), v335 (ref)
    v15.helpers.alpha = v15.helpers.lerp("alpha_arrows", v22.features.visuals.arrows.value and 255 or 0, 12);
    if v15.helpers.alpha == 0 then
        return;
    else
        local v381 = l_entity_0.get_local_player();
        if not v381 or not v381:is_alive() then
            return;
        else
            local v382 = v264();
            local v383 = nil;
            local l_x_1 = l_render_0.screen_size().x;
            local l_y_2 = l_render_0.screen_size().y;
            if v22.features.visuals.arrows.style.value == "Modern" then
                v15.helpers.y = v15.helpers.lerp("y_arrows", v381.m_bIsScoped and 15 or 2, 12, 1);
                v15.helpers.arrows = v15.helpers.lerp("arrows", v17.manual.work() == 1 and 255 or 0, 12);
                v383 = v267(v382, v15.helpers.arrows * (v15.helpers.alpha / 255));
                l_render_0.text(v335.arrows_font, vector(l_x_1 / 2 - 50, l_y_2 / 2 - v15.helpers.y), v383, "c", "\226\169\185");
                v15.helpers.arrows = v15.helpers.lerp("arrows_2", v17.manual.work() == 2 and 255 or 0, 12);
                v383 = v267(v382, v15.helpers.arrows * (v15.helpers.alpha / 255));
                l_render_0.text(v335.arrows_font, vector(l_x_1 / 2 + 50, l_y_2 / 2 - v15.helpers.y), v383, "c", "\226\169\186");
            else
                v15.helpers.y = v15.helpers.lerp("y_arrows", v381.m_bIsScoped and 15 or 0, 12, 1);
                v15.helpers.arrows = v15.helpers.lerp("arrows", v17.manual.work() == 1 and 255 or 0, 12);
                v383 = v267(v382, v15.helpers.arrows * (v15.helpers.alpha / 255));
                l_render_0.text(v335.arrows_font_2, vector(l_x_1 / 2 - 50, l_y_2 / 2 - v15.helpers.y), v383, "c", "<");
                v15.helpers.arrows = v15.helpers.lerp("arrows_2", v17.manual.work() == 2 and 255 or 0, 12);
                v383 = v267(v382, v15.helpers.arrows * (v15.helpers.alpha / 255));
                l_render_0.text(v335.arrows_font_2, vector(l_x_1 / 2 + 50, l_y_2 / 2 - v15.helpers.y), v383, "c", ">");
            end;
            return;
        end;
    end;
end;
l_events_0.render(v335.arrows);
v338 = {
    font = l_render_0.load_font("Calibri Bold", vector(24, 24), "ad"), 
    dt = l_render_0.load_image_from_file("materials/panorama/images/icons/ui/bullet_burst.svg")
};
v338.render = function(_)
    -- upvalues: v22 (ref), l_entity_0 (ref), v23 (ref), v288 (ref), v289 (ref), v338 (ref), l_render_0 (ref), v15 (ref)
    if not v22.features.visuals.side_indicators.value then
        return;
    else
        local v387 = l_entity_0.get_local_player();
        if not v387 or not v387:is_alive() then
            return;
        else
            local v388 = false;
            local v389 = ui.get_binds();
            for v390 = 1, #v389 do
                local v391 = v389[v390];
                if v391.name == v23.rage.selection.damage:name() and v391.active then
                    v388 = true;
                end;
            end;
            local v392 = v288 / v289;
            local v393 = "0 / 0 (0%)";
            if v392 > 0 then
                v393 = string.format("%d / %d (%2.0f%%)", v288, v289, v392 * 100);
            end;
            local v394 = {
                [1] = {
                    index = 5, 
                    text = "FS", 
                    icon = v338.dt, 
                    key = v23.aa.angles.freestanding:get(), 
                    color = {
                        [1] = 215, 
                        [2] = 211, 
                        [3] = 213
                    }
                }, 
                [2] = {
                    index = 7, 
                    text = "SAFE", 
                    icon = v338.dt, 
                    key = v23.rage.safety.force_safety:get() == "Force", 
                    color = {
                        [1] = 215, 
                        [2] = 211, 
                        [3] = 213
                    }
                }, 
                [3] = {
                    index = 8, 
                    text = "BAIM", 
                    icon = v338.dt, 
                    key = v23.rage.safety.force_baim:get() == "Force", 
                    color = {
                        [1] = 215, 
                        [2] = 211, 
                        [3] = 213
                    }
                }, 
                [4] = {
                    index = 3, 
                    text = "PING", 
                    icon = v338.dt, 
                    key = v22.features.misc.unlock_ping:get() > 0 or v23.misc.fake_latency:get() > 0, 
                    color = {
                        [1] = 215, 
                        [2] = 211, 
                        [3] = 213
                    }
                }, 
                [5] = {
                    index = 2, 
                    text = "OSAA", 
                    icon = v338.dt, 
                    key = v23.rage.main.hideshots:get() and not v23.rage.main.doubletap:get(), 
                    color = {
                        [1] = 215, 
                        [2] = 211, 
                        [3] = 213
                    }
                }, 
                [6] = {
                    index = 1, 
                    text = "DT", 
                    icon = v338.dt, 
                    icon_2 = rage.exploit:get() == 1 and v338.dt, 
                    key = v23.rage.main.doubletap:get(), 
                    color = rage.exploit:get() == 1 and {
                        [1] = 215, 
                        [2] = 211, 
                        [3] = 213
                    } or {
                        [1] = 255, 
                        [2] = 0, 
                        [3] = 50
                    }
                }, 
                [7] = {
                    index = 6, 
                    text = "DA", 
                    icon = v338.dt, 
                    key = v23.rage.main.enabled.dormant:get(), 
                    color = {
                        [1] = 215, 
                        [2] = 211, 
                        [3] = 213
                    }
                }, 
                [8] = {
                    index = 4, 
                    text = "MD", 
                    icon = v338.dt, 
                    key = v388, 
                    color = {
                        [1] = 215, 
                        [2] = 211, 
                        [3] = 213
                    }
                }, 
                [9] = {
                    index = 9, 
                    key = true, 
                    text = v393, 
                    color = {
                        [1] = 215, 
                        [2] = 211, 
                        [3] = 213
                    }
                }
            };
            local v395 = 29;
            local v396 = l_render_0.screen_size().y / 1.47 + 1;
            local v397 = 0;
            v15.helpers.offset = 0;
            for _, v399 in ipairs(v394) do
                if v22.features.visuals.side_indicators.elements:get(v399.index) then
                    if v22.features.visuals.side_indicators.style.value == "CS:GO" and v399.key then
                        local v400 = l_render_0.measure_text(v338.font, nil, v399.text);
                        l_render_0.gradient(vector(v395 - 10, v396 + v397 - 5), vector(v395 + v400.x / 2, v396 + v397 + 25), color(0, 0, 0, 0), color(0, 0, 0, 55), color(0, 0, 0, 0), color(0, 0, 0, 55));
                        l_render_0.gradient(vector(v395 + v400.x / 2, v396 + v397 - 5), vector(v395 + v400.x + 10, v396 + v397 + 25), color(0, 0, 0, 55), color(0, 0, 0, 0), color(0, 0, 0, 55), color(0, 0, 0, 0));
                        l_render_0.text(v338.font, vector(v395, v396 + v397), color(v399.color[1], v399.color[2], v399.color[3], 255), nil, v399.text);
                        v397 = v397 - 40;
                    elseif v22.features.visuals.side_indicators.style.value == "CS2" then
                        v15.helpers.alpha = v15.helpers.lerp("lilith_ind_" .. v399.text .. "_alpha", v399.key and 255 or 0, 12);
                        local v401 = l_render_0.measure_text(v338.font, nil, v399.text);
                        l_render_0.rect(vector(v395 - 10, v396 + v397 - 5), vector(v395 + v401.x + 10, v396 + v397 + 25), color(0, 0, 0, 55 * (v15.helpers.alpha / 255)), 4);
                        l_render_0.text(v338.font, vector(v395, v396 + v397), color(v399.color[1], v399.color[2], v399.color[3], v15.helpers.alpha), nil, v399.text);
                        v15.helpers.offset = v15.helpers.lerp("lilith_ind_" .. v399.text, v399.key and 40 or 0);
                        v397 = v397 - v15.helpers.offset;
                    end;
                end;
            end;
            return;
        end;
    end;
end;
l_events_0.render(v338.render);
v340 = {};
v15.helpers.zoom = 0;
v340.animate = function(_, v403)
    -- upvalues: v22 (ref), l_entity_0 (ref), v15 (ref)
    if not v22.features.visuals.animated_zoom.value then
        return;
    else
        local v404 = l_entity_0.get_local_player();
        if not v404 or not v404:is_alive() then
            return;
        else
            local l_m_bIsScoped_0 = v404.m_bIsScoped;
            local l_value_5 = v22.features.visuals.animated_zoom.fov.value;
            v15.helpers.zoom = v15.helpers.lerp("zoom", l_m_bIsScoped_0 and l_value_5 or 0, v22.features.visuals.animated_zoom.speed.value);
            v403.fov = v403.fov - v15.helpers.zoom;
            return;
        end;
    end;
end;
l_events_0.override_view(function(v407)
    -- upvalues: v340 (ref)
    v340:animate(v407);
end);
local v412 = {
    render = function(_)
        -- upvalues: l_render_0 (ref), v15 (ref), v22 (ref)
        local l_x_2 = l_render_0.screen_size().x;
        local l_y_3 = l_render_0.screen_size().y;
        v15.helpers.alpha = v15.helpers.lerp("aspect_alpha", v22.features.visuals.aspect.value and 52 or 0, 12);
        if v15.helpers.alpha == 0 then
            return;
        else
            local v411 = l_x_2 / l_y_3;
            v15.helpers.ratio = v15.helpers.lerp("ratio", v22.features.visuals.aspect.value and v22.features.visuals.aspect.ratio.value * 0.01 or v411, 12);
            if v15.helpers.ratio == v411 then
                cvar.r_aspectratio:float(0);
                return;
            else
                cvar.r_aspectratio:float(v15.helpers.ratio, true);
                return;
            end;
        end;
    end
};
l_events_0.render(v412.render);
l_events_0.shutdown(function()
    cvar.r_aspectratio:float(0);
end);
local v413 = {};
v15.helpers.view_fov = 0;
v15.helpers.view_x = 0;
v15.helpers.view_y = 0;
v15.helpers.view_z = 0;
v413.render = function(_)
    -- upvalues: v15 (ref), v22 (ref)
    v15.helpers.alpha = v15.helpers.lerp("viewmodel_alpha", v22.features.visuals.viewmodel.value and 52 or 0, 12);
    if v15.helpers.alpha == 0 then
        return;
    else
        if v22.features.visuals.viewmodel.value then
            v15.helpers.view_fov = v15.helpers.lerp("view_fov", v22.features.visuals.viewmodel.fov.value, 12);
            v15.helpers.view_x = v15.helpers.lerp("view_x", v22.features.visuals.viewmodel.x.value / 10, 12);
            v15.helpers.view_y = v15.helpers.lerp("view_y", v22.features.visuals.viewmodel.y.value / 10, 12);
            v15.helpers.view_z = v15.helpers.lerp("view_z", v22.features.visuals.viewmodel.z.value / 10, 12);
        else
            v15.helpers.view_fov = v15.helpers.lerp("view_fov", 68, 12);
            v15.helpers.view_x = v15.helpers.lerp("view_x", 2.5, 12);
            v15.helpers.view_y = v15.helpers.lerp("view_y", 0, 12);
            v15.helpers.view_z = v15.helpers.lerp("view_z", -1.5, 12);
        end;
        cvar.viewmodel_fov:float(v15.helpers.view_fov, true);
        cvar.viewmodel_offset_x:float(v15.helpers.view_x, true);
        cvar.viewmodel_offset_y:float(v15.helpers.view_y, true);
        cvar.viewmodel_offset_z:float(v15.helpers.view_z, true);
        return;
    end;
end;
l_events_0.render(v413.render);
l_events_0.shutdown(function()
    cvar.viewmodel_fov:float(68, true);
    cvar.viewmodel_offset_x:float(2.5, true);
    cvar.viewmodel_offset_y:float(0, true);
    cvar.viewmodel_offset_z:float(-1.5, true);
end);
local v415 = {};
local v416 = "";
local v417 = false;
local v418 = v11.cast("int(__fastcall*)(const char*, const char*)", utils.opcode_scan("engine.dll", "53 56 57 8B DA 8B F9 FF 15"));
v415.clan_tag_anim = function(_, v420, v421)
    -- upvalues: l_math_0 (ref)
    if not globals.is_connected then
        return;
    else
        local v422 = "               " .. v420 .. "                      ";
        local _ = globals.tickinterval;
        local v424 = (globals.tickcount + l_math_0.floor(utils.net_channel().avg_latency[0] + 0.22 / globals.tickinterval + 0.5)) / l_math_0.floor(0.3 / globals.tickinterval + 0.5);
        v424 = v421[l_math_0.floor(v424 % #v421) + 1] + 1;
        return string.sub(v422, v424, v424 + 15);
    end;
end;
do
    local l_v416_0, l_v417_0, l_v418_0 = v416, v417, v418;
    v415.clan_tag = function(_)
        -- upvalues: v22 (ref), l_entity_0 (ref), v415 (ref), l_v416_0 (ref), l_v418_0 (ref), l_v417_0 (ref)
        local l_value_6 = v22.features.misc.clantag.value;
        if l_value_6 then
            local v430 = l_entity_0.get_local_player();
            local v431 = v415:clan_tag_anim(v22.script:lower() .. ".nl", {
                [1] = 0, 
                [2] = 1, 
                [3] = 2, 
                [4] = 3, 
                [5] = 4, 
                [6] = 5, 
                [7] = 6, 
                [8] = 7, 
                [9] = 8, 
                [10] = 9, 
                [11] = 10, 
                [12] = 11, 
                [13] = 12, 
                [14] = 13, 
                [15] = 13, 
                [16] = 13, 
                [17] = 13, 
                [18] = 13, 
                [19] = 13, 
                [20] = 13, 
                [21] = 13, 
                [22] = 13, 
                [23] = 13, 
                [24] = 14, 
                [25] = 15, 
                [26] = 16, 
                [27] = 17, 
                [28] = 18, 
                [29] = 19, 
                [30] = 20, 
                [31] = 21, 
                [32] = 22, 
                [33] = 23, 
                [34] = 24, 
                [35] = 25, 
                [36] = 26, 
                [37] = 27
            });
            if v430 ~= nil and globals.is_connected and globals.choked_commands and v431 ~= l_v416_0 then
                l_v418_0(v431, v431);
                l_v416_0 = v431;
            end;
        elseif l_v417_0 then
            l_v418_0("", "");
        end;
        l_v417_0 = l_value_6;
    end;
    l_events_0.render(v415.clan_tag);
    v415.phrases = {
        kill = {
            [1] = {
                [1] = "\208\186\208\190\208\186\208\184 \209\143\208\186\208\184"
            }, 
            [2] = {
                [1] = "\208\191\208\176\209\131 \208\191\208\176\209\131", 
                [2] = "\209\133\208\176\209\133\208\176 \209\130\208\184 \208\177\209\139\208\187 \209\131\208\177\208\184\209\130"
            }, 
            [3] = {
                [1] = "\208\145\208\158\208\156\208\150\208\152\208\154 \208\149\208\145\208\163 \208\162\208\175 \208\157\208\149 \208\159\208\163\208\154\208\144\208\153"
            }, 
            [4] = {
                [1] = "\208\161\208\158\208\161\208\149\208\168\208\172 \208\156\208\157\208\149 \208\154\208\144\208\154 \208\160\208\144\208\154 \208\146 \208\162\208\149\208\155\208\175\208\167\208\172\208\174 \208\159\208\158\208\160\208\163 \208\155\208\158\208\155\208\152\208\154(("
            }, 
            [5] = {
                [1] = "\208\162\208\171 \208\167\208\158 \208\154\208\158\208\157\208\164\208\152\208\147 \208\163\208\150\208\149 \208\163 \208\159\208\158\208\146\208\160\208\158\208\162\208\152\208\154\208\144 \208\154\208\163\208\159\208\152\208\162\208\172 \208\157\208\144 \208\159\208\160\208\149\208\148\208\152\208\154\208\162 \208\157\208\149 \208\156\208\158\208\150\208\149\208\168\208\172", 
                [2] = "\208\161\208\144\208\161\208\144\208\155?"
            }, 
            [6] = {
                [1] = "\208\167\208\149 \208\183\208\176\208\188\208\186\208\180\209\139\209\136\209\140 \208\177\208\181\208\183 emberlash \208\178 2024?"
            }, 
            [7] = {
                [1] = "\208\144\208\155\208\190 \208\177\208\190\208\188\208\182 \208\180\208\176 \209\130\208\181\208\177\208\181 \208\180\208\176\208\182\208\181 sm_metan \208\189\208\181 \208\191\208\190\208\188\208\190\208\182\208\181\209\130 \208\187\208\190\208\187"
            }, 
            [8] = {
                [1] = "\208\165\208\146\208\144\208\162\208\152\208\162\209\140 \208\191\209\131\208\186\208\176\209\130\209\140 \208\179\208\190\208\178\208\189\208\190 \209\130\209\131\208\191\208\190\208\181 \208\184\208\180\208\184 \209\131\208\177\208\181\208\185\209\129\209\143 \208\189\208\176\209\133\209\131\208\185", 
                [2] = "\208\184\208\180\208\184 \208\183\208\176\208\185\208\180\208\184 \208\178 \208\188\208\190\208\185 \208\187\209\131\209\135\209\136\208\184\208\185 \208\180\208\184\209\129\208\186\208\190\209\128\208\180 - discord.gg/emberlash"
            }, 
            [9] = {
                [1] = "\208\191\208\181\209\128\208\181\208\184\208\179\209\128\208\176\208\189\208\176 12 \208\187\208\181\209\130\208\186\208\176 \208\181\208\177\209\131\209\135\208\176\209\143"
            }, 
            [10] = {
                [1] = "\208\187\208\190\208\187\208\184\208\186 \208\177\209\128\208\176\209\130\208\176\208\189\209\135\208\184\208\186 \209\130\208\181\208\177\208\181 \209\129\208\178\208\181\209\128\209\133\209\128\208\176\208\183\209\131\208\188\209\131 \209\130\208\190\208\187\209\140\208\186\208\190 vs xoxain \208\184 \208\184\208\179\209\128\208\176\209\130\209\140"
            }, 
            [11] = {
                [1] = "\209\135\208\181 \209\130\208\190 \209\130\209\139 \208\188\208\190\208\184 \208\179\209\128\209\143\208\183\208\189\209\139\208\181 \209\143\208\184\209\135\208\186\208\184 \208\190\208\177\208\187\208\184\208\183\208\176\208\187 \209\129\209\139\208\189 \209\145\208\177\208\176\208\189\208\190\208\185 \208\191\208\184\208\183\208\180"
            }, 
            [12] = {
                [1] = "\209\129\209\139\208\189 \209\136\208\187\209\142\209\133\208\184 \209\130\209\139 \208\180\209\131\208\188\208\176\208\187 \208\188\208\190\208\185 \208\177\208\184\208\179\208\179\208\184 \208\180\208\182\208\190\208\189-\208\190\208\189 by powrotic \209\129\209\128\208\176\208\178\208\189\208\184\209\130\209\129\209\143 \209\129 \209\130\208\178\208\190\208\181\208\185?"
            }, 
            [13] = {
                [1] = "\208\155\208\158\208\155 \208\152\208\148\208\152 \208\160\208\175\208\155\208\154\208\144 \208\160\208\158\208\151\208\158\208\146\208\171\208\149 \208\146\208\152\208\151\208\163\208\144\208\155\208\171 \208\186\209\131\208\191\208\184 \209\132\208\181\208\188\208\177\208\190\208\185\209\135\208\184\208\186", 
                [2] = "discord.gg/emberlash"
            }, 
            [14] = {
                [1] = "\209\130\208\186 \208\189\209\131 \208\184 \208\189\208\181 \208\190\209\130\208\186\209\128\209\139\208\178\208\176\208\185 \209\128\208\190\209\130\208\184\208\186", 
                [2] = "\209\133\209\131\208\181\209\129\208\190\209\129", 
                [3] = "\208\187\209\131\209\135\209\136\208\181 \208\184\208\180\208\184 \208\187\209\131\208\176\209\136\208\186\209\131 \208\188\208\190\209\142 \208\186\209\131\208\191\208\184 discord.gg/emberlash"
            }, 
            [15] = {
                [1] = "\208\187\208\190\208\187 \208\180\208\176 \208\180\208\176\208\182\208\181 \208\191\208\183 \209\130\208\181\208\177\209\143 \208\191\208\181\209\128\208\181\208\184\208\179\208\187\208\176\208\181\209\130 \208\187\208\190\208\187\208\181\208\186", 
                [2] = "\208\184\208\180\208\184 \208\187\209\131\208\176\209\136\208\186\209\131 (emberlash) \208\191\209\128\208\184\208\186\209\131\208\191\208\184"
            }, 
            [16] = {
                [1] = "\208\187\208\190\208\187 \209\130\209\139 \209\135\208\181 \208\186\208\176\208\186 \209\130\208\176\208\189\208\176\209\128\209\131 \208\178\208\181\209\129\208\181\208\187\209\139\208\185 \208\186\208\187\208\190\209\131\208\189++("
            }, 
            [17] = {
                [1] = "\209\137\208\176\209\129 \209\136\208\176\209\133\208\176 \208\178\209\139\208\185\208\180\208\181\209\130 \208\184\208\183 \208\186\208\190\208\188\209\139 \208\184 \208\191\208\184\208\183\208\180\208\176 \209\130\208\181\208\177\208\181 \208\184 \209\130\208\178\208\190\208\184\208\188 \208\176\208\189\209\130\208\184\208\191\208\176\208\191\208\176\208\180\208\176\208\184\208\186\208\176\208\188"
            }, 
            [18] = {
                [1] = "\208\187\208\190\208\187 \209\135\208\181\208\187 \208\186\209\128\208\184\208\189\208\182 ", 
                [2] = "\209\137\208\176\209\129 \208\188\208\190\209\143 \208\177\209\128\208\176\209\130\208\178\208\176 \209\129 Bl\195\163ss\196\147d \208\183\208\176\208\187\208\181\209\130\208\184\209\130"
            }, 
            [19] = {
                [1] = "\208\163\208\177\208\184\208\187\208\184?", 
                [2] = "\208\151\208\189\208\176\209\135\208\184\209\130 \208\191\208\181\209\128\208\181\208\184\208\179\209\128\208\176\208\187\208\184"
            }, 
            [20] = {
                [1] = "\208\188\208\190\208\185 emberlash \208\190\209\130\209\135\208\184\208\189\209\135\208\176\208\189\209\135\208\190\208\189\208\184\208\187 \209\130\208\181\208\177\209\143 \208\191\209\128\208\184\208\180\209\131\209\128\208\190\208\186"
            }, 
            [21] = {
                [1] = "\208\179\208\190\208\178\208\190\209\128\208\184\209\136\209\140 \209\135\208\184\209\130 \208\188\208\184\209\129\209\129\208\176\208\181\209\130 \208\184\208\180\208\184 \208\186\209\131\208\191\208\184 sm_metan #emberlash"
            }, 
            [22] = {
                [1] = "\209\135\208\190 \208\183\208\176\208\191\209\128\208\181\208\180\208\184\208\186\209\130\208\184\208\187\208\184 \209\130\208\181\208\177\209\143 \208\187\208\190\209\136\208\191\208\181\208\180?", 
                [2] = "\208\184\208\180\208\184 \208\178\208\179\208\181\209\130\208\176\208\185 \208\179\209\128\208\184\208\188\209\131\208\176\209\128\209\139 \208\191\208\190\208\178\209\128\208\190\209\130\208\184\208\186\208\176"
            }, 
            [23] = {
                [1] = "\209\129\208\190\209\129\208\184 \209\133\209\131\208\185\209\134\208\176 \208\191\208\187\208\176\208\186\209\129\208\176 \208\182\208\176\208\187\208\186\208\176\209\143", 
                [2] = "\209\135\208\181 \209\130\209\139 \209\130\208\176\208\188 \208\178\209\143\208\186\208\176\208\181\209\136\209\140 \208\188\208\190\208\185 emberlash \209\130\208\181 \208\178 \209\128\208\190\209\130\208\184\208\186 \208\189\208\176\208\180\208\176\208\178\208\176\208\187"
            }, 
            [24] = {
                [1] = "\209\135\209\130\208\190 \209\135\209\130\208\190 \209\131\208\177\208\184\209\137\208\181 \209\129\208\186\208\176\209\128\208\181\208\180 \208\178\209\129\208\181 \208\186\208\176\209\128\209\130\209\139 \208\184\208\183\208\184"
            }, 
            [25] = {
                [1] = "\209\137\208\176\209\129 \208\191\209\128\208\190\209\130\208\176\208\191\208\176\209\142 \209\130\208\181\208\177\209\143 \208\186\208\176\208\186 \209\130\208\176\208\191\208\176\209\142 \209\133\208\176\208\188\209\129\209\130\208\181\209\128\208\186\208\190\208\184\208\189"
            }, 
            [26] = {
                [1] = "\208\187\208\190\208\187 \209\131\208\177\208\184\208\187 \208\186\209\131\208\191\208\184 emberlash"
            }, 
            [27] = {
                [1] = "\209\128\208\176\208\189\208\180\208\181\209\128\208\176\208\189\208\180\208\181\209\128\208\176\208\189\208\180\208\181\208\178\209\131 \209\130\208\178\208\190\209\143 \208\188\208\176\209\130\209\140 \209\136\208\187\209\142\209\133\208\176 \209\129\208\190\209\129\208\176\208\187\208\176 \208\189\208\176\209\143\208\178\209\131"
            }, 
            [28] = {
                [1] = "1", 
                [2] = "\209\130\208\181\208\191\208\181\209\128\209\140 \208\180\209\131\208\188\208\176\208\185 \208\186\209\130\208\190 \209\141\209\130\208\190 \208\189\208\176\208\191\208\184\209\129\208\176\208\187)))"
            }, 
            [29] = {
                [1] = "\208\188\209\139 \208\187\208\181\209\130\208\184\208\188 \208\189\208\184\208\183\208\186\208\190", 
                [2] = "\208\178 \208\177\208\190\209\136\208\186\208\181 \209\133\209\128\208\176\208\189\209\142 \208\178\209\129\208\181 emberlash"
            }, 
            [30] = {
                [1] = "\209\129\208\189\208\190\208\178\208\176 \208\191\208\176\208\187\209\142 \208\178 \209\141\208\186\209\128\208\176\208\189", 
                [2] = "\209\129\208\189\208\190\208\178\208\176 \208\178\208\184\208\182\209\131 \209\141\209\130\208\190\209\130 \208\180\208\184\209\129\208\186\208\190\209\128\208\180", 
                [3] = ".gg/emberlash"
            }, 
            [31] = {
                [1] = "1", 
                [2] = "\208\184\208\180\208\184 \209\130\209\139 \208\189\208\176\209\133\209\131\208\185 \208\180\208\181\208\177\208\184\208\187\208\184\208\189\208\176"
            }, 
            [32] = {
                [1] = "1", 
                [2] = "\208\164\208\165\208\144\208\164\208\171\208\165\208\144\208\171\208\165\208\164\208\144\208\165", 
                [3] = "\208\177\208\190\208\188\208\182 \209\130\209\139 \208\186\209\131\208\180\208\176"
            }, 
            [33] = {
                [1] = "\208\188\208\190\209\143 \209\129\208\184\208\187\208\176 emberlash", 
                [2] = "\209\135\209\130\208\190 \208\189\208\181 \208\177\209\128\208\184\208\186\208\176\209\142 \208\187\209\134\209\136\208\181\209\135\208\186\209\131"
            }, 
            [34] = {
                [1] = "\209\141\209\130\208\190 \208\191\209\128\208\190\208\184\209\129\209\133\208\190\208\180\208\184\209\130 \208\178 \208\180\208\181\208\185\209\129\209\130\208\178\208\184\209\130\208\181\208\187\209\140\208\189\208\190\209\129\209\130\208\184?", 
                [2] = "1"
            }
        }, 
        death = {
            [1] = {
                [1] = "\208\189\209\131 \208\190\208\189 \208\182\208\181 \209\128\208\181\208\176\208\187\209\140\208\189\208\190", 
                [2] = "\208\191\208\190\208\180\209\128\209\139\208\178\208\176\208\181\209\130 \209\129\208\181\208\177\209\143", 
                [3] = "\208\184 \209\143 \208\189\208\181 \208\188\208\190\208\179\209\131 \208\191\208\190\208\191\208\176\209\129\209\130\209\140"
            }, 
            [2] = {
                [1] = "\209\130\209\139 \209\135\208\181 \208\178\208\176\209\137\208\181 \208\181\208\177\208\176\208\189\209\131\209\130\209\139\208\185?", 
                [2] = "\209\143 \209\130\208\178\208\190\209\142 \208\188\208\176\209\130\209\140 \208\181\208\177\208\176\208\187", 
                [3] = "\208\181\208\177\208\176\208\189\209\139\208\185 \209\130\209\131\208\191\208\190\208\185 \209\131\208\177\208\187\209\142\208\180\208\190\208\186"
            }, 
            [3] = {
                [1] = "\208\178 \209\141\209\130\208\190\208\188 \209\128\208\176\209\131\208\189\208\180\208\181 \209\141\208\188\208\177\208\181\209\128\208\187\208\176\209\136\208\184\208\186 \208\189\208\181 \208\191\209\128\208\190\208\186\208\181\209\128\208\184\208\187", 
                [2] = "\208\183\208\189\208\176\209\135\208\184\209\130 \208\191\209\128\208\190\208\186\208\181\209\128\208\184\209\130 \208\178 \209\129\208\187\208\181\208\180\209\131\209\142\209\137\208\181\208\188"
            }, 
            [4] = {
                [1] = "\208\190\208\191\209\143\209\130\209\140 \208\179\208\190\208\178\208\189\208\190 \209\131\208\177\208\184\208\178\208\176\208\181\209\130", 
                [2] = "\209\143 \208\191\209\128\208\190\209\129\209\130\208\190 \208\189\208\181 \208\188\208\190\208\179\209\131 \209\131\208\182\208\181"
            }, 
            [5] = {
                [1] = "\208\189\209\131 \208\186\208\176\208\186 \209\130\209\139 \208\188\208\190\208\184 \208\176\208\189\209\130\208\184\208\176\208\184\208\188\209\139 \209\130\208\176\208\191\208\176\208\181\209\136\209\140 \208\178 \209\141\208\188\208\177\208\181\209\128\208\187\208\176\209\136\208\181??", 
                [2] = "\209\135\208\181 \208\181\208\177\209\131 \208\180\208\176\208\187?"
            }, 
            [6] = {
                [1] = "\209\143 \208\189\208\181 \208\188\208\190\208\179\209\131 \208\178 \209\130\208\181\208\177\209\143 \208\191\208\190\208\191\208\176\209\129\209\130\209\140", 
                [2] = "\209\129\208\180\208\181\208\187\208\176\208\181\209\136\209\140 \208\188\208\189\208\181 \209\130\208\176\208\186\208\184\208\181 \208\182\208\181 \208\191\209\128\208\181\209\129\208\181\209\130\208\184\208\186\208\184?", 
                [3] = "\208\189\208\176 emberlash.nl"
            }, 
            [7] = {
                [1] = "\208\157\208\163 \208\167\208\162\208\158 \208\162\208\171 \208\151\208\144 \208\148\208\158\208\155\208\145\208\158\208\149\208\145", 
                [2] = "\208\145\208\155\208\175\208\148\208\152\208\157\208\144 \208\149\208\145\208\144\208\157\208\144 \208\175 \208\162\208\172\208\175\208\146\208\158\208\174 \208\156\208\144\208\162\208\172 \208\149\208\145\208\144\208\155"
            }, 
            [8] = {
                [1] = "\209\129\209\139\208\189 \209\136\208\187\209\142\209\133\208\184 \208\181\208\177\208\176\208\189\208\190\208\185 \209\143 \208\191\209\128\208\190\209\129\209\130\208\190 \208\189\208\181 \208\183\208\189\208\176\209\142 \208\186\208\176\208\186 \209\130\208\181\208\177\209\143 \208\181\209\137\209\145 \208\189\208\176\208\183\208\178\208\176\209\130\209\140", 
                [2] = "\208\183\208\176 \209\130\208\178\208\190\208\184 \208\180\208\181\208\185\209\129\209\130\208\178\208\184\209\143 \208\191\208\184\208\180\208\176\209\128\208\176\209\129"
            }, 
            [9] = {
                [1] = "\208\186\208\176\208\186\208\190\208\185 \208\182\208\181 \209\130\209\139 \208\165\208\163\208\149\208\161\208\158\208\161", 
                [2] = "\208\157\208\163 \208\175 \208\156\208\152\208\161\208\161\208\144\208\174 \208\149\208\156\208\163 \208\146 \208\160\208\163\208\154\208\163 \208\144 \208\158\208\157 \208\148\208\163\208\156\208\144\208\149\208\162", 
                [3] = "\208\167\208\162\208\158 \208\173\208\162\208\158 \208\155\208\166"
            }
        }
    };
    v415.phrase_count = {
        death = 0, 
        kill = 0
    };
    v415.trashtalk = function(v432)
        -- upvalues: v22 (ref), l_entity_0 (ref), v415 (ref)
        if not v22.features.misc.trashtalk.value then
            return;
        else
            local v433 = l_entity_0.get_local_player();
            local v434 = l_entity_0.get(v432.userid, true);
            local v435 = l_entity_0.get(v432.attacker, true);
            if not v433 or not v434 or not v435 then
                return;
            else
                v415.phrase_count.death = v415.phrase_count.death % #v415.phrases.death + 1;
                v415.phrase_count.kill = v415.phrase_count.kill % #v415.phrases.kill + 1;
                local v436 = {
                    death = v415.phrases.death[v415.phrase_count.death], 
                    kill = v415.phrases.kill[v415.phrase_count.kill]
                };
                local function v440(v437)
                    for v438 = 1, #v437 do
                        do
                            local l_v438_0 = v438;
                            utils.execute_after(l_v438_0 * 3, function()
                                -- upvalues: v437 (ref), l_v438_0 (ref)
                                utils.console_exec(("say %s"):format(v437[l_v438_0]));
                            end);
                        end;
                    end;
                end;
                if v22.features.misc.trashtalk.work:get("On Kill") and v435 == v433 and v434 ~= v433 then
                    v440(v436.kill);
                elseif v22.features.misc.trashtalk.work:get("On Death") and v434 == v433 and v435 ~= v433 then
                    v440(v436.death);
                end;
                return;
            end;
        end;
    end;
    l_events_0.player_death(v415.trashtalk);
end;
v416 = {
    createmove = function(_)
        -- upvalues: v22 (ref), v23 (ref)
        if not v22.features.misc.unlock_ping.value == 0 then
            v23.misc.fake_latency:override();
            return;
        else
            local l_value_7 = v22.features.misc.unlock_ping.value;
            v23.misc.fake_latency:override(l_value_7);
            return;
        end;
    end
};
l_events_0.createmove(v416.createmove);
v417 = {
    tracer_circle_intersection = function(_, v444, v445, v446)
        -- upvalues: l_math_0 (ref)
        local v447 = l_math_0.abs(v444.x) > l_math_0.abs(v444.y);
        local v448 = nil;
        local v449 = nil;
        local v450 = nil;
        local v451 = nil;
        local v452 = nil;
        local v453 = nil;
        local v454 = nil;
        local v455 = nil;
        local v456 = nil;
        local v457 = nil;
        if v447 then
            v448 = v444.y / v444.x;
            v449 = 1 + v448 * v448;
            v450 = -2 * v445.x - 2 * v448 * v445.y;
        else
            v448 = v444.x / v444.y;
            v449 = 1 + v448 * v448;
            v450 = -2 * v445.y - 2 * v448 * v445.x;
        end;
        v451 = v445:length2dsqr() - v446 * v446;
        v452 = v450 * v450 - 4 * v449 * v451;
        if v452 < 0 then
            return v445 + (v444 * v445:dot(v444) - v445):normalized() * v446;
        elseif v452 < 0.001 then
            if v447 then
                v456 = -v450 / (2 * v449);
                v457 = v448 * v456;
            else
                v457 = -v450 / (2 * v449);
                v456 = v448 * v457;
            end;
            return vector(v456, v457);
        else
            v453 = l_math_0.sqrt(v452);
            if v447 then
                v456 = (-v450 + v453) / (2 * v449);
                v457 = v448 * v456;
                v454 = vector(v456, v457);
                v456 = (-v450 - v453) / (2 * v449);
                v457 = v448 * v456;
                v455 = vector(v456, v457);
            else
                v457 = (-v450 + v453) / (2 * v449);
                v456 = v448 * v457;
                v454 = vector(v456, v457);
                v457 = (-v450 - v453) / (2 * v449);
                v456 = v448 * v457;
                v455 = vector(v456, v457);
            end;
            local v458;
            if v444:dot(v454) <= v444:dot(v455) or not v454 then
                v458 = v455;
            else
                v458 = v454;
            end;
            return v458;
        end;
    end, 
    calc_pitch = function(_, v460, v461, v462, v463, v464)
        -- upvalues: l_math_0 (ref)
        local v465 = l_math_0.clamp(v463 * 0.9, 15, 750) * (l_math_0.clamp(v464, 0, 1) * 0.7 + 0.3);
        local v466 = v462 * 1.25 + v460 * v465;
        local _ = vector(v462.x, v462.y, v461) * 1.25 + v460 * v465;
        local v468 = v466:angles();
        local v469 = v460:angles().x - v468.x;
        return v469 * (l_math_0.cos(l_math_0.rad(v469)) + 1) * 0.5;
    end
};
v417.calc_yaw = function(_, v471, v472, v473, v474)
    -- upvalues: l_math_0 (ref), v417 (ref)
    local v475 = v471:clone();
    v475.z = 0;
    v475:normalize();
    local v476 = v475:dot(v471) / v471:length();
    local v477 = l_math_0.clamp(v473 * 0.9, 15, 750) * (l_math_0.clamp(v474, 0, 1) * 0.7 + 0.3) * v476;
    return (v417:tracer_circle_intersection(v475, v472 * 1.25, v477) - v472 * 1.25):angles().y;
end;
v417.render = function(v478)
    -- upvalues: v22 (ref), l_entity_0 (ref), l_math_0 (ref), v417 (ref)
    if not v22.features.misc.super_toss.value then
        return;
    else
        local v479 = l_entity_0.get_local_player();
        if not v479 or not v479:is_alive() then
            return;
        else
            local v480 = v479:get_player_weapon();
            if not v480 then
                return;
            else
                local v481 = v480:get_weapon_info();
                if not v481 then
                    return;
                else
                    local l_velocity_0 = v478.velocity;
                    local v483 = v478.angles:clone();
                    local v484 = l_math_0.clamp(v480.m_flThrowStrength, 0, 1);
                    v483.x = v483.x + v417:calc_pitch(vector():angles(v483), l_math_0.clamp(-l_velocity_0.z, -120, 120), l_velocity_0, v481.throw_velocity, v484);
                    local v485 = vector():angles(v483);
                    local v486 = v485 * (l_math_0.clamp(v481.throw_velocity * 0.9, 15, 750) * (v484 * 0.7 + 0.3));
                    if (l_velocity_0 * 1.25 + v486):dot(v485) > 0 then
                        v483.y = v417:calc_yaw(v485, l_velocity_0, v481.throw_velocity, v484);
                    end;
                    v478.angles = v483;
                    return;
                end;
            end;
        end;
    end;
end;
l_events_0.grenade_override_view(v417.render);
v417.apply_throw = function(v487)
    -- upvalues: v22 (ref), l_entity_0 (ref), l_render_0 (ref), l_math_0 (ref), v417 (ref)
    if not v22.features.misc.super_toss.value then
        return;
    else
        local v488 = l_entity_0.get_local_player();
        if not v488 or not v488:is_alive() then
            return;
        else
            local l_velocity_1 = v488:simulate_movement().velocity;
            local l_l_velocity_1_0 = l_velocity_1;
            if l_render_0.camera_angles() ~= v487.view_angles:clone() then
                return;
            else
                local v491 = v488:get_player_weapon();
                if not v491 then
                    return;
                else
                    local v492 = v491:get_weapon_info();
                    if not v492 or v492.weapon_type ~= 9 then
                        return;
                    elseif v491.m_fThrowTime < globals.curtime - to_time(globals.clock_offset) then
                        return;
                    else
                        local v493 = v487.view_angles:clone();
                        local v494 = vector():angles(v493);
                        local v495 = (l_velocity_1 + l_l_velocity_1_0) * 0.5;
                        local v496 = v494 * (l_math_0.clamp(v492.throw_velocity * 0.9, 15, 750) * (v491.m_flThrowStrength * 0.7 + 0.3));
                        local v497 = l_velocity_1 * 1.25 + v496;
                        local v498 = (v496 + v495 * 1.25):normalized();
                        if v497:dot(v494) > 0 then
                            v498 = v494;
                        end;
                        v487.view_angles.x = v487.view_angles.x + v417:calc_pitch(vector():angles(v487.view_angles), 0, v495, v492.throw_velocity, v491.m_flThrowStrength);
                        v487.view_angles.y = v417:calc_yaw(v498, l_l_velocity_1_0, v492.throw_velocity, v491.m_flThrowStrength);
                        return;
                    end;
                end;
            end;
        end;
    end;
end;
l_events_0.createmove(v417.apply_throw);
v417.fix_throw = function(v499)
    -- upvalues: v23 (ref), v22 (ref), l_entity_0 (ref), l_math_0 (ref)
    v23.misc.air_strafe:override();
    v23.misc.strafe_assist:override();
    if not v22.features.misc.super_toss.value then
        return;
    else
        local v500 = l_entity_0.get_local_player();
        if not v500 or not v500:is_alive() then
            return;
        else
            local v501 = v500:get_player_weapon();
            if not v501 then
                return;
            else
                local v502 = v501:get_weapon_info();
                if not v502 or v502.weapon_type ~= 9 then
                    return;
                elseif v501.m_fThrowTime < globals.curtime - to_time(globals.clock_offset) then
                    return;
                else
                    local l_m_vecVelocity_0 = v500.m_vecVelocity;
                    local v504 = l_math_0.rad(l_math_0.atan2(l_m_vecVelocity_0.y, l_m_vecVelocity_0.x));
                    if v504 < 0 then
                        v504 = v504 + 360;
                    end;
                    v504 = v504 - l_math_0.floor(v504 / 360 + 0.5) * 360;
                    local _ = l_math_0.normalize_yaw(v499.view_angles.y - v504);
                    v23.misc.air_strafe:override(false);
                    v23.misc.strafe_assist:override(false);
                    return;
                end;
            end;
        end;
    end;
end;
l_events_0.createmove(v417.fix_throw, true);
v418 = {
    damage_info = {}, 
    molotov_positions = {}
};
local v506 = true;
l_events_0.grenade_prediction:set(function(v507)
    -- upvalues: v418 (ref)
    if v507.type == "Frag" and v507.target then
        v418.damage_info[v507.target:get_index()] = v507.damage;
    elseif v507.type == "Molotov" and v507.collisions then
        for _, v509 in ipairs(v507.collisions) do
            table.insert(v418.molotov_positions, v509);
        end;
    end;
end);
v418.should_throw_grenade = function(v510, v511)
    -- upvalues: l_entity_0 (ref), v418 (ref), v22 (ref)
    local v512 = l_entity_0.get_local_player();
    if not v512 or not v512:is_alive() then
        return false;
    else
        local v513 = v512:get_player_weapon();
        if not v513 then
            return false;
        elseif v513:get_classname() ~= v510 then
            return false;
        elseif v510 == "CHEGrenade" then
            local v514 = v511:get_index();
            return (v418.damage_info[v514] or 0) >= v22.features.misc.auto_nade_release.hp.value;
        elseif v510 == "CMolotovGrenade" or v510 == "CIncendiaryGrenade" then
            local v515 = v511:get_origin();
            for _, v517 in ipairs(v418.molotov_positions) do
                if v517:dist(v515) <= 0 then
                    return true;
                end;
            end;
            return false;
        else
            if v510 == "CSmokeGrenade" then
                local v518 = l_entity_0.get("CMolotovGrenade", true);
                if v518 and v518:is_visible() then
                    local v519 = v518:get_origin();
                    return v512:get_eye_position():dist(v519) <= 300;
                end;
            end;
            return false;
        end;
    end;
end;
do
    local l_v506_0 = v506;
    v418.createmove = function(v521)
        -- upvalues: v22 (ref), l_entity_0 (ref), v418 (ref), l_v506_0 (ref)
        if not v22.features.misc.auto_nade_release.value then
            return;
        else
            local v522 = l_entity_0.get_local_player();
            if not v522 or not v522:is_alive() then
                return;
            else
                if v521.in_attack then
                    local v523 = v522:get_player_weapon();
                    if not v523 then
                        return;
                    else
                        local v524 = v523:get_classname();
                        local v525 = l_entity_0.get_players(true);
                        for _, v527 in ipairs(v525) do
                            if v418.should_throw_grenade(v524, v527) then
                                v521.in_attack = false;
                                l_v506_0 = false;
                                return;
                            end;
                        end;
                    end;
                end;
                l_v506_0 = true;
                return;
            end;
        end;
    end;
    l_events_0.createmove(v418.createmove);
end;
v506 = {
    char_ptr = v11.typeof("char*"), 
    nullptr = v11.new("void*"), 
    class_ptr = v11.typeof("void***"), 
    get_entity_address = utils.get_vfunc("client.dll", "VClientEntityList003", 3, "void*(__thiscall*)(void*, int)"), 
    animation_layer_t = v11.typeof("struct { char pad0[0x18]; uint32_t sequence; float prev_cycle, weight, weight_delta_rate, playback_rate, cycle; void *entity; char pad1[0x4]; } **")
};
v506.render = function(_)
    -- upvalues: v22 (ref), v23 (ref), l_entity_0 (ref), v11 (ref), v506 (ref), v16 (ref)
    if not v22.features.misc.animations.value then
        v23.misc.leg:override();
        return;
    else
        local v529 = l_entity_0.get_local_player();
        if not v529 or not v529:is_alive() then
            v23.misc.leg:override();
            return;
        else
            local v530 = v11.cast(v506.class_ptr, v506.get_entity_address(v529:get_index()));
            if v530 == v506.nullptr then
                return;
            else
                local v531 = v11.cast(v506.animation_layer_t, v11.cast(v506.char_ptr, v530) + 10640)[0];
                if v16.ground_tick and v529.m_vecVelocity:length2d() > 1.5 then
                    if v22.features.misc.animations.ground:get() == 2 then
                        v529.m_flPoseParameter[0] = 1;
                        v23.misc.leg:override("Sliding");
                    elseif v22.features.misc.animations.ground:get() == 3 then
                        v529.m_flPoseParameter[7] = utils.random_float(0, 1);
                        v23.misc.leg:override("Walking");
                    elseif v22.features.misc.animations.ground:get() == 4 then
                        v529.m_flPoseParameter[0] = globals.tickcount % 4 > 1 and 0.5 or 1;
                        v23.misc.leg:override(globals.tickcount % 4 > 1 and "Sliding" or "Default");
                    elseif v22.features.misc.animations.ground:get() == 5 then
                        v529.m_flPoseParameter[7] = 1;
                        v23.misc.leg:override("Walking");
                    end;
                elseif not v16.ground_tick and v529.m_vecVelocity:length2d() > 1.5 then
                    if v22.features.misc.animations.air:get() == 2 then
                        v529.m_flPoseParameter[6] = 1;
                        v23.misc.leg:override("Sliding");
                    elseif v22.features.misc.animations.air:get() == 3 then
                        v529.m_flPoseParameter[6] = utils.random_float(0, 1);
                        v23.misc.leg:override("Walking");
                    elseif v22.features.misc.animations.air:get() == 4 then
                        v531[6].weight = 1;
                    end;
                end;
                if v22.features.misc.animations.extra:get(1) and v529.m_vecVelocity:length2d() > 1.5 then
                    v531[12].weight = 1;
                end;
                if v22.features.misc.animations.extra:get(2) and v16.ticks > 8 and v16.ticks < 170 then
                    v529.m_flPoseParameter[12] = 0.5;
                end;
                return;
            end;
        end;
    end;
end;
l_events_0.post_update_clientside_animation(v506.render);
l_events_0.shutdown:set(function()
    -- upvalues: l_db_0 (ref), v83 (ref)
    l_db_0.emberlash_configuration_list_999666112 = v83.db;
end);
v10.sidebar("emberlash  \a{Text Preview}\226\128\162  \v\f<moon-stars>", "\226\152\172");
v83.setup = v10.setup({
    [1] = v22.conditions, 
    [2] = v22.defensive, 
    [3] = v22.antiaim, 
    [4] = v22.features, 
    [5] = v22.accent
}, true);