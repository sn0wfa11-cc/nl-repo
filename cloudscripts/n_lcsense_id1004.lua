_G.SCRIPT_NAME = "lcsense";

local pui = (function()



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

local base64 = (function()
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

local clipboard = (function()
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

local inspect = function() end
local smoothy = (function()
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
end)();
local easing = {}

local last_update = 1747063995;
--print(common.get_unixtime())
local reference do
    reference = { }

    reference.rage = {
        main = {
            dormant_aimbot = ui.find("Aimbot", "Ragebot", "Main", "Enabled", "Dormant Aimbot"),

            hide_shots = ui.find("Aimbot", "Ragebot", "Main", "Hide Shots"),
            hide_shots_options = ui.find("Aimbot", "Ragebot", "Main", "Hide Shots", "Options"),

            double_tap = ui.find("Aimbot", "Ragebot", "Main", "Double Tap"),
            double_tap_lag_options = ui.find("Aimbot", "Ragebot", "Main", "Double Tap", "Lag Options"),

            peek_assist = {
                ui.find("Aimbot", "Ragebot", "Main", "Peek Assist"),
                ui.find("Aimbot", "Ragebot", "Main", "Peek Assist", "Style"),
                ui.find("Aimbot", "Ragebot", "Main", "Peek Assist", "Auto Stop"),
                ui.find("Aimbot", "Ragebot", "Main", "Peek Assist", "Retreat Mode")
            }
        },

        selection = {
            hit_chance = ui.find("Aimbot", "Ragebot", "Selection", "Hit Chance"),
            minimum_damage = ui.find("Aimbot", "Ragebot", "Selection", "Min. Damage"),
            safe_points = ui.find("Aimbot", "Ragebot", "Safety", "Safe Points"),
            body_aim = ui.find("Aimbot", "Ragebot", "Safety", "Body Aim")
        }
    }

    reference.antiaim = {
        angles = {
            enabled = ui.find("Aimbot", "Anti Aim", "Angles", "Enabled"),
            pitch = ui.find("Aimbot", "Anti Aim", "Angles", "Pitch"),

            yaw = ui.find("Aimbot", "Anti Aim", "Angles", "Yaw"),
            yaw_base = ui.find("Aimbot", "Anti Aim", "Angles", "Yaw", "Base"),
            yaw_add = ui.find("Aimbot", "Anti Aim", "Angles", "Yaw", "Offset"),
            avoid_backstab = ui.find("Aimbot", "Anti Aim", "Angles", "Yaw", "Avoid Backstab"),
            hidden = ui.find("Aimbot", "Anti Aim", "Angles", "Yaw", "Hidden"),

            yaw_modifier = ui.find("Aimbot", "Anti Aim", "Angles", "Yaw Modifier"),
            modifier_offset = ui.find("Aimbot", "Anti Aim", "Angles", "Yaw Modifier", "Offset"),

            body_yaw = ui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw"),
            inverter = ui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Inverter"),
            left_limit = ui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Left Limit"),
            right_limit = ui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Right Limit"),
            options = ui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Options"),
            freestanding_body_yaw = ui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Freestanding"),

            freestanding = ui.find("Aimbot", "Anti Aim", "Angles", "Freestanding"),
            freestand_peek = ui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Freestanding"),
            disable_yaw_modifiers = ui.find("Aimbot", "Anti Aim", "Angles", "Freestanding", "Disable Yaw Modifiers"),
            body_freestanding = ui.find("Aimbot", "Anti Aim", "Angles", "Freestanding", "Body Freestanding"),

            extended_angles = ui.find("Aimbot", "Anti Aim", "Angles", "Extended Angles"),
            extended_pitch = ui.find("Aimbot", "Anti Aim", "Angles", "Extended Angles", "Extended Pitch"),
            extended_roll = ui.find("Aimbot", "Anti Aim", "Angles", "Extended Angles", "Extended Roll")
        },

        fake_lag = {
            enabled = ui.find("Aimbot", "Anti Aim", "Fake Lag", "Enabled"),
            limit = ui.find("Aimbot", "Anti Aim", "Fake Lag", "Limit")
        },

        misc = {
            fake_duck = ui.find("Aimbot", "Anti Aim", "Misc", "Fake Duck"),
            slow_walk = ui.find("Aimbot", "Anti Aim", "Misc", "Slow Walk"),
            leg_movement = ui.find("Aimbot", "Anti Aim", "Misc", "Leg Movement")
        }
    }

    reference.ping_spike = ui.find("Miscellaneous", "Main", "Other", "Fake Latency")
end

local e_num = {
    states = {
        "Standing", "Running", "Slowing", "Crouching", "Sneaking", "Air", "Air Crouching", "Legit AA", "Freestanding"
    },

    teams = {
        "T", "CT"
    }
}

local log = {}; do
    function log:message(msg)
        print_raw(
            string.format('[\a%sgazolina\aDEFAULT] %s', ui.get_style()["Link Active"]:to_hex(), msg)
        )

    end

    function log:error(msg)
        print_raw(
            string.format('[\a%sgazolina\aDEFAULT] \aFF3E3EFF%s', ui.get_style()["Link Active"]:to_hex(), msg)
        )
    end

end

local screen = render.screen_size();

local windows = {}; do
    function windows:new(name, initial_pos)
        local initial_pos = initial_pos or vector();
        local group = ui.create("DRAGGING$$$)$)$)$");
        local mt = {};
        local mt_data = {
            dragging = false,
            mouse_pos = vector(0, 0),
            mouse_pos_diff = vector(0, 0),
            intersected = nil,

            size = vector(0, 0),
            position = vector(0, 0),

            reference = (function()
                local dragging_vector = {
                    group:slider(('%s:dragging_x'):format(name), -16384, 16384, initial_pos.x),
                    group:slider(('%s:dragging_y'):format(name), -16384, 16384, initial_pos.y)
                }

                dragging_vector[1]:visibility(false)
                dragging_vector[2]:visibility(false)

                return dragging_vector
            end)()
        }

        function mt.intersects(self, mouse, pos, size)
            return
                mouse.x >= pos.x and mouse.x <= pos.x+size.x and
                mouse.y >= pos.y and mouse.y <= pos.y+size.y
        end

        function mt.set_position(self, vec)
            self.reference[1]:set(vec.x);
            self.reference[2]:set(vec.y);
        end

        function mt.is_dragging(self)
            return self.dragging
        end

        function mt.update(self, size)
            local new_mouse_pos = ui.get_mouse_position()
            local menu_pos = ui.get_position()
            local menu_size = ui.get_size()

            local holding_key, intersection_check =
                ui.get_alpha() > 0 and common.is_button_down(1),
                self:intersects(new_mouse_pos, self.position, size) and not
                self:intersects(new_mouse_pos, menu_pos, menu_size)

            self.mouse_pos_diff = -(self.mouse_pos-new_mouse_pos)

            if holding_key and self.intersected == nil then
                self.intersected = intersection_check
            end

            if holding_key and self.intersected then
                self.dragging = true
            elseif not holding_key then
                self.dragging = false
                self.intersected = nil
            end

            if self.dragging then
                local limit, new_pos = size * .5, vector(
                    self.reference[1]:get() + self.mouse_pos_diff.x,
                    self.reference[2]:get() + self.mouse_pos_diff.y
                )

                self.reference[1]:set(math.max(-limit.x, math.min(screen.x-limit.x, new_pos.x)))
                self.reference[2]:set(math.max(-limit.y, math.min(screen.y-limit.y, new_pos.y)))
            end

            local pos = vector(
                self.reference[1]:get(),
                self.reference[2]:get()
            )

            self.mouse_pos = new_mouse_pos
            self.size = size;
            self.position = pos;
        end

        return setmetatable(mt, { __index = mt_data })
    end
end

local cvars = {}; do
    function cvars:get_original(convar)
        return tonumber(convar:string())
    end
end

local text_effects = {}; do
    function text_effects:animate(speed, from, to, text)
        if not text or text:gsub(" ", "") == "" then 
            return text
        end
    
        local output = ""
        local time = globals.realtime * speed
        local i = 1
        local len = #text
    
        while i <= len do
            local byte1 = text:byte(i)
            local is_cyrillic = (byte1 == 0xD0 or byte1 == 0xD1) and text:byte(i + 1)
    
            if is_cyrillic then
                local char = text:sub(i, i + 1)
                local index = (math.sin(time + i / 3) + 1) / 2
                local accent = from:lerp(to, math.clamp(index, 0, 1)):to_hex()
                output = output .. "\a" .. accent .. char -- фикс русских символов братик
                i = i + 2
            else
                local index = (math.sin(time + i / 3) + 1) / 2
                local accent = from:lerp(to, math.clamp(index, 0, 1)):to_hex()
                output = output .. "\a" .. accent .. text:sub(i, i)
                i = i + 1
            end
        end
    
        return output
    end

    function text_effects:format(icon, text, pre_spaces, post_spaces, post_post_spaces, icon_color)
        pre_spaces = pre_spaces or 0
        post_spaces = post_spaces or 0 
        post_post_spaces = post_post_spaces or 0
        text = text or "ERROR"

        local space = "\xE2\x80\x8A"

        local get = ui.get_icon(icon);
        local clean = string.gsub(get, " ", "")

        if clean == "" then
            get = icon;
        end

        if icon_color then
            get = "\a" .. icon_color .. get .. "\r"
        else
            get = "\v" .. get .. "\r"
        end

        return string.rep(space, pre_spaces)  .. get .. string.rep(space, post_spaces) .. text .. string.rep(space, post_post_spaces)
    end

    function text_effects:colored(...)
        local output = "";
        
        for key, value in pairs({...}) do
            local accent = value[2];
            local text = value[1];

            output = output .. "\a" .. accent:to_hex() .. text;
        end

        return output;
    end
end

local keybinds = {}; do
    function keybinds:get_state(name)
        local value, active = 0, false
        local binds = ui.get_binds()
        
        for i = 1, #binds do
            local bind = binds[i]
            if bind.name == name then
                value = bind.value
                active = bind.active
                break
            end
        end

        return {value, active}
    end
end

local menu = {}; do
    local interpoint = "•";

    local info = {}; do
        
        local groups = {
            pui.create(text_effects:format("house", "", 0, 0, 0), " ", 1),
            pui.create(text_effects:format("house", "", 0, 0, 0), "", 1),
            pui.create(text_effects:format("house", "", 0, 0, 0), "  ", 1)
        }

        groups[1]:list("", {text_effects:format("user", "About", 1, 8)})
        groups[2]:label(text_effects:format("triangle-exclamation", "The script is a work in progress and\nsome features may not work as intended.", 1, 3, 0, "aeae61ff"))
        groups[2]:label(text_effects:format("bug", "Report Bugs", 1, 3, 0, "DEFAULT"))
        groups[2]:button(text_effects:format("discord", "Discord Server", 1, 2), function() panorama.SteamOverlayAPI.OpenExternalBrowserURL("https://discord.gg/QwJx52dPSe") end, true)
        groups[2]:button(text_effects:format("", "🦫 Sata Config", 0, 2), function() panorama.SteamOverlayAPI.OpenExternalBrowserURL("https://ru.neverlose.cc/market/item?id=ojYbuQ") end, true)
        groups[2]:button(text_effects:format("youtube", "Sata's YouTube", 0, 2), function() panorama.SteamOverlayAPI.OpenExternalBrowserURL("https://www.youtube.com/channel/UCN5jetnEx5fkG7Cdr0iYh4g") end, true)

        groups[3]:label(text_effects:format("user", "Welcome back, \v" .. common.get_username(), 0, 8));
        groups[3]:label(text_effects:format("code-branch", "Last update: " .. "\v" .. common.get_date("%m/%d %H:%M", last_update) ..  "\r", 0, 8));


        local group = pui.create(text_effects:format("house", "", 0, 0, 0), "Settings", 1)

        local sidebar = {}; do
            sidebar.label = group:label(text_effects:format(interpoint, "Sidebar", 2, 2, 2))
            local gear = sidebar.label:create();

            sidebar.text = gear:input("Text", _G.SCRIPT_NAME)
            sidebar.color = gear:color_picker(text_effects:format(interpoint, "Color", 5, 5, 5), {
                ["Inner"] = { color(175, 255, 55, 255) },
                ["Outter"] = { color(35, 128, 255, 255) }
            })
            sidebar.speed = gear:slider(text_effects:format(interpoint, "Speed", 5, 5, 5), 1, 32, 4)
            info.sidebar = sidebar;
        end

        local watermark = {}; do
            watermark.label = group:label(text_effects:format(interpoint, "Watermark", 2, 2, 2))
            local gear = watermark.label:create();

            watermark.mode = gear:listable("Options", {
                "Customizable Text",
                "Customizable Color",
                "Customizable Font"
            })

            watermark.text = gear:input("Text", _G.SCRIPT_NAME):depend({watermark.mode, 1})
            watermark.gradient = gear:switch(text_effects:format(interpoint, "Gradient", 2, 2, 2)):depend({watermark.mode, 2})
            watermark.color = gear:color_picker(text_effects:format(interpoint, "Color", 5, 5, 5), {
                ["Inner"] = { color(175, 255, 55, 255) },
                ["Outter"] = { color(35, 128, 255, 255) }
            }):depend({watermark.mode, 2}, {watermark.gradient, true})
            watermark.speed = gear:slider(text_effects:format(interpoint, "Speed", 5, 5, 5), 1, 32, 4):depend({watermark.mode, 2}, {watermark.gradient, true})
            watermark.non_gradient = gear:color_picker(text_effects:format(interpoint, "Color", 2, 2, 2)):depend({watermark.mode, 2}, {watermark.gradient, false})
            watermark.font = gear:combo(text_effects:format(interpoint, "Font", 2, 2, 2), {"Default", "Small", "Console", "Bold"}):depend({watermark.mode, 3})

            info.watermark = watermark;
        end
        
        local notify = {}; do
            notify.label = group:label(text_effects:format(interpoint, "Notifications", 2, 2, 2))
            local gear = notify.label:create();

            notify.style = gear:combo(text_effects:format(interpoint, "Mode", 15, 2, 2), {"Cat"})

            notify.text_color = gear:color_picker(text_effects:format(interpoint, "Text Color", 15, 2, 2), color())
            notify.border_color = gear:color_picker(text_effects:format(interpoint, "Border Color", 15, 2, 2), color())

            notify.spam = gear:switch(text_effects:format(" ", "Test Notification", 25, 15, 35))

            info.notify = notify;
        end

        local presets = {}; do
            local delete_state = {
                false, false
            }
            
            local group = pui.create(text_effects:format("house", "", 0, 0, 0), "Presets", 2);

            presets.list = group:list(text_effects:format("list", "List of available configs", 1, 2, 1), {});
            
            presets.name = group:input(text_effects:format("pen", "Name", 1, 2, 1), "")
            presets.create = group:button(text_effects:format("paste", "", 0, 0, 0, "00BCD4ff"), nil, true);
            presets.create:tooltip("Create preset.")

            presets.load = group:button(text_effects:format("upload", "", 0, 0, 0, "3F51B5ff"), nil, true);
            presets.load:tooltip("Load selected preset.")

            presets.save = group:button(text_effects:format("floppy-disk", "", 0, 0, 0, "388E3Cff"), nil, true);
            presets.save:tooltip("Save selected preset.")

            presets.import = group:button(text_effects:format("file-import", "", 0, 0, 0, "4CAF50ff"), nil, true);
            presets.import:tooltip("Import new preset.")

            presets.export = group:button(text_effects:format("file-export", "", 0, 0, 0, "2196F3ff"), nil, true);
            presets.export:tooltip("Export selected preset.")
            
            local hidden_switch = group:switch(" ", false)
            hidden_switch:visibility(false);


            presets.delete = group:button(text_effects:format("trash", "", 0, 0, 0, "ff0000ff"), function() 
                hidden_switch:set(true);
            end):depend({hidden_switch, false})

            presets.delete_confirm = group:button(text_effects:format("trash-check", "", 0, 0, 0, "45ec4aff"), function()
                hidden_switch:set(false)
            end):depend({hidden_switch, true})

            presets.delete_cancel = group:button(text_effects:format("trash-xmark", "", 0, 0, 0, "ff0000ff"), function() 
                hidden_switch:set(false)
            end):depend({hidden_switch, true})
            
            local information = {}; do
                local group = pui.create(text_effects:format("house", "", 0, 0, 0), "Presets", 2);
                
                information.creator = group:label("Author: \v...")
                presets.information = information
            end
            
            info.presets = presets;
        end

        menu.info = info
    end

    local antiaim = {}; do

        local main = {}; do

            local configure = {}; do
                local group = pui.create(text_effects:format("list-tree", "", 0, 0, 0), "Selection", 1);

                configure.team = group:list(text_effects:format("", "", 0, 0, 0), {
                    "\aFF0000FF" .. interpoint .. "\r  T", "\a8698fdff" .. interpoint .. "\r  CT"
                });

                


                configure.state = group:list(text_effects:format("users", "Select the state you want to change.", 2, 2, 2), e_num.states)

                main.configure = configure
            end

            local additional = {}; do
                local group = pui.create(text_effects:format("list-tree", "", 0, 0, 0), "Tweaks", 1);

                local legit_aa = {}; do
                    legit_aa.enabled = group:switch(text_effects:format("face-zany", "Legit AA", 2, 2, 2));

                    local gear = legit_aa.enabled:create();
                    legit_aa.mode = gear:combo(text_effects:format(interpoint, "Yaw Base", 2, 2, 2), {"Local View", "At Target"}):depend({legit_aa.enabled, true});
                
                    additional.legit_aa = legit_aa;
                end

                local manual_yaw = {}; do
                    manual_yaw.select = group:combo(text_effects:format("rotate", "Manual Yaw", 2, 2, 2), {"Disabled", "Left", "Right", "Forward"});

                    local gear = manual_yaw.select:create();
                    manual_yaw.static = gear:switch(text_effects:format(interpoint, "Static", 2, 2, 2));
                    manual_yaw.inverter = gear:switch(text_effects:format(interpoint, "Inverter", 2, 2, 2)):depend({manual_yaw.static, true})
                
                    additional.manual_yaw = manual_yaw;
                end

                local backstab = {}; do
                    backstab.switch = group:switch(text_effects:format("sword", "Avoid Backstab", 2, 2, 2));

                    additional.backstab = backstab
                end

                local warmup_aa = {}; do
                    warmup_aa.select = group:combo(text_effects:format("gear", "State", 2, 2, 2), {"Disabled", "Warmup", "No Enemies", "Force"});
                    local gear = warmup_aa.select:create();

                    warmup_aa.pitch = gear:combo(text_effects:format(interpoint, "Pitch", 2, 2, 2), "Disabled", "Down"):depend({warmup_aa.select, "Disabled", true})
                    warmup_aa.yaw = gear:combo(text_effects:format(interpoint, "Yaw", 2, 2, 2), "Spin", "Distortion", "L&R"):depend({warmup_aa.select, "Disabled", true})

                    warmup_aa.range = gear:slider(text_effects:format("arrows-left-right", "Range", 2, 2, 2), 1, 360, 360):depend({warmup_aa.yaw, "L&R", true}, {warmup_aa.select, "Disabled", true})
                    warmup_aa.speed = gear:slider(text_effects:format("gauge", "Speed", 2, 2, 2), 1, 128, 32, 1, "t"):depend({warmup_aa.yaw, "L&R", true}, {warmup_aa.select, "Disabled", true})

                    warmup_aa.left_yaw = gear:slider(text_effects:format("arrow-left", "Left Offset", 2, 2, 2), -180, 180, 0):depend({warmup_aa.yaw, "L&R"}, {warmup_aa.select, "Disabled", true})
                    warmup_aa.right_yaw = gear:slider(text_effects:format("arrow-right", "Right Offset", 2, 2, 2), -180, 180, 0):depend({warmup_aa.yaw, "L&R"}, {warmup_aa.select, "Disabled", true})
                    
                    additional.warmup_aa = warmup_aa;
                end

                local safe_head = {}; do
                    safe_head.switch = group:switch(text_effects:format("head-side", "Safe Head", 2, 2, 2));

                    local gear = safe_head.switch:create();
                    safe_head.states = gear:selectable(text_effects:format("list-check", "Conditions", 2, 2, 2), {
                        "Air Crouch",
                        "Zeus",
                        "Knife",
                        "Height Advantage"
                    }):depend({safe_head.switch, true});
                    safe_head.height = gear:slider(text_effects:format("ruler-vertical", "Height", 2, 2, 2), 0, 200, 25, 1, "u."):depend({safe_head.switch, true}, {safe_head.states, "Height Advantage"});
                    safe_head.height:tooltip(text_effects:format("info-circle", "If value equals zero then safe head works only on the same height as your enemy.", 1, 2, 1))

                    additional.safe_head = safe_head;
                end
            
                main.additional = additional
            end

            antiaim.main = main;
        end

        local angles = {}; do
            
            local group = pui.create(text_effects:format("list-tree", "", 0, 0, 0), "Builder", 2);

            local break_lc = {}; do
                break_lc.group = pui.create(text_effects:format("list-tree", "", 0, 0, 0), "Snap builder"); 
                break_lc.select = break_lc.group:selectable(text_effects:format(interpoint, "Break LC", 2, 5, 2, "9ca7e1ff"), e_num.states);

                local gear = break_lc.select:create();
                break_lc.disable_on_grenade = gear:switch(text_effects:format("", "Disable on Grenade", 0, 0, 0));
                break_lc.hide_shots = gear:combo(text_effects:format("", "Hide Shots", 0, 0, 0), {"Favor Fire Rate", "Favor Fake Lag", "Break LC"})
                
                angles.break_lc = break_lc;
            end

            local ctx = {}; do
                for idx, state in pairs(e_num.states) do
                    ctx[state] = {};

                    for team, i in pairs(e_num.teams) do
                        ctx[state][i] = {};

                        local b = ctx[state][i];
                        local m_team = main.configure.team;
                        local m_state = main.configure.state;


                        b.allow_state = group:switch(text_effects:format("shield-check", ("Allow \v%s\r state"):format(state), 2, 2, 2), true):depend({m_team, team}, {m_state, idx})
                        b.yaw = group:combo(text_effects:format(interpoint, "Yaw", 2, 2, 2), {"Disabled", "Backward"}, "Backward"):depend({m_team, team}, {m_state, idx}) do
                            local gear = b.yaw:create();

                            b.yaw_mode = gear:combo(text_effects:format("", "Mode", 0, 0, 0), {"Solo", "L/R"}):depend({b.yaw, "Backward"});
                            b.offset = gear:slider(text_effects:format("turn-down-right", "Offset", 10, 2, 2), -180, 180, 0):depend({b.yaw, "Backward"}, {b.yaw_mode, "Solo"});

                            b.yaw_left = gear:slider(text_effects:format("turn-down-right", "Left", 10, 2, 2), -180, 180, 0):depend({b.yaw, "Backward"}, {b.yaw_mode, "L/R"});
                            b.yaw_right = gear:slider(text_effects:format("turn-down-right", "Right", 10, 2, 2), -180, 180, 0):depend({b.yaw, "Backward"}, {b.yaw_mode, "L/R"});

                            b.delay = gear:switch(text_effects:format(interpoint, "Delay", 2, 2, 2, "FFA500FF")):depend({b.yaw, "Backward"}, {b.yaw_mode, "L/R"});
                            b.delay_method = gear:combo(text_effects:format("", "Method", 10, 2, 2), {"Default", "Random", "Custom"}):depend({b.yaw, "Backward"}, {b.yaw_mode, "L/R"}, {b.delay, true});

                            b.delay_default = gear:slider(text_effects:format("turn-down-right", "\aFFA500FFTiming\r", 15, 2, 2), 2, 22, 0):depend({b.yaw, "Backward"}, {b.yaw_mode, "L/R"}, {b.delay_method, "Default"}, {b.delay, true});

                            b.delay_random_min = gear:slider(text_effects:format("turn-down-right", "\aFFA500FFMin. Timing\r", 18, 2, 2), 2, 22, 0):depend({b.yaw, "Backward"}, {b.yaw_mode, "L/R"}, {b.delay_method, "Random"}, {b.delay, true});
                            b.delay_random_max = gear:slider(text_effects:format("turn-down-right", "\aFFA500FFMax. Timing\r", 18, 2, 2), 2, 22, 0):depend({b.yaw, "Backward"}, {b.yaw_mode, "L/R"}, {b.delay_method, "Random"}, {b.delay, true});

                            b.delay_custom_sliders = gear:slider(text_effects:format(interpoint, "Sliders", 17, 2, 2), 2, 6, 2):depend({b.yaw, "Backward"}, {b.yaw_mode, "L/R"}, {b.delay_method, "Custom"}, {b.delay, true});

                            for i = 1, 6 do
                                b["delay_" .. i] = gear:slider(text_effects:format("turn-down-right", ("%s"):format(i), 14 + 5 * i, 2, 2), 2, 22, 0):depend({b.yaw, "Backward"}, {b.yaw_mode, "L/R"}, {b.delay_method, "Custom"}, {b.delay, true}, {b.delay_custom_sliders, function()
                                    if i <= 2 then
                                        return true;
                                    end

                                    return b.delay_custom_sliders.value >= i
                                end});
                            end
                        end;

                        b.modifier = group:combo(text_effects:format("turn-down-right", "Modifier", 10, 2, 2), {"Disabled", "Center", "Offset", "Random", "Spin", "3-Way", "Bobro", "5-Way"}):depend({m_team, team}, {m_state, idx}, {b.yaw, "Backward"}) do
                            local gear = b.modifier:create();

                            b.randomize = gear:switch(text_effects:format("", "Randomize", 0, 0, 0)):depend({m_team, team}, {m_state, idx}, {b.yaw, "Backward"}, {b.modifier, "Disabled", true});
                            
                            b.modifier_mode = gear:combo(text_effects:format("", "Mode", 0, 0, 0), "Default", "Custom"):depend({m_team, team}, {m_state, idx}, {b.yaw, "Backward"}, {b.modifier, "Disabled", true}, {b.randomize, true});
                            
                            
                            b.min = gear:slider(text_effects:format("turn-down-right", "Minimum", 10, 2, 2), -180, 180, 0):depend({m_team, team}, {m_state, idx}, {b.yaw, "Backward"}, {b.modifier, "Disabled", true}, {b.randomize, true}, {b.modifier_mode, "Default"})
                            b.max = gear:slider(text_effects:format("turn-down-right", "Maximum", 10, 2, 2), -180, 180, 0):depend({m_team, team}, {m_state, idx}, {b.yaw, "Backward"}, {b.modifier, "Disabled", true}, {b.randomize, true}, {b.modifier_mode, "Default"})

                            b.modifier_custom_sliders = gear:slider(text_effects:format(interpoint, "Sliders", 7, 5, 2), 2, 6, 2):depend({m_team, team}, {m_state, idx}, {b.yaw, "Backward"}, {b.modifier, "Disabled", true}, {b.randomize, true}, {b.modifier_mode, "Custom"});

                            for i = 1, 6 do
                                b["modifier_sliders_" .. i] = gear:slider(text_effects:format("turn-down-right", ("%s"):format(i), 10 + 5 * i, 2, 2), -180, 180, 0):depend({m_team, team}, {m_state, idx}, {b.yaw, "Backward"}, {b.modifier, "Disabled", true}, {b.randomize, true}, {b.modifier_mode, "Custom"}, {b.modifier_custom_sliders, function()
                                    if i <= 2 then
                                        return true;
                                    end

                                    return b.modifier_custom_sliders.value >= i
                                end});
                            end

                            b.modifier_offset = gear:slider(text_effects:format(interpoint, "Offset", 2, 2, 2), -180, 180, 0):depend({m_team, team}, {m_state, idx}, {b.yaw, "Backward"}, {b.modifier, "Disabled", true}, {b.randomize, false})
                        end

                        b.body_yaw = group:switch(text_effects:format(interpoint, "Body Yaw", 2, 2, 2)):depend({m_team, team}, {m_state, idx}) do
                            local gear = b.body_yaw:create();

                            b.body_freestanding = gear:combo("Freestanding", {"Off", "Peek Fake", "Peek Real"}):depend({m_team, team}, {m_state, idx}, {b.body_yaw, true});

                            b.mode = gear:combo(text_effects:format("", "Mode", 0, 0, 0), {"Static", "Ticks", "Random"}):depend({m_team, team}, {m_state, idx}, {b.body_yaw, true});
                            b.mode_ticks = gear:slider(text_effects:format("turn-down-right", "Ticks", 10, 2, 2), 4, 16, 4, 1, "t"):depend({m_team, team}, {m_state, idx}, {b.body_yaw, true}, {b.mode, "Ticks"});
                            b.mode_random = gear:slider(text_effects:format("turn-down-right", "Random Ticks", 10, 2, 2), 4, 16, 4, 1, "x"):depend({m_team, team}, {m_state, idx}, {b.body_yaw, true}, {b.mode, "Random"});
                        
                        
                            b.limit_mode = gear:combo(text_effects:format("", "Limit Mode", 0, 0, 0), {"Static", "Random", "From/To", "Speed-based Switch"}):depend({m_team, team}, {m_state, idx}, {b.body_yaw, true});

                            b.left_limit = gear:slider(text_effects:format("turn-down-right", "Left Limit", 10, 2, 2), 0, 60, 60):depend({m_team, team}, {m_state, idx}, {b.body_yaw, true}, {b.limit_mode, "Static"});
                            b.right_limit = gear:slider(text_effects:format("turn-down-right", "Right Limit", 10, 2, 2), 0, 60, 60):depend({m_team, team}, {m_state, idx}, {b.body_yaw, true}, {b.limit_mode, "Static"});

                            b.minimum_limit = gear:slider(text_effects:format("turn-down-right", "Minimum", 10, 2, 2), 0, 60, 60):depend({m_team, team}, {m_state, idx}, {b.body_yaw, true}, {b.limit_mode, "Random"});
                            b.maximum_limit = gear:slider(text_effects:format("turn-down-right", "Maximum", 10, 2, 2), 0, 60, 60):depend({m_team, team}, {m_state, idx}, {b.body_yaw, true}, {b.limit_mode, "Random"});

                            b.from_limit = gear:slider(text_effects:format("turn-down-right", "From", 10, 2, 2), 0, 60, 60):depend({m_team, team}, {m_state, idx}, {b.body_yaw, true}, {b.limit_mode, function()
                                return b.limit_mode:get() == "From/To" or b.limit_mode:get() == "Speed-based Switch"
                            end});

                            b.to_limit = gear:slider(text_effects:format("turn-down-right", "To", 10, 2, 2), 0, 60, 60):depend({m_team, team}, {m_state, idx}, {b.body_yaw, true}, {b.limit_mode, function()
                                return b.limit_mode:get() == "From/To" or b.limit_mode:get() == "Speed-based Switch"
                            end});

                            b.sb_speed = gear:slider(text_effects:format("turn-down-right", "\aFFA500FFTiming\r", 15, 2, 2), 1, 22, 0):depend({m_team, team}, {m_state, idx}, {b.body_yaw, true}, {b.limit_mode, "Speed-based Switch"});

                        end
                        b.body_yaw_options = group:selectable(text_effects:format("turn-down-right", "Options", 10, 2, 2), {"Avoid Overlap", "Jitter", "Randomize Jitter", "Anti Bruteforce"}):depend({m_team, team}, {m_state, idx}, {b.body_yaw, true})

                        b.send_to_opposite = group:button(text_effects:format("share-from-square", "Send to the opposite side", 17, 2, 20), function ()
                            local opposite_team = m_team:get() == 1 and "CT" or "T";
                            local current_state = m_state:list()[m_state:get()];

                            local original = ctx[current_state][m_team:get() == 1 and "T" or "CT"]
                            local opposite = ctx[current_state][opposite_team]
                            for key, value in pairs(original) do

                                for k, v in pairs(opposite) do

                                    if k == key then
                                        v:set(value:get())
                                    end
                                end
                            end

                            cvar.playvol:call("ui/beepclear.wav", 1.0)
                        end, true):depend({m_team, team}, {m_state, idx})

                        b.choke = break_lc.group:combo(text_effects:format(interpoint, "Tickbase", 2, 5, 2, "ff0000ff"), {"Default", "Custom"}):depend({m_team, team}, {m_state, idx}, {break_lc.select, function()
                            return break_lc.select:get(idx)
                        end}); do
                            local gear = b.choke:create();

                            b.random_choke = gear:switch(text_effects:format("", "Random Choke", 0, 0, 0)):depend({m_team, team}, {m_state, idx}, {b.choke, "Custom"})
                            b.choke_slider = gear:slider(text_effects:format("turn-down-right", "Choke", 10, 2, 2), 2, 22, 16, 1, "t"):depend({m_team, team}, {m_state, idx}, {b.choke, "Custom"}, {b.random_choke, false})

                            b.choke_method = gear:combo(text_effects:format(interpoint, "Method", 2, 2, 2), {"Default", "Custom"}):depend({m_team, team}, {m_state, idx}, {b.choke, "Custom"}, {b.random_choke, true})
                            b.choke_from = gear:slider(text_effects:format("turn-down-right", "Choke from", 10, 2, 2), 1, 22, 16):depend({m_team, team}, {m_state, idx}, {b.choke, "Custom"}, {b.random_choke, true}, {b.choke_method, "Default"})
                            b.choke_to = gear:slider(text_effects:format("turn-down-right", "Choke to", 10, 2, 2), 1, 22, 16):depend({m_team, team}, {m_state, idx}, {b.choke, "Custom"}, {b.random_choke, true}, {b.choke_method, "Default"})


                            b.choke_sliders = gear:slider(text_effects:format("", "Sliders", 15, 0, 0), 2, 6, 2):depend({m_team, team}, {m_state, idx}, {b.choke, "Custom"}, {b.random_choke, true}, {b.choke_method, "Custom"})
                            for i = 1, 6 do
                                b["choke1_" .. i] = gear:slider(text_effects:format("turn-down-right", ("%s"):format(i), 14 + 5 * i, 2, 2), 2, 22, 0, 1, "t"):depend({m_team, team}, {m_state, idx}, {b.choke, "Custom"}, {b.random_choke, true}, {b.choke_method, "Custom"}, {b.choke_sliders, function()
                                    if i <= 2 then
                                        return true;
                                    end

                                    return b.choke_sliders.value >= i
                                end});
                            end
                        end

                        ctx[state][i] = b;
                        angles.builder = ctx;
                    end
                end
            end


            local freestanding = {}; do
                freestanding.switch = group:switch(text_effects:format("arrows-rotate", "Freestanding", 2, 2, 2));

                local gear = freestanding.switch:create();
                freestanding.prefer_manual = gear:switch(text_effects:format(interpoint, "Prefer Manual", 2, 2, 2));

                local dsbl_tbl = e_num.states;
                table.remove(dsbl_tbl, 9)

                freestanding.disablers = gear:selectable(text_effects:format(interpoint, "Disablers", 2, 2, 2), dsbl_tbl);
                freestanding.body_fs = gear:switch(text_effects:format(interpoint, "Body Freestanding", 2, 2, 2))
                freestanding.yaw_mod = gear:switch(text_effects:format(interpoint, "Disable Yaw Modifiers", 2, 2, 2))

                angles.freestanding = freestanding;
            end

            local anti_bruteforce = {}; do
                anti_bruteforce.switch = group:switch(text_effects:format("reply-clock", "Anti-Bruteforce", 2, 2, 2));

                local gear =  anti_bruteforce.switch:create();
                anti_bruteforce.states = gear:selectable(text_effects:format(interpoint, "States", 2, 2, 2), e_num.states):depend({anti_bruteforce.switch, true})
                anti_bruteforce.mode = gear:combo(text_effects:format(interpoint, "Mode", 2, 2, 2), {"Increasing", "Decreasing", "Meta"}):depend({anti_bruteforce.switch, true}, {anti_bruteforce.states, true})
                anti_bruteforce.switch:tooltip(text_effects:format("info-circle", "Anti-bruteforce with automatic preset to avoid hs ^_^.", 1, 2, 1))
                
                angles.anti_bruteforce = anti_bruteforce;
            end

            antiaim.angles = angles;
        end


        menu.antiaim = antiaim;
    end

    local misc = {}; do

        local player_animations = {}; do
            local group = pui.create(text_effects:format("bottle-droplet", "", 0, 0, 0), "Animations", 1);

            local jitter_legs = {}; do
                jitter_legs.switch = group:switch(text_effects:format("user-ninja", "Jitter Legs", 2, 2, 2));

                local gear = jitter_legs.switch:create();
                jitter_legs.from = gear:slider(text_effects:format("", "Start", 2, 2, 2), 0, 100, 0, 0.01, "x"):depend({jitter_legs.switch, true});
                jitter_legs.to = gear:slider(text_effects:format("", "End", 2, 2, 2), 0, 100, 0, 0.01, "x"):depend({jitter_legs.switch, true});
                
                player_animations.jitter_legs = jitter_legs;
            end

            local leaning = {}; do
                leaning.value = group:slider(text_effects:format("lines-leaning", "Leaning", 2, 3, 2), 0, 100, 50, 1, "%");

                player_animations.leaning = leaning;
            end

            local falling = {}; do
                falling.value = group:slider(text_effects:format("person-falling", "Falling", 2, 2, 2), 0, 100, 50, 1, "%");

                player_animations.falling = falling;
            end

            misc.player_animations = player_animations;
        end

        local aimbot = {}; do
            local group = pui.create(text_effects:format("bottle-droplet", "", 0, 0, 0), "Aimbot", 1);

            local latency = {}; do
                latency.switch = group:switch(text_effects:format("wifi", "Unlock Fake Latency", 2, 2, 2), false);
                latency.switch:set_callback(function(e)local value = e:get();cvar.sv_maxunlag:float(value and 2 or 0.1)end)
                latency.switch:tooltip(text_effects:format("info-circle", "Allows you to use maximum Fake Latency (200-300)", 1, 2, 1))

                aimbot.latency = latency;
            end

            local fakeduck = {}; do
                fakeduck.unlock = group:switch(text_effects:format("rabbit-running", "Unlock FD Speed", 2, 2, 2));
                fakeduck.unlock:tooltip(text_effects:format("info-circle", "Allows you to move a bit faster on Fake duck", 1, 2, 1))

                fakeduck.freeze_period = group:switch(text_effects:format("duck", "Fakeduck on Freezetime", 2, 4, 2));
                fakeduck.freeze_period:tooltip(text_effects:format("info-circle", "Allows you to Fake duck on freezetime period.\n\n Helps on de_bank a lot.", 1, 2, 1))

                aimbot.fakeduck = fakeduck;
            end
            
            local logging = {}; do
                logging.switch = group:switch(text_effects:format("timeline-arrow", "Log Events", 2, 2, 2));

                local gear = logging.switch:create();

                local mode = {}; do
                    mode.select = gear:selectable(text_effects:format(interpoint, "Events", 2, 2, 2), {"Aimbot", "Connection problems", "Low FPS"}):depend({logging.switch, true});
                    
                    mode.is_notification = gear:switch(text_effects:format("", "Notification", 10, 2, 2)):depend({logging.switch, true}, {mode.select, "Aimbot"});

                    logging.mode = mode;
                end

                local colors = {}; do
                
                    colors.prefix = gear:color_picker(text_effects:format("", "Prefix Color", 10, 2, 2)):depend({logging.switch, true}, {mode.select, "Aimbot"});
                    colors.main = gear:color_picker(text_effects:format("", "Main Color", 10, 2, 2)):depend({logging.switch, true}, {mode.select, "Aimbot"});

                    logging.colors = colors
                end

                aimbot.logging = logging;
            end

            misc.aimbot = aimbot;
        end
        
        local movement = {}; do
            local group = pui.create(text_effects:format("bottle-droplet", "", 0, 0, 0), "Movement", 1);

            movement.fall_damage = group:switch(text_effects:format("person-falling", "Avoid Fall Damage", 2, 4, 2));
            movement.fall_damage:tooltip("Attempts to perform a jumpbug\nwhen possible.\n\nThis is a 1:1 replica from \a7a9809ffgamesense\r")

            movement.fast_ladder = group:switch(text_effects:format("water-ladder", "Fast Ladder", 2, 2, 2));
            movement.fast_ladder:tooltip("- Abuses the ladder movement\nmechanic and makes you move a\nlittle faster")

            movement.air_duck_collision = group:switch(text_effects:format("person-walking-dashed-line-arrow-right", "Collision Air Duck", 2, 1, 2));
            movement.air_duck_collision:tooltip("Automatically ducks if there's a possibility of avoiding collision by making the player fully-ducked. \n\nDoesn't work on ground.")

            movement.edge_quick_stop = group:switch(text_effects:format("person-circle-exclamation", "Edge Quick Stop", 2, 2, 2));
            movement.edge_quick_stop:tooltip("Prevents you from walking or jumping off edges, similar to the Minecraft sneaking mechanic. \n\nWorks best with Peek Assist.")

            misc.movement = movement
        end

        menu.misc = misc;
    end

    local visuals = {}; do
        local group = pui.create(text_effects:format("bottle-droplet", "", 0, 0, 0), "Visuals", 2);

        local scope_overlay = {}; do
            scope_overlay.switch = group:switch(text_effects:format("crosshairs", "Better Scope Overlay", 2, 2, 2));

            local gear = scope_overlay.switch:create();
            scope_overlay.options = gear:selectable(text_effects:format(interpoint, "Options", 2, 2, 2), {"Rotation", "Inverted"}):depend({scope_overlay.switch, true})
            scope_overlay.animation = gear:switch("Animate"):depend({scope_overlay.switch, true}):depend({scope_overlay.options, "Rotation"});


            scope_overlay.length = gear:slider("Length", 10, 300, 185):depend({scope_overlay.switch, true})
            scope_overlay.gap = gear:slider("Gap", 1, 300, 5):depend({scope_overlay.switch, true})

            local colors = {}; do
                colors.main = gear:color_picker("Main Accent", color(255)):depend({scope_overlay.switch, true})
                colors.edge = gear:color_picker("Edge Accent", color(0)):depend({scope_overlay.switch, true})

                scope_overlay.colors = colors;
            end

            visuals.scope_overlay = scope_overlay
        end


        local manual_arrows = {}; do
            manual_arrows.switch = group:switch(text_effects:format("arrows-turn-to-dots", "Manual Arrows", 2, 2, 2));
            
            local gear = manual_arrows.switch:create();
            manual_arrows.font = gear:combo(text_effects:format(interpoint, "Font", 2, 2, 2), {"Default", "Small", "Console", "Bold"}):depend({manual_arrows.switch, true});
            manual_arrows.color = gear:color_picker(text_effects:format(interpoint, "Color", 2, 2, 2), color()):depend({manual_arrows.switch, true});
            manual_arrows.offset = gear:slider(text_effects:format(interpoint, "Offset", 2, 2, 2), 0, 200, 35):depend({manual_arrows.switch, true});

            local symbols = {}; do
                symbols.left = gear:input("Left Symbol", "力量"):depend({manual_arrows.switch, true})
                symbols.right = gear:input("Right Symbol", "力量"):depend({manual_arrows.switch, true})
                symbols.forward = gear:input("Forward Symbol", "力量"):depend({manual_arrows.switch, true})

                manual_arrows.symbols = symbols;
            end
            visuals.manual_arrows = manual_arrows;
        end

        local aspect_ratio = {}; do
            aspect_ratio.switch = group:switch(text_effects:format("glasses", "Aspect Ratio", 2, 2, 2));

            local gear = aspect_ratio.switch:create();
            aspect_ratio.value = gear:slider(text_effects:format(interpoint, "Value", 2, 2, 2), 1, 200, 133, 0.01):depend({aspect_ratio.switch, true});

            local r_aspectratio = cvar.r_aspectratio;

            local function shutdown()
                r_aspectratio:float(cvars:get_original(r_aspectratio))
            end

            local function on_change()
                if not aspect_ratio.switch:get() then
                    shutdown()
                    return;
                end

                local value = aspect_ratio.value:get() * .01

                r_aspectratio:float(value, true);
            end

            aspect_ratio.switch:set_callback(on_change, true);
            aspect_ratio.value:set_callback(on_change);
            events.shutdown(shutdown)

            visuals.aspect_ratio = aspect_ratio;
        end

        local viewmodel_changer = {}; do
            viewmodel_changer.switch = group:switch(text_effects:format("hand", "Viewmodel Changer", 2, 3, 2));
            
            local gear = viewmodel_changer.switch:create();

            viewmodel_changer.fov = gear:slider(text_effects:format(interpoint, "Field of View", 2, 2, 2), 0, 1000, 680, 0.1):depend({viewmodel_changer.switch, true});
            viewmodel_changer.x = gear:slider(text_effects:format(interpoint, "Offset X", 2, 2, 2), -100, 100, 0, 0.1):depend({viewmodel_changer.switch, true});
            viewmodel_changer.y = gear:slider(text_effects:format(interpoint, "Offset Y", 2, 2, 2), -100, 100, 0, 0.1):depend({viewmodel_changer.switch, true});
            viewmodel_changer.z = gear:slider(text_effects:format(interpoint, "Offset Z", 2, 2, 2), -100, 100, 0, 0.1):depend({viewmodel_changer.switch, true});

            local viewmodel_fov = cvar.viewmodel_fov;

            local viewmodel_offset_x = cvar.viewmodel_offset_x;
            local viewmodel_offset_y = cvar.viewmodel_offset_y;
            local viewmodel_offset_z = cvar.viewmodel_offset_z;

            local function shutdown()
                viewmodel_fov:float(cvars:get_original(viewmodel_fov), false)

                viewmodel_offset_x:float(cvars:get_original(viewmodel_offset_x), false)
                viewmodel_offset_y:float(cvars:get_original(viewmodel_offset_y), false)
                viewmodel_offset_z:float(cvars:get_original(viewmodel_offset_z), false)
            end

            local function on_change()
                local x, y, z, fov = viewmodel_changer.x:get(), viewmodel_changer.y:get(), viewmodel_changer.z:get(), viewmodel_changer.fov:get()

                if viewmodel_changer.switch:get() then
                    viewmodel_fov:float(fov * 0.1, true)
                    viewmodel_offset_x:float(x * 0.1, true)
                    viewmodel_offset_y:float(y * 0.1, true)
                    viewmodel_offset_z:float(z * 0.1, true)
                else
                    shutdown()
                end
            end

            events.shutdown(shutdown)
            viewmodel_changer.switch:set_callback(on_change, true)
            viewmodel_changer.x:set_callback(on_change)
            viewmodel_changer.y:set_callback(on_change)
            viewmodel_changer.z:set_callback(on_change)
            viewmodel_changer.fov:set_callback(on_change)

            
            visuals.viewmodel_changer = viewmodel_changer;
        end

        local skeet_indicators = {}; do
            skeet_indicators.switch = group:switch(text_effects:format("paintbrush", "Game\a95b806ffSense\r Indicators", 2, 2, 2));

            local gear = skeet_indicators.switch:create();
            skeet_indicators.bomb = gear:switch("Bomb"):depend({skeet_indicators.switch, true})
            skeet_indicators.features = gear:selectable(text_effects:format(interpoint, "Feature ind.", 2, 2, 2), {
                "Force safe point",
                "Force body aim",
                "Ping spike",
                "Double tap",
                "Duck peek assist",
                "Freestanding",
                "On shot anti-aim",
                "Minimum damage override"
            }):depend({skeet_indicators.switch, true})

            skeet_indicators.additional = gear:selectable(text_effects:format(interpoint, "Additional ind.", 2, 2, 2), {
                "Hitchance override",
                "Dormant aimbot"
            }):depend({skeet_indicators.switch, true})

            visuals.skeet_indicators = skeet_indicators;
        end


        local velocity_warning = {}; do
            velocity_warning.switch = group:switch(text_effects:format("rabbit-running", "Velocity Warning", 2, 2, 2));

            local gear = velocity_warning.switch:create();
            velocity_warning.color = gear:color_picker(text_effects:format(interpoint, "Color", 2, 2, 2)):depend({velocity_warning.switch, true})
            
            visuals.velocity_warning = velocity_warning;
        end
            
        local hitmarker = {}; do
            hitmarker.select = group:selectable(text_effects:format("bullseye-arrow", "Hit Marker", 2, 4, 2), {"2D", "3D"});

            local gear = hitmarker.select:create();
            hitmarker.color = gear:color_picker(text_effects:format(interpoint, "Color", 2, 2, 2), {
                ["2D"] = { color(175, 255, 55, 255) },
                ["3D"] = { color(35, 128, 255, 255) }
            }):depend({hitmarker.select, true});
            hitmarker.time = gear:slider(text_effects:format(interpoint, "Duration", 2, 2, 2), 0, 100, 1, 0.1, "s"):depend({hitmarker.select, true});

            visuals.hitmarker = hitmarker;
        end

        local player_transparency = {}; do
            player_transparency.switch = group:switch(text_effects:format("face-dotted", "Keep Model Transparency", 2, 4, 2));
            player_transparency.switch:tooltip("- Keeps the local player model transparent after shooting with bolt-action sniper rifles and adds extra fade-in/out animation \n\n- This is a 1:1 replica from \a95b806ffgamesense")
            
            visuals.player_transparency = player_transparency;
        end

        local damage_indicator = {}; do
            damage_indicator.switch = group:switch(text_effects:format("claw-marks", "Damage Indicator", 2, 3, 2));

            visuals.damage_indicator = damage_indicator;
        end

        local legacy_desync = {}; do
            legacy_desync.switch = group:switch(text_effects:format("calendar-range", "Legacy Desync", 2, 5, 2));
            legacy_desync.switch:tooltip("Brings back old desync like back then in 2020. Pre-riptide animations")

            visuals.legacy_desync = legacy_desync;
        end

        local remove_sleeves = {}; do
            remove_sleeves.switch = group:switch(text_effects:format("shirt-long-sleeve", "Remove Sleeves", 2, 2.5, 2));

            visuals.remove_sleeves = remove_sleeves;
        end

        local increased_fl = {}; do
            local ref = ui.find("Aimbot", "Anti Aim", "Fake Lag", "Limit");
            
            increased_fl.switch = group:switch(text_effects:format("lock", "Clock Correction", 2, 5, 2));
            increased_fl.ticks = increased_fl.switch:create():slider("Client-issued ticks", 1, 22, 15, 1, function(e)
                if e == 15 then return "NL" end
                if e == 16 then return "GS" end
                if e == 17 then return "Default" end
                return e;
            end):depend(increased_fl.switch)

            local sv_maxusrcmdprocessticks = cvar.sv_maxusrcmdprocessticks;
            local function shutdown()
                sv_maxusrcmdprocessticks:int(cvars:get_original(sv_maxusrcmdprocessticks), false);
                ref:set(cvars:get_original(sv_maxusrcmdprocessticks) - 2)
            end

            local function on_change()
                local ticks = increased_fl.ticks:get()
                local list = {
                    ["nopoint"] = true,
                    ["ramzan777888"] = true
                }

                if list[common.get_username()] then
                    increased_fl.switch:disabled(false)
                    increased_fl.ticks:disabled(false)
                    if increased_fl.switch:get() then
                        sv_maxusrcmdprocessticks:int(ticks, true)
                        ref:set(ticks - 2);
                    else
                        shutdown()
                    end
                else
                    increased_fl.switch:disabled(true)
                    increased_fl.ticks:disabled(true)
                    shutdown()
                end
            end

            events.shutdown(shutdown)
            events.render(on_change)

            visuals.increased_fl = increased_fl;
        end

        menu.visuals = visuals;
    end
end

local notify = {}; do
    local data = {}

    function notify.new(text, color, icon)
        local style = menu.info.notify.style:get()
        local time = 3
        
        table.insert(data, {
            text = text,

            duration = globals.realtime + 3,
            alpha = smoothy.new(0),
            color = color or ui.get_style()["Link Active"],
            icon = icon or "bolt"
        })
    end

    local function outline_container(icon, text, pos, clr, alpha, add_y)
        clr = clr or color(255);

        local text_size = render.measure_text(1, "d", text) + vector(33, 10)

        pos = pos - vector(text_size.x/2, 0);
        

        render.rect_outline(pos, pos + text_size, color(0):alpha_modulate(alpha * 255), 1, 5);
        render.rect(pos + vector(1, 1), pos - vector(1, 1) + text_size, color(0, 0, 0, 120 * alpha), 5);

        render.rect(pos + vector(25, 4), pos + vector(25, text_size.y - 4), color(160, 160, 160, 255 * alpha), 0);

        render.text(1, pos + vector(10, 4), clr:alpha_modulate(255 * alpha), "d", ui.get_icon(icon))
        render.text(1, pos + vector(30, 4), color():alpha_modulate(255 * alpha), "d", text)
    end

    local function cat_container(ctx, center, add_y)
        local text = ctx.text;

        local accent = ctx.color or color(255);
        ctx.alpha(.1, globals.realtime < ctx.duration);
        local alpha_value = ctx.alpha.value;

        outline_container(ctx.icon, text_effects:colored(
            (function()
                local parts = {}
                for i, txt in pairs(text) do
                    table.insert(parts, {
                        txt,
                        (i % 2 == 0 and accent or color(255)):alpha_modulate(255 * alpha_value)
                    })
                end
                return unpack(parts)
            end)()  
        ), center + vector(0, add_y), accent, alpha_value, add_y)


        add_y = add_y * alpha_value;

        return alpha_value < 0.01 and (ctx.duration + 3 < globals.realtime) or #data > 6, alpha_value;
    end

    local function on_paint()
        local center = screen / vector(2, 1.4)
        local add_y = 0

        for i = #data, 1, -1 do
            local ctx = data[i]
            local style = menu.info.notify.style:get()
            
            if style == "Cat" then
                local should_clear, alpha = cat_container(ctx, center, add_y);

                if should_clear then
                    table.remove(data, i)
                end

                add_y = add_y + 27 * alpha
            end
        end
    end

    local function test_notify()
        if not menu.info.notify.spam:get() then
            return
        end
        notify.new({
            "Hello",
            " world! ",
            "boys and ",
            "ladies","","","","",""
        }, color(255, 0, 0, 255))

        notify.new({
            "Hello",
            " world! ",
            "boys and ",
            "ladies","","","","",""
        }, color(255, 255, 255, 255))

        utils.execute_after(5, test_notify)
    end 

    menu.info.notify.spam:set_callback(test_notify)
    test_notify();
    events.render(on_paint)
end

local presets = {}; do
    local _NAME = "mo4ablyadskaya";
    local database = db[_NAME] or {};
    local xor_key = "3e b1 59 f2 8d 04 c7 aa 6f d0 23 9c 45 e8";

    local sep = "♡⋆⋆························⋆⋆♡";
    
    local pinned = {"\a{Link Active}•   Delay", "\a{Link Active}•    Meta", "\a{Link Active}•   MetaLc", sep}


    if not database[pinned[1]] then
        database[pinned[1]] = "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"
    end
    
    if not database[pinned[2]] then
        database[pinned[2]] = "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FnUCR1RQZ0hJBmZmAWUhfXU3dQUFbVMITzZmcQkhYVdTZiZ1RDUlYmw8cjV+bVByTHMnEVxgZhJ1ZDNIFWBmcGNtMWRMciISWHpkBGFmJydXdSgQNnJyXkNkflMYd2J2N2FhEmkmYlh3dmVWA3VpMUt8ZhBSWWMkDURuMHImdHJoYXRBIkFmcBArYFQsaSNGFH9tVyxoeH1QbWZheSpRV1Q4dGAebiVcV3d2YmM2ZHZ/ejFPVzZhDkVkVglpLmRhCTBhWAByN2F5KTN3Qi5xNURDanJHejRhYXpiN21wJhFTdHhhTXUxZER0IWJlVXY2D3EmCnJ4JRE2enZ0Q2ZqU2VVc00/aXcjeTBicXxpeA1gQ2BUS3RlaFpVZTcvZWFWEFxiZUV6Ymw1ZXJkagB5RFFjKkZqYH1lNFZ1CA9hY1lXKmNXOzRhUV5CPUhucGVmWilhXEJ3MWlLMXMzUmlnbHFTZldyM3UBUGgiUG41JUdnPGEDWHhkRFh+IBFmZkEOSH4hETh3c11dDydgeVkxWFtldDZ5bjYwanwnTAh2cXVLdG8yUHFgdQFsfAJPMGlYd3RhN0V4biEYc2MQOWVhNytWZFZXL2UQZ2dlV1tmZndQL3lhMEMjRldXfUtfY3h9PW1oYWVVYldUOHJwJGwxSkt1ckdzNmRTdHkkXwY8ciNWaGZvbTNUWFwHc2ZudzZcT1kncm82ZSFDaXoDRHcndmJ/dVR6dSNnU2V2dAhlMGd6bDRhdXd3UnJvIwpPdSURPndxZGl1flJLZXJHMHVhVVAxchBkd3guC3dtMRh+YlcqdGUnK2ZjN1gmYnV3Y2JsWkJwBE8nfVsVZzNndlZtVyx1eH0HbmRzVylkcVg4dnQFZCJceVF2YmskdQV/UjBAfTZyM2dkcl5EL3dlXzd2dgVTN3FhLjJ1dz5nCH1pemV1dDJlXHdxDUtSN2ggc3dCAHgzZ3p9NXJDd2cidXgAMFBwJ0s1c2NwB3N9CBBlcmIBYnEgGRFyZQ1+did7cH9WWHptYSpicg0NcmdVGDZoS1F5ZmgqbWFdYi55dVVFJ2lxV252FWV2fRNqZgRxVWJYOzB2cCdCI1hqc2V2CCphWH9CN3pDCnIKfGVnbHU1Y3FIMXNmTHUiUG4jAxF8MmEPW0FnYlB8JBIBb3YgDHA9ZThidGR8bSNeemgmEAUbZyJ1eAAwTGcjZghgeHdyY3gZR3dTTB1tdjMRIGNXTXh0EXhPfjVpdmNLWmNhMChrcAttM2JmY3xkeCpBZnBtKGADEXgjXxh8aHIJcWdAJmp3WGEtY1cNNGVhCWwlXFdzdkhjNmR2f3g2eUsGcjRwC3BBcgV0ZVclZHJ2cTBxeSgzcWAXZiFTY3NfZXY2SAR2dgl+YyF2AWN6BHxjJVUQdzFYQ3dhBFtwOTBtZClXPXNjc1BvejYYd2MRVGh3CRERcBF8d3gne3B5NRVnfEcpVWQkWEJjPhgrZUxjeWRSMnVsdGkLamUrZzp0EFdtVyxqeG1cb2hjVzRjYRU3cmMFQiNcQ3d3R1EqYVh7QzFPWzZGGnhuZm9pImdIWzdnV2VEJnV2IzARTgdzE3JOYERPejRheWZnElN+N2Y4d3Z0b3ojVRVtIXV6cnQ2eWU0FlB0LndcYmVzWHN/Um15c0wjfnAzTCl+SH94Yx57Qns1WHViSzViYjcNVnQRaj5ycQdhdGgpc3UFVyNra11nJ2NPeW1yJ2tmCDVhZnJpAFERAjVnUQV4IXVPY2FmCSpxYVlSI1N2K2UJCHJxe3ElYHFQNndnBXE1Yk85NRFaF3UTXHJkRGJqJnJ5VGIdW2I2SCB0eGRRYjVlVH0mTHZ2ZiIGdScnV2w1RyV9ZXRXZm8yam5UEQ1+djNiAXBxf2BlVGBxYFRlZGxMMlZzICt1YzNXJ2ROCmdhfFZzd2AQUmBmI2snY098bFdSd2dpLWJoYhgmYHRQJXFgEkQwR1RGZ3Z8KGFTWmIhVH4HYQVSdGEIU1NmYQkAc2VtciRQGTUlR2c8YQNcRGRhZhYnTFx7eCAIcD1hM2BmWWhtI15IciBMBWFwBE9wNAZtdT5ILkpyXnl1bCJhd3JiAXZxIGEwaVh3dGE3RXhuIWVVYxBSeWM5WENuMxAvYVd4UXZBInliUlgiYGYJQydjT39tcidrZghUbWZYTyphcVgUdHAedTdiaWN0Rww2ZFN0eSRfBjxyI2NkclFxV2RhbiFzZnFyJ3VTLjURdDdGHFR6amJmaSdYeVRhN1tiNkggf3ZCe2YEAmJyJWZIYHFSRHUmJ3l7NExVYHZeQ2dsInpnc0dde30OSANyV392ZVYDQWAxS3FjEDV8b1EvZmRXcSlnTgpgZGwPc3UEaT19WwpiKmNhY2h1V1B1bQ9kZWJ5O1FXWARycCdCI1tySmV1SjJ0BQV3IX11BHQVZGlnVRgiZ0pMAnJcZmExYhEjJkdnBGUhW0FqVFB8IBFQf3UgTBwjdld7eHR/czcAU2o1cQBldFJybScgVGYnZgh3dwNpc2MLYnltdiN+dVVUEWdXf2BhNwZmfjVpfGx1MWVhCg12ZAgYNWcQWXVifylme2duIntUVWQgVhR/bVcsaHdTNW1oWE8iYkpQInRwHkQ2YnJwVVdBJGdTdEEgfQszdDMFZmZvYTZgcmISdQEBQTFxVzM0EkUnYQgIaXpldXQyZkxldTN6dCERBmJ6TV1tMWRifiF1Yht2U3pBIwpHZzViLmB2dGV0YSFDd3FHMHdlN3EwdxBwdHYzC3liD21/bHUXU3IJEWVkCnUjd1d7Z2F8VnN3YBAra1gwcSFncnl/SzNrZgktbWgFUzFRV1Q4dGAebiVcV3d2YmM2ZHZ/aDRSSyB1I2BlZ3tyBXd1VyVkcnZoNwV5MTJ2WgV2IVNjcGV1djZIBHZ0I1BrN2EFckVSb2QxAm56IXZ9d3Q2eXo3GWYZJWYyd3JadkF/JWVsckcwdWFVZjF0Tg1peA1gcX8cUHVSR1pGcgYWc2IzZTFRZnt6YlILY2Z3UDR5clFjNl0QY2h3PHV1fTF3ZHJpL2VhFQdyTgVkMwBySldiSQZ3TH92MXkKPHYYBXNjf0M1YHVhL3Z1dmcxZXYjMExCNHcwQEVjYmJ/JnVid3dUCXkmZjdyYV5jVjBeaXswWGZ3ZARhegAzGXQjWC1Rcll1dmEmGHdjTBV9eyJEKXNmVgB4CnBibSEYeWVxKnRwFisWbjBxPGVMeHd0aClpZn0RLH1YK0E6dFRWaHIJZUNtMWRnYXkpYWUgBWFaPHIwRxFqdnddNWFTWmchVH4HYQV4amEIECJ3dEsnYVdTYidQTDEgTFICdBMFRHNZT20yYUdmZxJTfjdmJHh2QgBmJ2VTbTVxAGd0UnJtJyB2fyUREHZhAER2flJLZ3JHMHVhVFQAcktGcWEuCmR/HFBlfGIiYnIKL3lhVlMjUWVrZ2RSU3Vsd2Y2cFskRSdkbmd9ZRJgQVNUYWRyUyhlZSAtYVggQzZXRHpnZUEkZHZ/eDZ5SwZyNgVzYX8YJWByYTdnV3lmJ1BMMSBMUgJ0EwVEUHF6dCARYnNyVVdwPWEjfmNwXmMzA1hoJ2Z6G2YyA2MlJ0NhNUclfWV0V2ZvMmpuc0dcf3EjciNwYU14djNkem8iSwV1Vyp0dgZVYXEnaSxlS0VyZ3FbZWZ3UDJwWyRFJ2RyVn0QIHxBUCpocVNmL3JlVTVycCR2NWIZRnViSQZlXAFlIX11MXIzAWFibkwyc0wMJ2RXfUYiWxAmNWZgK0ZVfUFxZUN2NkgEdnUzQH4nEBYed01/dDR0VHY0ZWJ5YyJhZjMjdXU+Ry1/YVoLY2EyenljdR0XcjMRNHNmYHZyN3twexMVZ3xHKVRhNBlyYj4YK2VMY3lkUjJ1bHRpAm5mP3QwWlh7aHERZXVtMWpnYU9VYkcvB3JwFnUCR1RmZGJJBmVcAWUhfXUxcjMBYWJuSzNjcUgxdAENUzdhYS8gRwIuZAhldXdibmondkwadzN6fSEQO3JhWXBxLlVxdTV2RHJiG2EPNgYZeCJ1NXNjc2Zxf1JteXNMCXJwI2YqfksFd3YzZ3h5E2kBZkslemQ0LHNxJ2krZkxad3dBInliUlgiYGYjazVaEXh9Tl9reH1UbWR2ZgVxTCgHZXQNQjBhGVFyR3M2ZFN0eSRfBgB0BVZtY29TU2ZhCQBzZW1yJFAZNSVHZzxhA1h4ZERhejRiek9xM1BmIREncmZwY24+A2J+NGVmdmQUYXA2UXFXM2JQYWhadW5vBERyVBAjcnEJbiNjWEVuaB5zen9UEHpiSw9SZDQ3Y3AOUCZTEFlgYXwpQXUFciJwci9GOnRyZHt1CmByC1xnZGFhMWNXWBR1BwpxNnFuc2ZYSQZlXAFlIX11BHQVZGlnVRgiZ0pMAHQBbnciUG4jO2ZwMnE2cnVgA0N0MmZMZXUzenQhEQZiekJNZzBZRH4iWGVVdTYPcSYKcnglETZ6dnRDZmoZWGBiZh19ciBQI35Ic3hjHnNCezVYdWwQWlRkNDt6YzBpXGJlRXpibDVlcm0ZMn1bCmMqY2FjaHVXUHVtD2RlYnk7UVgnBXNgIEMxWHZGdlhJBmV2AWUhfXUEdBVkaWdVGCJnSkwgdHZAeDFiUzAHV3c+Zwhld3MDS3onEQFweCMBeSQQIB5zQlFqMHRmayFnV2JxUkRxJid5ezRMVWB2XkNnbCJ6Z1QQP3V3I1g1dxF4AGIRe3B7NRVnfEcpb2EKO2RjMHImdHJwY3VoFHVycGUubnZcRgB0bmd9ZRJgZkALZGdiGDRldVU1dVo0eDZxTFRgdXAhYVNFczRpCiByNwBkYFUYJGFiehJ0dkBFMGIRIyZHfyBkCGV1d2F6ejN1fmR1I0B2N2EFY2ZZaG0jWWJoNGZEfmQiX3UnJ1dhMGJQYWhadXpuIXF3cUgBUXEjVDt0S3Bodjd7en9VS3hmeFpiYTQ7ZXAOUDB3cnB9cQgPeHFtGC9gAzd4J2NPV3RlX2t3Xy5qd19PJmFaUCVzYCxyMnVxe3ZiYzZ4ZkJ3AX12K3dSfGFhf08sZFpMIHZ2emgxZVQ7N2VsJ3IxW0FnYlB8JBIBcnJUQHUjdThzdlJ7aj5ebXszcmZCYhRUYyYKcnUlETZqQmdDYm0IZVVkZQFucidxMHMQDX5zLgttbyJDBWx2IXpkNFhFZBFqPlJhe0FjfzFjdQRqInByL20naRBjaHUoUXdTF2F3U0wrbWEFOXFjJHYydXFXckxKLnQFQXIgbEQiYQ5FdHFeei1zR1w9dAFYdyZgejMgRwIuZAhldXdienAndkRzYiJhZzdhBWJmWWhtI15EcSBmSHJ1JwN1JydXZTVHJX1ldHFpbwRIcnd3Cm5hEmkgYlh3dmVWfERuD1N0dRNbeHIJDmNxDmI0dnV/eWRSF3R7YHkyYANVcSFjZWVtcidrZggpbmYFRyJRV1g0dnBXdzZ1cXtyTk4hclhzYjF6UDNkJ3xjZn9LKGB0TCB0dkB4MWJUIyZHYyJkCGV1d2J6cCd2RHNBDkh+IRE4d3NdWmMlVXl3MVhDd2EEW3A5MG4ZI2Zcc2Nzend/Um15c0wjfnAzTCljWFp8dSNKZ2AlWHViSzViYjcNVnQ3aj5ycQdhdGgpc3UFVyNra11hJ2NPeW1yJ2tmCDVhZnJpAFERJDVnUQV4IXVPY2FmCSpxYVlSI312K2UJCHJxe3ElYHFQNndnBGciUG4zJUdnPGEDdkRqRHJjM3FXdmQSS3wzSFZyeHR/bTNnERclZXpgZjICbgAzdnsidjZ2cXdyY3hSZXt3Yg57cjMRBHNmXgB2M2R0byJ1e2ZHKnR2BlVhcSdpLGVLRXJncVpCdQRxKGADNHEhYGoMe0s8ZHF9E3J3XBkrZWEFBXFjHk0xV0RRYWZaKUYFBHYyfXYrZQkIcnF7cSVgcVA2d2cFYjJhQyk1EVoXdDVId3dlGGo3YXF4ZlQBYCZ2Wx52dAhuMWdhezNxdWV0UnJtJyBQcCdLNh94XkNubCFDd3FHKGlgEkcEYxBCdXgjXmJiDxB6Yks2VngGK0pnI2U8aEt8d3RoKUJ2BEgie1skQyNGV1d9SyB/eH1UcWZjVylkcVg4dnQFZCJceVF2YmskdGJZQSRUWC1kDndudFVTNmZHCQB2Zg1TN3FhLjJ1dz5nCH1pemV1dDJmTGV1M09wPWIgS3R0b3UxZEN7MFhmemQEYWYAM3J0JUw2YHhKdkF9NhBlcmIBdnAJWDV+TGR1dQ1GZ38cUGN8YiJicgpQRmMjSyJoS2dncUEMdX1eSz1tZi9FNFpxV21XLGh3UzVtaFhPImJKUDJ2YzxuMEdURmYRaC1ycmNnMAh2K2UJCHJxe3EqZld6PnJcQHc2WnkuNRF0N2EICEFWRGJ+IhBmeHE3S343ZltheHQIZzFkZms0ZlhzYht9ZjAKcVcwYlBhaFp1bm8ERH5gTB1+dVdEI3J1Xn52IHhnYgxmdXdiImB2IBZzYTMYLGhLa3pifylQcmBXK252M2EzeRh5aHIJd2dAJmp3WBQoZWEVOXNgJGwCSHZXYHZOIXVfe1IgCHYrZScIcnF7cSpmV3o+clxAdzZaeTA1Zgc0cjZUbFB1ZXo0YXF6YjdtcCYRU3R1ZHNqMGd6FyFmRH5iMmVzMzVLYDRHC2Foc35tfhQVZGBmHX93IxEgfkx4dncjYHFrVW0FdmEqdHYgVWFxJ2kpZXVrYGJ/MnVsd2IueXIScTNkZm17EF9oQVMpbmYFRyJ2TAk5cWAKazZlT2NmTFIocnIMejZqXzZhDkJoZG9PMGB1Xzd1XEB1MHIQWTVmBz9zNnVBcWVtaDdhcXhmVUhwKnUkYHhkf2UjVRRqMHFTeXEbYXAAMFB8JXYIZWVzWHd6NhBlcmIBYnEgGDBpV3xedSN8RWwPZWViRypicg0NcmdVGDRlS2tlcUEMZ2d3Yix9Xwl0MHkZYH1lNGBmQBRoUQVXKWMQIAVhXR55MkpMc2B2AS52dnxvIH0DLXgwSW50V08iYFcJIWF4elkiUG04IE5SDmEICWR3YnJ0J0wBbUEOSGYnEDh3Z1kMdTdZZn4wWGZ3ZARhegAwYmUndjJkcl55b2EyUHtgWAZZYVdINXBlQXp5VmR1bjVqe3FlKW9hJw1WYjNlMXZyXWVlCDV0Z1JpImADN2wAd0xsf2hfUHJuNW1mBRA0dkwJEGFYX3EycmpqZkhJKmFZf3YxX1c8dDNWQmdreRVhcnohcmV1cid1Uwg1S3QFYSdUa2BbZn8hZgFmdglPcDZIIFRnX1JtI15EcSBmSHJxUkRjAgZucSR1Mn1yWnZtfhRifWIRUH5lIkMhY1hFaGgec3p/VG1/bHUXU3Y5WWNwDlA2d3JwfXEJLUV3YFMneWtdYidjT3ltcidrZggpbmYFRyJydFEnYVFebCBceVdyTEoudAVBciBsRCZhDkV0cV56LXNHXD10AVh3JmB6NyBHAi5kCGV1d2J6cCd2RHNBCQFgJnZacmFZbHcuVXF1NXZifWQER2YAMFRwI2YMYHZadkF+GkRyYEw3bnAwVzBicXx7dzMLRWAsGGZsSw9UYTcoc3IOZjJ3cnB9cQktRXdgUydaAitFNVpyVnx2K2VkQC5sc3YZK2ZXEQRzByRNMnFLY3RHVTBkU3R5JF9XNnQjcHl0Xlc1Z0h+MmRydngxYXUiNndFI2EICGt6ZXV0MmZic3czUGkqcSNyYVlgbydwR3smEXp5YSFfDyM0cVcwSFBhaFp1ZWEiGXZhdwptYRJpIGJYd3ZlVmBxbjFlVlZyNlZ4CShFdCdYJmUQZ31hfw9QYXRqAHlUUWMqRmpRe0seZHRwXGdkYWExY1dYFHUHCnE2cW5zZlhJBmVcAWUhfXUxcjMBYWJuSyVgcXI2dmYBaCJQbjMlR2c8YQN2RGpEcmMzdkxzcTN+YyRII1BnX2NiPl5iaCBIZXlxFGFmNgZEbCkQLnJ4dFdwbydYemN1VXtrEk8GZ3FNeHYzZHpvIksFZWUlYGEkWERXVhAvZ3F4UXVOV2dnUmkmaVhcRgB0WGR9SwpzZkAUdHN2ETVzZSMFcmAobgJHUFBndnwyYVNaYyB9Ay1kJ3xuZm9TNmRkTAB0AW53IlBuIztLbAd0MUBTanZDdDJmTHd0N0tSM0gVYGZwY24zZ1hyIEt6enAEBmo2FhljNEcLZ2FaA3F/NmZ6bXYWe2sSRwZncU14eCNeQm0hEGRsE1piZDRQemcnaj5xcnBjdWgUdXcFGCRuYixpJ2lue3hMNFZ2Xy5qd1gUKGVhBRR1WjR4NnFMVHJHczJkU3R5JF8GPHIjYAtjfxggYVhbN2dXbUQmdXYjNXZCNHM1fnJkW0N6NGJ6XHcJTGAmciN8Z1JVcDB0EX8nTHpncAR9djMzamYld11keF5DZWEhZmBzR11rYBJHBGMQBXd2M150bSF1ZVZ1Um9hJDRzcgFpCmVLa3JmfBtjZnRYImBmXHc1Wnpke0wsQHdTPWRjBXkxdkwGAmZkFWogdXJUZxFOLXJYWXIwUksgdCNWZmdscTBUEW03Z1d9RCZ1diM1dkI0czV+cmRbRBYmdgV/dTNAYCN3UmJnWQ1xLlVxdTV2QGRiMl9nORZuZSkQKn13A1dmahtiG3dYBlllN3kmYnF8aXgNYENgVEt0ZWhae2MkDXVjMGk1UWJgd3dBInliUlgiYGZcdzVaemR7TCxAclMTbWhyeTtiWlEkYVFeaiBceVdyTGwvcnJZczZpaSNGGnhuZm9pImdIXBJmWHVqJnVENSVibAdyA35sZFtlejRhdWxiN1tiNkggYndkSWU+A0wXJWYJZGMEZmMlIGJ0JWUqdmhadXNuIhFxYhENcntUEDBpEGx9eDB8cX41aWVjEAdmZSlYQ24zEC9hV3hRdkEieWJSWCJpAy9UM3diVntLN2VkQCJsc3YZK2FhUBR0cB51N2JpY3RHDDZkU3R5JFBDMnZSf0J0V3EuY1cBLHFldngiX3YjNnZgJUYTXERkYWV6NGFxemI3bXAtESxpekJVcDB0ZXszcmZOZAQGcCckT3UudiJoQmd1amEEVGFzR11pYBJILWJxfAtlHkJvf1Rle2xLWmdvUC9lYDBxI3ZyXWVlCDV0Z1JpImADN2wAdHp5e0swenFtIWxock8vZRAgLWFbMEM2YRBhUEwJJXR2fHkkX3U8ciBWC2JvQzRzTA0hdVtQdyd1UyM1EXQrRhxIemB3UGkmS2J/dwlcZzdhCgZnXAxqNHdifiFyZXlxGXliNiBqZiV2CFF2Sn1RbCFEYWB1BntgN1AbchFkdWUxeGhsInF0YmVafGJRNHNxJ2kAdngDfXEJLUV3YFMnfVsKcQYBdlN4TDBrcWkuandYYS1jVw00ZWEJaSVcV3N3R1EqYVh7QzFPWzZlNgR0dF5YM3ZMaQdhXHJCNwZpJiR3RSFhCAhremV1dDJmfnx3CXJ1MxJSZGdZDXMuVXF1NXZifWQER2YjG0tgNEcLY2hzfm1+FGJ9YhFQfmUiQyRjWEVoaB5zen9UbX9sdRdTb1E7Y2FWESZ0cnRrdEEiQWZwbShgAxF4AHQRVn8QDlB1aS5Gd1pDImVHLyR0cyNCIHVyYGBmWjNyYwxoMXlDMXIwf2RyXkQ3dkxpB2FcckI3BmkmBxBSPHM1dkRjYXl6NGF5emI3bXAndhJhdUJ/DzR0U3szcWljdFJybScganAlZiJqZXNfdWobenJyYgF9ciNyMXloDG1lHl1ofhxie3FlMVNjJCdqVx5qJnRyeGN1aBR1dV51LG1lCVQjcGlxbHFSd2dpLWJoYhgmYHRRJ2FRXmwgXHlXckxOIXRyc24DCWozZw5/cHB7UCNgYX4HcWVAUyVfVDskSFkgZCFUQ2RUTHskEgFxcSBIZiZ2Wx5zQlFqMHRmayFiZVV1Uw9xJgpycyd2HHJzAEtlYSJ2dmR2CW1hEmkgYlh3dmVWYHFuMWVWVnVSU2UkCUZjJ2o+dnh7cmQJMXp3QmosfVg3eDoBZnRpZixkdwg1a2ZjVypmcg41Z1EFeCF1T2NhZgkqcWFZUjBfeT9yIwVtUwhTNmZLYS9lWENkJ3VTJzRMQj9GE1xyalRYbDJhR2JiN1tiNkggfHhkc3UEA0hyIEwFYXFSRHcjCkdnNWIufXcDBmptN1h6YhEjfmESaTB4EXx3eCcLSG4DantxZVJtaCAoa3QnFTB3V3t+YX8LRncEdS9aAx1COlpMe2hyCXFiaVF2dnZlKmRxFjVnUTN4IXVPY2d2fChzYgRiMWxLB3MzRmlje3IFdExpAWVyAHI3YXkpM3JvNmEOam1nW2ZzInJ5eGZUamMkTAYec1JvbzB0VHY1cQBhdFJybScgVGYnZjIfcl5DZGwLYXdxRyB3ZTdxMHJlDX53I2hDYCJqdXdhKQFjUStjYRFqNHZ1AnxibA9xcAV1MloDK2gzd3JifU5fendtD2JoYWU0dkwGJWRRM3YlV1RWYWZ8IHNiY2cDTwY8ciNjZHJRcQ9gcXI2dmYBaCJfdiM1dkI0czV+cmRbRBYndlBycglAZjdhBX9kYFZxLnB6diBmfn5iFF9mMyVMYiVmCHV2AnV0Yw9pd3FHMHdlN3EwcmUNfncjaENgImkFZXUbZWEkN2NkVRk2dnJCYXRBIkFmcBApbnYJdTVadnlpZihreH01YWNfYVVyECAtZXQVaiB1clRnEU4tclhZcjBSSyB0I1ZmZ2xxMFQReTdnV31EJnV2IzV2QjRzNX5yZFtEFiZ2BX91M0BgI3dSZ2dZDXEuVXF1NXZAZGIyX2c5Fm5lKRAqfXcDV2ZqG2IbdEgGWWU3eSZicXx3dlZoZ2AicnV3YiZ2diBVYXEnaTZmSwZ1ZFJSUHZgRylvAzBxIWR6bH0RKGBnaS14Z2IQIWNXWDh3WidCI1diZmdlSiFkdn9nNmlhA3YmBW5mb1M2ZGVhL2ZXfUQmdXYjNBFsF3UcZkRkVGV6NGF1emI3bXAgTFMednQIbjFnYXszcXVldFJybScjGXQjWC1RZXp1Ym4ESGxjdQF9YR1xMHllcG9CDUpxYFVydXdiImB2IBZzYjNlMVFlAnxibDZ1bHRpVmADHUQnYFdXfksgdkFULW1oBVMxdkwGI2RRMGU8ZU9jUEsJKHRYWUE3CHYrd1J8SVF7cgVlEGI2dHYBQzUFeTA3ZmAkcjFTY2BLRG8hWAR2dlRidi0SU3ZzUn9mNwJieiB2fn5kFG5jJSRyQCdMPXNoWnVjbwREblQQHXp2DU8odHZ8YXYnRXhvVBhzZxNadWI3BVZhV2E8aEsKY2VeKm1kZGkQb2U3ZzRdaVdtVyx5ZgtVandYYS1jVw00YVFeQj1IbnBlZlopYVxCdzRPRzxzFWNxU05EI3VMTwFlcgByMgZlLDIRcyNGVVNBcWVDajdhcXhmVEh6JnYOd2NhSnQjVRRqMVhbZXQ2eWQ5Bkx6J3EiH2JadkF6UxBlcmIBfHczRDtwYnAAYid7cHwlFWd8RylVZCRYQmM0ZVxxcXhRdXs2eWJSWCJtAw1ENXR2WHt2LFB3eS5Gc2V2L3JlVTVxB1d3N0duRmd2CTJzcgxxJFRYM3kaYHNjf0sqc0tfN3EBREMwBldZNBFeBXIlcmt3ZRhrNWIMZGc3THchTFN9eGFNdD50EX0mS2ZgcVJEdyYneXs0TCp5eGRbZmMLRGRzR11qZh15JmJxfH52I0p1aSVqU2ZMKXlhMBZzYyN1NGZMWRh1eCptYnQVMHByL3c0Wlhsfk5edWZAFHh2U24pdkc7NHRwNGECAXVjdEdJKGV2Qnc3eWkHcTBWC3N7cgV3S1clZHJ2eDFhdSI2d0UnYQgIa3pldXQyZmJzdzNQaSpxM3JhWWBvJ3BHeyYRenlhIV8PNzNuYiNmXX5CZ3FtbCJEcmdLPHtrEk8GZ3FNeHYzZHpvIksFYks1UmI3N0NnJ2o+dFcHYXRoKXN1BVcja2tcRjRdcmd9ZTdlZE8tSGhidSZhcVQnYV4NQjZxbldidXxUdVhzQTd5SwRGFUZhYntyBXdLVyVkcnZ4MWF1IjZ3Qi5xNURDanJIFicRXHpmEnVgNmErfGdSc3M+A0wXIBEFemMhYmMlJ2FnNUclfWV0CmZhG0QbYmYddncgVzBpWG9qaB5zen9UV2BsEA96b1FQRmMjdiZ0cXtKZmwlY3AFbiJwci9GN11HV25yJ1NiaRxoZmJpB2RxWCR0YRZ2N2FUUGViSQZmU3RBIH0LM3QzVnB0XlgxdkxpB2FcDUE3W2EuN3ZaF3QlSHZlW2V6NGFXZGcSU343ZltheHR8YyVaekIiEWphYyJ+YyYKcnglETZ2Qmd1Ym8URGRicgZZZjd5JmJxfGl4DWBxYghxYGF1F3tyCQ5lcQ5iNHZ1AnxibA9xcAV1Mn1bCnEBZBlXfHVeZWdpLWlmBUMuZUcVNHVbFkEyYnZ1ZxFsVHUFTUQ3eWkjdVJ/QnBRSDF2ZWIAdAFuQTFbYSY0TUI/dBN2RHdlGHopTGZydiBAfiBII3xnUlVwMHQRfydMemdwBAJnNCN2cCNiLVFhWgNxfzZmemIRI3JyVGY1dxMNa3gzXnJgImlmVnImVngJIEV0J1gmZ0sKdWN8OUZ1BGlSaQMdQjQBdnl8aF51ZkAUdnZTbil2R1gEcnAeRjdhbnNVEEoqc2JncjBQcQplUn9CcHtIMXZlYgB0AW5BMVthJjRNQiF0JUhDZFtEbTNxYXZkElN8M0hWcnZkTWUxZGpyJktmG2UEBmo0Bm5lIBJcZmVzWHF/Um15c0wNaHIzZjR1ZWBoQgp8em0hcXRlZi1ZdQYoa3QnFTB3V3t8Ygk5ZnUEciJ7WyRDI0ZXV3x1IFN1bVxpagVhLWNXDTRhUV9uMVhuandiVjRxYgBxMU8GAHcFY2RyVWEuZmJcMmRydmIwYRQtN2dCPHM1WHJgA0NYNWFxemI3bXAjdiAec01rZjBkYXszcWl7dTYHYzAGTBklZgh+dwJQY3hSdWVyRzB1YVVmMXRHf2BlVHh1bw9TYmERKVRyBhZzYjNlMVFlRXZiCDJ1bHQRMnpUUWMqRmp0eEwCQHd9XGJoZmYFdklVBENeBXYlWBlmZRJaNHNiUUMzfXYrZiRzcHB8VC1zSnk3Z1tfcjJhdTE1EHgXdRx2emBEYXo0ZWJmcSNPfjdmIGF4dwgPMFl6fiZLYmFhIg5lORZIfjRHC3NGZGVnflMYd2NMFX17IkQpc2ZReGNXYGhsIXZ7cWUpb2EnDVZiM2UxUWUKYWZsD3p3c24ie10WcQdkTHt/EDB1Zk8caGJcZVdzZSMyc3AWczZlcXtyTkoxdQRnQjFtdgdhBXhqYQgQInd0SyZhV1NsJ1BMMSBMUgJ0EwVEc1lPajJhR2ZiHVtiNkggdXV0TWwwY3YXMWJlVXUlcm8jCk91JBEMYHdkanJjD0N3cUcGd2U3cTBzS1J3dw1nZWIMdnV3YjZgdiAWc2BWRyloZWRicFE6dWx3ZjdwWyRFJ2RuZ31lEmBBUz14ZgUVK3BMLClkUTN2JVd2U2cRdCFGBQRyM3lHPHInf0J0V3UyZ1h6AnRidUYiW08tNREPN0YcanVlVGZ/JmJ5VGIkAHwzSFZyd0JBcDEDZhchZkR+YjJlczM0cVczSFBhaFp1ZGwyWHhgdxVtcA1PKGdib3RhN0V4YDF1e2ERCFZ4DTNjZzN2NHZ1Y3ZkbCVwe2dmIntbLEMjRldXexAwa3Z+DxZzXGYFcksWI2R0AkQ2YVBmZHddO2FTWmchVH4HYQVkZWF/QwBUEXk3Z1d1RCZ1diMzZnA8cTZITnBYQ1g2YgxkZzdMdiQRV3NxYUp3I1UUazBxU3lxFGFmNgZEbCkRKmZxZ1dwbydYYGJmHX1yIFAjY1hFaGgec3p/VHF0bEsldW9RM3ZjDWUzZxFgd3dBBHliUlgibnYzRTddTFh9SzBzeG1cYndTTCttYQU5cWMkdjJ1cVdyTE4hdHJzbgNAdTJ0BWRvYW5LKmNyTzdnV3VEJnV2IzNmcDxxNkhOY2JydiFMAXtBCWp5JmIjUGNeVnEucHp/IXZYenAEBmo2FhljNEcLZ2FaA3F/NmZ5YHYrbXwJcgNyZV5uZR5dZHs1FWd8RyliZDRQemcuGCtnZWN2cUEMdXpjcSNqdglyJ2BXV31LIH9mQBR2dlNuKXZHWDB3cB51MmFURmdmfClzYWR3IlRmLWQOd250VVM2ZkthL2VyQ2QndVMuMnZGBXQ2cnZQckxzJxFcYGYSdWQzSBVgZnBjbj4DYn41cQB3bQthYjAGGXI0SBNzeANLZWEnWGdjdhF9cAl1MGlYZ3RhN0V4biEYc2ITWnpkNC9CZBFqPnFXB2F0aClCd2BxK25YCXgzYGlxaHcsUHYJLWt3XBkrY3FQN3NgKHE2YnJGYhAJO3ZyDHoDQHEHczNkZWBSdiN1TGEBZXIAcjdheSkydnwFcjZUTmpUUHwhWHlUZlYJdSRmLGd2d3hjLnB6diBmfn5iFF9mMyVMZidMPmR2AlBjeFJte3diDntwI0Q6dWVsdXYgeFFrD1dgYks1fGZSWWJwDlAwd3JwfXEJUnp1Xksmb2YzYQB3bmN6SzRgcgkpFnNcZgVyZRYjZHQCdTBHalBhTHwhdVkMaDF5QzFyMHxzU052I3VMaQFlcgByN2F5KTJ2fAVyNlROY3JMcyFMZmZyCGFmN2EFYGZZaG0jXkxoJhEFc2MiZXMAM3Z7InY2dnF3cQ99JmVVd2IWaWA3UAdyS2R1dlZecWtXGGZsSw9UYTcrZFceeiZ0cnBjdWgUdXdgeSZpAzNnJ2NPf21yJ2tmCS1lZlhDKGN0UDJzcBZzNmVxe2VlVjFyZkJ3MF95P3IjBW1mbFcic0wNM3FmAWExZXYjNEwHNXMmdk5qRFh3IBBhdmQSAGI2YSt8Z11dYwQCRGkmTHpxcVJEciYneXs0SzZgQmQKam8iUGFzR11vZTd5JmJxfFt1IFF4eRNpW2EQLWNlUSdjYydqNHZ2WXJmV1pBdQV5NH1bCkYjY3ltbFcRZXR9IXNqBRQoZWECNWdeAhEgSnFjd2JWB3FhUVIwX0M0cyBnZHJeaj52TGoqeGIAcgAGdSw3EQcEclRTY2F2RFMtSHlUdA1McSZMV2F0T010NHR2bSZIZVVmMXl2NFFPdSRMXXVzAEtnahR6cmcQI3pwVFgDchBReGMReBZgVHp1fEcpVmNRM2pXV0snYWF4UWZvKWR1QlgibVhcdzFfGXR4TAJAd1QlcmViVy9iECAtRU4CWjdianVhdUkkZHZ/ayRSBwdhBXhqYQgQInNMDDd6dlB2MmJXMTdibzxhA2pxanIVfzYSAGdmEnVgNmErfGdSXWk+Axl+MU1XZ3FSRHMmJ3l7NEwqeXhkW2Z6J1dgc0dda2ASRwRjEHhyeA1GcXssGWNxYgx8cwkgQ3ANbShnZUF2dXFbZGZ3UDJwWyRFJ2RuZ31lEmBicF10d1NMO3NMKAVhWjxyMEcRalURDTR0BQV3IlR6J2QOd250VXUpZlcBMkYBDXc1cWUsM2JvNmENdkRkYnJvJ0thdmc3THchTFN9eGFNdD50EX0mS2V3d1J2dyYneXs0TCp5eGRbZmMLYnltdiN+dVVTMGlYf3RhN0V4bw9HemN1NVllJFlzcg5mMndycH1xCTF0d15lAX1bFWczZ3ZWbVcsY3V9E2VhY1g2dkwGImRRM3YlV2pqZ2ZSB0ZDfHciVGI/ZScAZGd/bS1jcgkSZUh1aiZfRDUlYmw0cjVcemFZT2wyYUdnYidbYjZIIHR4ZFFiNWVTbjVxAGN0UnJtJyBqcCVmImpCY2ZjeFJTe3diDntyMxEEc2ZeAHUKZGdsMRh8VnYtYmQ0M3ZkCm4mdHJoY3VoFHV1XnUsbWUJVDQBdlN4TDBrcWkuRnNcETVzZSM3cmAKeTNkTFRhdU4udAVkdyJTdVV2MHh2YQhUI3ZlYjFyZgFzNGB5MzB2RjR0E1hOalRyYDJhR2ZnElN+N2Y4d3Z0b3oEAnp6IHZ+ZGQnAm45Fkd1Pkctf2FaC2NhG2ZkYncVdXcjdgN0cX9gYh5zQns1WHVsSzVSZSlYQ24zEC9hV3hRdkEieWJSWCJgdglGNV1yWH1LX2N1eS5Gd1lhMWZyOzhxTgV2JVdUZmRiSQZldgFlIX11BHEwWmlhbG0qVFdQPnRmQGgiUG43JGJZIGQhVHZlVFN6NGFxemI3bXAmERZ+dWRVdj5lVHUnTEB+ZjZ6QSAneXkwYhNzeANLZWEmZVVzTT9tcSBYA3NHf3ZlVgNBYDF1BWVlJWBhJFhEcA5QPHdycH1xCVJ6dV51Ump2CXI1d21XbnI3U2JpHGhmYlchZHEzOHJjBUIjW3JFZxFWNHRMfHkkXwY8ciNWaGZvbTNUV1widQBuQzdgeTA1Zgc0cjZUbHdlGG83YXF4ZlRqYyRMFnZ1ZH9zBANMaCYReXd3U3lKMBl2YyURVHNoWnVubwREfmBMHX51V0QBcBBsa3YgY3h5HGJ5dUcUVmM0WHVuM3kvZUx7GGVSG0Z1XnUyaQBdZCdjT2BsSC9TYmkcaGZiVyFkcTM4cmMCTTFHUFBhZgk0dQYNZyRUWCJmUghycXtxKmZXej5yXEB3Nlp5MDVmBzRyNlRsUHV5ejRiQ2FkJ1tiNkggf3ZCe2owXhF+IXdYYGQyX2U0GXJiKVc1c2NwB3Z6JhBlcmIBdnAJWANwEF5xcVULZ24xS3NiESl7bxk0c3IOcjB3cnB9cQlSenVeSyZvZjNhAHduY3pLNGByCSkWdFxmBXJlFiNkdAJ3NldicGF1QSRnU3RBIH0LM3UFcHBnf0sqVFdcPXQBWHciUG0nMHZeIXIxW0FjYnJ2IUwBe3ggdnU3YQpkc11/Zi5wemsnTHJ9ZjcCbTkWVHwjYi1RYnN+b3o2GHdnEQEXdQ5INXBlZ3hjHndCezVYdWZLWlljJA1EbjByJnRyaGF0QSJBZnNLI2pELGknZmpseGUSdnZ+LWJ3XBkrYHEvJkYHCkM2WGljdEhvNGZMAWUhfXUqcTBoC2FvSyVgdWEvYV4AQwBfVDEgSwczdh5Aa2VUanAlSHlUYgJ9fDNLWnxnX3hjJVkYeyVMRHlkC20PMzNqdCNmMXNjd1dzbSJ5eXNMAWhyMGYRcBF8cXYgfGJvIRRzYxBWUXIJDnNTVnkidnFKd2EJWnN8BhgBbWUGcSFncnl/SzNrZggta2hxT1VgcS8mRgcWajJxGVZnS00kZ1lGdwRfQyF2I2B0dFFQI2pLYhBkcnZxMHF5KDNybzZhDXZEZGJybydLYXZnN0x3IUxTfXhjbw8nYHlZMXJbZXQ2eWQ5Bkx6J3EiH2FwdkF6UxBlcmIBfHczRDtwYnAAYQF7cHsTFWd8RylVZCRYQmM0ZVxxV3hRdU5XZ2dSaS1vdlx6NFlmWG9HL31iT1F2dnZlJGRhUAByZzRNIltxe3ZIYzZkdn94NnlLBnI2BWhgVUsqc0wMJmZYQ2QndVMgMmZCA3IwQHZkW2ZwJ3ZhdmQdTFgkETBzdGRRdSNaR3slZglkYwRlDzMwUHwnZjJjZXNYcn1TEGVyYgF8dzNEO3BoDWt4M15yYCJpZnFiDHxzCSBDcA1tKGdlQXZwVTF6ZndQM3pUUWMqRmpRe0seZHR5LkZkcWUyZXVVNXJwJHY1YhlGdnJJBmVMAWUhfXUxcjMBYWJuTDNzTAwsZFd9RiJbECY1ZmArRlVpQXFlQ3Y2SAR2dTNAficQFh5kcGBBJ2N1dzFYQ3diMmVtNxkZGTNyLVFicANxfzZmcWB2CXp7IkMkY1hFWGgec3p/VHF0bEsldW9RL2ZkV3EpZ04KYGRsD3N1BGk9fVsKZSpjYWNodTRgd20hQ2oFQyJlRy8kdHMjQiNccVF2YmskcnJjeTRqQwp0M2B2Zn9LJXNMDDd5AFBhNXF5LiBIUT5yJXJ1Z1tYFiZmdnp1M2J9KnZbc3FwYEEnWk9pMFhmcWIiBmI1G0xlJHZRdXhkBg9vIlB7c0dda2ASRwRjEGxoeA0DUW4xS3xjETJWeAk4YXEOYjR2dUV2YggxUHdeSy9vZTRxIWN5f21yJ2tmCBNtZmJPMVFXWARycCdCI1tyWmVmUjJzYnh3IX11BHEwXWRyXnovd2VfN3RmemwwYXE2NXdCPHM1WHJgA0NYNWFxemI3bXAmERZ+Z1kNcS5VcXU1dkB+ZBRfbjAWVBklZgh+dwJQY3hSdWVyRzB1YVR2AXB1Y3hjEXhNbDFlY2MQLlZzICtEYVZxI1Fme3JkCTF6d0JqAHpyUWMqRmpgfWU0YEFUNW1nBUc0dkwGJ2RRM3YlV1RWYWZ8IHNiY2ckVFgzeQUFZGBVTCN2ZWIAdAFuQTFbYSY0TUIxdjZqbWpySBYmdgV/dTNAYCNyI1BkYFZxLnB6diBmfn5iFF9mMyVMeCURNnZlc1hjXAt6YGRmFXZhHXEwcmUNfncjaENgImkFbHU5UmZRN2VwDlAwd3JwfXEJUnp1Xksmb2YzYQB3bmN6SzRgcgkpFnNmZgVzdiwlZFEzdiVXVFZhZnwgc2JjZwNAcQdzM2RlYFJ1U3dLYS9lYWFEJnV2IzV2QjRzNX5yZFtEFiZ2BX91M0BgI3dSZWdZDW4nRRB3MVhDd2QiAmU5FmJ8J3UuH3FkCmphMnpnZxIKbWESaQdkYnN0YTdFeG4hGHNjEDllYTcrVmRWVy9lEGdnZVdbZGZ3UDR5clFjKkZqYH1lNFZ1CA9hY1lXNGNhFTdyYwJrAgFhY3RHUShldkJ3MU9lN3UVYHZ0XlgxdkxpB2FbdnM3WxAsNXdCMXMlQHRkWENYIWZ2eHIJT343ZSBzdlJ7cD5kEVkmSGVVZjF5djRRT3UgTAh4d1lXD28yUHptdSB7axIUJmJYd3ZlV3x4YghtZ2IQNVRyCQ5icQ5iNHZ2Y3xwUhtGdwVLNH1bCmUjRhR/bVcsfHZ+AGhxXGUNZnEnAHYHNGw2dXFXckt8JXYGDHk3aWUhYQ5FbXBeZi93ZV83d2Z6ZQUGcSwzZnM+Zw9UEHp3Q3o3SHpvdiANHCNmFnl1d3hjJVVDYTBxVFBoJgdjOzBIcCR2EHp4dGJjeBtHd1ESIHtrVW0wc2VCdngKVlFrCHF4Zks2VngNM2NnM3Y0dnV7fGJvD1B1c2knbmUrZzdaFVF6S1NmZkAUaFQFdSd2S1U1cVoWRDNkTH5idQAkZ19nZzNpagdhBXxvZ3wYU2VxbixGAQVkNXFhLDVLVT5nDgRBV2JYbCVMZmZmHW1wImIgCGZwY2QxdFR0JkhlVXEafXYzM2pmJXItfWV0cWlvBEhyd3cKamESaS5iWHd2ZVZ8RG4PU3R1E1t8cgkOYnInFTB3V3twY2xaRHVNZVJ5RCxpIHAUf21XLGp4bVxvaGVpVXFlIC1lZy94IXVPY2IReC9zBWBmAwlqM2cOXXBwe1AjY1dAAnMBV2MFQBkjJkdzBGUhW0FnchFpIHZmGnVVTGMmWCNQY2NwbydwR3slZglkYwRlDzYWbmMiZl11ZXNYY1wLemBkZhV2YR1xMHNLUnd3DWRRaw9XYGJLNXxyCQ5idwEVMHdXe3BjbFpEdQYYPWB2CXc0XWp+aHIJcWdAJmp3WGEtY1cNNEYGIHclXFd2dUhjNmR2f3E3aQoydzd/QmN8cTJgdV83cnZQRjJiYVkkcm82ZQ9DaXoDRHwhEQV3dCJhYDdhBWJmWWhtI15ifiARam5wD35jJSdxeTBiE3N2XmltbiFQG3RiBlllHXkmYnF8fnYjSnVpLBlkcWIMfHMJIENwDXEjZxB3anBROnVsd2oueXIScTQBdmN4TApAdlQxd2RyVypRWCcFc2AgQzFYdWN0R0koZXZCdzd5aQdxMFYLZ39tJ2Nyfgd2cnVqJU9ENSVibDRyNVx6YVlQdyEQYnx3CQhwPWIgW3RnXXU+A0t7MFhmcWIiBmI1G0xlJHZRdXhkBg9vImptc0ddb2ASRwRjEGRxeDN0bWIIaXhsZTFvYzlYRG4zFSZ0cmRjdWgUdXVzaSlga1xFNVoRZH9XL31hQCZsc3YZK2NhBTl2cRZ2N2FUUGViSQZmU3RBIH0LM3QjVm1mbGlTZnFMMXJidWoiWRgzNRFdB0QlX0F6A0R3IhBfdmQSU3wzSFZydmRveTFkTG4gTVh5YyJPajAKcVczRyV/YVoLY28iUHtzR112ZSRHBmdxTXh4I15CbSEQZGwTWmJkNFB6ZydqPnFycGN1aBR1dwUYJG5iLGknaXJkeGUSemZPHGhmYlchZXRQJXFgEkQwR1NjdEdBKGV2QncxaUsxcjYFdmZvdShnEGEvZWF1RCZ1diM1dkI0czV+cmRbQ3o0YnpPcjN6fDdiVnJ2ZE1lMWRqciZLZhthC2V0MAZMeCkQKn13A1dmahthd3FHKHdlN3EwcmUNfncjaENgImkFbBBaVGEwKGtwC20zYmZjfGR4KkFmcBApbnYJdTVadnlpZV9hdQkpYWR2ZgVyZRYjZHQCdTBHalBhTHwhdVkMaDF5QzFyMHxzU05EI3VMaQFlcgByN2F5KTJ2fAVyNlROY3JMcyFMZmZyCGFgN2EFYGZZaG0jXkxoJhEFc2MiZXMAM3Z7InY2dnF3cQ96CGVVd2IWaWA3UAdyS2R1dlZecWtXGGZsSw9UYTcrZFceciZ0cnBjdWgUdXcFGCRvZj9CNF1qWHxlHlZ1bTF4YwZYMnZMBiNkUTN2JVdUVmFmfCBzYmNnA0BxB3MzZGVgUnVTdEthL2RheWYnUEwxIExCMnIMakRgA0NYNkgMZGc3TGAnERp0dkJVDzMDWGgnZnl3dxthczAWbXs0Sy5yeHRXcG8iUFVgcgZZdjBQJXBhTXhxVl5zbTJxBWxLD2FkNzBzcg56MHdycH1xCC11e2NtMG5mM3cnY098bEdSd2dpLXJmBlcpZHFYOHZ0BWQidhRRdmJrJHdic2QkVFgzeQVwY2YJZS5nR3k3ZHJ2azJiFFk1ZnAydiFTY3pfQ2o3YXF4ZlV6cSB3U392QntmI1UUeyhYWE1xUwdjNRZEbikQLnp2ZEd1flJLYXRiFml0J3EwfHF/YHMBeHVuMVd6Znhae2UkJ2VjN2o+YRF7ZmJ4FHV2cBgka2tcdTNkdlZ8ZjRkdwg1bWZYcitwSyNKclorQiB1cmNnEU4HRgRZdjMIdit2IHx1Z2tQI2NHTDF3ZwVrMmIUWTUQZCRzNUB3Y3ZDWCxyekR4IAlmJBAjcmZwY0UjX0t1NXZifWQER2YnJ1d1LBAyZHJeS25+Uxh3YxFUaHcJECF+SHN4Yx5VQns1WHVhdQtvZFE0YlceaiZ0cnRpdEEiQWZwbShgAxF4I18YfmhyCXZnQCZqd1hhLWNXDTRlYQluJVxXdnVYYzZkdn94NnlLBnI0cAtza3IFdWVXJWRydnEwcXkoM3FgF2YPU2NwWFNoN0h6cXgzYn8kElN2c1JNbiNVFGoycltldDZ5ZDkGTHond11+dgJXaW8EQ3dxSAFSdiBUKnJLBHhoN3h3bTEYfmITWntjJA11YzBqJnRydGt0QSJBZnBtKGADEXgAd25jeks0YHIJKmhxU3YvcmVVNXEHV3c3R25GZWZdJGdTcGMhVH4HYQVkZWF/QwBzTA0hdVtQdyd1Uykzdl4zdzBfandlGGo3YXF4ZlQJdSZMLGt6BGBjJVV5dzFYQ3diMmVtNxkZGTBYLVFhcANxfzZmcWB2CXp7IkMqY1hFaGgec3p/VHF0bEsldW8ZNHNyDmoqcldKd2JsNUF2BEtSelQsaSNgFH9tVyxjdX0TZWFjVyRhcicndAcOTTFHUFBhZgk0dUx8byBTAy1kJ3xmZ29PLmV0TDFyZmZzNWF1OSBHAiVkCGV1d2JmfydMdm9BCWp1IEwSYXhwYEEjXERuIWV+ZGQmem0nIGpwJWYiakJndWJvFERkYncVdnEgYTBpWG90YTdFeGAxdXthEQ9ZZgonRWMjGCtRZQJ6ZE4qbWFCFTBwci91M2QZYGllHlZ3fQ9yd1NMN3JlFiNkdAJ2NmFidVURaC10YllhJFRYJ2UnCHJxe3EtYXFUPnZ3BUU3BhAmIEcCPnoMVHhqWFAJJ3J5eGZUanEtSCNQY3BWcS5wenYlSwl+ZCFlbgAwUHwldghlZXNYd3o2EGVyYgF2dyN5MGlXBG1hNwZmfjVpfGMQVmVjNzdEV1ZXL2dLWWVxQQxhYlIVMHByL0Y6dHJWaHIJZXltD2dlBGIrc2UjAnQHIEMCSHJmZ0xOL3RmfG8jfQMtZCd8bWEIaSJUWHo+cQFYYSJQbjIkSFkgZCFUdmpyZnMhZlxzch1LUjdnJGB1ZFZjLnB6diBmfn5iFF9mMyVMciN1KmV4ZAYPagQZfmBmJ2t1DU8oZFcAamg3eHluD3FgYmUPU2YPWERhVnEjdnJCd2lVNWZxXhgvfVQScTpaGVF6SzxWdX4tFmYFdSdiVwUnYVFeaiBceVdyTGwvcnJZczZpaSNGGnhuZm9pImdIXBJlYnVqJnVENSVibD90E3ZyZGJYfyZnAWF3M3p2JBAgZXoEYGMlVXF3MVhDd2QiAmU5FmJ8J3UuH3FkCmphMnpnZxIKbGESaSZiWHd2ZVYDQWAxS3FjEDV8b1AvQ24zcSNidn8YdmgqbWJSFTBwci9GOnRyZHt1CmByC1x3ZnJPIWVyIyJGQSdCI1x5UXZiayR0YgxxNmllAHIwfAtgCE82YGF+J3UCBGYiUG4uJHF/BGUhW0Fqcm5+JnZmYGYSdWI2YSt8Z11jYj5eYmggTVhwYzICbDRRcVcjZS5mdkoLY2oUantgZhV2dyBqNWNYWm5xV2RxfjVpZWMQB2ZlKVhDbjMQL2FXeFF2QSJ5YlJYImkDL1Qzd2JWe0s3ZWRAInV2U24pdkg7BEYHCnEwYRl1ckdzMmd2AWUhfXUqcTBrZHJRcQ1jcVwGdgF6YjF1VDEgSwczdh5AdWRUbmwyYUd7YhJLfDNIVnJxZG94BANMaCYReXd3U3lTJjVxdTViLmp1AmEPahRQfG1lIHtrElcqYlh0X3QnRXhZCHF4bGUxZWMKAnNyClQmVGhgd3cIEHV2BVcsYAIBVDN3cmx/EDNlZAk1eGRieil2RyMEcnMeTTZYcmphdUoycWIAcTZpAjRhDkVkVwhhJ3NLXzdxXAV4NGB5ADB1ez5nDHZrYFRhdDJmemV1MHocLREsaXpCTXE0dBFoIHVhd3cZWGMHIBljI2YyY2VwC2NrU2YNcmIBfHczRDtwYX9gZVRgcWBUZWRsTDJWcyArdG4jGC1lSHcYdXgqbWJ0FTBwci9yNQEZZntIIEBiTy5Gc1wRNXNlIzJzcBZzNmZERnZYSQZlXAFlIX11MHMjBWtnaENTdGVhL2VYQ2QndVMgMmZCA3IyYk5wWENYNmIMZGc3THchTFN9eGNvDyRaeVkxcltldDZ5ZDkGTHond113cXRLbn5SS2Z0SBZpYDdQM3V1DXN2Lgt5YCJxf2x1MlZ4BisQYzN5J2FLRWVxThR1dmBHKW8DM1QzdFhkexAwdWZAFHV0XBE1c2UjMnNwFnM2ZExwZ2Z8InJhf2gkVFgjZA53bnRVdSlmVwEyRgBuQyJQbjInSFkgZCFUQ2RUTHskWHlUdVRQfiN2AXxnUntmPnR2YjRhaXd3UmZvIwpPdSdmMn11AkMPelNlVXdIFmlgN1A6cGVCfXMuCmd/HFBodXFXfnMgK3VjM1cnZE4LZXFBDG9nd2IsfVg3eDoBZnRpYjNlZEAqbHN2GStlYQUFcWMeTSJbcXt2SGM2ZHZ/cTdpCjJ3NgVjY2x1NWZXVBJ1AQFBMXFXMzRYbzZmMUNpegNEfCERBXd0ImJ2JBEwc3RkUXUjVRRrMHFTeXEUYWY2BkRsKRFVdnJeR3BhNmVVc04jfnJUTCVydmd4aDd4cmAhV3hnE1p8YjRUdWFWEFxnS3dpcUEMZWd3Yix9WDd4OgFmdGlmLGR3CDVrZmNXKmRxFjVnUQV4IXVPY2FLVi90Ywx5NmkGAHYnf0JzXnovd2VfN3R2UHY1cHkxMnZaBXYhU2NwZXV2NkgEdnczen0hEDgedmRNZTBgeVk1d2JhYSFhajc0cXs0TFVyc1p2QXo2EGVyYgF2cSBiA3JmYGlCDUpDbiFLY3FiDHh2IFVhcSdpK2hLB3d3QSJ5YlJYImBmCUM1WhF4fU5fa3h9VG1kdmYFcUwoB2V0DUIwYUxlYXJJBmFZe2E0alcAcVJ/bnRVUyxgYX4SdVx6RDFxeS4gRwIkZAhldXdiSGkhTGYacTN6dyF1J3JhWXhvJ3BHeyBMWHFjIlNqNBlxdT5ILWZoAGFiaCZleXNMDWhyM2Y0dWVgaEINfGFrCHF6bBNae2MkDXVjMGk1dnJCZ3RBIkFmcBApbnYJdTVadnlpZVdQdW0yaHFcZQtlcTMwdmAKbiVbT2Nndloic2JvRDdqdQp0FVJoYAhtNXNMDCJlckNkJ3VTLjURdAVyA0hEY2dQbSdMXHB1IExnKnEvcmFZaG8ncEd7IExYcWMiU2o0GXIZIBEcenZeaXNqCVdnc0ddaWASRwRjEAV3djNedG0hdWVWdi1iZDQzdmQKbVxyYXhRdWhXZ2dSaS9gAzdCNGRMVnx4X3p3bQ9iaGFlNFERODVnUTN4IXVPY2d2WiJzYm9EN2p1CnUVAWlnf20zZ1pLImFXU2QnUEwxIExaB3IlSEVlVGJqM3V+eHgjCXUjZSQeZF5gQSdwT2kwWGZkYhRTdDQZaXU+RyV/YVoLY2oUantgZhV2fAlUAHJLRnFlHkJ0byFXZmJXFFZmCidFYyMYK2hMXXZxQRNxdgVXPW5iEnEzZExQehE0QHdtD2llYUQrcEwwI2RRM3YlWHZjVRBKNnJiY3EkVFgiZA53bnRSaSxUV1A+dGZAaCJQbjckYlkgZCFUYmdbaXo0YnpcdiNIfyB2LGJ4cGBtI1kReiJnWHliIlN1JydXeDBHLX9hWgtjaCJqbFQRDWhyMxAwaVd8TGgIe3h+NWlWYREHWWYKDXhuIHImdHJga3RBIWxnUmkSfVsVaidkZmN9EF92QVQpcmdhQyJ2TAkndV0kQyB1cmNnEU4HRgVvZzdpaSB2I3BwZ38YL2AQYS9hXgV2MV9UMSBMbAdyJkhOYVRyYTJhQGByVUB1NkggcnZCe3oEAhF6ImdYZGUxYWo2MEhiNEcUB2V6X2ptMURyZ0gGdWFVeTB+YU14dQ1aQW0PdnV3YSkPYTQ7cmczVzx2cUp3YVILenBgdjNaSyBxIWNpbWxXEWV2UwNrZQV6NlERIDVnUQV4IXVPY2IReC9zBWBmAwlyM2cOf3Bwe1AjY1dAAnMBV2MFQBEjJkdvBGUhW0FnchFpIHZlZ0ECT3A9YSN+Y3BeYzMDWGgnZnlmcA9UYyUncXkwYhNzdWRHcGwEehtgSwFocCdPKGdib3RhN0V4bw9HemN1NVljNDdlbiMYLHZyQndqbDVxdgR1LGpyLEUnZG5nfWUSYEFUKWplYkMiYksgLWVnK3ghdU9jYhF4L3MFY1IwTwoAciNgdGBBcgV3S1clZHJ2cTBxeSgzd0IkdFRTY3NfbXY2SAR2dTNAficQEXJhUnNiPndEfjBYZnFiIgZiNRtLZDRHC2Zoc35tfhREcmJmN2J8Ak8waVh/dGE3RXhgMXV7YREPWXYWKGt0NG4qcldKd2JsNUF2BEtSenIsaSFGFH9tVyxjdX0TZWFjWDJ2TAYiZFEzdiVXampnZlIHRkNsdyJUdj9lJwBkZ39tLWNyCRJxAFBhNXF5LgcQUjxzNXZEY2F5ejRhZXpiN21wJEwGfHdnCA8wdGZ/JUt6eWY2ekEjJEdnNWIudXYDCmJoJ1h6YHUjcXAJVzBpV3xUdiNodWwhV2NxYRRWYSQ3Q2AwS1xidXdjYmxaQntgECNrcixpI2AUf21XLGN1fRNlYWNXO2ZxGTd0Bw5NMGEZUXJHczRkU3R5JF9lI3QVRgthfxgqYXJ5N2dXZWQnUEwxIExeN3IMdk5qRFh3IBBhdmQSAGI2YSt8Z1JRaj5kEW00ZkBkYjJmYyUkckwjZiJldwNyY382ZnpjdVV7axJHBmdxTXh4I3RubSEQZGwTWmJkNFB6ZydqPnFycGN1aBR1dwVLLn1bCmMqY2FjaHVXVncID2lkYhRVY2EVAnNjI0IjXGFxd0dRKmFYBEI3eWozZwl8WWN/QzVhcVs3ZHJ2RTcGECYHEGwzdAN2eGpYQ1g1SAxkZzdMfSZ2OHd6TXtqMwMZbDVxAGF0UnJtJyBUZidmCHd3A2lzflJLd3RyDQtxIGUwYnF8aXgNYENgVEt0ZWhaVWU3L2VhVhBcYmVFemJsNWVyZGoAeVRRYypGamB9ZTRWdQgPYWNZVypjVzs0YVFeQj5xbmdidQkqdnZ8eSRfBjxyI1ZoZm9tM1RXTDNyW3J3NXVUOydxZwRlIVtBalRQfCARUH91IEwcI3ZXe3h0f3M3AFNqNXEAZXRScm0nIFRmJ2YId3cDaXNjC2J5bXYjfnVVVBFnV39gYTcGZn41aXxsdTFlYQoNdmQIGDVnEFl1Yn8pZntnbiJ7WyRDI0ZXV31LX2N4fT1taGFlVWJXVDhycCRsMUpLdXJHczZkU3R5JF8GPHIjVmhmb20zVFhcB3Nmbnc2XE9ZJ3JvNmUhQ2l6A0R3J3Zif3VUenUjZ1NldnQIZTBnemw0YXV3d1JybyMKT3UlET53cWRpdX5SS2VyRzB1YVVQMXIQZHd4Lgt3bTEYfmJXKnRhCidDZFZ2NHZ2e3JkCTF6dwVLAG5iLGk0ZGZjfGUza2YJLW1oBVMxUVdUOHRgHm4lXFd3dmJjNmR2f2g0UksgdSNgZWd7cgV3dVclZHJ2aDcFeTEydloFdiFTY3BldXY2SAR2dCNQazdhBXJFUm9kMQJueiF2fXd0Nnl6NxlmGSVmMndyWnZBfyVlZ3JHMHVhVWYxdE4NaXgNYHF/HFB1UkdaRnIGFnNiM2UxUWZ7emJSC2Nmd1A0elRRYzZdEXBtVyxhcggxYWMEQyZjRzs4dFovQiNYEGNiTFoid2MMczAIdit2IHx1Z2tQI2BhCSBxZnZGMWJTMCBHAxNhDENBUFhLeiZLenN1VEBgKnZbc3Zdf2I+cHlZIhBmYmImB2MzM2Z8I2YqeWVzX2duIhlgYHIOe3sjTCd+SwV3djd7cGwyaWRiEVJxcyArRGAzSyp2cl1ScQklc3VeSzRvZlxDN1pXV252FWV2CCFnZQRhMWZxIDVnXVJCMUhmUGVmSi5hU0VhMFBpNng3AGRhf20kYXJ6EnFmeXIkXGojM3ZGM3EDXERkA0NYIWZ2eHIJT343ZltheHR8YyVaeksgZmJ2ZDZxEjkWbm40S1R9ZXQGYm8benZiZxVicSAYMGkRQXh3IwdkYCJpY2IRKlZ4DTNjZzN2NHZ2f3ZkbDV2cVJqAH1eN0IzdGZXfRAwY2ZPHGhjBEMmYWEVMmFRX0Y1YVBwYXVvKmFfe3Y3X2kKcyNgYWd7cgVlEGI9cmZAdTByESMmR3MgZAhldXdhemwiEGJzcg1LUjVyIAd4Z390I1pHey9mXH5iFGZjJgpyUzRNVH1ld3F4bCFEcG1iBll2MFAlcGYEdmVXVnVrVBBkZU5abWIwKGtiEWk0ZUtrZXBVD3hxZGoAcGEoaCpjYWNodiRWcW0pbndTTCttYRUicWACdjZhaWN3YlY0cWIAdDdtditlU1VycV56LXNIYj5yAURoBQdhIjdYbzZmCHl3cwNLeiZ2Znh1I0hmN2EFckZ0CHQzZHp1Jkx9d3Q2eXQzBm5wJ2ItUWFFdnl/Um15c0sdenYNTyhjE3hqdyMGeGoiEXtxZS1vYwo7emNXdTZlR3hRZ14pZnFeZTRuYixpIUYUf21XLHN1fSFpd1NMK1NlIyx4YwF2JVcZUWFMXSRnX0Z3MV9LIXMzUnl0XlcCc0diAnVcbnc2WnkgNRFeB3UPU2N3ZnpUKWhQWENWAV4sYiN8Z11dcTNkS3szdnZ2ZDF9ZiYKcmIjZQh9dkp2QX4aYnZkYgZ1YVVYNXl2ZAB1DQt6bghqdXdhKlVpDDsSVQt5CFN3aHdoeBR1cllpJ2kDM2czcGlxfmEsa3h+KXJ3U0wyc0woBWFaEnkwYW1jdEhWDnQFf2cxCH4DdBUBZnZrcQR2ZWIgc2ZudzJbRzMgRwMpYQNqeGpEUGoyYUACZlZiZSBLOHdzXmBtI1pDaTFXU2V1NXJxIwpxezRLUHNCSgtjagtucmB2IHtrEhAGZ3FNeHIzZG5sNWpTcXAge1QrJUdRSWQABRVHSxJfIGxARWIgDFItSQseY3ZKFSdlc3kcaGQFaTFlciMCcWMCcyVcWHhyTEovdHIMZyRUXxZhC1ZwYVVtM3NLXzdhR31kJnZMNSRhZyBhD1tBZmZEADdIenJ3CVxmN2EFckFCVWI+dEd7MFhmfGUUdWU5Fm55I2ItUXJZdXZhJhh3YnYVfXInTyhhSHN0YTdFaH4cYnt1cVd+cyArb3AIETR2dQZ8ZApacnJwZSRvZjNDMEZpcWhxKEtDCj1KVlp1CW1LIAVhXTxqNmFuZXJHczJkU3R5JFBXNncgZ2RyUXEXVnNuDnpoTEc5ZUsWA1hkVXk3dUFmW0d0MmZMf3IJV3A9ZQlyd2QIbjNeVG01cQFWcRRTYjkwbnMjdip8ZXNfQn4UdmdgdidZciJEJnBmfHV4DWN4eVVxZWYQNmJyDTdFYSMYJWhheFFmbylkdQQRLH1YHXQwAXZteGYNZWQJEGhjBHEuYWEnO2FRX24xWG5qa3JrJHRyDHQ3T0M/clJ/QmJBcSBmV1ACdVtxciRcaiM1dmAFdA9TY3dmelQpE3pdRFZQXixiI3xnXWtzMGRqciNYZVVxU31NAghyXixOIl1EcHVEfzZmemIRI35hEmorYxBea0INB0FsMUtxYxAtbWUkDUZhAWo+YRF7ZmJ4FHVyYHUsbmYrZydjUFxodyBWd30ta2R2Zil2SBY1RmMBdiVYdnRgdU4rc3Z8bzN6dSZyMEZDcXtxKmZYcjJ0ZlBENXVUOzZYbDNzNlROZEtifSB3AXF3CW5+IRAke3ZCVmMlXmp6IBBicnQ2eWY0BmZwKRAiZncDcWxjC2JhYhAwe2tUFTFydnhxaDd4dG8hV3tWdTFtYzQneGM3aj5hEXtmYngUdXVwZT1qe1xFN1pyUXtML2VkCTV4ZGJ5OnNlIyN0cDRhNmJyRmJ2YC10YnNhNmlLP3VSf0JiQXEnY3FQB3NmTHUiUG04IEt8M3QmckR3ZRhoN2FyUWc3THghEDhkeGdjDz50ZnAhYmVVZwh5ZzMgTHg0RwthaHN+bX4bYmxtdSN8dzdPKHR2fGF2J0V4bDEZdXdiNn5zCSNucSdpNGVLd2NjfFZyZndPA31fP3Q6AHZWaHIJdGJqJmxzcRQ6b3VVNXZaHmsyYURXZlhJBndMf3YwQH02cRpkC2BVQzVhcUs3Z1tfcjYHFCo3ZlICYQgJbWNhYn83SHpidiNuZSRYI1BjY1p0LlVyXDBYZnFhIk9iNDBuGSJ2UXV3A3FibTJYZ3NHXFphVVQndWZke3c3e3BgVGV7ZXU1cXMgK3luMHErZkx7eGJ/KnVsc1QibQNcRTp3aVdueBVlYgo2aHZ2ZiRtSTNSelgoDz5ZYWN3YlYCYVkFeSRQcTZ0I2BjY3tyBVcQYithXQxGIlwQKjV2cz5nCGFpemV2XTdIen93VEhgJBEsZXhkew8wXkd7M3VHd2ULbWowBnZ/NEcUd3UDCnRhJhh3ZGYdfHcOUzBpWHNhaB5waX41aXtiEAdtYlANVmMjdTVkSwZwcUETbmZzbTFvZTdyNUZpcXt1IGtyUzF5dnZlKmZxGSRxYApNNWJyc2cQATthU0VwJF9xPHQjBXR0Xlgjc1lyVnpeZhE5WRgNIEhRPnIDQHdgA0NYMmhic3VUUGUmSztyZnBjcDBeamwmS313d1J+diYneXs0SypodwJXZGw2ZVVgTDd1dQkQBGMReFt4I3hBbjJudXdmEFZhClhjZ1ZlNmVXeFFxCld1Z1JpLG5mP2cnY09XYVcva2YJLW1oBVMxdkwGNWheAmU8ZU9jZmZoJXdiY2cDQFcjcTMJc2B/QzNgcUgwd2J1ajRPUzA3EQckcRMAQXFhZmolEWZRZzdMYCQRW2F0Un8PNwNIfiZLdnJlCHpBNTRyYiMRCGV1ZEBjeBtEZ2R2J1xgN1Ajc0sNanYuC0FsVHVlbEsldXIJEWxwDWUqaEsCcmZsD3p3dGoAanUvaDRWV1d4ZV9rd1Qtd3dTSwZ2RwU3cgcnQiNbcWB2YVE2ZXV0ZSB+fjNkJ3xtZG8YL3NMDDdhR0QRJH8ZAztOfBxhDFd1d2JqeyZIeVRiJFN8M0hWcnZ0f28wAmJxNXEAZnc1Zm8jCk91JRAmZXcDS29qCGVVV1gBXWFXdQRjEXhvdyBgd201alNmTCl5YTdRQ3AKbS1lS2dlcFIPeXVeSy1tZTdEM2dtV252FWV2fTViZWFDLmNXGTB0dAVkAQByBGB1TitzcnNBNE9qPXQaUmVgUnE2YGF9N2RydhM3B1MuMHZGJGElYnJqVERpJUh5eGZVW3AqWFZyd1JNbjNaeVkiEGZiYiYHYzQgbnQjZTJjdgJyY3gZR3dWTBVrcQkQNndLcHx2J3Bmbg9LeWZHKmJyDDtGZA1tI3YQe3xibwh3dgVLL31UEnE7AUxte2EkenJtD29oZmYpdkk7BHZgAnY2ZXp1YnVRJGR2f1czaXEGYSB0ZWdvESFjclwgc2VyaCJfdiM7S2w3cjZqbWdUVHwgEQ19Zh1tcC52FXBzQkFwNHByeiB1fn50InVqNlFxezROVXp4dENubSIUdWBmN3ZxIxk1Y3UNbHYgeGhtIXF0cWEUVmcGK1RxJ2k1YWVZZWFSBHVscHkjYHUreDZWV1d/dTBrd1MpbWRxT1VhVy8ldFoeeDYAcXtkWFYrdAVNQjBTdithCXhOb1dhAWhJclZ6WHVGIlxPNDJ1dDFzIVNjZGJydCZ2ZlFnN0xkIREGaXZkTWUwZEgXJWYJdmQUbWYzJHFXLlgud3hnZmN4UnVtd2IWaWA3UCN0S15udQ1VeHlVcWVmEDZicg0Gc3IBETJ3cnB9cQgIdWx0EQFwWyRFJ2dPV25yI3dnQCV5YmEUXhUMQxVJWwMCXgEXBgUXClcTBwMOVUU="
    end

    if not database[pinned[3]] then
        database[pinned[3]] = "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"
    end


    local function save_database()
        db[_NAME] = database;
    end 

    local function xorstr(str)
        local key = xor_key
        local strlen, keylen = #str, #key

        local strbuf = ffi.new('char[?]', strlen+1)
        local keybuf = ffi.new('char[?]', keylen+1)

        ffi.copy(strbuf, str)
        ffi.copy(keybuf, key)

        for i=0, strlen-1 do
            strbuf[i] = bit.bxor(strbuf[i], keybuf[i % keylen])
        end

        return ffi.string(strbuf, strlen)
    end

    local function encrypt_preset(str)
        return base64.encode(
            xorstr(json.stringify(str))
        )
    end

    local function decrypt_preset(str)
        local success, preset = pcall(function()
            return json.parse(xorstr(base64.decode(str)))
        end)

        if success == false then
            log:error("Unable to decrypt preset")
            return
        end

        return preset;
    end

    local function update_information()
        local list = menu.info.presets.list;
        local selected = menu.info.presets.name:get();

        if selected == nil then
            log:error("Unable to find preset")
            return
        end

        local str = database[selected];

        if str == nil then
            log:error("Unable to find preset")
            return
        end

        local preset = decrypt_preset(str);

        if preset ~= nil then
            local format = common.get_date("%m/%d %H:%M", preset.time)
            menu.info.presets.information.creator:name(string.format("\v%s\r    |    \v%s\r", preset.author, format))
        end
    end

    local function update_list()
        local m = {};

        for _, name in ipairs(pinned) do
            m[#m + 1] = name
        end

        for name, _ in pairs(database) do
            local already_added = false
            for _, added_name in ipairs(m) do
                if added_name == name then
                    already_added = true
                    break
                end
            end
            if not already_added then
                m[#m + 1] = name
            end
        end



        menu.info.presets.list:update(m);

        local list = menu.info.presets.list
        local name = list:list()[list:get()];

        if name == nil then
            return
        end

        if name ~= sep then
            menu.info.presets.name:set(name)
            update_information();
        end

        local selected_pinned = false;

        for key, value in ipairs(pinned) do
            if value == name then
                selected_pinned = true;
                break;
            end
        end

        menu.info.presets.save:disabled(selected_pinned);
        menu.info.presets.export:disabled(selected_pinned);
        menu.info.presets.delete:disabled(selected_pinned);
        menu.info.presets.delete_confirm:disabled(selected_pinned);
        menu.info.presets.delete_cancel:disabled(selected_pinned);
    end

    local function update_preset(name, data)
        database[name] = data;

        save_database();
        update_list();
    end

    local function on_create()
        local name = menu.info.presets.name:get();

        if name == nil or name:gsub(" ", "") == "" then
            log:error("Unable to create preset with empty name")
            notify.new({"Unable to create preset with empty name"})
            return
        end

        if name == sep then
            return
        end

        if database[name] ~= nil then
            log:error("Preset already exists")
            notify.new({"Preset already exists"})
            return
        end

        local settings = {
            config = encrypt_preset(pui.save()),
            author = common.get_username(),
            time = common.get_unixtime()
        }

        notify.new({"Created preset with name - ", name})

        update_preset(name, encrypt_preset(settings)); 
    end

    local function on_load()
        local list = menu.info.presets.list;
        local name = menu.info.presets.name:get();

        if name == nil or name:gsub(" ", "") == "" then
            log:error("Unable to load preset with empty name")
            notify.new({"Wrong input name."})
            return
        end

        if name == sep then
            return
        end

        local str = database[name];

        if str == nil then
            log:error("Unable to find preset")
            notify.new({"Unable to find preset"})
            return
        end

        local preset = decrypt_preset(str);
        local config = decrypt_preset(preset.config);

        local success = pcall(function()
            return pui.load(config)
        end)

        if success then
            log:message(string.format("Loaded %s's config (%s)", preset.author, name))
            notify.new({"Loaded ", preset.author, "'s config - ", name})
        end
    end

    local function on_save()
        local list = menu.info.presets.list;
        local name = menu.info.presets.name:get();
        if name == nil or name:gsub(" ", "") == "" then
            log:error("Unable to create preset with empty name")
            notify.new({"Unable to create preset with empty name"})
            return
        end

        if name == sep then
            return
        end

        local str = database[name];

        if str == nil then
            log:error("Unable to find preset")
            notify.new({"Unable to find preset"})
            return
        end

        local preset = decrypt_preset(str);

        preset.config = encrypt_preset(pui.save());

        update_preset(name, encrypt_preset(preset))
        log:message(string.format("Overwrited %s's config (%s)", preset.author, name))
        notify.new({"Overwrited ", preset.author, "'s config - ", name})
    end

    local function on_import()
        local cbdata = clipboard.get()

        if cbdata == nil or cbdata:gsub(" ", "") == "" then
            log:error("Unable to find clipboard data")
            notify.new({"Unable to find clipboard data"})
            return
        end

        local name = menu.info.presets.name:get();

        if name == nil or name:gsub(" ", "") == "" then
            log:error("Unable to import preset with empty name")
            notify.new({"Unable to import preset with empty name"})
            return
        end

        if name == sep then
            return
        end

        if database[name] ~= nil then
            log:error("Preset already exists")
            notify.new({"Preset already exists"})
            return
        end

        local success = pcall(function()
            return update_preset(name, cbdata);
        end)

        local preset = decrypt_preset(cbdata);

        if success then
            log:message(string.format("Imported %s's config (%s)", preset.author, name))
            notify.new({"Imported ", preset.author, "'s config - ", name})
        end
    end

    local function on_export()
        local list = menu.info.presets.list;
        local name = menu.info.presets.name:get();

        if name == nil or name:gsub(" ", "") == "" then
            log:error("Unable to find preset.")
            notify.new({"Unable to find preset."})
            return
        end

        if name == sep then
            return
        end

        local str = database[name];

        if str == nil then
            log:error("Unable to find preset.")
            notify.new({"Unable to find preset."})
            return
        end

        local preset = decrypt_preset(str);

        local success = pcall(function()
            return clipboard.set(str);
        end)

        if success then
            log:message(string.format("Copied %s's config (%s)", preset.author, name))
            notify.new({"Copied ", preset.author, "'s config - ", name})
        end
    end

    local function on_delete()
        local list = menu.info.presets.list;
        local name = menu.info.presets.name:get();

        if name == nil or name:gsub(" ", "") == "" then
            log:error("Unable to find preset.")
            notify.new({"Unable to find preset."})
            return
        end

        if name == sep then
            return
        end

        local str = database[name];

        if str == nil then
            log:error("Unable to find preset")
            notify.new({"Unable to find preset."})
            return
        end

        local preset = decrypt_preset(str);
        
        log:message(string.format("Deleted %s's config (%s)", preset.author, name))
        notify.new({"Deleted ", preset.author, "'s config - ", name})

        update_preset(name, nil)
    end

    menu.info.presets.create:set_callback(on_create);
    menu.info.presets.load:set_callback(on_load);
    menu.info.presets.save:set_callback(on_save);
    menu.info.presets.export:set_callback(on_export);
    menu.info.presets.import:set_callback(on_import);
    menu.info.presets.delete_confirm:set_callback(on_delete);
    menu.info.presets.list:set_callback(update_list, true);

    events.shutdown(save_database)
    save_database();
end
 
local conditions = {};  do

    function conditions.get(is_legit_aa)
        local player = entity.get_local_player()

        if player == nil or not player:is_alive() then
            return;
        end

        local animstate = player:get_anim_state();

        if animstate == nil then
            return
        end

        local duck_amount = player.m_flDuckAmount;
        local speed = player.m_vecVelocity:length2d();

        local on_ground = animstate.on_ground and not animstate.landed_on_ground_this_frame

        local team = player.m_iTeamNum == 2 and "T" or "CT";

        local legit_data = menu.antiaim.angles.builder["Legit AA"][team];
        local freestand_data = menu.antiaim.angles.builder["Freestanding"][team];

        if is_legit_aa and legit_data.allow_state:get() then
            return "Legit AA";
        end

        if (reference.antiaim.angles.freestanding:get() or reference.antiaim.angles.freestanding:get_override()) and freestand_data.allow_state:get() then
            return "Freestanding";
        end

        if on_ground then
            if reference.antiaim.misc.slow_walk:get() then
                return "Slowing"
            end

            if speed < 5 then
                if duck_amount > 0 then
                    return "Crouching"
                end

                return "Standing"
            end

            if duck_amount > 0 then
                return "Sneaking"
            end

            return "Running"
        end

        return duck_amount > 0 and "Air Crouching" or "Air"
    end
end

local manual_aa = {}; do
    local list = {
        ["Forward"] = 180,
        ["Left"] = -90,
        ["Right"] = 90
    }

    function manual_aa.think()
        local value = menu.antiaim.main.additional.manual_yaw.select:get()

        if value == "Disabled" then
            return false, 0
        end

        local offset = list[value]

        if not offset then
            return false, 0
        end

        return true, offset;
    end

    function manual_aa.update(e, ctx, data)
        local is_manual_aa, offset = manual_aa.think();
        local is_static = menu.antiaim.main.additional.manual_yaw.static:get();
        local inverter = menu.antiaim.main.additional.manual_yaw.inverter:get();

        if is_manual_aa then
            ctx.yaw_offset = offset;
            ctx.yaw_base = "Local View"

            if is_static then
                ctx.yaw_modifier = "Disabled";
                rage.antiaim:inverter(inverter)
            end
        end
    end
end

local safe_head = {}; do

    local function can_lethal_hit_stomach(me, enemy)
        local stomach = me:get_hitbox_position(3)
        local eye_position = enemy:get_eye_position()

        local ctx = enemy:simulate_movement()
        ctx:think(16)

        local predicted_eye = ctx.origin + vector(0, 0, ctx.view_offset)

        local damage, tr = utils.trace_bullet(enemy, predicted_eye, stomach)

        if damage ~= 0 and damage >= me.m_iHealth then
            return true
        end

        return false
    end

    local function is_enemy_headshot_lethal(me, enemy)
        local eye_position = enemy:get_eye_position()
        local head_position = me:get_hitbox_position(0)

        local damage, tr = utils.trace_bullet(enemy, eye_position, head_position)

        if damage >= me.m_iHealth then
            return true
        end

        local ctx = enemy:simulate_movement()
        ctx:think(32)

        local damage_2, tr_2 = utils.trace_bullet(enemy, ctx.origin + vector(0, 0, ctx.view_offset), head_position)

        if damage_2 >= me.m_iHealth then
            return true
        end

        return false
    end

    function safe_head.think(e)
        local me = entity.get_local_player()

        if me == nil or not me:is_alive() then
            return false;
        end

        local weapon = me:get_player_weapon()

        if weapon == nil then
            return false;
        end

        if not menu.antiaim.main.additional.safe_head.switch:get() then
            return false;
        end

        local threat = entity.get_threat();

        if threat == nil or not threat:is_alive() then
            return false;
        end
        
        local class = weapon:get_classname();

        local is_knife = class == "CKnife";
        local is_zeus = class == "CWeaponTaser";

        local origin = me:get_origin();
        local delta = origin - threat:get_origin();

        local height = menu.antiaim.main.additional.safe_head.height:get();

        return {
            ["Air Crouch"] = conditions.get() == "Air Crouching",
            ["Zeus"] = is_zeus,
            ["Knife"] = is_knife,
            ["Height Advantage"] = delta.z >= height
        }, can_lethal_hit_stomach(me, threat)
    end

    local safe_head_until_tick = 0

    function safe_head.update(e, ctx, data)
        local is_safe_head_table, is_lethal_hit_stomach = safe_head.think(e)

        if type(is_safe_head_table) == "boolean" and not is_safe_head_table then
            return
        end

        local me = entity.get_local_player()

        if me == nil or not me:is_alive() then
            return false;
        end

        local weapon = me:get_player_weapon()

        if weapon == nil then
            return false;
        end

        local threat = entity.get_threat();

        if threat == nil or not threat:is_alive() then
            return false;
        end



        local is_knife = weapon:get_classname() == "CKnife"

        local local_velocity = me.m_vecVelocity:length()
        local z_base = (me.m_flDuckAmount > 0 and 45 or 60)
        local z_diff = math.ceil((me:get_origin().z + z_base) - (threat:get_origin().z or 0))

        local winfo = weapon:get_weapon_info()
        local max_speed = (winfo and (winfo.max_speed_alt or winfo.max_speed)) or 250
        if me.m_bIsScoped and winfo ~= nil and winfo.max_speed_alt ~= nil then
            max_speed = winfo.max_speed_alt
        end

        if me.m_flDuckAmount > 0 then
            max_speed = max_speed * 0.34
        end

        local is_accelerating = local_velocity > 1.1001 and local_velocity < (max_speed - max_speed * 0.1)

        local in_forward = (e.in_forward == true) or ((e.forwardmove or 0) > 0)
        local in_back = (e.in_back == true) or ((e.forwardmove or 0) < 0)
        local in_moveright = (e.in_moveright == true) or ((e.sidemove or 0) > 0)
        local in_moveleft = (e.in_moveleft == true) or ((e.sidemove or 0) < 0)

        -- decide if we should force safe head
        local team = me.m_iTeamNum
        local should_force_safe = false

        local c = conditions.get()
        local is_jumping = c == "Air Crouching" or c == "Air"
        local is_crouching = c == "Crouching" or c == "Sneaking"
        local is_standing = c == "Standing"


        if is_knife and c == "Air Crouching" then
            should_force_safe = ((team == 3) and -35 or -20) < z_diff
        else
            local z_ok = (is_standing and (((team == 3) and -6 or 20) <= z_diff))
                or (is_crouching and (not is_jumping) and (((team == 3) and -20 or -4) <= z_diff))

            local enemy_flags = threat.m_fFlags or 0
            local enemy_on_ground = bit.band(enemy_flags, 1) ~= 0
            local enemy_speed2d = threat.m_vecVelocity:length2d()

            local stomach_lethal = is_lethal_hit_stomach
            local motion_ok = (not enemy_on_ground and enemy_speed2d > 75) or (stomach_lethal ~= true)

            if z_ok and motion_ok then
                local head_lethal = is_enemy_headshot_lethal(me, threat)
                local now = globals.tickcount
                if head_lethal == false then
                    should_force_safe = true
                    safe_head_until_tick = now + 16
                elseif head_lethal == true then
                    should_force_safe = false
                    safe_head_until_tick = 0
                else
                    should_force_safe = safe_head_until_tick >= now
                end
            end
        end

        if not should_force_safe then
            return
        end

        ctx.pitch = "Down"
        ctx.yaw_base = "At Target"
        
        local yaw_offset_value
        if is_standing then
            yaw_offset_value = 35
        elseif is_jumping then
            yaw_offset_value = 32
        elseif in_forward and (e.forwardmove or 0) > 0 then
            if is_accelerating then
                yaw_offset_value = (in_moveright and (e.sidemove or 0) > 0) and 33
                    or (in_moveleft and (e.sidemove or 0) < 0) and 20 or 20
            else
                yaw_offset_value = (in_moveright and (e.sidemove or 0) > 0) and 38
                    or (in_moveleft and (e.sidemove or 0) < 0) and 14 or 26
            end
        elseif in_back and (e.forwardmove or 0) < 0 then
            if is_accelerating then
                yaw_offset_value = (in_moveright and (e.sidemove or 0) > 0) and 30
                    or (in_moveleft and (e.sidemove or 0) < 0) and 20 or 30
            else
                yaw_offset_value = (in_moveright and (e.sidemove or 0) > 0) and 30
                    or (in_moveleft and (e.sidemove or 0) < 0) and 20 or 30
            end
        else
            yaw_offset_value = (in_moveright and (e.sidemove or 0) > 0) and 38
                or (in_moveleft and (e.sidemove or 0) < 0) and 20 or 32
        end

        do
            local bias = 45
            local mirror = true
            if mirror then
                yaw_offset_value = -yaw_offset_value
            end
            ctx.yaw_offset = yaw_offset_value + bias
        end


        ctx.yaw_modifier = "Disabled"
        ctx.body_yaw_options = {}
        ctx.left_limit = 1
        ctx.right_limit = 1

    end
end

local warmup_aa = {}; do
    local distortion = 0;

    function warmup_aa.think()
        local me = entity.get_local_player();
    
        if me == nil or not me:is_alive() then
            return false;
        end

        local game_rules = entity.get_game_rules();

        if game_rules == nil then
            return false;
        end

        local mode = menu.antiaim.main.additional.warmup_aa.select:get()

        if mode == "Disabled" then
            return false;
        end

        local are_all_enemies_dead = true

        for i=1, globals.max_players do
            local player = entity.get(i)
            
            if player ~= nil then
                local player_resource = player:get_resource();

                if player_resource.m_bConnected and player_resource.m_bConnected == true then
                    if player:is_enemy() and player:is_alive() then
                        are_all_enemies_dead = false;
                        break;
                    end
                end
            end
        end


        local check_for_idiots = game_rules.m_bWarmupPeriod;
        
        if not check_for_idiots then
            check_for_idiots = are_all_enemies_dead;

            if not check_for_idiots then
                check_for_idiots = game_rules.m_bWarmupPeriod
            end
        end

        return {
            ["Warmup"] = game_rules.m_bWarmupPeriod,
            ["No Enemies"] = are_all_enemies_dead,
            ["Force"] = check_for_idiots     
        }
    end

    function warmup_aa.update(e, ctx, cmd)
        local is_warmup_aa_table = warmup_aa.think();

        if type(is_warmup_aa_table) ~= "boolean" and not is_warmup_aa_table then
            return
        end

        local mode = menu.antiaim.main.additional.warmup_aa.select:get()

        if mode == "Disabled" then
            return;
        end

        local yaw = menu.antiaim.main.additional.warmup_aa.yaw:get();
        
        local range = menu.antiaim.main.additional.warmup_aa.range:get();
        local speed = menu.antiaim.main.additional.warmup_aa.speed:get();

        local left_yaw = menu.antiaim.main.additional.warmup_aa.left_yaw:get();
        local right_yaw = menu.antiaim.main.additional.warmup_aa.right_yaw:get();

        if is_warmup_aa_table[ mode ] and mode ~= "Disabled" then
            ctx.pitch = menu.antiaim.main.additional.warmup_aa.pitch:get();
            ctx.yaw = "Backward";
            ctx.yaw_modifier = "Disabled";
            
            if yaw == "L&R" then
                ctx.body_yaw = true;
                ctx.body_yaw_options = {"Jitter"}
                ctx.yaw_offset = rage.antiaim:inverter() and left_yaw or right_yaw
            else
                if yaw == "Distortion" then
                    if globals.tickcount % speed == 0 then
                        distortion = utils.random_int(-range, range)
                    end

                    ctx.yaw_offset = distortion
                end

                if yaw == "Spin" then
                    ctx.yaw_offset = (globals.framecount * (speed * .1)) % range
                end

                ctx.pitch = pitch
                ctx.body_yaw = false;
                ctx.yaw_modifier = "Disabled"
                ctx.modifier_offset = 0
                rage.antiaim:inverter(false)
                    
                rage.exploit:allow_charge(false)
                cmd.no_choke = true
            end
        end
    end
end

local legit_aa = {}; do
    legit_aa.is_working = false;

    local function is_pickup_available(player)
        local eye_position = player:get_eye_position();
        local camera_angles = render.camera_angles();
        local forward = vector():angles(camera_angles)
        local eye_angle = eye_position + forward * 128

        local trace = utils.trace_line(eye_position, eye_angle, 0xFFFFFFFF)
        if trace.entity == nil then
            return false
        end

        local classname = trace.entity:get_classname()

        if classname:find("Weapon") or classname:find("Door") then
            return true
        end

        return false
    end

    local function is_bomb_defuse(player)
        if player.m_iTeamNum ~= 3 then
            return false;
        end

        local origin_ = player:get_origin()

        local CPlantedC4 = entity.get_entities("CPlantedC4");

        for i = 1, #CPlantedC4 do
            local c4 = CPlantedC4[i];

            if c4 == nil then
                return false;
            end
            
            local origin = c4:get_origin()

            if origin == nil then
                return false;
            end
            
            if c4.m_bBombTicking and origin_:dist(origin) < 87.5 then
                return true;
            end
        end
    end

    local function is_hostage_pickup(player)
        local eye_position = player:get_eye_position();
        local camera_angles = render.camera_angles();
        local forward = vector():angles(camera_angles)
        local eye_angle = eye_position + forward * 128

        local mins = vector(-1, -1, -1)
        local maxs = vector(1, 1, 1)

        local mask = bit.bor(0x1, 0x2, 0x8, 0x4000, 0x2000000)

        local trace = utils.trace_hull(eye_position, eye_angle, mins, maxs, player, mask)

        if trace.entity == nil then
            return false;
        end

        local origin = player:get_origin();
        if origin:dist(trace.entity:get_origin()) < 125 and trace.entity:get_classid() == 97 then
            return true;
        end
    
        return false;
    end

    local function is_use_needed(e, player, weapon)
        if weapon then
            local wpn_classname = weapon:get_classname();

            if wpn_classname == 'CC4' then
                return true
            end
        end

        if is_pickup_available(player) then
            return true;
        end

        if is_bomb_defuse(player) then
            return true;
        end

        if is_hostage_pickup(player) then
            return true;
        end

        return false;
    end

    function legit_aa.think(e)
        local me = entity.get_local_player()

        if me == nil or not me:is_alive() then
            return false;
        end

        local weapon = me:get_player_weapon()

        if weapon == nil then
            return false;
        end

        if not menu.antiaim.main.additional.legit_aa.enabled:get() then
            return false;
        end

        if not e.in_use then
            return false;
        end

        if is_use_needed(e, me, weapon) then
            return false;
        end


        return true;
    end

    function legit_aa.update(e, ctx, data)
        legit_aa.is_working = legit_aa.think(e);
        if not legit_aa.is_working then
            return
        end

        e.in_use = false;

        ctx.pitch = "Disabled";
        ctx.yaw_base = menu.antiaim.main.additional.legit_aa.mode:get();
    end
end

local break_lc = {}; do
    local current_slider = 1;
    local switch_delay = 0;

    function break_lc.think(e)
        local me = entity.get_local_player();

        if me == nil or not me:is_alive() then
            return false;
        end

        local weapon = me:get_player_weapon()

        if weapon == nil then
            return false;
        end

        local state = conditions.get();

        if not menu.antiaim.angles.break_lc.select:get(state) then
            return false;
        end

        local throw_time = weapon.m_fThrowTime;

        if menu.antiaim.angles.break_lc.disable_on_grenade:get() and weapon:get_weapon_info().weapon_type == 9 or (throw_time ~= nil and throw_time ~= 0) then
            return false;
        end
        
        return true;
    end

    function break_lc.update(e, ctx, data)
        local is_break_lc = break_lc.think(e);

        if not is_break_lc then
            return
        end

        local choke_mode = data.choke:get();
        local choke_random = data.random_choke:get();
        local choke_slider = data.choke_slider:get();
        local choke_method = data.choke_method:get();
        local choke_from = data.choke_from:get();
        local choke_to = data.choke_to:get();
        local choke_sliders = data.choke_sliders:get();

        if e.choked_commands == 0 then
            switch_delay = switch_delay + 1;
            local current_slider_value = data["choke1_" .. current_slider]:get() or 1;
            current_slider_value = math.max(current_slider_value, 1)
            
            if choke_sliders >= current_slider_value then
                switch_delay = 0;
                current_slider = current_slider + 1
                if current_slider > choke_sliders then
                    current_slider = 1
                end
            end
        end

        if choke_mode == "Custom" then
            if not choke_random then
                if globals.tickcount % choke_slider == 0 then
                    ctx.lag_options = "Always On";
                end
            else
                if choke_method == "Default" then
                    local slider = 1;

                    if globals.tickcount % choke_from == 0 then
                        slider = slider + 1;

                        if slider >= 3 then
                            slider = 1
                        end
                    end

                    local ui_slider = slider == 1 and choke_from or choke_to
                    if globals.tickcount % ui_slider == 0 then
                        ctx.lag_options = "Always On";
                    end
                else
                    local choke_value = data["choke1_" .. current_slider]:get() or 1;
                    if globals.tickcount % choke_value == 0 then
                        ctx.lag_options = "Always On"
                    end
                end
            end
        else
            ctx.lag_options = "Always On";
        end

        ctx.hs_options = menu.antiaim.angles.break_lc.hide_shots:get();
    end
end

local freestanding = {}; do

    local function condition_for_freestand()
        -- fuck it
        local player = entity.get_local_player()

        if player == nil or not player:is_alive() then
            return;
        end

        local animstate = player:get_anim_state();

        if animstate == nil then
            return
        end

        local duck_amount = player.m_flDuckAmount;
        local speed = player.m_vecVelocity:length2d();

        local on_ground = animstate.on_ground and not animstate.landed_on_ground_this_frame

        local team = player.m_iTeamNum == 2 and "T" or "CT";

        local legit_data = menu.antiaim.angles.builder["Legit AA"][team];

        if is_legit_aa and legit_data.allow_state:get() then
            return "Legit AA";
        end

        if on_ground then
            if reference.antiaim.misc.slow_walk:get() then
                return "Slowing"
            end

            if speed < 5 then
                if duck_amount > 0 then
                    return "Crouching"
                end

                return "Standing"
            end

            if duck_amount > 0 then
                return "Sneaking"
            end

            return "Running"
        end

        return duck_amount > 0 and "Air Crouching" or "Air"
    end
    function freestanding.think(e)
        local fs_condition = condition_for_freestand(legit_aa.is_working);
        if menu.antiaim.angles.freestanding.disablers:get(fs_condition) then
            return false;
        end

        if not menu.antiaim.angles.freestanding.switch:get() then
            return false;
        end

        return true
    end

    function freestanding.update(e, ctx, data)
        local is_freestanding = freestanding.think(e)

        ctx.freestanding = is_freestanding;
        ctx.body_freestanding = menu.antiaim.angles.freestanding.body_fs:get()
        ctx.disable_yaw_modifiers = menu.antiaim.angles.freestanding.yaw_mod:get()
    end
end

local anti_bruteforce = {}; do

    local last_tick_triggered = 0;
    local reset_time = 0;
    local is_working = false;

    local offset = 0;

    function anti_bruteforce.reset()
        is_working = false;
        last_tick_triggered = 0;
        reset_time = 0;
        offset = 0;
    end
    

    function anti_bruteforce.think(e)
        if not menu.antiaim.angles.anti_bruteforce.switch:get() then
            return false;
        end

        if not menu.antiaim.angles.anti_bruteforce.states:get(conditions.get(legit_aa.is_working)) then
            return false
        end

        return true;
    end

    function anti_bruteforce.bullet_impact(e)
        local player = entity.get_local_player()

        if player == nil or not player:is_alive() then
            return
        end

        local userid = entity.get(e.userid, true)
    
        if userid == nil or not userid:is_alive() or userid:is_dormant() or not userid:is_enemy() then
            return
        end

        if last_tick_triggered == globals.tickcount then 
            return 
        end

        local impact = vector(e.x, e.y, e.z)
        local userid_pos = userid:get_eye_position()
        local player_pos = player:get_hitbox_position(0);
        local distance = player_pos:closest_ray_point(userid_pos, impact):dist(player_pos)
    
        if distance > 40 then 
            return
        end

        --[[notify.new({
            "Anti-Bruteforce updated by ",
            userid:get_name(),
            "'s shot ",
            "", 
            "[", 
            offset, 
            "°;", 
            math.floor(tostring(distance)), 
            "]"
        }, ui.get_style()["Link Active"], "sparkles")]]
    
        last_tick_triggered = globals.tickcount
        reset_time = globals.realtime + 3
    
        local mode = menu.antiaim.angles.anti_bruteforce.mode:get();

        if mode == "Increasing" then
            offset = math.random(-5, 10)
        elseif mode == "Decreasing" then
            offset = 5
        else
            offset = math.random(-15, 15)
        end
    end

    function anti_bruteforce.update(e, ctx)
        if not anti_bruteforce.think(e) then
            return
        end

        if reset_time <= globals.realtime then
            anti_bruteforce.reset()
        else
            is_working = true
        end

        if not is_working then
            return
        end

        ctx.yaw_offset = ctx.yaw_offset + (rage.antiaim:inverter() and offset or -offset)
    end

    events.bullet_impact(anti_bruteforce.bullet_impact)
end

local instance = {}; do

    local antiaim = {}; do
        function antiaim:reset()
            for key, value in pairs(reference.antiaim.angles) do
                value:override();
            end
        end

        function antiaim:define()
            self.pitch = nil;
            self.yaw = nil;
            self.yaw_offset = nil;
            self.yaw_base = nil;
            self.yaw_modifier = nil;
            self.modifier_offset = nil;
            self.left_limit = nil;
            self.right_limit = nil;

            self.body_yaw = nil;
            self.body_yaw_options = nil;

            self.disable_yaw_modifiers = nil;
            self.body_freestanding = nil;

            self.freestanding = nil;
            self.freestand_peek = nil;

            self.lag_options = nil;
            self.hs_options = nil;

            self.avoid_backstab = nil;

            self.ignore_inverter = false;
        end

        function antiaim:run()
            local pitch = self.pitch or "Disabled";
            reference.antiaim.angles.pitch:override(pitch);

            local yaw = self.yaw or "Disabled";
            reference.antiaim.angles.yaw:override(yaw);

            local yaw_offset = self.yaw_offset or 0;
            reference.antiaim.angles.yaw_add:override(yaw_offset);

            local yaw_base = self.yaw_base or "Local View";
            reference.antiaim.angles.yaw_base:override(yaw_base);

            local yaw_modifier = self.yaw_modifier or "Disabled";
            reference.antiaim.angles.yaw_modifier:override(yaw_modifier);

            local modifier_offset = self.modifier_offset or 0;
            reference.antiaim.angles.modifier_offset:override(modifier_offset);

            local left_limit, right_limit = self.left_limit or 0, self.right_limit or 0;
            reference.antiaim.angles.left_limit:override(left_limit);
            reference.antiaim.angles.right_limit:override(right_limit);

            local body_yaw = self.body_yaw or false;
            reference.antiaim.angles.body_yaw:override(body_yaw);

            local body_yaw_options = self.body_yaw_options or {};
            reference.antiaim.angles.options:override(body_yaw_options);

            local disable_yaw_modifiers = self.disable_yaw_modifiers or false;
            reference.antiaim.angles.disable_yaw_modifiers:override(disable_yaw_modifiers);

            local body_freestanding = self.body_freestanding or false;
            reference.antiaim.angles.body_freestanding:override(body_freestanding);

            local freestanding = self.freestanding or false;
            reference.antiaim.angles.freestanding:override(freestanding);

            local freestand_peek = self.freestand_peek or "Off";
            reference.antiaim.angles.freestand_peek:override(freestand_peek);

            local lag_options = self.lag_options or "On Peek";
            reference.rage.main.double_tap_lag_options:override(lag_options)

            local hs_options = self.hs_options or "Favor Fire Rate";
            reference.rage.main.hide_shots_options:override(hs_options)

            local avoid_backstab = self.avoid_backstab or false;
            reference.antiaim.angles.avoid_backstab:override(avoid_backstab);
        end

        antiaim:reset()
    end

    instance.create_antiaim = function()
        return setmetatable({}, {__index = antiaim})
    end
end

local builder = {}; do
    local data = instance.create_antiaim();

    local current_slider = 1;
    local current_modifier_slider = 1;

    local switch_delay = 0;
    local switch_modifier = 0;

    local side = false;
    local switch = false;

    local ticks = 0;
    local bobro = 1;

    local from_to_ticks = 0;
    local from_to_swap = false;

    function builder.get_exploit_values(offset, index)
        return ({
            [1] = -offset,
            [2] = -offset/2,
            [3] = -offset/3,
            [4] = offset/3,
            [5] = offset/2,
            [6] = offset
        })[index or 1]
    end

    function builder.get_preset(state, team)
        local items = menu.antiaim.angles.builder[state]

        if items == nil then
            return nil
        end

        return items[team]
    end

    function builder.update_yaw(e, ctx, data)
        ctx.pitch = "Down";
        ctx.yaw = data.yaw:get();
        ctx.yaw_base = "At Target";

        local yaw_type = data.yaw_mode:get();
        local is_delay = data.delay:get();

        local left_yaw = data.yaw_left:get();
        local right_yaw = data.yaw_right:get();

        local delay_mode = data.delay_method:get();
        local delay_ticks = data.delay_default:get();
        
        local min_delay = data.delay_random_min:get();
        local max_delay = data.delay_random_max:get();

        local delay_sliders = data.delay_custom_sliders:get();
        local current_slider_value = data["delay_" .. current_slider]:get() or 1;
        current_slider_value = math.max(current_slider_value, 1);

        local div = 1.95

        if yaw_type == "Solo" then
            ctx.yaw_offset = data.offset:get();
        elseif yaw_type == "L/R" then

            if is_delay then
                if e.choked_commands == 0 then
                    switch_delay = switch_delay + 1

                    if delay_mode == "Default" then
                        if switch_delay >= delay_ticks/div then
                            switch_delay = 0;
                            side = not side;
                        end
                    elseif delay_mode == "Random" then
                        if switch_delay >= utils.random_int(min_delay, max_delay)/div then
                            switch_delay = 0;
                            side = not side;
                        end
                    else
                        if switch_delay >= current_slider_value/div then
                            switch_delay = 0;
                            side = not side;

                            current_slider = current_slider + 1

                            if current_slider > delay_sliders then
                                current_slider = 1;
                            end
                        end
                    end
                end
                
                rage.antiaim:inverter(side);
                ctx.yaw_offset = side and left_yaw or right_yaw;
            else
                ctx.yaw_offset = rage.antiaim:inverter() and left_yaw or right_yaw;
            end
        end
    end

    function builder.update_body_yaw(e, ctx, data)
        local body_yaw = data.body_yaw:get();
        local body_yaw_options = data.body_yaw_options:get();
        local body_yaw_mode = data.mode:get()
        local body_yaw_ticks = data.mode_ticks:get();
        local body_yaw_ticks_random = data.mode_random:get();

        if body_yaw_mode == "Static" then
            ctx.body_yaw = body_yaw;
        elseif body_yaw_mode == "Ticks" and not reference.antiaim.misc.fake_duck:get() then
            local amount = body_yaw_ticks;

            if globals.tickcount % amount == 0 then
                switch = not switch
                ticks = 0
            end

            if not switch then
                ticks = ticks + 1
            end

            if ticks >= utils.random_int(2, 6) then
                switch = true
                ticks = 0
            end

            local trigger = utils.random_int(3, 6)


            if trigger == 1 or trigger == 2 then
                trigger = 9
            else
                trigger = trigger + 1
            end

            ctx.body_yaw = switch
        elseif body_yaw_mode == "Random" and not reference.antiaim.misc.fake_duck:get() then
            ctx.body_yaw = globals.tickcount % body_yaw_ticks_random == 0;
        end

        local body_yaw_limit_mode = data.limit_mode:get();
        local body_yaw_limit_minimum = data.minimum_limit:get();
        local body_yaw_limit_maximum = data.maximum_limit:get();

        local body_yaw_limit_from = data.from_limit:get();
        local body_yaw_limit_to = data.to_limit:get();

        local inverter = rage.antiaim:inverter();
        
        if body_yaw_limit_mode == "Speed-based Switch" then
            if e.choked_commands == 0 then
                from_to_ticks = from_to_ticks + 1
            end

            if from_to_ticks >= data.sb_speed:get() then
                from_to_ticks = 0;
                from_to_swap = not from_to_swap;
            end

            inverter = from_to_swap;
        end

        local left, right = 0, 0; do
            if body_yaw_limit_mode == "Static" then
                left = data.left_limit:get();
                right = data.right_limit:get();
            elseif body_yaw_limit_mode == "Random" then
                left = math.random(body_yaw_limit_minimum, body_yaw_limit_maximum);
                right = math.random(body_yaw_limit_minimum, body_yaw_limit_maximum)
            else
                left = inverter and body_yaw_limit_from or body_yaw_limit_to;
                right = inverter and body_yaw_limit_from or body_yaw_limit_to;
            end

            ctx.left_limit = left;
            ctx.right_limit = right;
        end

        ctx.freestand_peek = data.body_freestanding:get()
        ctx.body_yaw_options = body_yaw_options;
    end
    
    function builder.update_modifier(e, ctx, data)
        local yaw_modifier = data.modifier:get();
        local yaw_modifier_mode = data.modifier_mode:get();
        local yaw_modifier_randomize = data.randomize:get();
        local yaw_modifier_minimum = data.min:get();
        local yaw_modifier_maximum = data.max:get();
        local yaw_modifier_sliders = data.modifier_custom_sliders:get();
        local yaw_modifier_offset = data.modifier_offset:get();

        local current_slider_value = data["modifier_sliders_" .. current_modifier_slider]:get() or 1;
        current_slider_value = math.max(current_slider_value, 1);

        if e.choked_commands == 0 then  
            bobro = bobro + 1;
            if bobro >= 7 then
                bobro = 1;
            end
        end


        if yaw_modifier_randomize then
            if yaw_modifier_mode == "Default" then
                local value = math.random(yaw_modifier_minimum, yaw_modifier_maximum);
                ctx.modifier_offset = yaw_modifier == "Bobro" and builder.get_exploit_values(value, bobro) or value; 
            elseif yaw_modifier_mode == "Custom" then
                if e.choked_commands == 0 then
                    switch_modifier = switch_modifier + 1;
                    if switch_modifier >= current_slider_value then
                        switch_modifier = 0;
                        current_modifier_slider = current_modifier_slider + 1;

                        if current_modifier_slider > yaw_modifier_sliders then
                            current_modifier_slider = 1;
                        end
                    end
                end

                local default_value = data["modifier_sliders_" .. current_modifier_slider]:get();
                local bober_value = builder.get_exploit_values(default_value, bobro);
                ctx.modifier_offset = yaw_modifier == "Bobro" and bober_value or default_value;
            end
        else
            local bober_value = builder.get_exploit_values(yaw_modifier_offset, bobro);
            ctx.modifier_offset = yaw_modifier == "Bobro" and bober_value or yaw_modifier_offset;
        end

        ctx.yaw_modifier = yaw_modifier == "Bobro" and "3-Way" or yaw_modifier;
    end 

    function builder.update(e, condition, player)
        data:define();

        local team = player.m_iTeamNum == 2 and "T" or "CT";
        local items = builder.get_preset(condition, team)

        if items == nil then
            return
        end

        if not items.allow_state:get() then goto continue end

        data.avoid_backstab = menu.antiaim.main.additional.backstab.switch:get();
        
        builder.update_yaw(e, data, items)
        builder.update_body_yaw(e, data, items)
        builder.update_modifier(e, data, items)

        anti_bruteforce.update(e, data)

        break_lc.update(e, data, items)
        warmup_aa.update(e, data, e)

        local is_legit_aa = legit_aa.think(e);
        if is_legit_aa then
            legit_aa.update(e, data, items)
            data:run()
            return
        end;

        safe_head.update(e, data, items)
        
        local is_manual_aa = manual_aa.think()
        local is_freestand = freestanding.think()
        

        if menu.antiaim.angles.freestanding.prefer_manual:get() and is_manual_aa then
            manual_aa.update(e, data, items)
        elseif is_freestand then
            freestanding.update(e, data, items)
        else
            manual_aa.update(e, data, items)
        end


        data:run()

        ::continue::
    end

    local function callback(e)
        local me = entity.get_local_player()
        local is_legit_aa = legit_aa.think(e)
        local condition = conditions.get(is_legit_aa);

        builder.update(e, condition, me)
    end

    events.createmove(callback)
end

local player_animations = {}; do
    local animlayer_t = ffi.typeof [[
        struct { 
            bool client_blend; 
            float blend_in; 
            void *studio_hdr; 
            int dispatch_sequence; 
            int second_dispatch_sequence; 
            uint32_t order; 
            uint32_t sequence; 
            float prev_cycle; 
            float weight; 
            float weight_delta_rate; 
            float playback_rate; 
            float cycle; 
            void *entity; 
            char pad_0x0038[0x4]; 
        } **
    ]];

    function player_animations.get_anim_overlay(player, idx)
        return ffi.cast(animlayer_t, ffi.cast("char*", player[0]) + 0x2990)[0][idx]
    end
    
    local in_use = false;

    local function createmove(e)
        in_use = e.in_use;
        
        if menu.misc.player_animations.jitter_legs.switch:get() then
            reference.antiaim.misc.leg_movement:override(e.command_number % 3 == 0 and "Walking" or "Sliding")
        else
            reference.antiaim.misc.leg_movement:override()
        end
    end
    local function apply(player)
        if not menu.misc.player_animations.jitter_legs.switch:get() then
            return
        end

        local me = entity.get_local_player()

        if me == nil or not me:is_alive() then
            return
        end

        local weapon = me:get_player_weapon()

        if weapon == nil then
            return
        end

        if me ~= player then
            return
        end

        local overlay = player_animations.get_anim_overlay(player, 12)
        if overlay and me.m_vecVelocity:length2d() > 5 then
            overlay.weight = menu.misc.player_animations.leaning.value:get() / 100;
        end

        if weapon:get_index() == 668 then
            if in_use then
                local bomb_overlay = player_animations.get_anim_overlay(player, 10);

                if bomb_overlay then
                    bomb_overlay.weight = 1
                    bomb_overlay.sequence = 200;
                    bomb_overlay.cycle = 0.1 
                end
            end
        end

        local from = menu.misc.player_animations.jitter_legs.from:get() / 100;
        local to = menu.misc.player_animations.jitter_legs.to:get() / 100;


        if menu.misc.player_animations.jitter_legs.switch:get() then
            player.m_flPoseParameter[0] = (globals.clock_offset + globals.client_tick) % 3 == 0 and from or to
        end

        me.m_flPoseParameter[6] = menu.misc.player_animations.falling.value:get() / 100;
    end

    events.post_update_clientside_animation(apply)
    events.createmove(createmove);
end

local unlock_fakeduck_speed do
    local function apply(e)
        if not menu.misc.aimbot.fakeduck.unlock:get() then
            return
        end

        if not reference.antiaim.misc.fake_duck:get() then
            return
        end

        local threshold = 5.0
        local forwardmove = e.forwardmove
        local sidemove = e.sidemove
        
        if math.abs(forwardmove) > threshold or math.abs(sidemove) > threshold then
            local speed = (forwardmove * forwardmove + sidemove * sidemove) ^ 0.5
            local factor = 450 / speed
            e.forwardmove = forwardmove * factor
            e.sidemove = sidemove * factor
        end
    end

    events.createmove_run(apply)
end

local unlock_freeze_period do

    local function createmove(e)
        if not menu.misc.aimbot.fakeduck.freeze_period:get() then
            return
        end

        if not reference.antiaim.misc.fake_duck:get() then
            return
        end

        local rules = entity.get_game_rules()
        if not rules then 
            return 
        end

        if not rules.m_bFreezePeriod then
            return
        end

        e.in_bullrush = true
    
        if e.choked_commands < 7 then
            e.in_duck = false
        else
            e.in_duck = true
        end
        
        e.send_packet = not e.choked_commands == 14
    end

    local function on_override_view(ctx)
        local me = entity.get_local_player()
        
        if me == nil or not me:is_alive() then
            return
        end

        local rules = entity.get_game_rules()
        if not rules then 
            return 
        end

        if not rules.m_bFreezePeriod then
            return
        end
        
        local offset = ctx.camera;
        if menu.misc.aimbot.fakeduck.freeze_period:get() and reference.antiaim.misc.fake_duck:get() then
            ctx.camera = vector(
                offset.x,
                offset.y,
                offset.z - me.m_vecViewOffset.z + 64
            )
        end
    end

    events.createmove(createmove)
    events.override_view(on_override_view)
end


local events_logging do
    local jmp_ecx = utils.opcode_scan('engine.dll', 'FF E1')
    local fnGetModuleHandle = ffi.cast('uint32_t(__fastcall*)(unsigned int, unsigned int, const char*)', jmp_ecx)
    local fnGetProcAddress = ffi.cast('uint32_t(__fastcall*)(unsigned int, unsigned int, uint32_t, const char*)', jmp_ecx)
    local pGetProcAddress = ffi.cast('uint32_t**', ffi.cast('uint32_t', utils.opcode_scan('engine.dll', 'FF 15 ? ? ? ? A3 ? ? ? ? EB 05')) + 2)[0][0]
    local pGetModuleHandle = ffi.cast('uint32_t**', ffi.cast('uint32_t', utils.opcode_scan('engine.dll', 'FF 15 ? ? ? ? 85 C0 74 0B')) + 2)[0][0]
    
    local function proc_bind(sModuleName, sFunctionName, sTypeOf)
        local ctype = ffi.typeof(sTypeOf)
        return function(...)
            return ffi.cast(ctype, jmp_ecx)(fnGetProcAddress(pGetProcAddress, 0, fnGetModuleHandle(pGetModuleHandle, 0, sModuleName), sFunctionName), 0, ...)
        end
    end
    
    local fnEnumDisplaySettingsA = proc_bind('user32.dll', 'EnumDisplaySettingsA', 'int(__fastcall*)(unsigned int, unsigned int, unsigned int, unsigned long, void*)');
    local pLpDevMode = ffi.new('struct { char pad_0[120]; unsigned long dmDisplayFrequency; char pad_2[32]; }[1]')
    
    fnEnumDisplaySettingsA(0, 4294967295, pLpDevMode[0])

    local function fps_problem()
        local fps = 1 / globals.absoluteframetime;
        local frequency = tonumber(pLpDevMode[0].dmDisplayFrequency)
        local is_fps = fps < frequency or fps <= 30;

        if is_fps and menu.misc.aimbot.logging.mode.select:get(3) then
            notify.new({
                "Alert! ",
                "FPS ",
                "is too ",
                "low ", "[", math.floor(fps),":",frequency,"]",""
            }, ui.get_style()["Link Active"])
    
        end

        utils.execute_after(5, fps_problem)
    end

    local function connection_error()
        local me = entity.get_local_player();

        if me == nil or not me:is_alive() then
            return;
        end

        local resource = me:get_resource();

        if resource == nil then
            return
        end

        local net_channel = utils.net_channel();

        if net_channel == nil then
            return
        end

        local loss = (net_channel.loss[0] + net_channel.loss[1]) * 100;

        if (loss >= 8 or resource.m_iPing >= 120) and menu.misc.aimbot.logging.mode.select:get(2) then
            notify.new({
                "Alert! ",
                "Connection ",
                "issue detected ",
                "", "[", math.floor(loss),":",resource.m_iPing,"]",""
            }, ui.get_style()["Link Active"])
    
        end

        utils.execute_after(5, connection_error)
    end

    connection_error();
    fps_problem();
end

local aimbot_logs do
    local hitgroup_str = {
        [0] = 'generic',
        'head', 'chest', 'stomach',
        'left arm', 'right arm',
        'left leg', 'right leg',
        'neck', 'generic', 'gear'
    }

    local function fmt(str, color) 
        return "\a" .. color .. str .. "\aDEFAULT" 
    end

    local function aim_ack(e)
        if not menu.misc.aimbot.logging.switch:get() then
            return;
        end

        if not menu.misc.aimbot.logging.mode.select:get(1) then
            return;
        end

        local me = entity.get_local_player();

        if me == nil or not me:is_alive() then
            return;
        end

        local target = e.target;

        if target == nil then
            return;
        end

        local prefix = menu.misc.aimbot.logging.colors.prefix:get():to_hex();
        local accent = menu.misc.aimbot.logging.colors.main:get():to_hex();

        local name = fmt(target:get_name(), accent)
        local script = fmt(_G.SCRIPT_NAME, prefix)
        local hc = fmt(e.hitchance, accent)
        local bt = fmt(e.backtrack, accent)
        local bt_ms = fmt(math.floor(to_time(e.backtrack) * 1000), accent)

        if e.state == nil then
            local hitgroup = fmt(hitgroup_str[e.hitgroup], accent)..(e.wanted_hitgroup ~= e.hitgroup and fmt("("..hitgroup_str[e.wanted_hitgroup]..")", "DEFAULT") or "")
            local damage = fmt(e.damage, accent)..(e.wanted_damage ~= e.damage and fmt("("..e.wanted_damage..")", "DEFAULT") or "")

            if menu.misc.aimbot.logging.mode.is_notification:get() then
                notify.new({
                    "Hit ",
                    target:get_name(),
                    "'s ",
                    hitgroup_str[e.hitgroup],
                    " for ",
                    e.damage,
                    " damage"
                }, ui.get_style()["Link Active"], "poo-storm")
            end

            print_dev(("%s · Hit %s's %s for %s damage [hc: %s%% · bt: %st]"):format(script, name, hitgroup, damage, hc, bt))
            print_raw(("%s · Hit %s's %s for %s damage [hc: %s%% · bt: %st(%sms)]"):format(script, name, hitgroup, damage, hc, bt, bt_ms))
        else
            local wanted_dmg = fmt(e.wanted_damage, accent)
            local wanted_hg = fmt(hitgroup_str[e.wanted_hitgroup], accent)
            local state = fmt(e.state, accent)

            if menu.misc.aimbot.logging.mode.is_notification:get() then
                notify.new({
                    "Missed ",
                    target:get_name(),
                    " in ",
                    hitgroup_str[e.wanted_hitgroup],
                    " due to ",
                    e.state
                }, color(255, 0, 0, 255), "poo")
            end

            print_dev(("%s · Missed %s's %s due to %s [dmg: %s · hc: %s%% · bt: %st]"):format(script, name, wanted_hg, state, wanted_dmg, hc, bt))
            print_raw(("%s · Missed %s's %s due to %s [dmg: %s · hc: %s%% · bt: %st(%sms)]"):format(script, name, wanted_hg, state, wanted_dmg, hc, bt, bt_ms))
        end
    end

    events.aim_ack(aim_ack);
end
local watermark = {}; do
    watermark.window = windows:new("watermark", vector(screen.x / 2, screen.y * 0.8));


    local holding = smoothy.new(0);
    function watermark.frame()

        if (true) then
            return;
        end
        
        local window = watermark.window
        local watermark_info = menu.info.watermark
        local font_map = {
            ["Default"] = 1,
            ["Small"] = 2, 
            ["Console"] = 3,
            ["Bold"] = 4
        }

        local text = _G.SCRIPT_NAME
        if watermark_info.mode:get(1) then
            local custom_text = watermark_info.text:get():gsub(" ", "")
            if custom_text ~= "" then
                text = watermark_info.text:get()
            end
        end

        if watermark_info.mode:get(2) then
            if watermark_info.gradient:get() then
                local colors = watermark_info.color
                text = text_effects:animate(
                    watermark_info.speed:get(),
                    colors:get("Outter")[1], 
                    colors:get("Inner")[1],
                    text
                )
            else
                text = "\a" .. watermark_info.non_gradient:get():to_hex() .. text
            end
        end

        local font = 1
        if watermark_info.mode:get(3) then
            font = font_map[watermark_info.font:get()] or 1
        end

        local is_dragging = window:is_dragging();

        holding(.05, is_dragging and .6 or 1)

        local pos = window.position;
        local text_size = render.measure_text(1, nil, text);

        render.text(font, pos, color(255, 255 * holding.value), nil, text)
        window:update(text_size);
    end

    events.render(watermark.frame)
end

local sidebar do
    local function update()
        if ui.get_alpha() <= 0 then
            return
        end

        local text = menu.info.sidebar.text:get();
        if text:gsub(" ", "") == "" then text = _G.SCRIPT_NAME; end

        local speed = menu.info.sidebar.speed:get();
        local from, to = menu.info.sidebar.color:get("Outter")[1], menu.info.sidebar.color:get("Inner")[1]
        local animated = text_effects:animate(speed, from, to, text);
        ui.sidebar(animated, "🔮")
    end

    events.render(update);
end

local scope_overlay do
    local alpha = smoothy.new(0);
    local scope = smoothy.new(0);

    local ref = ui.find("Visuals", "World", "Main", "Override Zoom", "Scope Overlay")

    local function on_draw()
        local me = entity.get_local_player()

        if me == nil or not me:is_alive() then
            return
        end

        local weapon = me:get_player_weapon()

        if weapon == nil then
            return
        end
        
        local can_show_scope = menu.visuals.scope_overlay.switch:get();
        local is_scoped = me.m_bIsScoped

        alpha(.05, can_show_scope);
        scope(.05, can_show_scope and is_scoped);

        if alpha.value <= 0 then
            ref:override();
            return
        end

        ref:override("Remove All");

        local alpha = alpha.value * scope.value;

        local center = screen * 0.5

        local offset = menu.visuals.scope_overlay.gap:get() * screen.y * (1 / screen.y)
        local position = menu.visuals.scope_overlay.length:get() * screen.y * (1 / screen.y)

        offset = math.floor(offset)
        position = math.floor(position)

        local delta = position - offset

        local color_a = menu.visuals.scope_overlay.colors.main:get()
        local color_b = menu.visuals.scope_overlay.colors.edge:get()


        if menu.visuals.scope_overlay.options:get(2) then
            color_a = menu.visuals.scope_overlay.colors.edge:get();
            color_b = menu.visuals.scope_overlay.colors.main:get()
        end

        color_a.a = color_a.a * alpha; 
        color_b.a = color_b.a * alpha; 

        local rotation = 45;
        local should_rotate = menu.visuals.scope_overlay.options:get(1)
        if should_rotate and menu.visuals.scope_overlay.animation:get() and me.m_vecVelocity:length2d() >= 5 then
            rotation = globals.framecount % 360;
        end

        if should_rotate then
            render.push_rotation(rotation)
        end

        render.gradient(vector(center.x, center.y - offset + 1), vector(center.x + 1, center.y - position * alpha), color_a, color_a, color_b, color_b) -- up
        render.gradient(vector(center.x, center.y + offset), vector(center.x + 1, center.y + position * alpha), color_a, color_a, color_b, color_b) -- down
        render.gradient(vector(center.x - offset + 1, center.y), vector(center.x - offset + 1 - delta * alpha, center.y + 1), color_a, color_b, color_a, color_b) -- left
        render.gradient(vector(center.x + offset, center.y), vector(center.x + offset + delta * alpha + 1, center.y + 1), color_a, color_b, color_a, color_b) -- right

        if should_rotate then
            render.pop_rotation()
        end
    end

    events.render(on_draw)
end

local manual_arrows do
    local data = {
        ["Left"] = {
            text = menu.visuals.manual_arrows.symbols.left,
            size = vector(-10, 0),
            alpha = smoothy.new(0)
        },
        ["Right"] = {
            text = menu.visuals.manual_arrows.symbols.right,
            size = vector(12, 0),
            alpha = smoothy.new(0)
        },
        ["Forward"] = {
            text = menu.visuals.manual_arrows.symbols.forward,
            size = vector(0, -10),
            alpha = smoothy.new(0)  
        }
    }

    local function on_draw()
        local me = entity.get_local_player()

        if me == nil or not me:is_alive() then
            return
        end

        local center = render.screen_size() / 2
        local enabled = menu.visuals.manual_arrows.switch:get()
        local value = menu.antiaim.main.additional.manual_yaw.select:get()

        local font = ({
            ["Default"] = 1,
            ["Small"] = 2,
            ["Console"] = 3,
            ["Bold"] = 4
        })[menu.visuals.manual_arrows.font:get()];

        local accent = menu.visuals.manual_arrows.color:get();
        local offset = menu.visuals.manual_arrows.offset:get();

        local list = {
            ["Left"] = vector(-offset, 0),
            ["Right"] = vector(offset, 0),
            ["Forward"] = vector(0, -offset)
        }

        for i, ctx in pairs(data) do
            ctx.alpha(.04, value == i and enabled);

            if ctx.alpha.value <= 0 then goto continue end

            local alpha = ctx.alpha.value;
            if alpha > 0 then
                render.text(font, center + ctx.size + list[i], accent:alpha_modulate(alpha * accent.a), "c", ctx.text:get())
            end

            ::continue::
        end
    end

    events.render(on_draw)
end

local draw = {}; do
    draw.data = {};
    draw.icon = render.load_image_from_file('materials/panorama/images/icons/ui/bomb_c4.svg', vector(32, 32));
    draw.font = render.load_font("Calibri Bold", vector(25, 23.5, 0), "da");

    function draw.progress_bar(r, g, b, progress, height)
        local progress_height = height * progress;
        render.rect(vector(0, 0), vector(20, height), color(0, 0, 0, 120));
        render.rect(vector(1, (0 + progress_height) + 1), vector(19, ((((0 + progress_height) + 1) + height) - progress_height) - 3), color(r, g, b, 120));
    end

    function draw.indicator(color, text, pct, should_draw_bomb)
        draw.data[#draw.data + 1] = {
            clr = color, 
            text = text, 
            pct = pct or -1,
            should_draw_bomb = should_draw_bomb or false
        };
    end
end

local bomb = {}; do
    bomb.site = nil;
    bomb.plant_start_time = nil;
    bomb.planter = nil;
    
    local function on_reset()
        bomb.site = nil;
        bomb.planter = nil;
    end

    local function on_plant(event)
        local resource = entity.get_player_resource();

        if not resource then
            return
        end

        local a_center, b_center = resource.m_bombsiteCenterA, resource.m_bombsiteCenterB;
        local site_entity = entity.get(event.site);

        if not site_entity then
            return
        else
            local center = site_entity.m_vecMins:lerp(site_entity.m_vecMaxs, 0.5);

            bomb.site = center:distsqr(a_center) < center:distsqr(b_center) and "A" or "B";
            bomb.plant_start_time = globals.curtime;
            bomb.planter = entity.get(event.userid, true);
        end
    end
    
    function bomb.scale_damage(damage, armor)
        if armor > 0 then
            local reduced_damage = damage * 0.5;
            if armor < (damage - reduced_damage) * 0.5 then
                reduced_damage = damage - armor * 2;
            end;

            damage = reduced_damage;
        end;

        return damage;
    end

    events.bomb_beginplant(on_plant)
    events.bomb_abortplant(on_reset);
    events.bomb_planted(on_reset);
    events.round_start(on_reset);
    events.round_end(on_reset);
end

local skeet_indicators do
    local data = {};

    local function draw_indicator(text, color, should_draw_bomb, progress)
        table.insert(draw.data, {
            text = text,
            clr = color,
            should_draw_bomb = should_draw_bomb,
            pct = progress or -1
        })
    end

    local function get_lerp_time(entity)
        local v6 = 0
        local v7 = 0
        local v8 = 0
        local v10 = 0
        
        local net_channel = {
            [1] = utils.net_channel(),
            [2] = utils.net_channel()
        }
        
        if entity ~= nil and entity:is_alive() then
            net_channel[1] = utils.net_channel()
            net_channel[2] = net_channel[1]
        
            if net_channel[1] then
                v8 = net_channel[1].sequence_nr[0]
                v8 = net_channel[2].sequence_nr[1] + v8
        
                v6 = v8
        
                v10 = v6 / math.min(math.max(0.1, 0.001), 0.2)
                
                return math.clamp(-1.7014636e38, math.min(math.max(v10, 0), 1), v10)
            end
        end
    end

    local function get_value(ref)
        return ref:get() or ref:get_override()
    end

    local function draw_bomb_info(me, curtime)
        if not menu.visuals.skeet_indicators.bomb:get() then return end

        local bomb_entity = entity.get_entities(129)[1]
        if bomb_entity and bomb_entity.m_hBombDefuser ~= nil then
            local defuse_progress = 1 - (10 - (bomb_entity.m_flDefuseCountDown - curtime)) * 0.1
            if defuse_progress > 0 and defuse_progress < 1 then
                local color = bomb_entity.m_flC4Blow - curtime < bomb_entity.m_flDefuseCountDown - curtime 
                    and color(255, 0, 0, 200)
                    or color(44, 131, 52, 200)
                draw.progress_bar(color.r, color.g, color.b, 1 - defuse_progress, screen.y)
            end
        end

        if bomb.planter then
            local plant_progress = (curtime - bomb.plant_start_time) / 3.125
            if plant_progress > 0 and plant_progress < 1 and entity.get_game_rules().m_bBombPlanted ~= 1 then
                draw_indicator(bomb.site, color(251, 237, 117, 200), true, plant_progress)
            end
            return
        end

        local armor = me.m_ArmorValue
        local health = me.m_iHealth

        entity.get_entities("CPlantedC4", true, function(ctx)
            if ctx.m_bBombDefused then return end
            
            local blow_time = ctx.m_flC4Blow
            local site = ctx.m_nBombSite == 0 and "A" or "B"

            if blow_time - curtime >= 0 then
                draw_indicator(string.format("%s - %.1fs", site, blow_time - curtime), color(255, 255, 255, 200), true)

                if me:is_alive() then
                    local distance = me:get_eye_position():dist(ctx:get_origin())
                    local damage = bomb.scale_damage(
                        math.max(500 * math.exp(-((distance * distance) / ((1750 * 2) / 3) * (1750 / 3))), 0),
                        armor
                    )

                    if damage >= 1 then
                        if damage < health then
                            draw_indicator(string.format("-%d HP", damage), color(235, 236, 124, 200))
                        else
                            draw_indicator("FATAL", color(255, 0, 50, 200))
                        end
                    end
                end
            end
        end)
    end

    local function draw_features(me, is_alive)
        local features = menu.visuals.skeet_indicators.features
        local additional = menu.visuals.skeet_indicators.additional
        if #features:get() == 0 and #additional:get() == 0 then return end
        
        local features = {
            {
                text = "PING",
                condition = function() return features:get("Ping spike") and get_value(reference.ping_spike) > 0 and is_alive end,
                color = function()
                    local factor = get_lerp_time(me);
                    return color(255, 200):lerp(color(151, 175, 54, 200), factor)
                end
            },
            {
                text = "DUCK",
                condition = function() return features:get("Duck peek assist") and get_value(reference.antiaim.misc.fake_duck) end,
                color = color(255, 255, 255, 200)
            },
            {
                text = "OSAA", 
                condition = function() return features:get("On shot anti-aim") and get_value(reference.rage.main.hide_shots) and not get_value(reference.rage.main.double_tap) end,
                color = color(255, 255, 255, 200)
            },
            {
                text = "DT",
                condition = function() return features:get("Double tap") and get_value(reference.rage.main.double_tap) end,
                color = function() return rage.exploit:get() == 1 and color(255, 255, 255, 200) or color(255, 0, 50, 200) end
            },
            {
                text = "DA",
                condition = function() return additional:get("Dormant aimbot") and get_value(reference.rage.main.dormant_aimbot) end,
                color = color(255, 255, 255, 200)
            },
            {
                text = "SAFE",
                condition = function() return features:get("Force safe point") and get_value(reference.rage.selection.safe_points) == "Force" end,
                color = color(255, 255, 255, 200)
            },
            {
                text = "BODY",
                condition = function() return features:get("Force body aim") and get_value(reference.rage.selection.body_aim) == "Force" end,
                color = color(255, 255, 255, 200)
            },
            {
                text = "MD",
                condition = function() return features:get("Minimum damage override") and keybinds:get_state("Min. Damage")[2] end,
                color = color(255, 255, 255, 200)
            },
            {
                text = "H1TCHANCE",
                condition = function() return additional:get("Hitchance override") and keybinds:get_state("Hit Chance")[2] end,
                color = color(255, 255, 255, 200)
            },
            {
                text = "FS",
                condition = function() return features:get("Freestanding") and get_value(reference.antiaim.angles.freestanding) end,
                color = color(255, 255, 255, 200)
            }
        }

        for _, feature in ipairs(features) do
            if feature.condition() then
                local color = type(feature.color) == "function" and feature.color() or feature.color
                draw_indicator(feature.text, color)
            end
        end
    end

    local function draw_indicators()
        local position = vector(19, screen.y - 353)
        local add_y = 0
        
        for _, ctx in ipairs(draw.data) do
            if ctx.should_draw_bomb then
                ctx.text = "      \xE2\x80\x8A" .. ctx.text
            end

            local size = render.measure_text(draw.font, "d", ctx.text)
            size.y = size.y * 1.19

            render.gradient(
                position - vector(size.x, 4) + vector(0, add_y),
                position + vector(size.x, size.y) + vector(0, add_y),
                color(0, 0),
                color(0, 51),
                color(0, 0),
                color(0, 51)
            )

            render.gradient(
                position + vector(size.x + 0.5,  -4) + vector(0, add_y),
                position + vector(size.x * 1.5, size.y) + vector(0, add_y),
                color(0, 51),
                color(0, 0),
                color(0, 51),
                color(0, 0)
            )

            if ctx.pct ~= -1 then
                local circle_pos = vector(((position.x + 10) + size.x) + 20, ((position.y + add_y) + size.y * 0.5) - 2)
                render.circle_outline(circle_pos, color(0, 200), 10, 0, 1, 5)
                render.circle_outline(circle_pos, color(255, 200), 9, 0, ctx.pct, 3)
            end

            if ctx.should_draw_bomb then
                render.texture(draw.icon, vector(position.x + 11, ((position.y + 2) + add_y) - 7), ctx.clr)
            end

            render.text(draw.font, vector(position.x + 10, ((position.y + 2) + add_y)), ctx.clr, "d", ctx.text)

            add_y = add_y - (size.y + 12.5)
        end
    end

    local function on_draw()
        if not menu.visuals.skeet_indicators.switch:get() then return end
        local me = entity.get_local_player()
        if not me then return end

        local is_alive = me:is_alive()
        
        draw_features(me, is_alive)
        draw_bomb_info(me, globals.curtime)
        draw_indicators()
        
        draw.data = {}
    end

    events.render(on_draw)
end

local velocity_warning = {}; do
    velocity_warning.window = windows:new("velocity_warning", vector(screen.x / 2, screen.y * 0.2));

    local alpha = smoothy.new(0);
    local holding = smoothy.new(0);
    
    function velocity_warning.frame()
        local me = entity.get_local_player()
        if me == nil then return end

        local window = velocity_warning.window;

        local modifier = me.m_flVelocityModifier;

        local menu_check = ui.get_alpha() > 0;
        local alive_check = me:is_alive();
        local velocity_check = modifier < 1;
        

        local is_dragging = window:is_dragging();
        local can_show_warning = menu.visuals.velocity_warning.switch:get() and ((alive_check and velocity_check) or menu_check);

        alpha(.05, can_show_warning);
        holding(.5, can_show_warning and is_dragging and .6 or 1);

        if alpha.value <= 0 then return end

        if menu_check and (not velocity_check or not alive_check) then
            modifier = math.min(1, globals.tickcount % 200 / 150)
        end

        local alpha = alpha.value * holding.value;

        local bar_color = menu.visuals.velocity_warning.color:get();
        
        local position = window.position;
        local size = window.size + vector(0, 2);

        local text = ("Max velocity was reduced by %d%%"):format(modifier * 100)
        local text_size = render.measure_text(1, "", text)

        local bar_pos = position + vector(9, 24);
        local bar_size = vector(size.x, 4);

        render.text(1, 
            position + vector(19, 7), color(255, 255, 255, bar_color.a * alpha), 
            "", text
        )
        
        render.rect(bar_pos - vector(1, 1), bar_pos + bar_size + vector(1, 1), color(0, alpha * bar_color.a), 2)
        render.rect(bar_pos, bar_pos + vector(bar_size.x * alpha * modifier, bar_size.y), bar_color:alpha_modulate(bar_color.a * alpha), 2)

        window:update(vector(
            math.max(text_size.x + 15, bar_size.x), 
            text_size.y + bar_size.y + 25
        ), vector(10, -2))
    end

    events.render(velocity_warning.frame)
end


local hitmarker do
    local data = {
        time = globals.realtime,
        alpha = smoothy.new(0),
        wait_time = 0.4
    }; 
     
    local function aim_ack(ctx)
        if ctx.state ~= nil then return end
        local duration = menu.visuals.hitmarker.time:get() / 10;
        local time = globals.realtime + duration;
        local position = ctx.aim;
    
        data = {
            time = time,
            point = position,
            alpha = smoothy.new(0)
        }
    end


    local function on_draw()
        local me = entity.get_local_player();
        if me == nil then return end;
        
        local element = menu.visuals.hitmarker.select;
        local center = screen / 2;

        local colors = {
            menu.visuals.hitmarker.color:get("2D")[1],
            menu.visuals.hitmarker.color:get("3D")[1]
        }
        
        data.alpha(.025, globals.realtime <= data.time and me:is_alive());
        if data.alpha.value <= 0 then return end

        local pct = data.alpha.value;

        if element:get(1) then
            local accent = colors[1]:alpha_modulate(colors[1].a * pct);
           
            local offset = 5;
            local length = 10;

            render.line(center + vector(offset, offset), center + vector((length / screen.x) * screen.x, (length / screen.y * screen.y)), accent)
            render.line(center - vector(offset, -offset), center - vector((length / screen.x) * screen.x, -(length / screen.y) * screen.y), accent)

            render.line(center - vector(offset, offset), center - vector((length / screen.x) * screen.x, (length / screen.y) * screen.y), accent)
            render.line(center + vector(offset, -offset), center + vector((length / screen.x) * screen.x, -(length / screen.y) * screen.y), accent)
        end

        if element:get(2) then
            local accent = colors[2]:alpha_modulate(colors[2].a * pct);
            local point = data.point;

            if point == nil then
                return;
            end

            local position = point:to_screen()

            local size = 5

            if position and position.x then
                render.rect(position - vector(size, 0), position + vector(size, 0), accent)
                render.rect(position - vector(0, size), position + vector(0, size), accent)
            end
        end
    end

    events.aim_ack(aim_ack)
    events.render(on_draw)
end

local player_transparency do
    local function on_change(alpha)
        local me = entity.get_local_player();
        if me == nil or not me:is_alive() then return end
        if not menu.visuals.player_transparency.switch:get() then return end
        
        if me.m_bIsScoped or me.m_bResumeZoom then
            alpha = 59
        end
    end

    events.localplayer_transparency(on_change);
end

local damage_indicator = {} do
    damage_indicator.window = windows:new("damage_indicator", vector(screen.x * 0.51, screen.y * 0.51))

    local alpha = smoothy.new(0);
    local holding = smoothy.new(0);

    function damage_indicator.frame()
        local me = entity.get_local_player()
        if me == nil or not me:is_alive() then return end

        local window = damage_indicator.window
        local min_damage = keybinds:get_state("Min. Damage");

        local can_show_damage = (min_damage[2] or ui.get_alpha() > 0) and menu.visuals.damage_indicator.switch:get();

        alpha(.05, can_show_damage);
        holding(.05, can_show_damage and window:is_dragging() and .6 or 1);

        if alpha.value <= 0 then return end

        local alpha = alpha.value * holding.value;
        local position = window.position;

        local text = tostring(min_damage[1])
        local text_size = render.measure_text(1, nil, text) / 2

        render.text(1, position + vector(7, 1), color(255, 255 * alpha), nil, text)

        window:update(vector(
            math.max(text_size.x, 10), 
            text_size.y + 10)
        )
    end

    events.render(damage_indicator.frame)
end

--[[local legacy_desync do

    local sv_legacy_desync = cvar.sv_legacy_desync;

    local function shutdown()
        sv_legacy_desync:float(cvars:get_original(sv_legacy_desync), false)
    end

    local function on_createmove(e)
        local me = entity.get_local_player();
        if me == nil or not me:is_alive() then shutdown() return end
        if not menu.visuals.legacy_desync.switch:get() then return shutdown() end

        local weapon = me:get_player_weapon();
        if weapon == nil then shutdown() return end

        local last_shot_time = weapon.m_fLastShotTime;
        local is_shot = last_shot_time > me:get_simulation_time().old and last_shot_time <= me:get_simulation_time().current;
        sv_legacy_desync:float(is_shot and 0 or 1, true)
    end

    events.shutdown(shutdown);
    events.createmove(on_createmove)
end]]

local remove_sleeves do
    local thirdperson = ui.find("Visuals", "World", "Main", "Force Thirdperson");

    local function on_draw(e)
        local me = entity.get_local_player();
        if me == nil or not me:is_alive() then return end
        if not menu.visuals.remove_sleeves.switch:get() then return end
        if thirdperson:get() or thirdperson:get_override() then return end
        if e.name:find("sleeve") then return false end 

        return true;
    end

    events.draw_model(on_draw);
end

local fall_damage do
    local state = false

    local function trace(player, length)
        if not menu.misc.movement.fall_damage:get() then return false end
    
        local origin = player:get_origin()
        local pi = math.pi;
        
        for angle = 0, pi * 2, pi / 4 do
            local tr = utils.trace_line(origin, origin + vector(10 * math.cos(angle), 10 * math.sin(angle), -length), player)
            if tr.fraction < 1 - (1 / 128) then
                return true
            end
        end

        return false
    end

    local function createmove(e)
        if not menu.misc.movement.fall_damage:get() then return false end
        local me = entity.get_local_player()
        if me == nil or not me:is_alive() then return end
        local velocity = me.m_vecVelocity
        if velocity.z >= -500 then state = false return end

        e.in_duck = not trace(me, 15) and trace(me, 75)
    end

    events.createmove(createmove)
end

local fast_ladder do
    local function createmove(e)
        if not menu.misc.movement.fast_ladder:get() then return end
        if e.in_use then return end

        local me = entity.get_local_player()
        if me == nil or not me:is_alive() then return end
        if me.m_MoveType ~= 9 then return end
        
        local weapon = me:get_player_weapon()
        if weapon == nil or weapon.m_bPinPulled then return end

        if weapon.m_fThrowTime ~= nil and weapon.m_fThrowTime ~= 0 then return end


        if e.sidemove == 0 then
            e.view_angles.y = e.view_angles.y + 45;
        end;
        if e.in_forward and e.sidemove < 0 then
            e.view_angles.y = e.view_angles.y + 90;
        end;
        if e.in_back and e.sidemove > 0 then
            e.view_angles.y = e.view_angles.y + 90;
        end;
        e.in_moveleft = e.in_back;
        e.in_moveright = e.in_forward;
        if e.view_angles.x < 0 then
            e.view_angles.x = -45;
        end;
    end
    

    events.createmove(createmove)
end

local air_duck_collision do

    local function create_ctx(player)
        return player:simulate_movement(
            player.m_vecOrigin, player.m_vecVelocity, player.m_fFlags
        )
    end

    local function on_createmove(e)
        if not menu.misc.movement.air_duck_collision:get() then return false end
        local me = entity.get_local_player()
        if me == nil or not me:is_alive() then return end
        if me.m_MoveType == 9 or me.m_MoveType == 8 then return; end
        if e.in_duck then return end

        local flags = me.m_fFlags
        if bit.band(flags, bit.lshift(1, 0)) ~= 0 then return end

        local ctx = create_ctx(me)

        e.in_duck = true
        ctx:think(1)

        local hit_with_duck = (
            bit.band(ctx.flags, bit.lshift(1, 0)) == 0
            and ctx.did_hit_collision
        )

        local ctx = create_ctx(me)

        e.in_duck = false
        ctx:think(1)

        local hit_without_duck = (
            bit.band(ctx.flags, bit.lshift(1, 0)) == 0
            and ctx.did_hit_collision
        )

        if not hit_with_duck and hit_without_duck then
            e.in_duck = true
        end
    end

    events.createmove(on_createmove)
end

local edge_quick_stop do
    local function create_ctx(player)
        return player:simulate_movement(
            player.m_vecOrigin, player.m_vecVelocity, player.m_fFlags
        )
    end

    local function on_createmove(e)
        if not menu.misc.movement.edge_quick_stop:get() then return end
        local me = entity.get_local_player()
        if me == nil or not me:is_alive() then return end
        if me.m_MoveType == 9 or me.m_MoveType == 8 then return end

        local ctx = create_ctx(me);
        ctx:think(4);

        if ctx.velocity.z < 0 then
            e.block_movement = 2
        end
    end

    events.createmove(on_createmove)
end

pui.setup(menu);