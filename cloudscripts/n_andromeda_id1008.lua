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
end)()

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
end)()

local bomb = (function()
local results = {}

local c4_info =
{
    last_site = "",
    last_beep = 0,
    last_beep_diff = 1,

    planting_site = nil,
    planting_started_at = nil,
    planting_player = nil,
    planting_time = 3.125,

    mp_c4timer = cvar.mp_c4timer,

    reset = function(self, e)
        self.planting_site = nil
        self.planting_player = nil
    end,

    beep = function(self, c)
        self.last_beep_diff = math.clamp(globals.curtime - self.last_beep, 0, 1)
        self.last_beep = globals.curtime
    end,

    begin_plant = function(self, e)
        local player_resource = entity.get_player_resource()

        if not player_resource then
            return
        end

        local center_a, center_b =
            player_resource.m_bombsiteCenterA,
            player_resource.m_bombsiteCenterB

        local site = entity.get(e.site)

        if not site then
            return
        end

        local mins, maxs =
            site.m_vecMins, site.m_vecMaxs

        local center = mins:lerp(maxs, 0.5)
        local distance_a, distance_b = center:distsqr(center_a), center:distsqr(center_b)

        self.planting_site = distance_b > distance_a and "A" or "B"
        self.planting_started_at = globals.curtime
        self.planting_player = entity.get(e.userid, true)

        self.last_site = self.planting_site
    end,

    damage_apply_armor = function(self, damage, armor_value)
        local armor_ratio = 0.5
        local armor_bonus = 0.5

        if armor_value > 0 then
            local flNew = damage * armor_ratio
            local flArmor = (damage - flNew) * armor_bonus

            if flArmor > armor_value then
                flArmor = armor_value * (1 / armor_bonus)
                flNew = damage - flArmor
            end

            damage = flNew
        end

        return damage
    end,

    calculate_damage = function(self, from_player, other, armor_value)
        local eye_position = from_player:get_eye_position()
        local distance = eye_position:dist(other:get_origin())

        local damage, fatal = 500, false
        local radius = damage * 3.5

        damage = damage * math.exp(-((distance * distance) / ((radius * 2 / 3) * (radius / 3))))
        damage = math.floor(self:damage_apply_armor(math.max(damage, 0), armor_value))

        return damage
    end,

    get_active_bomb = function(self, from_player)
        local curtime = globals.curtime
        local from_player = from_player or entity.get_local_player()

        local armor_value = from_player.m_ArmorValue
        local health = from_player.m_iHealth

        if self.planting_player then
            local plant_percentage = (curtime - self.planting_started_at) / self.planting_time

            if plant_percentage > 0 and plant_percentage < 1 then
                local game_rules = entity.get_game_rules()

                if game_rules.m_bBombPlanted == 1 then
                    return
                end

                results = {
                    type = 1,
                    site = self.planting_site,
                    percentage = plant_percentage,
                    damage = self:calculate_damage(from_player, self.planting_player, armor_value)
                }
            end
        else

            entity.get_entities("CPlantedC4", true, function(c4)
                if c4.m_bBombDefused then
                    return
                end

                local explodes_at = c4.m_flC4Blow

                local site = c4.m_nBombSite == 0 and "A" or "B"
                local time_left = explodes_at - globals.curtime

                if time_left >= 0 then
                    local time_for_defuse = false
                    local barlength = -1
                    local defuselength = c4.m_flDefuseLength
                    local defusetimer = math.floor((c4.m_flDefuseCountDown - globals.curtime)*10) / 10
                    if defusetimer > 0 then
                        time_for_defuse = math.floor(time_left) > defusetimer
                        barlength = (((render.screen_size().y - 50) / defuselength) * (defusetimer))
                    end

                    local fatal = false
                    local damage = self:calculate_damage(from_player, c4, armor_value)

                    if from_player:is_alive() then
                        if damage >= 1 then
                            if damage >= health then
                                fatal = true
                            end
                        end
                    end

                    results = {
                        type = 2,
                        entity = c4,
                        from = from_player,
                        site = site,
                        damage = damage or -1,
                        defusetimer = defusetimer,
                        time_left = explodes_at - curtime,
                        time_for_defuse = time_for_defuse,
                        barlength = barlength,
                    }

                    return false
                end
            end)
        end
    end,
}

events.bomb_beginplant:set(function(e) c4_info:begin_plant(e) end)
events.bomb_abortplant:set(function() c4_info:reset() end)
events.bomb_planted:set(function() c4_info:reset() end)
events.round_start:set(function() c4_info:reset() end)

return results
end)()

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
end)()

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
end)()

local bit = require "bit"
local json = require "json"

local TICK_RATE = 64
local MAX_ROTATION = 180
local MIN_ROTATION = -180
local BODY_YAW_LIMIT = 60
local VELOCITY_THRESHOLD = 4
local DUCK_THRESHOLD = 0.5
local GROUND_TICKS_THRESHOLD = 4
local MAX_BRUTEFORCE_PHASES = 5
local BRUTEFORCE_RESET_TIME = 5.0
local MISS_DETECTION_RANGE = 150.0
local MISS_DETECTION_COOLDOWN = 0.5
local DMG_ANIMATION_SPEED = 0.1

pui.sidebar("\vAndromeda", "user-secret")

local COLORS = {
    accent = "\v",
    reset = "\r",
    icon = "\v\f"
}

local ICONS = {
    house = COLORS.icon .. "<house>" .. COLORS.reset,
    star = COLORS.icon .. "<star-christmas>" .. COLORS.reset,
    user = COLORS.icon .. "<user>" .. COLORS.reset,
    branch = COLORS.icon .. "<code-branch>" .. COLORS.reset,
    link = COLORS.icon .. "<link>" .. COLORS.reset,
    youtube = COLORS.icon .. "<youtube>" .. COLORS.reset,
    discord = COLORS.icon .. "<discord>" .. COLORS.reset,
    arrows_turn = COLORS.icon .. "<arrows-turn-to-dots>" .. COLORS.reset,
    arrows_dotted = COLORS.icon .. "<arrows-to-dotted-line>" .. COLORS.reset,
    gear = COLORS.icon .. "<gear>" .. COLORS.reset,
    folders = COLORS.icon .. "<folders>" .. COLORS.reset,
    star_shooting = COLORS.icon .. "<star-shooting>" .. COLORS.reset,
    pen_to_square = COLORS.icon .. "<pen-to-square>" .. COLORS.reset,
    wand_magic_sparkles = COLORS.icon .. "<wand-magic-sparkles>" .. COLORS.reset,
}

local refs = {
    pitch = pui.find("Aimbot", "Anti Aim", "Angles", "Pitch"),
    yaw = pui.find("Aimbot", "Anti Aim", "Angles", "Yaw", {
        base = "Base",
        offset = "Offset",
        avoid_backstab = "Avoid Backstab",
        hidden = "Hidden"
    }),
    yaw_modifier = pui.find("Aimbot", "Anti Aim", "Angles", "Yaw Modifier", {
        offset = "Offset"
    }),
    body_yaw = pui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw", {
        inverter = "Inverter",
        left_limit = "Left Limit",
        right_limit = "Right Limit",
        options = "Options",
        freestanding = "Freestanding"
    }),
    freestanding = pui.find("Aimbot", "Anti Aim", "Angles", "Freestanding", {
        disable_yaw_modifiers = "Disable Yaw Modifiers",
        body_freestanding = "Body Freestanding"
    }),
    slow_walk = pui.find("Aimbot", "Anti Aim", "Misc", "Slow Walk"),
    fake_duck = pui.find("Aimbot", "Anti Aim", "Misc", "Fake Duck"),
    legs_movement = pui.find("Aimbot", "Anti Aim", "Misc", "Leg Movement"),

    lag_options = pui.find("Aimbot", "Ragebot", "Main", "Double Tap", "Lag Options"),
    hide_shots_options = pui.find("Aimbot", "Ragebot", "Main", "Hide Shots", "Options"),
    doubletap = pui.find("Aimbot", "Ragebot", "Main", "Double Tap"),
    hide_shots = pui.find("Aimbot", "Ragebot", "Main", "Hide Shots"),
    minimum_damage = pui.find("Aimbot", "Ragebot", "Selection", "Min. Damage"),
    body_aim = pui.find("Aimbot", "Ragebot", "Safety", "Body Aim"),
    safe_point = pui.find("Aimbot", "Ragebot", "Safety", "Safe Points"),
    dormant_aimbot = pui.find("Aimbot", "Ragebot", "Main", "Enabled", "Dormant Aimbot"),

    field_of_view = pui.find("Visuals", "World", "Main", "Field of View"),
    override_zoom = pui.find("Visuals", "World", "Main", "Override Zoom", {
        force_viewmodel = "Force Viewmodel",
        scope_overlay = "Scope Overlay"
    }),

    fake_latency = pui.find("Miscellaneous", "Main", "Other", "Fake Latency"),
    air_strafe = pui.find("Miscellaneous", "Main", "Movement", "Air Strafe"),
    weapon_actions = pui.find("Miscellaneous", "Main", "Other", "Weapon Actions"),
}

local groups = {
    home = pui.create(ICONS.house, {
        {"main", "andromeda ~ \vuser", 1},
        {"configs", "andromeda ~ \vconfigs", 2}
    }),
    anti_aim = pui.create(ICONS.star, {
        {"main", "andromeda ~ \vmain", 1},
        {"direction", "andromeda ~ \vdirection", 1},
        {"bruteforce", "andromeda ~ \vbruteforce", 1},
        {"exploits", "andromeda ~ \vexploits manager", 1},
        {"builder", "andromeda ~ \vbuilder", 2},
        {"hidden", "andromeda ~ \vhidden settings", 2},
        {"ideal_tick", "andromeda ~ \videal tick", 2},
    }),
    other = pui.create(ICONS.star_shooting, {
        {"visuals", "andromeda ~ \vvisuals", 1},
        {"visuals_under", "##visuals_under", 1},
        {"misc", "andromeda ~ \vmisc", 2},
        {"movement", "##movement", 2},
        {"in_game", "##in_game", 2},
        {"view", "##view", 2},
    }),
}

local function console_print(text, color)
    if not text then return end
    print_raw("\a" .. color:to_hex() .. "Andromeda \aDEFAULT| " .. text)
end

local function format_percent(value)
    return value == 0 and "off" or value .. "%"
end

local function format_ticks(value)
    return value == 0 and "disabled" or value .. "t"
end

local function format_jitter_speed(value)
    return value < 2 and "default" or value .. "t"
end

local function format_value_or_disabled(value, suffix)
    return value < 1 and "disabled" or value .. suffix
end

local ctx = { } do
    ctx.smoothy = { } do
        ctx.smoothy.native_GetTimescale = utils.get_vfunc('engine.dll', 'VEngineClient014', 91, 'float(__thiscall*)(void*)')

        ctx.smoothy.to_pairs = {
            vector = { 'x', 'y', 'z' },
            imcolor = { 'r', 'g', 'b', 'a' }
        }

        local easing_fn = function(t, b, c, d)
            return c * t / d + b
        end

        ctx.smoothy.get_type = function(value)
            local val_type = type(value)

            if val_type == 'userdata' and value.__type then
                return string.lower(value.__type.name)
            end

            if val_type == 'boolean' then
                value = value and 1 or 0
            end

            return val_type
        end

        ctx.smoothy.copy_tables = function(destination, keysTable, valuesTable)
            valuesTable = valuesTable or keysTable
            local mt = getmetatable(keysTable)

            if mt and getmetatable(destination) == nil then
                setmetatable(destination, mt)
            end

            for k, v in pairs(keysTable) do
                if type(v) == 'table' then
                    destination[k] = ctx.smoothy.copy_tables({}, v, valuesTable[k])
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

        ctx.smoothy.resolve = function(easing_fn, previous, new, clock, duration)
            if type(new) == 'boolean' then new = new and 1 or 0 end
            if type(previous) == 'boolean' then previous = previous and 1 or 0 end

            
            if type(new) == 'string' then
                new = tonumber(new) or 0
            end

            if type(previous) == 'string' then
                previous = tonumber(previous) or 0
            end

            local result = easing_fn(clock, previous, new - previous, duration)

            if type(new) == 'number' then
                if math.abs(new - result) <= .001 then
                    result = new
                end

                if result % 1 < .0001 then
                    result = math.floor(result)
                elseif result % 1 > .9999 then
                    result = math.ceil(result)
                end
            end

            return result
        end

        ctx.smoothy.perform_easing = function(ntype, easing_fn, previous, new, clock, duration)
            if ctx.smoothy.to_pairs[ntype] then
                for _, key in ipairs(ctx.smoothy.to_pairs[ntype]) do
                    previous[key] = ctx.smoothy.perform_easing(
                        type(new[key]), easing_fn,
                        previous[key], new[key],
                        clock, duration
                    )
                end

                return previous
            end

            if ntype == 'table' then
                for k, v in pairs(new) do
                    previous[k] = previous[k] or v
                    previous[k] = ctx.smoothy.perform_easing(
                        type(v), easing_fn,
                        previous[k], v,
                        clock, duration
                    )
                end

                return previous
            end

            return ctx.smoothy.resolve(easing_fn, previous, new, clock, duration)
        end

        ctx.smoothy.adjusted_speed = nil
        ctx.smoothy.base_speed = 0.15
        ctx.smoothy._list = {}

        ctx.smoothy.new = function(name, new_value, speed, init)
            if name == nil then return new_value end

            if ctx.smoothy._list[name] == nil then
                local default_value

                if type(new_value) == 'userdata' then
                    if new_value.__type and string.lower(new_value.__type.name) == 'imcolor' then
                    default_value = color(new_value.r, new_value.g, new_value.b, new_value.a)
                    else
                        default_value = new_value:clone()
                    end
                elseif type(new_value) == 'boolean' then
                    default_value = new_value and 1 or 0
                else
                    default_value = new_value
                end

                ctx.smoothy._list[name] = init or default_value
            end

            local current = ctx.smoothy._list[name]

            if current == new_value then
                return new_value
            end

            local duration = speed or ctx.smoothy.base_speed
            local clock = globals.frametime / ctx.smoothy.native_GetTimescale()
            local value_type = ctx.smoothy.get_type(new_value)
            local current_type = ctx.smoothy.get_type(current)

            if ctx.smoothy.adjusted_speed then
                duration = duration * ctx.smoothy.adjusted_speed
            end

            if clock <= 0 or clock >= duration then
                if current_type == 'imcolor' or current_type == 'vector' then
                    ctx.smoothy._list[name] = new_value:clone()
                elseif current_type == 'table' then
                    ctx.smoothy.copy_tables(current, new_value)
                else
                    ctx.smoothy._list[name] = new_value
                end
            else
                ctx.smoothy._list[name] = ctx.smoothy.perform_easing(
                    current_type, easing_fn,
                    current, new_value,
                    clock, duration
                )
            end

            return ctx.smoothy._list[name]
        end

        ctx.smoothy.color_lerp = function(start, end_pos, time)
            if type(start) ~= "userdata" or type(end_pos) ~= "userdata" then
                return end_pos
            end

            local clock = globals.frametime / ctx.smoothy.native_GetTimescale()
            local duration = time

            local easing_fn = function(t, b, c, d)
                return c * t / d + b
            end

            local result = color(
                ctx.smoothy.resolve(easing_fn, start.r, end_pos.r, clock, duration),
                ctx.smoothy.resolve(easing_fn, start.g, end_pos.g, clock, duration),
                ctx.smoothy.resolve(easing_fn, start.b, end_pos.b, clock, duration),
                ctx.smoothy.resolve(easing_fn, start.a, end_pos.a, clock, duration)
            )

            return result
        end

        ctx.smoothy.reset = function(name)
            if name then
                ctx.smoothy._list[name] = nil
            else
                ctx.smoothy._list = {}
            end
        end
    end

    ctx.menu = { other = { visuals = { }, misc = { } } } do
        ctx.menu.neverlose_username = common.get_username():lower()

        ctx.menu.home = {}
        ctx.menu.home.welcome_back = groups.home.main:label(" " .. ICONS.user .. "    Welcome, " .. COLORS.accent .. ctx.menu.neverlose_username .. "!")
        ctx.menu.home.branch = groups.home.main:label(" " .. ICONS.branch .. "    Branch: " .. COLORS.accent .. "Imperial")

        ctx.menu.home.links = groups.home.main:label(ICONS.link .. "   Links: ")
        ctx.menu.home.youtube = groups.home.main:button(ICONS.youtube, function() end, true)
        ctx.menu.home.discord = groups.home.main:button(ICONS.discord, function() end, true)
        ctx.menu.home.nl_config = groups.home.main:button(COLORS.accent .. "NL" .. COLORS.reset .. " Config", function() end, true)

        ctx.menu.anti_aim = {}
        ctx.menu.anti_aim.section = groups.anti_aim.main:list("\n", {
                ICONS.gear .. "   Main",
            })

        ctx.menu.anti_aim.states_list = {
            "Shared", "Stand", "Move", "Air", "Air Crouch",
            "Crouch", "Crouch Move", "Slow-Motion", "Freestanding", "Manual Yaw"
        }

        ctx.menu.anti_aim.current_state = groups.anti_aim.builder:combo("\v\f<person>\r   Current " .. COLORS.accent .. "State", ctx.menu.anti_aim.states_list)

        ctx.menu.anti_aim.selected_state = groups.anti_aim.main:label("\v\f<triangle-exclamation>\r   Selected state: \v" .. ctx.menu.anti_aim.current_state:get())

        ctx.menu.anti_aim.current_state:set_callback(function(item)
            ctx.menu.anti_aim.selected_state:name("\v\f<triangle-exclamation>\r   Selected state: \v" .. item:get())
        end)

        ctx.menu.anti_aim.manual_yaw = groups.anti_aim.direction:combo(ICONS.arrows_turn .. "   Manual Yaw", {"Disabled", "Left", "Right", "Forward"})
        ctx.menu.anti_aim.freestanding = groups.anti_aim.direction:switch(ICONS.arrows_dotted .. "   Freestanding", false, function(gear)
                return {
                    disable_yaw_modifiers = gear:switch("Disable Yaw Modifiers", false),
                    body_freestanding = gear:switch("Body Freestanding", false),
                }
            end)
        ctx.menu.anti_aim.avoid_backstab = groups.anti_aim.direction:switch("\v\f<knife>\r   Avoid Backstab")

        ctx.menu.anti_aim.tweaks = groups.anti_aim.direction:selectable("\v\f<solar-system>\r   Tweaks", {"Warmup AA", "Safe-Head"})

        ctx.menu.anti_aim.safe_head_triggers = groups.anti_aim.direction:selectable("\v[s-h]\r Triggers", {"Knife", "Taser", "Above Enemy"})
        ctx.menu.anti_aim.height_difference = groups.anti_aim.direction:slider("\v[s-h]\r Height Difference", 1, 200, 64, 1, "u")

        ctx.menu.anti_aim.anti_bruteforce = groups.anti_aim.bruteforce:switch("\v\f<sensor-fire>\r   Anti-Bruteforce", false, function(gear)
                return {
                    detection_range = gear:slider("Detection Range", 50, 300, 150, 1, "u"),
                    detection_cooldown = gear:slider("Detection Cooldown", 0.1, 2.0, 0.5, 0.1, "s"),
                    custom_offsets = gear:switch("Custom Phase Offsets", false),
                }
            end)

        ctx.menu.anti_aim.builder = { }

        ctx.menu.anti_aim.custom_phase_offsets = {}
        ctx.menu.anti_aim.custom_phase_offsets.phase_1 = groups.anti_aim.bruteforce:slider("\v\f<angle>\r   Phase 1 Offset", -180, 180, 25, 1, "°")
        ctx.menu.anti_aim.custom_phase_offsets.phase_2 = groups.anti_aim.bruteforce:slider("\v\f<angle>\r   Phase 2 Offset", -180, 180, -15, 1, "°")
        ctx.menu.anti_aim.custom_phase_offsets.phase_3 = groups.anti_aim.bruteforce:slider("\v\f<angle>\r   Phase 3 Offset", -180, 180, 40, 1, "°")
        ctx.menu.anti_aim.custom_phase_offsets.phase_4 = groups.anti_aim.bruteforce:slider("\v\f<angle>\r   Phase 4 Offset", -180, 180, -35, 1, "°")
        ctx.menu.anti_aim.custom_phase_offsets.phase_5 = groups.anti_aim.bruteforce:slider("\v\f<angle>\r   Phase 5 Offset", -180, 180, 0, 1, "°")

        ctx.menu.other.visuals.watermark = groups.other.visuals:label(ICONS.pen_to_square .. "   Watermark", function(gear)
                return {
                    style = gear:combo("Style", {"Classic", "Gradient"}),
                    rainbow = gear:switch("Rainbow Mode", true),
                    rainbow_speed = gear:slider("Rainbow Speed", 1, 100, 40, 1, "%"),
                    rainbow_saturation = gear:slider("Rainbow Saturation", 0, 100, 100, 1, "%"),
                    rainbow_brightness = gear:slider("Rainbow Brightness", 0, 100, 100, 1, "%"),
                    background_color = gear:color_picker("Background", color(17, 17, 17, 170)),
                    accent_color = gear:color_picker("Accent", color(124, 193, 21, 255))
                }
            end)

        ctx.menu.other.visuals.centered_indicators = groups.other.visuals:switch(ICONS.wand_magic_sparkles .. "   Centered Indicators", false, function(gear)
                return {
                    centered_indicators_color = gear:color_picker("Accent Color", color(255, 100, 255, 255)),
                    offset = gear:slider("Vertical Offset", -50, 50, 0, 1, "px"),
                }
            end)

        ctx.menu.other.visuals.damage_indicator = groups.other.visuals:switch("\v\f<arrow-up-9-1>\r   Damage Indicator", false, function(gear)
                return {
                    only_when_overrided = gear:switch("Only When Overrided", false),
                    select_font = gear:combo("Damage Font", {"Verdana", "Pixel", "Console", "Bold"})
                }
            end)

        ctx.menu.other.visuals.feature_indicators = groups.other.visuals:switch("\v\f<moon>\r   Feature Indicators", false, function(gear)
                return {
                    enabled_indicators = gear:selectable("Select", {"DT", "HS", "DUCK", "SP", "BODY", "MD", "FS", "BOMB"}),
                }
            end)

        ctx.menu.other.visuals.aimbot_logs = groups.other.visuals:switch(ICONS.wand_magic_sparkles .. "   Aimbot Logs", true, function(gear)
                return {
                    output = gear:selectable("Output", {"Console", "Event", "Notify"}),
                    event_style = gear:combo("Event Style", {"Default", "Render"}),
                    max_logs = gear:slider("Max Logs", 1, 15, 8, 1, ""),
                    time = gear:slider("Time", 1, 10, 5, 1, "s"),
                    hit_color = gear:color_picker("Hit Color", color(124, 195, 13, 255)),
                    miss_color = gear:color_picker("Miss Color", color(255, 50, 50, 255)),
                }
            end)

        ctx.menu.other.visuals.quick_knife_switch = groups.other.visuals_under:switch("\v\f<gun>\r   Quick Knife Switch", false)

        ctx.menu.other.misc.section = groups.other.misc:list("\n", {
                "\v\f<sensor-on>\r   Movement",
                "\v\f<square-exclamation>\r     In-Game",
                "\v\f<users-viewfinder>\r   View",
            })

        ctx.menu.other.misc.movement = {}

        ctx.menu.other.misc.movement.fast_ladder = groups.other.movement:switch("\v\f<water-ladder>\r   Fast Ladder", false)
        ctx.menu.other.misc.movement.no_fall_damage = groups.other.movement:switch("\v\f<person-falling>\r   No Fall Damage", false)
        ctx.menu.other.misc.movement.super_toss = groups.other.movement:switch("\v\f<bomb>\r   Super Toss", false)

        ctx.menu.other.misc.in_game = {}

        ctx.menu.other.misc.in_game.trashtalk = groups.other.movement:switch("\v\f<face-angry>\r   Trashtalk", false)
        ctx.menu.other.misc.in_game.clantag = groups.other.movement:switch("\v\f<tag>\r   Clantag", false)
        ctx.menu.other.misc.in_game.ping_unlocker = groups.other.movement:switch("\v\f<wifi>\r   Ping Unlocker", false, function(gear)
                return {
                    ping_amount = gear:slider("Amount", 1, 200, 1, 1, "ms")
                }
            end)

        ctx.menu.other.misc.view = {}

        ctx.menu.other.misc.view.aspect_ratio = groups.other.movement:switch("\v\f<desktop>\r   Aspect Ratio", false, function(gear)
                return {
                    ratio_amount = gear:slider("Ratio", 1, 200, 133, 0.01),
                    ratio_3_2 = gear:button("3:2", function()
                    ctx.menu.other.misc.view.aspect_ratio.ratio_amount:set(150)
                    end, true),
                    ratio_5_4 = gear:button("5:4", function()
                    ctx.menu.other.misc.view.aspect_ratio.ratio_amount:set(125)
                    end, true),
                    ratio_4_3 = gear:button("4:3", function()
                    ctx.menu.other.misc.view.aspect_ratio.ratio_amount:set(133)
                    end, true),
                    ratio_16_9 = gear:button("16:9", function()
                    ctx.menu.other.misc.view.aspect_ratio.ratio_amount:set(180)
                    end, true),
                    ratio_16_10 = gear:button("16:10", function()
                    ctx.menu.other.misc.view.aspect_ratio.ratio_amount:set(160)
                    end, true)
                }
            end)

        ctx.menu.other.misc.view.viewmodel = groups.other.movement:switch("\v\f<hand>\r   Viewmodel", false, function(gear)
                return {
                    viewmodel_fov = gear:slider("Fov", -10000, 10000, 6800, 0.01),
                    viewmodel_x = gear:slider("X", -1000, 1000, 250, 0.01),
                    viewmodel_y = gear:slider("Y", -2000, 2000, 0, 0.01),
                    viewmodel_z = gear:slider("Z", -1000, 1000, -150, 0.01),
                    viewmodel_reset = gear:button("Reset", function()
                    ctx.menu.other.misc.view.viewmodel.viewmodel_fov:set(6800)
                    ctx.menu.other.misc.view.viewmodel.viewmodel_x:set(250)
                    ctx.menu.other.misc.view.viewmodel.viewmodel_y:set(0)
                    ctx.menu.other.misc.view.viewmodel.viewmodel_z:set(-150)
                    end, true)
                }
            end)

        ctx.menu.create_state_controls = function(state_name, index)
            return {
                override = groups.anti_aim.builder:switch("\v\f<toggle-on>\r   Override " .. COLORS.accent .. state_name),
                yaw = groups.anti_aim.builder:slider("\v\f<arrows-left-right>\r   Yaw " .. COLORS.accent .. "Offset" .. COLORS.reset, MIN_ROTATION, MAX_ROTATION, 0, 1, "°"),
                jitter_mode = groups.anti_aim.builder:combo("\v\f<fire>\r   Jitter Mode ", {"Default", "Andromeda"}),
                yaw_seperation = groups.anti_aim.builder:slider("\v!\r  Offset ~ " .. COLORS.accent .. "Separation" .. COLORS.reset, MIN_ROTATION, MAX_ROTATION, 0, 1, "°"),
                yaw_warp = groups.anti_aim.builder:slider("\v!\r  Offset ~ " .. COLORS.accent .. "Warp" .. COLORS.reset, MIN_ROTATION, MAX_ROTATION, 0, 1, "°"),
                frequent_yaw = groups.anti_aim.builder:switch("\v\f<code-compare>\r   Frequent Yaw", false, function(gear)
                    return {
                        amplitude = gear:slider("Amplitude", 1, 100, 35, 1, "°"),
                        frequency = gear:slider("Frequency", 1, 20, 5, 1, ""),
                    }
                end),
                yaw_spin = groups.anti_aim.builder:switch("\v\f<arrows-spin>\r   Yaw " .. COLORS.accent .. "Spin", false, function(gear)
                    return {
                        speed = gear:slider("Speed", 1, 100, 20, 1, "°/t"),
                        smooth = gear:switch("Smooth", false)
                    }
                end),
                randomization = groups.anti_aim.builder:switch("Yaw ~ " .. COLORS.accent .. "Randomization" .. COLORS.reset, false, function(gear)
                    return {
                        randomization_value = gear:slider("Value", 0, 100, 0, 1, function(self)
                            return self < 1 and "Disabled" or self .. "%"
                        end)
                    }
                end),
                minimum_yaw = groups.anti_aim.builder:slider("\v\f<minus>\r  Yaw ~ " .. COLORS.accent .. "Minimum" .. COLORS.reset, MIN_ROTATION, MAX_ROTATION, 0, 1, "°"),
                maximum_yaw = groups.anti_aim.builder:slider("\v\f<plus>\r  Yaw ~ " .. COLORS.accent .. "Maximum" .. COLORS.reset, MIN_ROTATION, MAX_ROTATION, 0, 1, "°"),
                step_size = groups.anti_aim.builder:slider("\v\f<spinner>\r  Yaw ~ " .. COLORS.accent .. "Step" .. COLORS.reset, 1, 50, 15, 1, "step"),
                anomaly_yaw = groups.anti_aim.builder:switch("\v\f<bug>\r  Yaw ~ " .. COLORS.accent .. "Anomaly" .. COLORS.reset),
                body_yaw = groups.anti_aim.builder:combo("\v\f<arrows-to-eye>\r   Body Yaw", {"Off", "Static", "Jitter", "Breaker"}, function(gear)
                    return {
                        delay_type = gear:combo("Jitter Type", {"Default", "Progressive", "Adaptive", "Dynamic", "Oscillating"}),
                        jitter_speed = gear:slider("Jitter Speed", 1, 20, 1, 1, format_jitter_speed),
                        min_speed = gear:slider("Min Speed", 1, 20, 1, 1, format_jitter_speed),
                        max_speed = gear:slider("Max Speed", 2, 20, 8, 1, format_jitter_speed),
                        hold_ticks = gear:slider("Hold Ticks", 0, 50, 0, 1, function(self)
                            return format_value_or_disabled(self, "t")
                        end),
                        randomization = gear:slider("Randomization", 0, 10, 0, 1, function(self)
                            return format_value_or_disabled(self, "t")
                        end),
                    }
                end),
                force_defensive = groups.anti_aim.builder:switch("\v\f<eye-slash>\r   Force Defensive"),
                hidden_pitch = groups.anti_aim.hidden:switch("\v\f<arrow-up-right-and-arrow-down-left-from-center>\r   Hidden " .. COLORS.accent .. "Pitch", false, function(gear)
                    return {
                        select_type = gear:combo("Type", {"Off", "Up", "Down", "Random", "Custom", "Sway"}),
                        custom = gear:slider("Custom", -89, 89, 0, 1, "°"),
                        min_amount = gear:slider("Min Amount", -89, 89, -35, 1, "°"),
                        max_amount = gear:slider("Max Amount", -89, 89, 35, 1, "°"),
                        sway_speed = gear:slider("Sway Speed", 1, 10, 3, 1, ""),
                        sway_min = gear:slider("Sway Min", -89, 89, -60, 1, "°"),
                        sway_max = gear:slider("Sway Max", -89, 89, 60, 1, "°"),
                    }
                end),
                hidden_yaw = groups.anti_aim.hidden:switch("\v\f<arrows-retweet>\r   Hidden " .. COLORS.accent .. "Yaw", false, function(gear)
                    return {
                        select_type = gear:combo("Type", {"Static", "Jitter", "Spin", "Random", "Opposite", "Distortion"}),
                        amount = gear:slider("Amount", MIN_ROTATION, MAX_ROTATION, 0, 1, "°"),
                        min_amount = gear:slider("Min Amount", MIN_ROTATION, MAX_ROTATION, -35, 1, "°"),
                        max_amount = gear:slider("Max Amount", MIN_ROTATION, MAX_ROTATION, 35, 1, "°"),
                        speed = gear:slider("Speed", 1, 100, 10, 1, "°"),
                        left_value = gear:slider("Left Value", MIN_ROTATION, MAX_ROTATION, -120, 1, "°"),
                        right_value = gear:slider("Right Value", MIN_ROTATION, MAX_ROTATION, 120, 1, "°"),
                        delay = gear:slider("Delay", 1, 20, 1, 1, format_jitter_speed),
                        distortion_range = gear:slider("Range", 10, 180, 90, 1, "°"),
                        distortion_frequency = gear:slider("Frequency", 1, 100, 25, 1, "%"),
                        distortion_step = gear:slider("Step", 1, 30, 5, 1, "°")
                    }
                end),
            }
        end

        for i = 1, #ctx.menu.anti_aim.states_list do
            local state_name = ctx.menu.anti_aim.states_list[i]
            ctx.menu.anti_aim.builder[i] = ctx.menu.create_state_controls(state_name, i)
        end

        ctx.menu.setup_dependencies = function()
            for i = 1, #ctx.menu.anti_aim.states_list do
                local current = ctx.menu.anti_aim.builder[i]

                local is_overrided = {
                    current.override,
                    function() return i == 1 or current.override:get() end
                }
                local is_state = { ctx.menu.anti_aim.current_state, ctx.menu.anti_aim.states_list[i] }
                local is_default_jitter_mode = { current.jitter_mode, "Default" }
                local is_andromeda_jitter_mode = { current.jitter_mode, "Andromeda" }
                local is_randomization = { current.randomization, true }
                local is_spin = { current.yaw_spin, true }
                local is_hidden_yaw = { current.hidden_yaw, true }
                local is_hidden_pitch = { current.hidden_pitch, true }
                local is_hidden_pitch_custom = { current.hidden_pitch.select_type, function() return current.hidden_pitch.select_type:get() == "Custom" end }
                local is_jitter = { current.body_yaw, "Jitter" }
                local is_not_default_delay = {
                    current.body_yaw.delay_type,
                    function() return current.body_yaw.delay_type:get() ~= "Default" end
                }

                ctx.menu.apply_dependencies(current, is_state, is_default_jitter_mode, is_andromeda_jitter_mode, is_overrided, is_randomization, is_spin, is_hidden_yaw, is_hidden_pitch, is_hidden_pitch_custom, is_jitter, is_not_default_delay, i, is_default_jitter, is_advanced_jitter)
            end

            ctx.menu.setup_bruteforce_dependencies()
            ctx.menu.setup_visual_dependencies()
            ctx.menu.setup_misc_dependencies()
        end

        ctx.menu.setup_visual_dependencies = function()
            
            local is_centered_indicators_enabled = { ctx.menu.other.visuals.centered_indicators, true }
            ctx.menu.other.visuals.centered_indicators.offset:depend(is_centered_indicators_enabled)
            ctx.menu.other.visuals.centered_indicators.centered_indicators_color:depend(is_centered_indicators_enabled)

            local is_damage_indicator_enabled = { ctx.menu.other.visuals.damage_indicator, true }
            ctx.menu.other.visuals.damage_indicator.only_when_overrided:depend(is_damage_indicator_enabled)
            ctx.menu.other.visuals.damage_indicator.select_font:depend(is_damage_indicator_enabled)

            
            local is_feature_indicators_enabled = { ctx.menu.other.visuals.feature_indicators, true }
            ctx.menu.other.visuals.feature_indicators.enabled_indicators:depend(is_feature_indicators_enabled)

            
            local is_aimbot_logs_enabled = { ctx.menu.other.visuals.aimbot_logs, true }
            local is_event = { ctx.menu.other.visuals.aimbot_logs.output, "Event" }

            ctx.menu.other.visuals.aimbot_logs.output:depend(is_aimbot_logs_enabled)
            ctx.menu.other.visuals.aimbot_logs.event_style:depend(is_aimbot_logs_enabled, is_event)
            ctx.menu.other.visuals.aimbot_logs.max_logs:depend(is_aimbot_logs_enabled)
            ctx.menu.other.visuals.aimbot_logs.time:depend(is_aimbot_logs_enabled)
            ctx.menu.other.visuals.aimbot_logs.hit_color:depend(is_aimbot_logs_enabled)
            ctx.menu.other.visuals.aimbot_logs.miss_color:depend(is_aimbot_logs_enabled)

            
            local is_rainbow_mode_enabled = { ctx.menu.other.visuals.watermark.rainbow, true }
            ctx.menu.other.visuals.watermark.rainbow_speed:depend(is_rainbow_mode_enabled)
            ctx.menu.other.visuals.watermark.rainbow_saturation:depend(is_rainbow_mode_enabled)
            ctx.menu.other.visuals.watermark.rainbow_brightness:depend(is_rainbow_mode_enabled)
        end

        ctx.menu.setup_misc_dependencies = function()
            
            local is_movement_section_selected = { ctx.menu.other.misc.section, 1 }
            local is_in_game_section_selected = { ctx.menu.other.misc.section, 2 }
            local is_view_section_selected = { ctx.menu.other.misc.section, 3 }

            
            local is_fast_ladder_enabled = { ctx.menu.other.misc.movement.fast_ladder, true }
            local is_no_fall_damage_enabled = { ctx.menu.other.misc.movement.no_fall_damage, true }
            local is_super_toss_enabled = { ctx.menu.other.misc.movement.super_toss, true }

            ctx.menu.other.misc.movement.fast_ladder:depend(is_movement_section_selected)
            ctx.menu.other.misc.movement.no_fall_damage:depend(is_movement_section_selected)
            ctx.menu.other.misc.movement.super_toss:depend(is_movement_section_selected)

            
            local is_trashtalk_enabled = { ctx.menu.other.misc.in_game.trashtalk, true }
            local is_clantag_enabled = { ctx.menu.other.misc.in_game.clantag, true }
            local is_ping_unlocker_enabled = { ctx.menu.other.misc.in_game.ping_unlocker, true }

            ctx.menu.other.misc.in_game.trashtalk:depend(is_in_game_section_selected)
            ctx.menu.other.misc.in_game.clantag:depend(is_in_game_section_selected)
            ctx.menu.other.misc.in_game.ping_unlocker:depend(is_in_game_section_selected)
            ctx.menu.other.misc.in_game.ping_unlocker.ping_amount:depend(is_ping_unlocker_enabled, is_in_game_section_selected)

            
            local is_aspect_ratio_enabled = { ctx.menu.other.misc.view.aspect_ratio, true }
            local is_viewmodel_enabled = { ctx.menu.other.misc.view.viewmodel, true }

            ctx.menu.other.misc.view.aspect_ratio:depend(is_view_section_selected)
            ctx.menu.other.misc.view.viewmodel:depend(is_view_section_selected)

            ctx.menu.other.misc.view.aspect_ratio.ratio_amount:depend(is_aspect_ratio_enabled, is_view_section_selected)
            ctx.menu.other.misc.view.aspect_ratio.ratio_3_2:depend(is_aspect_ratio_enabled, is_view_section_selected)
            ctx.menu.other.misc.view.aspect_ratio.ratio_5_4:depend(is_aspect_ratio_enabled, is_view_section_selected)
            ctx.menu.other.misc.view.aspect_ratio.ratio_4_3:depend(is_aspect_ratio_enabled, is_view_section_selected)
            ctx.menu.other.misc.view.aspect_ratio.ratio_16_9:depend(is_aspect_ratio_enabled, is_view_section_selected)
            ctx.menu.other.misc.view.aspect_ratio.ratio_16_10:depend(is_aspect_ratio_enabled, is_view_section_selected)

            ctx.menu.other.misc.view.viewmodel.viewmodel_fov:depend(is_viewmodel_enabled, is_view_section_selected)
            ctx.menu.other.misc.view.viewmodel.viewmodel_x:depend(is_viewmodel_enabled, is_view_section_selected)
            ctx.menu.other.misc.view.viewmodel.viewmodel_y:depend(is_viewmodel_enabled, is_view_section_selected)
            ctx.menu.other.misc.view.viewmodel.viewmodel_z:depend(is_viewmodel_enabled, is_view_section_selected)
            ctx.menu.other.misc.view.viewmodel.viewmodel_reset:depend(is_viewmodel_enabled, is_view_section_selected)
        end

        ctx.menu.setup_bruteforce_dependencies = function()
            local is_anti_bruteforce_enabled = { ctx.menu.anti_aim.anti_bruteforce, true }
            local is_custom_offsets_enabled = { ctx.menu.anti_aim.anti_bruteforce.custom_offsets, true }

            ctx.menu.anti_aim.anti_bruteforce.detection_range:depend(is_anti_bruteforce_enabled)
            ctx.menu.anti_aim.anti_bruteforce.detection_cooldown:depend(is_anti_bruteforce_enabled)
            ctx.menu.anti_aim.anti_bruteforce.custom_offsets:depend(is_anti_bruteforce_enabled)

            ctx.menu.anti_aim.custom_phase_offsets.phase_1:depend(is_anti_bruteforce_enabled, is_custom_offsets_enabled)
            ctx.menu.anti_aim.custom_phase_offsets.phase_2:depend(is_anti_bruteforce_enabled, is_custom_offsets_enabled)
            ctx.menu.anti_aim.custom_phase_offsets.phase_3:depend(is_anti_bruteforce_enabled, is_custom_offsets_enabled)
            ctx.menu.anti_aim.custom_phase_offsets.phase_4:depend(is_anti_bruteforce_enabled, is_custom_offsets_enabled)
            ctx.menu.anti_aim.custom_phase_offsets.phase_5:depend(is_anti_bruteforce_enabled, is_custom_offsets_enabled)
        end

        ctx.menu.apply_dependencies = function(current, is_state, is_default_jitter_mode, is_andromeda_jitter_mode, is_overrided, is_randomization, is_spin, is_hidden_yaw, is_hidden_pitch, is_hidden_pitch_custom, is_jitter, is_not_default_delay, index, is_default_jitter, is_advanced_jitter)
            local dependencies = {
                {current.override, {is_state, {current.override, function() return index ~= 1 end}}},

                {current.yaw, {is_state, is_overrided}},

                {current.jitter_mode, {is_state, is_overrided}},

                {current.yaw_seperation, {is_state, is_overrided, is_default_jitter_mode}},
                {current.yaw_warp, {is_state, is_overrided, is_default_jitter_mode}},

                {current.frequent_yaw, {is_state, is_overrided, is_default_jitter_mode}},
                {current.frequent_yaw.amplitude, {is_state, is_overrided, is_default_jitter_mode, {current.frequent_yaw, function() return current.frequent_yaw:get() end}}},
                {current.frequent_yaw.frequency, {is_state, is_overrided, is_default_jitter_mode, {current.frequent_yaw, function() return current.frequent_yaw:get() end}}},

                {current.yaw_spin, {is_state, is_overrided, is_default_jitter_mode}},
                {current.yaw_spin.speed, {is_state, is_overrided, is_spin, is_default_jitter_mode}},
                {current.yaw_spin.smooth, {is_state, is_overrided, is_spin, is_default_jitter_mode}},

                {current.randomization, {is_state, is_overrided, is_default_jitter_mode}},
                {current.randomization.randomization_value, {is_state, is_overrided, is_randomization, is_default_jitter_mode}},

                {current.minimum_yaw, {is_state, is_overrided, is_andromeda_jitter_mode}},
                {current.maximum_yaw, {is_state, is_overrided, is_andromeda_jitter_mode}},
                {current.step_size, {is_state, is_overrided, is_andromeda_jitter_mode}},
                {current.anomaly_yaw, {is_state, is_overrided, is_andromeda_jitter_mode}},

                {current.hidden_yaw, {is_state, is_overrided}},
                {current.hidden_yaw.select_type, {is_state, is_overrided, is_hidden_yaw}},
                {current.hidden_yaw.amount, {is_state, is_overrided, is_hidden_yaw, {current.hidden_yaw.select_type, function() return current.hidden_yaw.select_type:get() == "Static" end}}},
                {current.hidden_yaw.min_amount, {is_state, is_overrided, is_hidden_yaw, {current.hidden_yaw.select_type, function() return current.hidden_yaw.select_type:get() == "Random" end}}},
                {current.hidden_yaw.max_amount, {is_state, is_overrided, is_hidden_yaw, {current.hidden_yaw.select_type, function() return current.hidden_yaw.select_type:get() == "Random" end}}},
                {current.hidden_yaw.speed, {is_state, is_overrided, is_hidden_yaw, {current.hidden_yaw.select_type, function() return current.hidden_yaw.select_type:get() == "Spin" end}}},
                {current.hidden_yaw.left_value, {is_state, is_overrided, is_hidden_yaw, {current.hidden_yaw.select_type, function() return current.hidden_yaw.select_type:get() == "Jitter" end}}},
                {current.hidden_yaw.right_value, {is_state, is_overrided, is_hidden_yaw, {current.hidden_yaw.select_type, function() return current.hidden_yaw.select_type:get() == "Jitter" end}}},
                {current.hidden_yaw.delay, {is_state, is_overrided, is_hidden_yaw, {current.hidden_yaw.select_type, function() return current.hidden_yaw.select_type:get() == "Jitter" end}}},
                {current.hidden_yaw.distortion_range, {is_state, is_overrided, is_hidden_yaw, {current.hidden_yaw.select_type, function() return current.hidden_yaw.select_type:get() == "Distortion" end}}},
                {current.hidden_yaw.distortion_frequency, {is_state, is_overrided, is_hidden_yaw, {current.hidden_yaw.select_type, function() return current.hidden_yaw.select_type:get() == "Distortion" end}}},
                {current.hidden_yaw.distortion_step, {is_state, is_overrided, is_hidden_yaw, {current.hidden_yaw.select_type, function() return current.hidden_yaw.select_type:get() == "Distortion" end}}},

                {current.hidden_pitch, {is_state, is_overrided}},
                {current.hidden_pitch.select_type, {is_state, is_overrided, is_hidden_pitch}},
                {current.hidden_pitch.custom, {is_state, is_overrided, is_hidden_pitch, is_hidden_pitch_custom}},
                {current.hidden_pitch.min_amount, {is_state, is_overrided, is_hidden_pitch, {current.hidden_pitch.select_type, function() return current.hidden_pitch.select_type:get() == "Random" end}}},
                {current.hidden_pitch.max_amount, {is_state, is_overrided, is_hidden_pitch, {current.hidden_pitch.select_type, function() return current.hidden_pitch.select_type:get() == "Random" end}}},
                {current.hidden_pitch.sway_speed, {is_state, is_overrided, is_hidden_pitch, {current.hidden_pitch.select_type, function() return current.hidden_pitch.select_type:get() == "Sway" end}}},
                {current.hidden_pitch.sway_min, {is_state, is_overrided, is_hidden_pitch, {current.hidden_pitch.select_type, function() return current.hidden_pitch.select_type:get() == "Sway" end}}},
                {current.hidden_pitch.sway_max, {is_state, is_overrided, is_hidden_pitch, {current.hidden_pitch.select_type, function() return current.hidden_pitch.select_type:get() == "Sway" end}}},

                {current.body_yaw, {is_state, is_overrided}},
                {current.body_yaw.delay_type, {is_state, is_overrided, is_jitter}},
                {current.body_yaw.jitter_speed, {is_state, is_overrided, is_jitter, {current.body_yaw.delay_type, function() return current.body_yaw.delay_type:get() ~= "Progressive" and current.body_yaw.delay_type:get() ~= "Oscillating" end}}},
                {current.body_yaw.min_speed, {is_state, is_overrided, is_jitter, {current.body_yaw.delay_type, function() return current.body_yaw.delay_type:get() == "Progressive" or current.body_yaw.delay_type:get() == "Oscillating" end}}},
                {current.body_yaw.max_speed, {is_state, is_overrided, is_jitter, {current.body_yaw.delay_type, function() return current.body_yaw.delay_type:get() == "Progressive" or current.body_yaw.delay_type:get() == "Oscillating" end}}},
                {current.body_yaw.hold_ticks, {is_state, is_overrided, is_jitter, is_not_default_delay}},
                {current.body_yaw.randomization, {is_state, is_overrided, is_jitter, is_not_default_delay}},

                {current.force_defensive, {is_state, is_overrided}},

                {current.randomization, {is_state, is_overrided}},
                {current.randomization.randomization_value, {is_state, is_overrided, is_randomization}},

                {current.hidden_yaw, {is_state, is_overrided}},
            }

            for _, dep in ipairs(dependencies) do
                local element, conditions = dep[1], dep[2]
                element:depend(unpack(conditions))
            end

            local is_safe_head = {ctx.menu.anti_aim.tweaks, "Safe-Head"}
            local is_above_enemy = {ctx.menu.anti_aim.safe_head_triggers, "Above Enemy"}

            ctx.menu.anti_aim.safe_head_triggers:depend(is_safe_head)
            ctx.menu.anti_aim.height_difference:depend(is_safe_head, is_above_enemy)
        end
    end

    ctx.menu.setup_dependencies()
end

local anti_aim = { } do
    anti_aim.data = { } do
        anti_aim.data.player_data = {
            entindex = -1,
            alive = false,
            onground = true,
            velocity = 0.0,
            duckamount = 0.0,
            stamina = 80.0,
            onground_ticks = 0,
            stateid = 1,
            
            enemy_records = {},
            predicted_yaws = {},

            velocity_mod = function(indx)
                local vel_x, vel_y = indx.m_vecVelocity.x, indx.m_vecVelocity.y
                return math.sqrt(vel_x * vel_x + vel_y * vel_y)
            end,

            is_onground = function(player_data, indx)
                local on_ground = bit.band(indx.m_fFlags, 1) ~= 0

                if not on_ground then
                    player_data.onground_ticks = 0
                    return false
                end

                player_data.onground_ticks = player_data.onground_ticks + 1
                return player_data.onground_ticks > GROUND_TICKS_THRESHOLD
            end,

            state_trigger = function(player_data)
                local manual_yaw = ctx.menu.anti_aim.manual_yaw:get()
                local freestanding = ctx.menu.anti_aim.freestanding:get()
                local fake_duck_state = refs.fake_duck:get()
                local slow_walk = refs.slow_walk:get()

                if manual_yaw ~= "Disabled" then return 10 end
                if freestanding then return 9 end

                if not player_data.onground then
                    return player_data.duckamount > DUCK_THRESHOLD and 5 or 4
                end

                if player_data.duckamount > DUCK_THRESHOLD or fake_duck_state then
                    return player_data.velocity > VELOCITY_THRESHOLD and 7 or 6
                end

                if slow_walk then return 8 end

                return player_data.velocity > VELOCITY_THRESHOLD and 3 or 2
            end,
            
            get_most_frequent = function(self, tbl)
                local frequency = {}
                local max_count = 0
                local most_frequent = {}
                
                for i = 1, #tbl do
                    local num = tbl[i]
                    frequency[num] = (frequency[num] or 0) + 1
                    
                    if frequency[num] > max_count then
                        max_count = frequency[num]
                    end
                end
                
                for num, count in pairs(frequency) do
                    if count == max_count then
                        table.insert(most_frequent, num)
                    end
                end
                
                if #most_frequent == 1 and max_count == 1 then
                    return nil
                else
                    return most_frequent
                end
            end,
            
            find_patterns = function(self, yaw_history)
                local patterns = {}
                local min_pattern_length = 5
                local max_pattern_length = 10
                
                local history_array = {}
                for tick, yaw in pairs(yaw_history) do
                    if yaw then
                        table.insert(history_array, {tick = tick, yaw = yaw})
                    end
                end
                
                table.sort(history_array, function(a, b) return a.tick < b.tick end)
                
                local yaws = {}
                for _, entry in ipairs(history_array) do
                    table.insert(yaws, entry.yaw)
                end
                
                if #yaws < min_pattern_length * 2 then
                    return patterns
                end
                
                if #yaws > 150 then
                    table.remove(yaws, 1)
                end
                
                -- Check for cycles
                for pattern_length = min_pattern_length, math.min(max_pattern_length, math.floor(#yaws / 2)) do
                    for start_pos = 1, #yaws - pattern_length * 2 + 1 do
                        local pattern = {}
                        local is_match = true
                        
                        for i = 0, pattern_length - 1 do
                            pattern[i + 1] = yaws[start_pos + i]
                        end
                        
                        for i = 0, pattern_length - 1 do
                            if math.abs(yaws[start_pos + i] - yaws[start_pos + pattern_length + i]) > 1 then
                                is_match = false
                                break
                            end
                        end
                        
                        if is_match then
                            local next_yaw = nil
                            if start_pos + pattern_length * 2 <= #yaws then
                                next_yaw = yaws[start_pos + pattern_length * 2]
                            end
                            
                            table.insert(patterns, {
                                yaws = pattern,
                                length = pattern_length,
                                start_pos = start_pos,
                                next_yaw = next_yaw
                            })
                        end
                    end
                end
                
                return patterns
            end,
            
            predict_next_yaw = function(self, patterns)
                if #patterns == 0 then
                    return nil
                end
                
                -- Sort patterns by length (longer patterns are more reliable)
                table.sort(patterns, function(a, b) return a.length > b.length end)
                
                -- Return the predicted next yaw from the best pattern
                for _, pattern in ipairs(patterns) do
                    if pattern.next_yaw then
                        return pattern.next_yaw
                    end
                end
                
                return nil
            end,
            
            get_ping_in_ticks = function(self, enemy)
                if not enemy then return 0 end
                
                -- Get server tick rate
                local tick_rate = 1 / globals.tickinterval
                
                -- Try to get ping from player resource
                local player_resource = entity.get_player_resource()
                if player_resource then
                    local enemy_index = enemy:get_index()
                    local ping = player_resource.m_iPing[enemy_index]
                    
                    if ping and ping > 0 then
                        -- Convert ping from ms to ticks based on current server tick rate
                        return math.ceil(ping / 1000 * tick_rate)
                    end
                end
                
                -- Fallback to entity ping if player resource method failed
                local ping = enemy.m_iPing
                if ping and ping > 0 then
                    return math.ceil(ping / 1000 * tick_rate)
                end
                
                return 0
            end,
            
            record_enemy_yaw_data = function(self)
                local lp = entity.get_local_player()
                if not lp or not lp:is_alive() then return end
                
                local enemies = entity.get_players(true)
                if not enemies then return end
                
                local current_tick = globals.tickcount
                local my_yaw = lp.m_angEyeAngles.y
                
                for _, enemy in ipairs(enemies) do
                    if enemy and enemy:is_alive() then
                        local enemy_id = enemy:get_index()
                        
                        if not self.enemy_records[enemy_id] then
                            self.enemy_records[enemy_id] = {
                                yaw_history = {},
                                last_seen_tick = 0,
                                ping_ticks = self:get_ping_in_ticks(enemy)
                            }
                        end
                        
                        local record = self.enemy_records[enemy_id]
                        record.ping_ticks = self:get_ping_in_ticks(enemy)
                        
                        -- Record yaw only if enemy can see us (not dormant and not occluded)
                        if not enemy:is_dormant() and not enemy:is_occluded() then
                            record.yaw_history[current_tick] = my_yaw
                            record.last_seen_tick = current_tick
                            
                            -- Find patterns and predict next yaw
                            local patterns = self:find_patterns(record.yaw_history)
                            local predicted_yaw = self:predict_next_yaw(patterns)
                            
                            if predicted_yaw then
                                self.predicted_yaws[enemy_id] = predicted_yaw
                            end
                        else
                            record.yaw_history[current_tick] = nil
                        end
                        
                        -- Clean up old history entries
                        for tick, _ in pairs(record.yaw_history) do
                            if current_tick - tick > 128 then
                                record.yaw_history[tick] = nil
                            end
                        end
                    end
                end
            end,
            
            should_avoid_yaw = function(self, current_yaw)
                local dangerous_yaws = {}
                local ping_dangerous_yaws = {}
                
                local lp = entity.get_local_player()
                if not lp or not lp:is_alive() then
                    return false, nil
                end
                
                local current_tick = globals.tickcount
                
                -- Check predicted yaws from patterns
                for enemy_id, predicted_yaw in pairs(self.predicted_yaws) do
                    if math.abs(math.normalize_yaw(current_yaw - predicted_yaw)) < 5 then
                        table.insert(dangerous_yaws, predicted_yaw)
                    end
                end
                
                -- Check ping-based yaws
                for enemy_id, record in pairs(self.enemy_records) do
                    local ping_tick = current_tick - record.ping_ticks
                    local ping_yaw = record.yaw_history[ping_tick]
                    
                    if ping_yaw and math.abs(math.normalize_yaw(current_yaw - ping_yaw)) < 5 then
                        table.insert(ping_dangerous_yaws, ping_yaw)
                    end
                end
                
                -- Combine all dangerous yaws
                for _, yaw in ipairs(ping_dangerous_yaws) do
                    table.insert(dangerous_yaws, yaw)
                end
                
                -- Check if there are any dangerous yaws
                local most_frequent = self:get_most_frequent(dangerous_yaws)
                if most_frequent and #most_frequent > 0 then
                    return true, most_frequent[1]
                end
                
                return false, nil
            end,

            update = function(player_data)
                local lp = entity.get_local_player()
                if not lp then
                    player_data.alive = false
                    return
                end

                player_data.entindex = lp
                player_data.alive = lp:is_alive()

                if not player_data.alive then return end

                player_data.onground = player_data:is_onground(lp)
                player_data.velocity = player_data.velocity_mod(lp)
                player_data.duckamount = lp.m_flDuckAmount
                player_data.stamina = lp.m_flStamina
                
                player_data:record_enemy_yaw_data()
                
                player_data.stateid = player_data:state_trigger()
            end
        }

        
        anti_aim.data.anti_aim_data = {
            
            inverted = false,
            switch_ticks = 0,
            hold_ticks = 0,
            switch = false,
            last_calculated_delay = {}, 

            
            bruteforce = {
                active = false,
                phase = -1, 
                last_hurt_time = 0,
                history = {}, 
                max_history_size = 10,
                default_offsets = {0, 25, -15, 40, -35}, 
                reset_time = BRUTEFORCE_RESET_TIME
            },

            
            miss_detection = {
                last_time = 0,
                history = {}, 
                count = 0,
                max_history_size = 10,
                range = MISS_DETECTION_RANGE,
                cooldown = MISS_DETECTION_COOLDOWN,
            },

            
            safe_head = {
                active = false,
                reason = ""
            },

            
            overrides = {
                pitch = "Down",
                pitch_custom = 0,
                yaw_base = "At Target",
                yaw_offset = 0,
                yaw_hidden = false,
                yaw_modifier = "Disabled",
                yaw_modifier_offset = 0,
                body_yaw = true,
                body_yaw_left_limit = 60,
                body_yaw_right_limit = 60,
                body_yaw_options = "",
                freestanding = false,
                freestanding_disable_yaw_modifiers = false,
                freestanding_body_freestanding = false,
                avoid_backstab = true,
                lag_options = "Always enabled",
                hide_shots_options = "Favor fire rate"
            },

            
            reset_values = function()
                
                anti_aim.data.anti_aim_data.bruteforce.phase = -1
                anti_aim.data.anti_aim_data.bruteforce.active = false
                anti_aim.data.anti_aim_data.bruteforce.last_hurt_time = 0
                anti_aim.data.anti_aim_data.bruteforce.history = {}

                
                anti_aim.data.anti_aim_data.miss_detection.last_time = 0
                anti_aim.data.anti_aim_data.miss_detection.history = {}
                anti_aim.data.anti_aim_data.miss_detection.count = 0

                
                anti_aim.data.anti_aim_data.safe_head.active = false
                anti_aim.data.anti_aim_data.safe_head.reason = ""

                
                anti_aim.data.anti_aim_data.overrides.pitch = "Down"
                anti_aim.data.anti_aim_data.overrides.pitch_custom = 0
                anti_aim.data.anti_aim_data.overrides.yaw_base = "At Target"
                anti_aim.data.anti_aim_data.overrides.yaw_offset = 0
                anti_aim.data.anti_aim_data.overrides.yaw_hidden = false
                anti_aim.data.anti_aim_data.overrides.yaw_modifier = "Disabled"
                anti_aim.data.anti_aim_data.overrides.yaw_modifier_offset = 0
                anti_aim.data.anti_aim_data.overrides.body_yaw = true
                anti_aim.data.anti_aim_data.overrides.body_yaw_left_limit = 60
                anti_aim.data.anti_aim_data.overrides.body_yaw_right_limit = 60
                anti_aim.data.anti_aim_data.overrides.body_yaw_options = ""
                anti_aim.data.anti_aim_data.overrides.freestanding = false
                anti_aim.data.anti_aim_data.overrides.freestanding_disable_yaw_modifiers = false
                anti_aim.data.anti_aim_data.overrides.freestanding_body_freestanding = false
                anti_aim.data.anti_aim_data.overrides.avoid_backstab = true
                anti_aim.data.anti_aim_data.overrides.lag_options = "Always enabled"
                anti_aim.data.anti_aim_data.overrides.hide_shots_options = "Favor fire rate"

                
                anti_aim.data.anti_aim_data.switch_ticks = 0
                anti_aim.data.anti_aim_data.hold_ticks = 0
                anti_aim.data.anti_aim_data.switch = false
                anti_aim.data.anti_aim_data.last_calculated_delay = {}

                console_print("Anti-aim values reset at round start", color(255, 255, 255, 255))
                show_notification("Anti-aim values reset at round start", {255, 255, 255, 255})
            end,

            update_values = function()
                
                local overrides = anti_aim.data.anti_aim_data.overrides
                local bruteforce = anti_aim.data.anti_aim_data.bruteforce
                local miss_detection = anti_aim.data.anti_aim_data.miss_detection

                
                local override_map = {
                    {refs.pitch, overrides.pitch},
                    {refs.yaw.base, overrides.yaw_base},
                    {refs.yaw.offset, overrides.yaw_offset},
                    {refs.yaw.hidden, overrides.yaw_hidden},
                    {refs.yaw_modifier, overrides.yaw_modifier},
                    {refs.yaw_modifier.offset, overrides.yaw_modifier_offset},
                    {refs.body_yaw, overrides.body_yaw},
                    {refs.body_yaw.left_limit, overrides.body_yaw_left_limit},
                    {refs.body_yaw.right_limit, overrides.body_yaw_right_limit},
                    {refs.body_yaw.options, overrides.body_yaw_options},
                    {refs.freestanding, overrides.freestanding},
                    {refs.freestanding.disable_yaw_modifiers, overrides.freestanding_disable_yaw_modifiers},
                    {refs.freestanding.body_freestanding, overrides.freestanding_body_freestanding},
                    {refs.yaw.avoid_backstab, overrides.avoid_backstab},
                    {refs.lag_options, overrides.lag_options},
                    {refs.hide_shots_options, overrides.hide_shots_options}
                }

                
                for i = 1, #override_map do
                    local ref, value = override_map[i][1], override_map[i][2]
                    if value ~= nil then
                        ref:override(value)
                    end
                end

                
                if bruteforce.active then
                    local current_time = globals.realtime
                    local last_activity_time = math.max(bruteforce.last_hurt_time, miss_detection.last_time)

                    
                    if current_time - last_activity_time > bruteforce.reset_time then
                        bruteforce.phase = 0
                    end
                end
            end,

            activate_bruteforce = function(anti_aim_data)
                if not anti_aim_data.bruteforce.active then
                    anti_aim_data.bruteforce.active = true
                    anti_aim_data.bruteforce.phase = 0
                    console_print("Anti-bruteforce activated!", color(255, 255, 255, 255))
                    show_notification("Anti-bruteforce activated!", {255, 255, 255, 255})
                end
            end,

            check_safe_head_conditions = function(anti_aim_data, stateid)
                local lp = entity.get_local_player()
                if not lp or not lp:is_alive() or not ctx.menu.anti_aim.tweaks:get("Safe-Head") then
                    anti_aim_data.safe_head.active = false
                    return false
                end

                
                local knife_trigger = ctx.menu.anti_aim.safe_head_triggers:get("Knife")
                local taser_trigger = ctx.menu.anti_aim.safe_head_triggers:get("Taser")
                local above_enemy_trigger = ctx.menu.anti_aim.safe_head_triggers:get("Above Enemy")

                
                if stateid == 5 and (knife_trigger or taser_trigger) then
                    local active_weapon_handle = lp.m_hActiveWeapon
                    if active_weapon_handle then
                        local weapon = entity.get(active_weapon_handle)
                        if weapon then
                            local class_name = weapon:get_classname() or ""

                            
                            if knife_trigger and (class_name:find("knife", 1, true) or class_name:find("Knife", 1, true)) then
                                anti_aim_data.safe_head.active = true
                                anti_aim_data.safe_head.reason = "knife"
                                return true
                            end

                            
                            if taser_trigger and class_name:find("Taser", 1, true) then
                                anti_aim_data.safe_head.active = true
                                anti_aim_data.safe_head.reason = "taser"
                                return true
                            end
                        end
                    end
                end

                
                if stateid == 5 and above_enemy_trigger then
                    local player_origin = lp:get_origin()
                    if player_origin then
                        local height_difference = ctx.menu.anti_aim.height_difference:get()
                        local enemies = entity.get_players(true)

                        if enemies then
                            for _, enemy in ipairs(enemies) do
                                if enemy and enemy:is_alive() and not enemy:is_dormant() then
                                    local enemy_origin = enemy:get_origin()
                                    if enemy_origin and player_origin.z > enemy_origin.z + height_difference then
                                        anti_aim_data.safe_head.active = true
                                        anti_aim_data.safe_head.reason = "height"
                                        return true
                                    end
                                end
                            end
                        end
                    end
                end

                anti_aim_data.safe_head.active = false
                return false
            end,

            apply_safe_head = function(anti_aim_data)
                if not anti_aim_data.safe_head.active then return end

                
                anti_aim_data.overrides.pitch = "Down"
                anti_aim_data.overrides.yaw_offset = 0
                anti_aim_data.overrides.yaw_hidden = false
                anti_aim_data.overrides.body_yaw_left_limit = 0
                anti_aim_data.overrides.body_yaw_right_limit = 0
                anti_aim_data.overrides.body_yaw_options = ""
            end,

            on_player_hurt = function(anti_aim_data, event)
                local lp = entity.get_local_player()
                if not lp or not lp:is_alive() then return end

                if event.userid == lp:get_player_info().user_id then
                    anti_aim_data.activate_bruteforce(anti_aim_data)

                    anti_aim_data.bruteforce.last_hurt_time = globals.realtime

                    anti_aim_data.bruteforce.phase = (anti_aim_data.bruteforce.phase + 1) % MAX_BRUTEFORCE_PHASES

                    
                    table.insert(anti_aim_data.bruteforce.history, {
                        time = globals.realtime,
                        attacker = event.attacker,
                        hitgroup = event.hitgroup,
                        phase = anti_aim_data.bruteforce.phase
                    })

                    
                    if #anti_aim_data.bruteforce.history > anti_aim_data.bruteforce.max_history_size then
                        table.remove(anti_aim_data.bruteforce.history, 1)
                    end

                    console_print("Hit detected! Switched to phase " .. anti_aim_data.bruteforce.phase, color(255, 255, 255, 255))
                    show_notification("Hit detected! Switched to phase " .. anti_aim_data.bruteforce.phase, {255, 255, 255, 255})
                end
            end,

            on_bullet_impact = function(anti_aim_data, event)
                local lp = entity.get_local_player()
                if not lp or not lp:is_alive() then return end
                if not ctx.menu.anti_aim.anti_bruteforce:get() then return end

                
                if globals.realtime - anti_aim_data.miss_detection.last_time < ctx.menu.anti_aim.anti_bruteforce.detection_cooldown:get() then return end

                
                local detection_range = ctx.menu.anti_aim.anti_bruteforce.detection_range:get()

                
                local impact_pos = vector(event.x, event.y, event.z)

                
                local head_pos = lp:get_hitbox_position(0) 

                
                local attacker = entity.get(event.userid, true)
                if not attacker then return end

                
                if not attacker:is_enemy() then return end

                local attacker_pos = attacker:get_eye_position()
                if not attacker_pos then return end

                
                local direction = (impact_pos - attacker_pos):normalized()

                
                local to_head = head_pos - attacker_pos
                local projection = to_head:dot(direction)

                
                if projection <= 0 then return end

                
                local closest_point = attacker_pos + direction * projection

                
                local distance = head_pos:dist(closest_point)

                
                if distance >= detection_range then return end

                
                anti_aim_data.activate_bruteforce(anti_aim_data)

                anti_aim_data.miss_detection.last_time = globals.realtime
                anti_aim_data.miss_detection.count = anti_aim_data.miss_detection.count + 1

                anti_aim_data.bruteforce.phase = (anti_aim_data.bruteforce.phase + 1) % MAX_BRUTEFORCE_PHASES

                
                if #anti_aim_data.miss_detection.history >= anti_aim_data.miss_detection.max_history_size then
                    table.remove(anti_aim_data.miss_detection.history, 1)
                end

                table.insert(anti_aim_data.miss_detection.history, {
                    time = globals.realtime,
                    distance = distance,
                    phase = anti_aim_data.bruteforce.phase
                })

                console_print("Miss detected near head! Distance: " .. math.floor(distance) .. " units. Switched to phase " .. anti_aim_data.bruteforce.phase, color(255, 255, 255, 255))
                show_notification("Miss detected near head! Distance: " .. math.floor(distance) .. " units. Switched to phase " .. anti_aim_data.bruteforce.phase, {255, 255, 255, 255})
            end,
        }
    end

    anti_aim.create_move = { } do
        anti_aim.create_move.get_desync_side = function()
            local lp = entity.get_local_player()
            if lp == nil then return false end

            
            
            if globals.choked_commands == 0 then
                local body_yaw = lp.m_flPoseParameter[11] * 120 - 60
                return body_yaw > 0
            end
        end

        anti_aim.create_move.run = function(cmd)
            local lp = entity.get_local_player()
            if not lp or not lp:is_alive() then return end

            
            local stateid = anti_aim.data.player_data.stateid

            
            anti_aim.data.anti_aim_data:check_safe_head_conditions(anti_aim.data.player_data.stateid)

            
            if not ctx.menu.anti_aim.builder[stateid].override:get() then
                stateid = 1 
            end

            local current = ctx.menu.anti_aim.builder[stateid]

            anti_aim.data.anti_aim_data.inverted = not rage.antiaim:inverter()

            
            anti_aim.create_move.handle_body_yaw(current, cmd)

            
            anti_aim.create_move.handle_hidden_yaw_pitch(current)

            
            anti_aim.create_move.calculate_yaw_offset(current, cmd)

            
            if anti_aim.data.anti_aim_data.safe_head.active then
                anti_aim.data.anti_aim_data:apply_safe_head()
            end

            
            anti_aim.create_move.handle_force_defensive(current, stateid)

            
            anti_aim.data.anti_aim_data:update_values()
        end

        anti_aim.create_move.handle_body_yaw = function(current, cmd)
            if current.body_yaw:get() ~= "Off" then
                
                anti_aim.data.anti_aim_data.overrides.body_yaw = true
                anti_aim.data.anti_aim_data.overrides.body_yaw_left_limit = BODY_YAW_LIMIT
                anti_aim.data.anti_aim_data.overrides.body_yaw_right_limit = BODY_YAW_LIMIT

                if current.body_yaw:get() == "Jitter" then
                    anti_aim.create_move.handle_jitter_body_yaw(current, cmd)
                    anti_aim.data.anti_aim_data.overrides.body_yaw_options = "Jitter"
                elseif current.body_yaw:get() == "Breaker" then
                    
                    local time_factor = cmd.command_number % 100  
                    local base_oscillation = math.sin(time_factor) * 30  
                    local random_adjustment = math.random(-10, 10)

                    
                    local new_left_limit = base_oscillation + random_adjustment
                    local new_right_limit = -base_oscillation + random_adjustment

                    
                    if anti_aim.data.anti_aim_data.overrides.body_yaw_left_limit then
                        if math.abs(new_left_limit - anti_aim.data.anti_aim_data.overrides.body_yaw_left_limit) < 5 then
                            new_left_limit = new_left_limit + math.random(-5, 5)
                        end
                    end
                    
                    if anti_aim.data.anti_aim_data.overrides.body_yaw_right_limit then
                        if math.abs(new_right_limit - anti_aim.data.anti_aim_data.overrides.body_yaw_right_limit) < 5 then
                            new_right_limit = new_right_limit + math.random(-5, 5)
                        end
                    end
                
                    anti_aim.data.anti_aim_data.overrides.body_yaw = true
                    anti_aim.data.anti_aim_data.overrides.body_yaw_left_limit = new_left_limit
                    anti_aim.data.anti_aim_data.overrides.body_yaw_right_limit = new_right_limit
                    anti_aim.data.anti_aim_data.inverted = math.random(0, 1) == 0 and true or false
                    anti_aim.data.anti_aim_data.overrides.body_yaw_options = ""
                else
                    anti_aim.data.anti_aim_data.inverted = refs.body_yaw.inverter:get()
                    anti_aim.data.anti_aim_data.overrides.body_yaw_options = ""
                end
            else
                anti_aim.data.anti_aim_data.overrides.body_yaw = false
                anti_aim.data.anti_aim_data.overrides.body_yaw_left_limit = 0
                anti_aim.data.anti_aim_data.overrides.body_yaw_right_limit = 0
                rage.antiaim:inverter()
            end
        end

        anti_aim.create_move.handle_jitter_body_yaw = function(current, cmd)
            
            local aa_data = anti_aim.data.anti_aim_data

            
            if cmd.choked_commands == 0 then
                
                local delay_type = current.body_yaw.delay_type:get()
                local base_delay = current.body_yaw.jitter_speed:get()
                local hold_ticks = current.body_yaw.hold_ticks:get()
                local randomization = current.body_yaw.randomization:get()

                
                aa_data.switch_ticks = aa_data.switch_ticks + 1
                aa_data.hold_ticks = aa_data.hold_ticks + 1

                
                aa_data.last_calculated_delay = aa_data.last_calculated_delay or {}

                
                local delay = base_delay
                local stateid = anti_aim.data.player_data.stateid
                if not ctx.menu.anti_aim.builder[stateid].override:get() then stateid = 1 end

                if delay_type == "Progressive" then
                    
                    aa_data.prog_dir = aa_data.prog_dir or 1
                    aa_data.prog_val = aa_data.prog_val or ctx.menu.anti_aim.builder[stateid].body_yaw.min_speed:get()

                    
                    local min_speed = ctx.menu.anti_aim.builder[stateid].body_yaw.min_speed:get()
                    local max_speed = ctx.menu.anti_aim.builder[stateid].body_yaw.max_speed:get()

                    aa_data.prog_val = aa_data.prog_val + aa_data.prog_dir

                    
                    if aa_data.prog_val >= max_speed then
                        aa_data.prog_val, aa_data.prog_dir = max_speed, -1
                    elseif aa_data.prog_val <= min_speed then
                        aa_data.prog_val, aa_data.prog_dir = min_speed, 1
                    end

                    delay = aa_data.prog_val
                elseif delay_type == "Adaptive" then
                    
                    delay = anti_aim.data.player_data.onground
                        and math.max(2, base_delay - math.floor(anti_aim.data.player_data.velocity / 50))
                        or base_delay + 2
                elseif delay_type == "Dynamic" then
                    
                    local phases = {base_delay, math.max(2, base_delay - 2), base_delay + 1}
                    delay = phases[math.floor((globals.tickcount / 10) % 3) + 1] or base_delay
                elseif delay_type == "Oscillating" then
                    
                    local min_speed = ctx.menu.anti_aim.builder[stateid].body_yaw.min_speed:get()
                    local max_speed = ctx.menu.anti_aim.builder[stateid].body_yaw.max_speed:get()
                    local amplitude = (max_speed - min_speed) / 2

                    delay = math.floor(min_speed + amplitude + amplitude * math.sin(globals.tickcount * 0.1) + 0.5)
                end

                if delay_type ~= "Default" then
                    
                    if hold_ticks > 1 and aa_data.hold_ticks % 50 > hold_ticks then delay = 1 end
                    if randomization > 0 then delay = delay + math.random(-randomization, randomization) end
                end

                
                aa_data.last_calculated_delay[delay_type] = delay

                
                local current_delay = aa_data.last_calculated_delay[delay_type] or base_delay

                if aa_data.switch_ticks >= current_delay then
                    
                    aa_data.switch_ticks = 0
                    aa_data.switch = not aa_data.switch
                end
            end

            
            aa_data.inverted = aa_data.switch
            rage.antiaim:inverter(aa_data.inverted)
        end

        anti_aim.create_move.calculate_yaw_offset = function(current, cmd)
            if cmd.choked_commands ~= 0 then return end

            
            anti_aim.data.anti_aim_data.overrides.yaw_offset = current.yaw:get()

            
            if current.yaw_spin:get() then
                local spin_speed = current.yaw_spin.speed:get()
                local should_smooth = current.yaw_spin.smooth:get()

                local spin_addition

                
                local rotation_limit = 60

                if should_smooth then
                    
                    local time = globals.tickcount * (spin_speed / 100)
                    spin_addition = math.sin(time) * rotation_limit
                else
                    
                    local oscillation = (globals.tickcount * spin_speed) % (rotation_limit * 4)
                    if oscillation <= rotation_limit * 2 then
                        spin_addition = oscillation / 2
                    else
                        spin_addition = rotation_limit - ((oscillation - rotation_limit * 2) / 2)
                    end

                    
                    if (math.floor(globals.tickcount / 50) % 2) == 1 then
                        spin_addition = -spin_addition
                    end
                end

                
                anti_aim.data.anti_aim_data.overrides.yaw_offset = anti_aim.data.anti_aim_data.overrides.yaw_offset + spin_addition
            end

            if ctx.menu.anti_aim.anti_bruteforce:get() and anti_aim.data.anti_aim_data.bruteforce.active then
                local phase = anti_aim.data.anti_aim_data.bruteforce.phase

                if ctx.menu.anti_aim.anti_bruteforce.custom_offsets:get() then
                    local custom_offsets = {
                        ctx.menu.anti_aim.custom_phase_offsets.phase_1:get(),
                        ctx.menu.anti_aim.custom_phase_offsets.phase_2:get(),
                        ctx.menu.anti_aim.custom_phase_offsets.phase_3:get(),
                        ctx.menu.anti_aim.custom_phase_offsets.phase_4:get(),
                        ctx.menu.anti_aim.custom_phase_offsets.phase_5:get()
                    }
                    local bruteforce_offset = custom_offsets[phase + 1] or 0
                    anti_aim.data.anti_aim_data.overrides.yaw_offset = anti_aim.data.anti_aim_data.overrides.yaw_offset + bruteforce_offset
                else
                    local bruteforce_offset = anti_aim.data.anti_aim_data.bruteforce.default_offsets[phase + 1] or 0
                    anti_aim.data.anti_aim_data.overrides.yaw_offset = anti_aim.data.anti_aim_data.overrides.yaw_offset + bruteforce_offset
                end
            end

            
            anti_aim.create_move.apply_jitter_yaw_modifiers(current, cmd)

            if current.randomization:get() then
                local randomization_value = current.randomization.randomization_value:get()
                
                if randomization_value == 0 then
                    goto continue
                end
                
                local random_offset = (math.random(0, randomization_value * 2) - randomization_value) * 0.3
                anti_aim.data.anti_aim_data.overrides.yaw_offset = anti_aim.data.anti_aim_data.overrides.yaw_offset + random_offset

                ::continue::
            end

            anti_aim.create_move.handle_direction_mods(current)
        end

        anti_aim.create_move.apply_jitter_yaw_modifiers = function(current, cmd)
            local is_inverted
            local delay_type = current.body_yaw.delay_type:get()
            local base_delay = current.body_yaw.jitter_speed:get()
            local hold_ticks = current.body_yaw.hold_ticks:get()
            local randomization = current.body_yaw.randomization:get()
        
            local aa_data = anti_aim.data.anti_aim_data
            local final_delay = aa_data.last_calculated_delay[delay_type] or base_delay
        
            if final_delay > 1 then
                is_inverted = aa_data.inverted
            else
                is_inverted = anti_aim.create_move.get_desync_side()
            end
            
            local player_data = anti_aim.data.player_data
            local current_yaw = aa_data.overrides.yaw_offset
            local should_avoid, dangerous_yaw = player_data:should_avoid_yaw(current_yaw)

            local can_frequent_yaw = current.frequent_yaw:get()
            
            -- Pattern avoidance logic with amplitude and frequency
            if can_frequent_yaw then
                local amplitude = current.frequent_yaw.amplitude:get()
                local frequency = current.frequent_yaw.frequency:get()
                
                -- If we detected a dangerous yaw pattern from enemies
                if should_avoid and dangerous_yaw then
                    -- Calculate a safe offset away from the dangerous yaw
                    local safe_offset = amplitude * 0.75
                    
                    -- Determine direction to move away from dangerous yaw
                    local direction = ((dangerous_yaw - current_yaw) > 0) and -1 or 1
                    
                    -- Apply the offset based on frequency
                    aa_data.overrides.yaw_offset = aa_data.overrides.yaw_offset + 
                        (safe_offset * direction * (frequency / 10))
                end
            end
        
            if current.jitter_mode:get() == "Andromeda" then
                local cache_yaw = {}
                cache_yaw.saved_yaw = 0
                cache_yaw.previous_yaw = nil

                local yaw_offset = current.yaw:get()
                
                local min_yaw = current.minimum_yaw:get()
                local max_yaw = current.maximum_yaw:get()
                local step_size = current.step_size:get()
                local anomaly = current.anomaly_yaw:get()

                aa_data.overrides.yaw_offset = yaw_offset
                
                aa_data.overrides.yaw_offset = aa_data.overrides.yaw_offset + (is_inverted and min_yaw or max_yaw)
                
                local can_flick = cmd.command_number % 15 == 0
                
                local base_yaw = can_flick and min_yaw or max_yaw
                local adapted_yaw = base_yaw - (base_yaw / 2)
                
                adapted_yaw = math.floor(adapted_yaw / step_size + 0.5) * step_size
                
                if cache_yaw.previous_yaw and math.abs(adapted_yaw - cache_yaw.previous_yaw) < step_size then
                    adapted_yaw = adapted_yaw + step_size
                end
                
                cache_yaw.previous_yaw = cache_yaw.saved_yaw
                cache_yaw.saved_yaw = adapted_yaw
                
                local diff_yaw = (base_yaw - cache_yaw.saved_yaw) - (anomaly and (base_yaw / 2) or (can_flick and (min_yaw / 2) or (max_yaw / 2)))
                local multiplier = diff_yaw - cache_yaw.saved_yaw
                
                if (cache_yaw.saved_yaw - diff_yaw) > multiplier then
                    aa_data.overrides.yaw_offset = aa_data.overrides.yaw_offset + diff_yaw - (multiplier / 2)
                else
                    aa_data.overrides.yaw_offset = aa_data.overrides.yaw_offset + diff_yaw - (10 + step_size)
                end
            else
                aa_data.overrides.yaw_offset = aa_data.overrides.yaw_offset + 
                    (is_inverted and -current.yaw_seperation:get() or current.yaw_seperation:get())
        
                if is_inverted then
                    aa_data.overrides.yaw_offset = aa_data.overrides.yaw_offset - current.yaw_warp:get()
                else
                    local warp_coefficient = final_delay > 1 and 0.5 or 0.7
                    aa_data.overrides.yaw_offset = aa_data.overrides.yaw_offset + (current.yaw_warp:get() * warp_coefficient)
                end  

                -- 3-way system with amplitude and frequency
                if can_frequent_yaw then
                    local amplitude = current.frequent_yaw.amplitude:get()
                    local frequency = current.frequent_yaw.frequency:get()
                    
                    local tick_mod = globals.tickcount % 3
                    local way_offsets = {-amplitude/6, 0, amplitude/6} -- 3 ways scaled by amplitude
                    
                    -- Apply the current way offset
                    local current_way_offset = way_offsets[tick_mod + 1]
                    aa_data.overrides.yaw_offset = aa_data.overrides.yaw_offset + current_way_offset
                    
                    -- Add ping-based adaptation with amplitude and frequency
                    for enemy_id, record in pairs(player_data.enemy_records) do
                        if record.ping_ticks > 3 and record.last_seen_tick > 0 then
                            local ping_variation = math.min(record.ping_ticks * 0.5, 8)
                            local frequency_factor = frequency / 10
                            
                            -- Calculate a ping-adaptive offset
                            local ping_offset = ping_variation * frequency_factor * (amplitude / 30)
                            
                            -- Apply the offset
                            if tick_mod == 1 then -- Only apply on middle way
                                aa_data.overrides.yaw_offset = aa_data.overrides.yaw_offset + ping_offset
                            end
                            
                            break
                        end
                    end
                    
                    -- Add time-based variations with frequency
                    local time_factor = globals.realtime % (10 / frequency)
                    local subtle_offset = math.sin(time_factor * frequency) * (amplitude / 10)
                    aa_data.overrides.yaw_offset = aa_data.overrides.yaw_offset + subtle_offset
                end
            end
        
            if current.randomization:get() then
                local randomization_value = current.randomization.randomization_value:get()

                if randomization_value == 0 then
                    goto continue
                end

                -- Use a consistent offset instead of random
                local consistent_offset = (globals.tickcount % (randomization_value * 2)) - randomization_value
                consistent_offset = consistent_offset * 0.2
                aa_data.overrides.yaw_offset = aa_data.overrides.yaw_offset + consistent_offset

                ::continue::
            end

            -- Ping-based adaptation with amplitude and frequency
            if can_frequent_yaw then
                local amplitude = current.frequent_yaw.amplitude:get()
                local frequency = current.frequent_yaw.frequency:get()
                local current_tick = globals.tickcount
                
                for enemy_id, record in pairs(player_data.enemy_records) do
                    -- Only consider recently visible enemies with significant ping
                    if record.ping_ticks > 3 and record.last_seen_tick > 0 and (current_tick - record.last_seen_tick) < 32 then
                        local ping_variation = math.min(record.ping_ticks * 0.5, 7)
                        local frequency_factor = frequency / 10
                        
                        -- Calculate a ping-adaptive offset with amplitude
                        local ping_offset = ping_variation * frequency_factor * (amplitude / 35)
                        
                        -- Apply the offset based on tick pattern (3-way system)
                        local tick_mod = globals.tickcount % 3
                        if tick_mod == 2 then -- Apply only on the third way
                            aa_data.overrides.yaw_offset = aa_data.overrides.yaw_offset + ping_offset
                        elseif tick_mod == 0 then -- Apply negative on first way
                            aa_data.overrides.yaw_offset = aa_data.overrides.yaw_offset - ping_offset
                        end
                        
                        break
                    end
                end
                
                -- Add server time-based variation with amplitude and frequency
                if globals.tickcount % 16 == 0 then
                    local server_time_offset = (globals.curtime * frequency) % (amplitude / 2) - (amplitude / 4)
                    aa_data.overrides.yaw_offset = aa_data.overrides.yaw_offset + server_time_offset
                end
            end
        end

        anti_aim.create_move.apply_normal_yaw_modifiers = function(current)
            
            anti_aim.create_move.apply_jitter_yaw_modifiers(current)
        end

        anti_aim.create_move.quick_knife_switch = function()
            
            local peek_assist = ui.find("Aimbot", "Ragebot", "Main", "Peek Assist")

            
            events.aim_fire:set(function(e)
                
                if peek_assist:get() and ctx.menu.other.visuals.quick_knife_switch:get() then
                    
                    local local_player = entity.get_local_player()
                    if local_player then
                        local weapon = local_player:get_player_weapon()
                        if weapon and weapon:get_classname() == "CWeaponSSG08" then
                            
                            utils.console_exec("slot3")

                            utils.execute_after(0.05, function()
                                utils.console_exec("slot1")
                            end)
                        end
                    end
                end
            end)
        end

        anti_aim.create_move.recharge_doubletap = function()
            
            local peek_assist = ui.find("Aimbot", "Ragebot", "Main", "Peek Assist")

            
            events.aim_fire:set(function(e)
                
                if refs.doubletap:get() and peek_assist:get() then
                    
                    refs.doubletap:set(false)

                    utils.execute_after(0.05, function()
                        refs.doubletap:set(true)
                    end)
                end
            end)
        end

        anti_aim.create_move.handle_direction_mods = function(current)
            
            if globals.choked_commands == 0 then
                
                local manual_yaw = ctx.menu.anti_aim.manual_yaw:get()
                local freestanding = ctx.menu.anti_aim.freestanding:get()
                local disable_yaw_modifiers = ctx.menu.anti_aim.freestanding.disable_yaw_modifiers:get()
                local body_freestanding = ctx.menu.anti_aim.freestanding.body_freestanding:get()
                local avoid_backstab = ctx.menu.anti_aim.avoid_backstab:get()
                local warmup_aa = ctx.menu.anti_aim.tweaks:get("warmup aa")
                local is_warmup = entity.get_game_rules().m_bWarmupPeriod

                anti_aim.data.anti_aim_data.overrides.pitch = "Down"
                anti_aim.data.anti_aim_data.overrides.yaw_base = "At Target"

                
                if manual_yaw ~= "Disabled" then
                    
                    anti_aim.data.anti_aim_data.overrides.yaw_base = "Local View"

                    
                    local manual_offsets = {
                        ["Left"] = -90,
                        ["Right"] = 90,
                        ["Forward"] = 180
                    }

                    
                    local current_yaw_offset = anti_aim.data.anti_aim_data.overrides.yaw_offset or 0

                    
                    local manual_offset = manual_offsets[manual_yaw] or 0
                    anti_aim.data.anti_aim_data.overrides.yaw_offset = manual_offset + current_yaw_offset
                end

                
                if manual_yaw ~= "Disabled" and freestanding then
                    
                    anti_aim.data.anti_aim_data.overrides.freestanding = false
                    anti_aim.data.anti_aim_data.overrides.freestanding_disable_yaw_modifiers = false
                    anti_aim.data.anti_aim_data.overrides.freestanding_body_freestanding = false
                else
                    
                    anti_aim.data.anti_aim_data.overrides.freestanding = freestanding
                    anti_aim.data.anti_aim_data.overrides.freestanding_disable_yaw_modifiers = disable_yaw_modifiers
                    anti_aim.data.anti_aim_data.overrides.freestanding_body_freestanding = body_freestanding
                end

                
                anti_aim.data.anti_aim_data.overrides.avoid_backstab = avoid_backstab

                
                if warmup_aa and is_warmup then
                    
                    anti_aim.data.anti_aim_data.overrides.pitch = "Disabled"
                    anti_aim.data.anti_aim_data.overrides.yaw_offset = (globals.tickcount % 360) * 15
                    anti_aim.data.anti_aim_data.overrides.yaw_hidden = false
                    anti_aim.data.anti_aim_data.overrides.yaw_modifier = "Disabled"
                    anti_aim.data.anti_aim_data.overrides.yaw_modifier_offset = 0
                    anti_aim.data.anti_aim_data.overrides.body_yaw = false
                    anti_aim.data.anti_aim_data.overrides.body_yaw_left_limit = 0
                    anti_aim.data.anti_aim_data.overrides.body_yaw_right_limit = 0
                    anti_aim.data.anti_aim_data.overrides.body_yaw_options = ""
                end
            end
        end

        anti_aim.create_move.handle_force_defensive = function(current, stateid)
            
                
            local defensive_enabled = current.force_defensive:get()

            anti_aim.data.anti_aim_data.overrides.lag_options = defensive_enabled and "Always On" or "On Peek"
            anti_aim.data.anti_aim_data.overrides.hide_shots_options = defensive_enabled and "Break LC" or "Favor Fire Rate"
        end

        anti_aim.create_move.handle_hidden_yaw_pitch = function(current)
            
            local is_hidden_active = false
            local random_yaw_value = 0  
            
            anti_aim.create_move.left_right_tick_count = anti_aim.create_move.left_right_tick_count or 0
            anti_aim.create_move.left_right_side = anti_aim.create_move.left_right_side or false
            
            anti_aim.create_move.distortion_value = anti_aim.create_move.distortion_value or 0
            anti_aim.create_move.distortion_direction = anti_aim.create_move.distortion_direction or 1

            
            if current.hidden_yaw:get() then
                local yaw_type = current.hidden_yaw.select_type:get()
                is_hidden_active = true

                
                if yaw_type == "Static" then
                    
                    rage.antiaim:override_hidden_yaw_offset(current.hidden_yaw.amount:get())
                elseif yaw_type == "Jitter" then
                    
                    if globals.choked_commands == 0 then
                        anti_aim.create_move.left_right_tick_count = anti_aim.create_move.left_right_tick_count + 1

                        
                        if anti_aim.create_move.left_right_tick_count >= current.hidden_yaw.delay:get() then
                            anti_aim.create_move.left_right_side = not anti_aim.create_move.left_right_side
                            anti_aim.create_move.left_right_tick_count = 0
                        end

                        
                        local yaw_value = anti_aim.create_move.left_right_side and current.hidden_yaw.left_value:get() or current.hidden_yaw.right_value:get()
                        rage.antiaim:override_hidden_yaw_offset(yaw_value)
                    end
                elseif yaw_type == "Spin" then
                    
                    local spin_value = ((globals.tickcount * current.hidden_yaw.speed:get() / 5) % 360) - 180
                    rage.antiaim:override_hidden_yaw_offset(spin_value)
                elseif yaw_type == "Random" then
                    
                    local min_yaw = current.hidden_yaw.min_amount:get()
                    local max_yaw = current.hidden_yaw.max_amount:get()
                    random_yaw_value = math.random(min_yaw, max_yaw)

                    rage.antiaim:override_hidden_yaw_offset(random_yaw_value or 0)
                elseif yaw_type == "Opposite" then
                    rage.antiaim:override_hidden_yaw_offset(-180)
                elseif yaw_type == "Distortion" then
                    
                    if globals.choked_commands == 0 then
                        local range = current.hidden_yaw.distortion_range:get()
                        local step = current.hidden_yaw.distortion_step:get()
                        local frequency = current.hidden_yaw.distortion_frequency:get() / 100

                        
                        if math.random() < frequency then
                            anti_aim.create_move.distortion_direction = math.random() > 0.5 and 1 or -1
                        end

                        
                        local step_variation = math.random(step/2, step*2)
                        anti_aim.create_move.distortion_value = anti_aim.create_move.distortion_value + (step_variation * anti_aim.create_move.distortion_direction)

                        
                        if math.abs(anti_aim.create_move.distortion_value) > range then
                            anti_aim.create_move.distortion_value = range * (anti_aim.create_move.distortion_value < 0 and -1 or 1)
                            anti_aim.create_move.distortion_direction = -anti_aim.create_move.distortion_direction
                        end

                        
                        if math.random() < 0.1 then
                            anti_aim.create_move.distortion_value = math.random(-range, range)
                        end

                        rage.antiaim:override_hidden_yaw_offset(anti_aim.create_move.distortion_value)
                    end
                end
            end

            
            if current.hidden_pitch:get() then
                local pitch_type = current.hidden_pitch.select_type:get()
                is_hidden_active = true

                
                if pitch_type == "Off" then
                    
                    rage.antiaim:override_hidden_pitch(0)
                elseif pitch_type == "Up" then
                    rage.antiaim:override_hidden_pitch(-89)
                elseif pitch_type == "Down" then
                    rage.antiaim:override_hidden_pitch(89)
                elseif pitch_type == "Random" then
                    
                    local min_yaw = current.hidden_pitch.min_amount:get()
                    local max_yaw = current.hidden_pitch.max_amount:get()
                    random_yaw_value = math.random(min_yaw, max_yaw)

                    rage.antiaim:override_hidden_pitch(random_yaw_value or 0)
                elseif pitch_type == "Custom" then
                    
                    rage.antiaim:override_hidden_pitch(current.hidden_pitch.custom:get())
                elseif pitch_type == "Sway" then
                    
                    
                    anti_aim.create_move.sway_time = anti_aim.create_move.sway_time or 0

                    
                    local sway_min = current.hidden_pitch.sway_min:get()
                    local sway_max = current.hidden_pitch.sway_max:get()
                    local sway_speed = current.hidden_pitch.sway_speed:get()

                    
                    if globals.choked_commands == 0 then
                        anti_aim.create_move.sway_time = anti_aim.create_move.sway_time + (globals.frametime * sway_speed)
                    end

                    
                    local sway_range = (sway_max - sway_min) / 2
                    local sway_center = sway_min + sway_range
                    local sway_value = sway_center + math.sin(anti_aim.create_move.sway_time) * sway_range

                    
                    rage.antiaim:override_hidden_pitch(sway_value)
                end
            end

            
            anti_aim.data.anti_aim_data.overrides.yaw_hidden = is_hidden_active
        end

        -- anti_aim.create_move.ideal_tick = function()
        --     -- Initialize data structure for the ideal tick feature
        --     anti_aim.create_move.ideal_tick_data = anti_aim.create_move.ideal_tick_data or {
        --         auto_peek_position = nil,
        --         doubletap_state = false,
        --         in_action = false,
        --         should_return = false,
        --         return_time = 0,
        --         dt_restore_delay = 0.5 -- Delay in seconds before restoring doubletap
        --     }
            
        --     -- References to needed functions
        --     local peek_assist = ui.find("Aimbot", "Ragebot", "Main", "Peek Assist")
            
        --     -- Register the callback for aim_fire events
        --     events.aim_fire:set(function(e)
        --         local data = anti_aim.create_move.ideal_tick_data
        --         local local_player = entity.get_local_player()
                
        --         -- If we haven't saved a position yet or not in action, save the current position
        --         if not data.in_action and local_player then
        --             data.auto_peek_position = local_player:get_origin()
        --             data.doubletap_state = refs.doubletap:get() -- Save the current state of doubletap
        --             data.in_action = true
        --             data.should_return = true
                    
        --             -- Disable doubletap
        --             refs.doubletap:set(false)
                    
        --             -- Add debug indicator if needed
        --             console_print("Ideal Tick: Position saved, DT disabled", color(0, 255, 0, 255))
        --         end
        --     end)
            
        --     -- Handle the return logic in create_move
        --     events.createmove:set(function(cmd)
        --         local data = anti_aim.create_move.ideal_tick_data
                
        --         -- If we need to return to the saved position
        --         if data.should_return and data.auto_peek_position then
        --             local local_player = entity.get_local_player()
                    
        --             if local_player then
        --                 local current_pos = local_player:get_origin()
        --                 local distance = current_pos:dist(data.auto_peek_position)
                        
        --                 -- If we're close enough to the original position, start the delay before restoring doubletap
        --                 if distance < 5 then
        --                     if data.return_time == 0 then
        --                         data.return_time = globals.realtime + data.dt_restore_delay
        --                         console_print("Ideal Tick: Returned to position, waiting to restore DT", color(255, 165, 0, 255))
        --                     elseif globals.realtime >= data.return_time then
        --                         -- Restore doubletap to its original state after delay
        --                         refs.doubletap:set(data.doubletap_state)
                                
        --                         data.should_return = false
        --                         data.in_action = false
        --                         data.return_time = 0
                                
        --                         console_print("Ideal Tick: DT restored after delay", color(0, 255, 0, 255))
        --                     end
        --                     return
        --                 end
                        
        --                 -- Calculate movement direction to return to saved position
        --                 local direction = data.auto_peek_position - current_pos
        --                 direction:normalize()
                        
        --                 -- Force movement toward the saved position
        --                 cmd.forwardmove = direction.x * 450
        --                 cmd.sidemove = direction.y * 450
        --             end
        --         end
        --     end)
        -- end

        -- anti_aim.create_move.ideal_tick()
    end
end

local visuals = { } do
    visuals.watermark = { } do
        visuals.watermark.text = "ANDROMEDA"
        visuals.watermark.letter_offsets = {}
        visuals.watermark.letter_colors = {}
        visuals.watermark.gs_font = render.load_font("Verdana", 10, "adi")
        visuals.watermark.fps_value = 0
        visuals.watermark.last_update_time = 0

        visuals.watermark.initialize = function()
            for i = 1, #visuals.watermark.text do
                visuals.watermark.letter_offsets[i] = 0
                visuals.watermark.letter_colors[i] = color(255, 255, 255, 255)
            end
        end

        visuals.watermark.update = function()
            if not ctx.menu.other.visuals.watermark:get() then return end

            visuals.watermark.text = "ANDROMEDA"
            local time = globals.realtime
            local is_rainbow = ctx.menu.other.visuals.watermark.rainbow:get()
            local static_color = ctx.menu.other.visuals.watermark.accent_color:get()

            
            if time - visuals.watermark.last_update_time >= 0.5 then
                visuals.watermark.fps_value = math.floor(1.0 / globals.frametime)
                visuals.watermark.last_update_time = time
            end

            
            if #visuals.watermark.letter_offsets ~= #visuals.watermark.text then
                visuals.watermark.letter_offsets = {}
                visuals.watermark.letter_colors = {}
                for i = 1, #visuals.watermark.text do
                    visuals.watermark.letter_offsets[i] = 0
                    visuals.watermark.letter_colors[i] = color(255, 255, 255, 255)
                end
            end

            
            for i = 1, #visuals.watermark.text do
                visuals.watermark.letter_offsets[i] = math.sin((time * 5.0) + (i * 0.3)) * 1.2
                visuals.watermark.letter_colors[i] = is_rainbow and visuals.watermark.get_rainbow_color((i - 1) * 15) or static_color
            end
        end

        visuals.watermark.render = function()
            if not ctx.menu.other.visuals.watermark:get() then return end

            if ctx.menu.other.visuals.watermark.style:get() == "Classic" then
                visuals.watermark.render_wave_watermark()
            else
                visuals.watermark.render_gamesense_watermark()
            end
        end

        visuals.watermark.render_wave_watermark = function()
            local screen = render.screen_size()
            local char_width = 10
            local start_x = (screen.x - (#visuals.watermark.text * char_width)) / 2
            local start_y = screen.y - 15

            for i = 1, #visuals.watermark.text do
                render.text(1, vector(start_x + (i-1) * char_width, start_y + visuals.watermark.letter_offsets[i]),
                           visuals.watermark.letter_colors[i], nil, visuals.watermark.text:sub(i, i))
            end
        end

        visuals.watermark.render_gamesense_watermark = function()
            local screen = render.screen_size()
            local padding = 8

            
            local script_name_nya = "andro"
            local script_name_hook = "meda"
            local time_str = visuals.watermark.get_time_str()
            local fps = tostring(visuals.watermark.fps_value)
            local ping = tostring(visuals.watermark.get_ping())
            local fps_label = "FPS"
            local ping_label = "PING"

            
            local nya_size = render.measure_text(1, nil, script_name_nya)
            local hook_size = render.measure_text(1, nil, script_name_hook)
            local fps_label_size = render.measure_text(2, nil, fps_label)
            local ping_label_size = render.measure_text(2, nil, ping_label)
            local fps_value_size = render.measure_text(1, nil, fps)
            local ping_value_size = render.measure_text(1, nil, ping)
            local time_size = render.measure_text(1, nil, time_str)

            
            local text_width = nya_size.x + hook_size.x + fps_value_size.x + fps_label_size.x +
                              ping_value_size.x + ping_label_size.x + time_size.x + 12
            local box_width = text_width + (padding * 2)
            local box_height = math.max(nya_size.y, hook_size.y, fps_label_size.y,
                                      ping_label_size.y, time_size.y) + (padding * 2) - 5
            local box_x = screen.x - box_width - 15
            local box_y = 5

            
            local accent = ctx.menu.other.visuals.watermark.rainbow:get() and
                          visuals.watermark.get_rainbow_color() or ctx.menu.other.visuals.watermark.accent_color:get()
            local bg = ctx.menu.other.visuals.watermark.background_color:get()
            local bg_transparent = color(bg.r, bg.g, bg.b, 0)
            local white = color(255, 255, 255, 255)

            
            local grad_mid = box_x + (box_width / 2)
            render.gradient(vector(box_x, box_y + 3), vector(grad_mid, box_y + box_height),
                           bg_transparent, bg, bg_transparent, bg, true)
            render.gradient(vector(grad_mid, box_y + 3), vector(box_x + box_width, box_y + box_height),
                           bg, bg_transparent, bg, bg_transparent, true)

            
            local x = box_x + padding
            local y = box_y + padding - 2

            render.text(1, vector(x, y), white, nil, script_name_nya)
            x = x + nya_size.x
            render.text(1, vector(x, y), accent, nil, script_name_hook)
            x = x + hook_size.x + 7

            render.text(1, vector(x, y), accent, nil, fps)
            x = x + fps_value_size.x
            render.text(2, vector(x, y + 1), white, nil, fps_label)
            x = x + fps_label_size.x + 7

            render.text(1, vector(x, y), accent, nil, ping)
            x = x + ping_value_size.x
            render.text(2, vector(x, y + 1), white, nil, ping_label)
            x = x + ping_label_size.x + 7

            render.text(1, vector(x, y), white, nil, time_str)
        end

        visuals.watermark.get_time_str = function()
            local t = common.get_system_time()
            return string.format("%02d:%02d:%02d", t.hours, t.minutes, t.seconds)
        end

        visuals.watermark.get_ping = function()
            local net = utils.net_channel()
            return net and math.floor(net.avg_latency[1] * 1000) or 0
        end

        visuals.watermark.get_rainbow_color = function(offset)
            offset = offset or 0
            local speed = ctx.menu.other.visuals.watermark.rainbow_speed:get() / 50
            local s = ctx.menu.other.visuals.watermark.rainbow_saturation:get()
            local v = ctx.menu.other.visuals.watermark.rainbow_brightness:get()
            local h = (globals.realtime * 100 * speed + offset) % 360

            h = h % 360
            s = s / 100
            v = v / 100

            local c = v * s
            local x = c * (1 - math.abs((h / 60) % 2 - 1))
            local m = v - c
            local r, g, b = 0, 0, 0

            if h < 60 then r, g, b = c, x, 0
            elseif h < 120 then r, g, b = x, c, 0
            elseif h < 180 then r, g, b = 0, c, x
            elseif h < 240 then r, g, b = 0, x, c
            elseif h < 300 then r, g, b = x, 0, c
            else r, g, b = c, 0, x end

            return color(
                math.floor((r + m) * 255),
                math.floor((g + m) * 255),
                math.floor((b + m) * 255),
                255
            )
        end
    end

    visuals.feature_indicators = { } do
        visuals.feature_indicators.fonts = {
            main = render.load_font("Calibri", 24, "adb"),
            icon = render.load_font("Segoe UI Symbol", 24, "adb")
        }
        visuals.feature_indicators.alphas = {}
        visuals.feature_indicators.positions = {}
        visuals.feature_indicators.colors = {
            active = color(220, 220, 220, 255),
            inactive = color(220, 220, 220, 180),
            dt_ready = color(220, 220, 220, 255),
            dt_recharging = color(255, 50, 50, 255),
            bomb_active = color(255, 0, 0, 255),
            bomb_inactive = color(255, 240, 140, 255),
            bomb_fatal = color(255, 0, 0, 255),
            bomb_non_fatal = color(255, 240, 100, 255)
        }

        visuals.feature_indicators.render = function()
            if not ctx.menu.other.visuals.feature_indicators:get() then return end

            local lp = entity.get_local_player()
            if not lp or not lp:is_alive() then return end

            
            local dt_active = refs.doubletap:get()
            local dt_charged = rage.exploit:get() == 1
            local hs_active = not dt_active and refs.hide_shots:get()
            local fd_active = refs.fake_duck:get()
            local fs_active = ctx.menu.anti_aim.freestanding:get()

            
            local binds = ui.get_binds() or {}
            local baim_active, sp_active, dmg_override = false, false, false

            for _, bind in ipairs(binds) do
                if bind.name:find("Body Aim") then baim_active = bind.active end
                if bind.name:find("Safe Points") then sp_active = bind.active end
                if bind.name:find("Min. Damage") then dmg_override = bind.active end
            end

            
            local bomb_active = bomb.state == true
            local bomb_planting = bomb.state == false
            local bomb_site = bomb.site or ""
            local bomb_damage = bomb.dmg or "SAFE"
            local bomb_time = bomb.c4time or 0
            local plant_percentage = bomb.plant_percentage or 0

            
            local indicators = {
                { id = "dt", text = "DT", icon = "", active = dt_active, color = dt_charged and visuals.feature_indicators.colors.dt_ready or visuals.feature_indicators.colors.dt_recharging },
                { id = "hs", text = "HS", icon = "", active = hs_active, color = visuals.feature_indicators.colors.active },
                { id = "fd", text = "DUCK", icon = "", active = fd_active, color = visuals.feature_indicators.colors.active },
                { id = "sp", text = "SP", icon = "", active = sp_active, color = visuals.feature_indicators.colors.active },
                { id = "body", text = "BODY", icon = "", active = baim_active, color = visuals.feature_indicators.colors.active },
                { id = "md", text = "MD", icon = "", active = dmg_override, color = visuals.feature_indicators.colors.active },
                { id = "fs", text = "FS", icon = "", active = fs_active, color = visuals.feature_indicators.colors.active },
            }

            
            if bomb.state ~= nil then
                if bomb_active or bomb_planting then
                    table.insert(indicators, {
                        id = "bomb_site", text = bomb_site, icon = "",
                        active = bomb_planting,
                        color = bomb_planting and visuals.feature_indicators.colors.bomb_inactive or visuals.feature_indicators.colors.bomb_active
                    })

                    if bomb_active then
                        table.insert(indicators, {
                            id = "bomb", text = string.format("%.1fs", bomb_time),
                            icon = "", active = true, color = visuals.feature_indicators.colors.bomb_inactive
                        })

                        if bomb_damage ~= "-0 HP" then
                            table.insert(indicators, {
                                id = "bomb_damage", text = bomb_damage,
                                icon = bomb_damage == "FATAL" and "" or "",
                                active = true,
                                color = bomb_damage == "FATAL" and visuals.feature_indicators.colors.bomb_fatal or visuals.feature_indicators.colors.bomb_non_fatal
                            })
                        end
                    end
                end
            end

            
            local enabled = ctx.menu.other.visuals.feature_indicators.enabled_indicators:get()
            local filtered = {}

            for _, ind in ipairs(indicators) do
                local id_upper = string.upper(ind.id)
                local is_enabled = false

                
                if id_upper:find("BOMB") then
                    for _, enabled_ind in ipairs(enabled) do
                        if enabled_ind == "BOMB" then
                            is_enabled = true
                            break
                        end
                    end
                else
                    
                    for _, enabled_ind in ipairs(enabled) do
                        if enabled_ind == ind.text then
                            is_enabled = true
                            break
                        end
                    end
                end

                if is_enabled then
                    table.insert(filtered, ind)
                end
            end

            
            local active_count = 0
            for _, ind in ipairs(filtered) do
                
                if visuals.feature_indicators.alphas[ind.id] == nil then
                    visuals.feature_indicators.alphas[ind.id] = ind.active and 255 or 0
                end

                
                local target = ind.active and 255 or 0
                visuals.feature_indicators.alphas[ind.id] = ctx.smoothy.new("ind_" .. ind.id, target, 0.1)

                if visuals.feature_indicators.alphas[ind.id] > 5 then
                    active_count = active_count + 1
                end
            end

            if active_count == 0 then return end

            
            local screen = render.screen_size()
            local spacing = 35
            local total_height = active_count * spacing
            local start_y = (screen.y * 0.7) - (total_height / 2)
            local current_y = start_y

            
            for _, ind in ipairs(filtered) do
                if visuals.feature_indicators.alphas[ind.id] < 5 then goto continue end

                
                if not visuals.feature_indicators.positions[ind.id] then
                    visuals.feature_indicators.positions[ind.id] = current_y
                end

                visuals.feature_indicators.positions[ind.id] = ctx.smoothy.new("ind_pos_" .. ind.id, current_y, 0.12)
                current_y = current_y + spacing

                
                local y_pos = visuals.feature_indicators.positions[ind.id]
                local alpha = visuals.feature_indicators.alphas[ind.id]
                local indicator_color = ind.color
                indicator_color.a = alpha
                local icon_x = 30
                local text_x = icon_x + 25

                
                local icon_width = render.measure_text(visuals.feature_indicators.fonts.icon, nil, ind.icon).x
                local text_width = render.measure_text(visuals.feature_indicators.fonts.main, nil, ind.text).x
                local total_width = icon_width + 25 + text_width

                
                local center_x = icon_x + (total_width / 2)
                local shadow_alpha = math.floor(alpha * 0.35)
                local shadow_color_transparent = color(0, 0, 0, 0)
                local shadow_color_visible = color(0, 0, 0, shadow_alpha)

                
                render.gradient(
                    vector(icon_x - 5, y_pos - 15),
                    vector(center_x, y_pos + 15),
                    shadow_color_transparent, shadow_color_visible,
                    shadow_color_transparent, shadow_color_visible
                )
                render.gradient(
                    vector(center_x, y_pos - 15),
                    vector(icon_x + total_width + 5, y_pos + 15),
                    shadow_color_visible, shadow_color_transparent,
                    shadow_color_visible, shadow_color_transparent
                )

                
                render.text(visuals.feature_indicators.fonts.icon, vector(icon_x, y_pos - 11), indicator_color, nil, ind.icon)
                render.text(visuals.feature_indicators.fonts.main, vector(text_x, y_pos - 10), indicator_color, nil, ind.text)

                
                if ind.id == "bomb_site" and bomb_planting then
                    local circle_x = text_x + text_width + 15
                    render.circle_outline(
                        vector(circle_x, y_pos),
                        color(0, 0, 0, alpha),
                        10, 0, 1, 3
                    )

                    render.circle_outline(
                        vector(circle_x, y_pos),
                        color(200, 200, 200, alpha),
                        10, 0, plant_percentage, 3
                    )
                end

                ::continue::
            end
        end
    end

    visuals.centered_indicators = { } do
        
        visuals.centered_indicators.FONT_SIZE = 2
        visuals.centered_indicators.Y_BASE_OFFSET = 20
        visuals.centered_indicators.SCOPE_MAX_OFFSET = 105
        visuals.centered_indicators.INDICATOR_SPACING = 9
        visuals.centered_indicators.TEXT_LABEL = "A N D R O M E D A"

        
        local SPEEDS = {
            ANIMATION = -1,
            SCOPE = 0.05,
            BIND = 0.05,
            MEASURE = 0.1,
            DIM = 0.1,
            DT_COLOR = 0.1,
            DMG = 0.15
        }

        visuals.centered_indicators.ANIMATION_SPEED = SPEEDS.ANIMATION
        visuals.centered_indicators.SCOPE_ANIMATION_SPEED = SPEEDS.SCOPE
        visuals.centered_indicators.BIND_ANIMATION_SPEED = SPEEDS.BIND
        visuals.centered_indicators.MEASURE_ANIMATION_SPEED = SPEEDS.MEASURE
        visuals.centered_indicators.DIM_TRANSITION_SPEED = SPEEDS.DIM
        visuals.centered_indicators.DT_COLOR_TRANSITION_SPEED = SPEEDS.DT_COLOR
        visuals.centered_indicators.DMG_ANIMATION_SPEED = SPEEDS.DMG

        
        visuals.centered_indicators.animated_text_cache = {}

        
        visuals.centered_indicators.animated_text = function(text, speed, from_clr, to_clr, alpha)
            local time = globals.realtime * (speed or 1.5)
            local cache_key = text .. tostring(time) .. tostring(from_clr) .. tostring(to_clr) .. tostring(alpha)

            if visuals.centered_indicators.animated_text_cache[cache_key] then
                return visuals.centered_indicators.animated_text_cache[cache_key]
            end

            local result = {}

            if from_clr and to_clr then
                for i = 1, #text do
                    local letter = text:sub(i, i)
                    local wave = math.abs(math.sin(time + i * 0.5))
                    local r = from_clr.r + (to_clr.r - from_clr.r) * wave
                    local g = from_clr.g + (to_clr.g - from_clr.g) * wave
                    local b = from_clr.b + (to_clr.b - from_clr.b) * wave
                    result[i] = ('\a%02x%02x%02x%02x%s\a7F7F7F00'):format(r, g, b, alpha or 255, letter)
                end
            else
                for i = 1, #text do
                    result[i] = text:sub(i, i)
                end
            end

            local final_result = table.concat(result)
            visuals.centered_indicators.animated_text_cache[cache_key] = final_result

            
            local cache_count = 0
            for _ in pairs(visuals.centered_indicators.animated_text_cache) do
                cache_count = cache_count + 1
            end

            if cache_count > 100 then
                visuals.centered_indicators.animated_text_cache = {}
            end

            return final_result
        end

        
        local bind_cache = {}
        local bind_cache_time = 0
        visuals.centered_indicators.get_bind = function(name)
            
            local current_time = globals.realtime
            if current_time - bind_cache_time > 0.1 then
                bind_cache = {}
                bind_cache_time = current_time

                for _, bind in ipairs(ui.get_binds() or {}) do
                    bind_cache[bind.name] = {bind.active, bind.name:match(".*%[(.*)%]") or ""}
                end
            end

            for bind_name, bind_data in pairs(bind_cache) do
                if bind_name:find(name) then
                    return bind_data
                end
            end

            return {false, ""}
        end

        
        local grenade_classes = {
            ["CHEGrenade"] = true,
            ["CFlashbang"] = true,
            ["CSmokeGrenade"] = true,
            ["CMolotovGrenade"] = true,
            ["CDecoyGrenade"] = true,
            ["CIncendiaryGrenade"] = true
        }

        visuals.centered_indicators.is_holding_grenade = function()
            local lp = entity.get_local_player()
            if not lp or not lp:is_alive() then return false end

            local weapon = entity.get(lp.m_hActiveWeapon)
            return weapon and grenade_classes[weapon:get_classname() or ""] ~= nil
        end

        
        local state_names = {"SHARED", "STAND", "MOVE", "AIR", "AIR+DUCK", "DUCK", "DUCK+MOVE", "SLOW", "FREESTAND", "MANUAL"}
        visuals.centered_indicators.get_state_name = function()
            return state_names[anti_aim.data.player_data.stateid or 2] or "STAND"
        end

        visuals.centered_indicators.render = function()
            local lp = entity.get_local_player()
            if not lp or not lp:is_alive() or not ctx.menu.other.visuals.centered_indicators:get() then return end

            local screen_size = render.screen_size()
            local screen_center = vector(screen_size.x / 2, screen_size.y / 2)
            local y_offset = ctx.menu.other.visuals.centered_indicators.offset:get()
            local accent_color = ctx.menu.other.visuals.centered_indicators.centered_indicators_color:get()

            
            local is_scoped = lp.m_bIsScoped
            local is_grenade = visuals.centered_indicators.is_holding_grenade()
            local scope_add = ctx.smoothy.new("scope_add", is_scoped and visuals.centered_indicators.SCOPE_MAX_OFFSET or 0, SPEEDS.SCOPE)
            local scoped_value = math.min(tonumber(scope_add) or 0, 100) / 100
            local dim_factor = ctx.smoothy.new("dim_factor", (is_scoped or is_grenade) and 0.5 or 1.0, SPEEDS.DIM)

            local scope_data = {
                offset = scope_add,
                value = scoped_value,
                dim = dim_factor
            }

            
            local label_measure = render.measure_text(visuals.centered_indicators.FONT_SIZE, nil, visuals.centered_indicators.TEXT_LABEL).x
            local title_x = screen_center.x + (label_measure + 5) / 2 * scope_data.value
            local title_y = screen_center.y + visuals.centered_indicators.Y_BASE_OFFSET + y_offset

            local alpha_color = (scope_data.value > 0.1) and 150 or 255
            local base_color = color(
                90 * dim_factor,
                90 * dim_factor,
                90 * dim_factor,
                alpha_color * dim_factor
            )

            local from_color = base_color
            local to_color = color(
                accent_color.r * dim_factor,
                accent_color.g * dim_factor,
                accent_color.b * dim_factor,
                accent_color.a * dim_factor
            )

            render.text(
                visuals.centered_indicators.FONT_SIZE,
                vector(title_x, title_y),
                base_color,
                "c",
                visuals.centered_indicators.animated_text(visuals.centered_indicators.TEXT_LABEL, SPEEDS.ANIMATION, from_color, to_color, 255 * dim_factor)
            )

            
            local add_y = 0
            local indicators = {
                {"DT", refs.doubletap:get()},
                {"OS-AA", not refs.doubletap:get() and refs.hide_shots:get()},
                {"DMG", visuals.centered_indicators.get_bind("Min. Damage")[1]}
            }

            local realtime = globals.realtime

            for _, indicator in ipairs(indicators) do
                local alpha_value = ctx.smoothy.new("bind_" .. indicator[1], indicator[2] and 255 or 0, SPEEDS.BIND)
                local alpha = math.min(alpha_value, 100) / 100

                if alpha > 0.01 then
                    add_y = add_y + visuals.centered_indicators.INDICATOR_SPACING * alpha
                    local measure = render.measure_text(visuals.centered_indicators.FONT_SIZE, nil, indicator[1]).x
                    local x_pos = screen_center.x + (measure + 5) / 2 * scope_data.value
                    local y_pos = screen_center.y + visuals.centered_indicators.Y_BASE_OFFSET + y_offset + add_y


                    local indicator_color = color(
                        255 * dim_factor,
                        255 * dim_factor,
                        255 * dim_factor,
                        alpha_color * alpha * dim_factor
                    )

                    if indicator[1] == "DT" then
                        local is_charged = rage.exploit:get() == 1
                        local dt_charge_value = ctx.smoothy.new("dt_charge", is_charged and 1 or 0, SPEEDS.DT_COLOR)

                        
                        local status_text = is_charged and "READY" or "CHARGING"

                        
                        if not visuals.centered_indicators.last_dt_status then
                            visuals.centered_indicators.last_dt_status = status_text
                            visuals.centered_indicators.dt_animation_start = 0
                        end

                        
                        if visuals.centered_indicators.last_dt_status ~= status_text then
                            visuals.centered_indicators.dt_animation_start = realtime
                            visuals.centered_indicators.last_dt_status = status_text
                        end

                        
                        local animation_duration = 0.15 
                        local progress = math.min(1, (realtime - visuals.centered_indicators.dt_animation_start) / animation_duration)

                        
                        local animated_text = ""
                        local total_chars = #status_text
                        local chars_to_show = math.floor(total_chars * progress)

                        for i = 1, chars_to_show do
                            animated_text = animated_text .. status_text:sub(i, i)
                        end

                        
                        local fade_in_alpha = math.min(255, alpha_color * alpha * dim_factor * progress)
                        local fade_out_alpha = math.min(255, alpha_color * alpha * dim_factor * (1 - progress))

                        
                        local status_alpha = visuals.centered_indicators.last_dt_status == status_text
                            and fade_in_alpha
                            or (progress < 0.5 and fade_out_alpha or fade_in_alpha)

                        local status_color = is_charged
                            and color(100 * dim_factor, 255 * dim_factor, 100 * dim_factor, status_alpha)
                            or color(255 * dim_factor, 50 * dim_factor, 50 * dim_factor, status_alpha)

                        
                        local dt_width = render.measure_text(visuals.centered_indicators.FONT_SIZE, nil, indicator[1]).x
                        local status_width = render.measure_text(visuals.centered_indicators.FONT_SIZE, nil, animated_text).x

                        
                        local center_x = x_pos

                        
                        local dt_x = center_x - ((dt_width + status_width) / 2) + (dt_width / 2) + ((dt_width + status_width) / 2 - 6) * scope_data.value
                        local status_x = dt_x + (dt_width / 2) + (status_width / 2)

                        
                        render.text(visuals.centered_indicators.FONT_SIZE, vector(dt_x, y_pos), indicator_color, "c", indicator[1])
                        render.text(visuals.centered_indicators.FONT_SIZE, vector(status_x, y_pos), status_color, "c", animated_text)
                    else
                        render.text(visuals.centered_indicators.FONT_SIZE, vector(x_pos, y_pos), indicator_color, "c", indicator[1])
                    end
                end
            end

            
            local state_name = visuals.centered_indicators.get_state_name()
            local state_measure = ctx.smoothy.new("measured_state", render.measure_text(visuals.centered_indicators.FONT_SIZE, nil, state_name).x, SPEEDS.MEASURE)

            
            if not visuals.centered_indicators.last_state_name then
                visuals.centered_indicators.last_state_name = state_name
                visuals.centered_indicators.animated_state_text = state_name
                visuals.centered_indicators.state_animation_start = 0
            end

            
            if visuals.centered_indicators.last_state_name ~= state_name then
                visuals.centered_indicators.state_animation_start = realtime
                visuals.centered_indicators.last_state_name = state_name
            end

            
            local animation_duration = 0.2 
            local progress = math.min(1, (realtime - visuals.centered_indicators.state_animation_start) / animation_duration)

            
            if progress < 1 then
                local total_chars = #state_name
                local chars_to_show = math.floor(total_chars * progress)
                local animated_text = state_name:sub(1, chars_to_show)
                visuals.centered_indicators.animated_state_text = animated_text
            else
                visuals.centered_indicators.animated_state_text = state_name
            end

            local state_color = color(255 * dim_factor, 255 * dim_factor, 255 * dim_factor, alpha_color * dim_factor)
            local state_x = screen_center.x - state_measure / 2 + (state_measure / 2 + 2) * scope_data.value
            local state_y = screen_center.y + visuals.centered_indicators.Y_BASE_OFFSET + 3 + add_y + y_offset

            render.text(visuals.centered_indicators.FONT_SIZE, vector(state_x, state_y), state_color, nil, visuals.centered_indicators.animated_state_text)
        end
    end

    visuals.damage_indicator = { } do
        
        visuals.damage_indicator.FONT_MAPPING = {["Verdana"] = 1, ["Pixel"] = 2, ["Console"] = 3, ["Bold"] = 4}
        visuals.damage_indicator.DMG_ANIMATION_SPEED = 0.1
        visuals.damage_indicator.Y_BASE_OFFSET = 20
        visuals.damage_indicator.DIM_TRANSITION_SPEED = 0.1

        
        visuals.damage_indicator.cached_dmg_text = ""
        visuals.damage_indicator.cached_measure = 0

        visuals.damage_indicator.get_bind = function(name)
            for _, bind in ipairs(ui.get_binds() or {}) do
                if bind.name:find(name) then
                    return {bind.active, bind.name:match(".*%[(.*)%]") or ""}
                end
            end
            return {false, ""}
        end

        visuals.damage_indicator.is_holding_grenade = function()
            local lp = entity.get_local_player()
            if not lp or not lp:is_alive() then return false end

            local weapon = entity.get(lp.m_hActiveWeapon)
            return weapon and (weapon:get_classname() or ""):find("Grenade") ~= nil
        end

        visuals.damage_indicator.is_damage_overrided = function()
            
            local bind_state = visuals.damage_indicator.get_bind("Min. Damage")[1]
            return bind_state 
        end

        visuals.damage_indicator.render = function(scope_data, dim_factor)
            
            local lp = entity.get_local_player()
            if not lp or not lp:is_alive() or not ctx.menu.other.visuals.damage_indicator:get() then return end

            
            local only_when_overrided = ctx.menu.other.visuals.damage_indicator.only_when_overrided:get()
            local is_overrided = visuals.damage_indicator.is_damage_overrided()

            if only_when_overrided and not is_overrided then
                return
            end

            local current_mindmg = refs.minimum_damage:get()
            if current_mindmg < 0 then return end

            
            local screen_size = render.screen_size()
            local screen_center = vector(screen_size.x / 2, screen_size.y / 2)

            
            local is_scoped = lp.m_bIsScoped
            local is_grenade = visuals.damage_indicator.is_holding_grenade()
            local dim_factor = ctx.smoothy.new("dim_factor", (is_scoped or is_grenade) and 0.5 or 1.0, visuals.damage_indicator.DIM_TRANSITION_SPEED)

            
            local scope_value = scope_data and scope_data.value or 0

            
            local animated_mindmg
            if only_when_overrided then
                animated_mindmg = current_mindmg
            else
                animated_mindmg = ctx.smoothy.new("animated_mindmg", current_mindmg, visuals.damage_indicator.DMG_ANIMATION_SPEED)
            end

            
            local dmg_text = animated_mindmg < 1 and "AUTO" or tostring(math.floor(animated_mindmg + 0.5))

            
            if visuals.damage_indicator.cached_dmg_text ~= dmg_text then
                visuals.damage_indicator.cached_dmg_text = dmg_text
                local font_index = visuals.damage_indicator.FONT_MAPPING[ctx.menu.other.visuals.damage_indicator.select_font:get()] or 1
                visuals.damage_indicator.cached_measure = render.measure_text(font_index, nil, dmg_text).x
            end

            
            local dmg_x = screen_center.x + 3 
            local dmg_y = screen_center.y - 14  

            
            if scope_value and scope_value > 0 then
                dmg_x = dmg_x + 10 * scope_value 
            end

            
            local alpha_value = (scope_value and scope_value > 0.1) and 150 or 255

            
            local dmg_color = color(
                255 * dim_factor,
                255 * dim_factor,
                255 * dim_factor,
                alpha_value * dim_factor
            )

            
            local font_index = visuals.damage_indicator.FONT_MAPPING[ctx.menu.other.visuals.damage_indicator.select_font:get()] or 1
            render.text(font_index, vector(dmg_x, dmg_y), dmg_color, nil, dmg_text)
        end
    end

    visuals.notifications = { } do
        visuals.notifications.m_notify_text = {}
        visuals.notifications.cached_text_sizes = {} 

        visuals.notifications.add = function(text, color, time, use_console, type_text)
            
            color = color or { 255, 255, 255, 255 }
            time = time or 8.0

            
            local idx = #visuals.notifications.m_notify_text + 1

            
            if idx > 6 then
                table.remove(visuals.notifications.m_notify_text, 1)
                idx = 6
            end

            
            visuals.notifications.m_notify_text[idx] = {
                m_text = text,
                m_color = color,
                m_time = time,
                fade_start_time = globals.realtime,
                id = tostring(globals.realtime) 
            }

            
            if not visuals.notifications.cached_text_sizes[text] then
                visuals.notifications.cached_text_sizes[text] = {
                    normal = render.measure_text(1, "c", text),
                    small = render.measure_text(1, "c", string.upper(text))
                }
            end

            
            if use_console then
                local color_hex = string.format("%02X%02X%02X", color[1], color[2], color[3])
                print_raw(string.format("\a%s[Andromeda]\aFFFFFF %s", color_hex, text))
            end
        end

        visuals.notifications.think = function(screen_size, style)
            
            if not screen_size then return end

            local notify_count = #visuals.notifications.m_notify_text
            if notify_count == 0 then
                return
            end

            
            local center_x = screen_size.x * 0.5
            local base_y = screen_size.y * 0.1 + 50 
            local current_time = globals.realtime
            local frametime = globals.frametime

            
            local is_small = style == "small"

            
            for i = notify_count, 1, -1 do
                local notification = visuals.notifications.m_notify_text[i]

                
                notification.m_time = notification.m_time - frametime

                
                if notification.m_time <= 0.0 then
                    ctx.smoothy.reset("notify_alpha_" .. notification.id)
                    ctx.smoothy.reset("notify_y_" .. notification.id)
                    table.remove(visuals.notifications.m_notify_text, i)
                end
            end

            
            notify_count = #visuals.notifications.m_notify_text
            if notify_count == 0 then
                return
            end

            
            for idx = 1, notify_count do
                local notification = visuals.notifications.m_notify_text[idx]
                local text_to_render = is_small and string.upper(notification.m_text) or notification.m_text

                
                local text_size = is_small
                    and visuals.notifications.cached_text_sizes[notification.m_text].small
                    or visuals.notifications.cached_text_sizes[notification.m_text].normal

                local half_width = math.ceil(text_size.x * 0.5)

                
                local time_factor = math.min(1, (current_time - notification.fade_start_time) * 5)
                local fade_factor = math.min(1, notification.m_time * 5)
                local target_alpha = math.floor(255 * time_factor * fade_factor)

                
                local alpha = ctx.smoothy.new("notify_alpha_" .. notification.id, target_alpha, 0.1)

                
                if alpha < 1 then
                    goto continue
                end

                
                local target_y = base_y + (idx - 1) * 40
                local y_pos = ctx.smoothy.new("notify_y_" .. notification.id, target_y, 0.1)
                local smooth_center_y = screen_size.y - y_pos 

                local color_notify = notification.m_color

                
                render.rect(
                    vector(center_x - half_width - 4, smooth_center_y - 47),
                    vector(center_x + half_width + 5, smooth_center_y + text_size.y - 38),
                    color(12, 12, 12, alpha),
                    0
                )

                
                render.rect(
                    vector(center_x - half_width - 8, smooth_center_y - 51),
                    vector(center_x + half_width + 9, smooth_center_y - 48),
                    color(40, 40, 40, alpha),
                    0
                )

                render.rect(
                    vector(center_x - half_width - 5, smooth_center_y - 48),
                    vector(center_x + half_width + 5, smooth_center_y - 47),
                    color(60, 60, 60, alpha),
                    0
                )

                
                render.rect(
                    vector(center_x - half_width - 10, smooth_center_y - 53),
                    vector(center_x - half_width - 9, smooth_center_y + text_size.y - 34),
                    color(12, 12, 12, alpha),
                    0
                )

                render.rect(
                    vector(center_x - half_width - 9, smooth_center_y - 51),
                    vector(center_x - half_width - 8, smooth_center_y + text_size.y - 33),
                    color(60, 60, 60, alpha),
                    0
                )

                render.rect(
                    vector(center_x - half_width - 8, smooth_center_y - 48),
                    vector(center_x - half_width - 5, smooth_center_y + text_size.y - 38),
                    color(40, 40, 40, alpha),
                    0
                )

                render.rect(
                    vector(center_x - half_width - 5, smooth_center_y - 48),
                    vector(center_x - half_width - 4, smooth_center_y + text_size.y - 39),
                    color(60, 60, 60, alpha),
                    0
                )

                
                render.rect(
                    vector(center_x + half_width + 10, smooth_center_y - 53),
                    vector(center_x + half_width + 11, smooth_center_y + text_size.y - 33),
                    color(12, 12, 12, alpha),
                    0
                )

                render.rect(
                    vector(center_x + half_width + 9, smooth_center_y - 52),
                    vector(center_x + half_width + 10, smooth_center_y + text_size.y - 34),
                    color(60, 60, 60, alpha),
                    0
                )

                render.rect(
                    vector(center_x + half_width + 6, smooth_center_y - 48),
                    vector(center_x + half_width + 9, smooth_center_y + text_size.y - 38),
                    color(40, 40, 40, alpha),
                    0
                )

                render.rect(
                    vector(center_x + half_width + 5, smooth_center_y - 48),
                    vector(center_x + half_width + 6, smooth_center_y + text_size.y - 38),
                    color(60, 60, 60, alpha),
                    0
                )

                
                render.rect(
                    vector(center_x - half_width - 10, smooth_center_y + text_size.y - 34),
                    vector(center_x + half_width + 10, smooth_center_y + text_size.y - 33),
                    color(12, 12, 12, alpha),
                    0
                )

                render.rect(
                    vector(center_x - half_width - 5, smooth_center_y + text_size.y - 39),
                    vector(center_x + half_width + 5, smooth_center_y + text_size.y - 38),
                    color(60, 60, 60, alpha),
                    0
                )

                render.rect(
                    vector(center_x - half_width - 8, smooth_center_y + text_size.y - 38),
                    vector(center_x + half_width + 9, smooth_center_y + text_size.y - 35),
                    color(40, 40, 40, alpha),
                    0
                )

                render.rect(
                    vector(center_x - half_width - 8, smooth_center_y + text_size.y - 35),
                    vector(center_x + half_width + 9, smooth_center_y + text_size.y - 34),
                    color(60, 60, 60, alpha),
                    0
                )

                
                local smooth_center_y = smooth_center_y - 46
                render.gradient(
                    vector(center_x - math.ceil(text_size.x / 2 + 3), smooth_center_y),
                    vector(center_x - 4, smooth_center_y + 1),
                    color(59, 175, 222, alpha),
                    color(202, 70, 205, alpha),
                    color(59, 175, 222, math.max(0, math.min(255, alpha)) - 100),
                    color(202, 70, 205, alpha),
                    true
                )

                render.gradient(
                    vector(center_x - 4, smooth_center_y),
                    vector(center_x + math.ceil(text_size.x / 2 + 4), smooth_center_y + 1),
                    color(202, 70, 205, alpha),
                    color(204, 227, 53, alpha),
                    color(202, 70, 205, alpha),
                    color(204, 227, 53, math.max(0, math.min(255, alpha)) - 100),
                    true
                )

                
                render.text(
                    1,
                    vector(center_x, smooth_center_y + text_size.y - 2),
                    color(209, 209, 209, alpha),
                    "c",
                    text_to_render
                )

                ::continue::
            end
        end

        visuals.notifications.initialize = function()
            
            g_notify = visuals.notifications
            visuals.notifications.cached_text_sizes = {}
        end
    end

    visuals.aimbot_logs = { } do
        visuals.aimbot_logs.logs = {}
        visuals.aimbot_logs.hitbox_names = {
            [0] = 'generic',
            'head', 'chest', 'stomach',
            'left arm', 'right arm',
            'left leg', 'right leg',
            'neck', 'generic', 'gear'
        }
        visuals.aimbot_logs.weapon_actions = {["hegrenade"]="Naded",["inferno"]="Burned",["knife"]="Knifed"}

        visuals.aimbot_logs.add = function(text, color)
            
            local max_logs = ctx.menu.other.visuals.aimbot_logs.max_logs:get() or 8
            local current_time = globals.realtime

            for i = 1, math.min(#visuals.aimbot_logs.logs, max_logs - 1) do
                local log = visuals.aimbot_logs.logs[i]
                log.target_y = log.target_y + 20
                log.is_shifting = true
            end

            
            table.insert(visuals.aimbot_logs.logs, 1, {
                text = text,
                color = color or color(255, 255, 255, 255),
                time = current_time,
                x_pos = -200,
                alpha = 0,
                y_pos = 10,
                target_y = 10,
                is_shifting = false
            })

            
            if #visuals.aimbot_logs.logs > max_logs then
                table.remove(visuals.aimbot_logs.logs)
            end

            if ctx.menu.other.visuals.aimbot_logs.output:get("Console") then
                console_print(text, color)
            end
        end

        visuals.aimbot_logs.update = function()
            if not ctx.menu.other.visuals.aimbot_logs:get() then
                visuals.aimbot_logs.logs = {}
                return
            end

            local current_time = globals.realtime
            local fade_time = ctx.menu.other.visuals.aimbot_logs.time:get() or 5

            for i = #visuals.aimbot_logs.logs, 1, -1 do
                local log = visuals.aimbot_logs.logs[i]
                local time_diff = current_time - log.time

                
                if time_diff < 0.3 then
                    log.alpha = (time_diff / 0.3) * 255
                    log.x_pos = math.min(10, log.x_pos + (10 - log.x_pos) * 0.1)
                elseif time_diff > (fade_time - 0.7) then
                    log.alpha = 255 * (1 - ((time_diff - (fade_time - 0.7)) / 0.7))
                else
                    log.alpha = 255
                    log.x_pos = 10
                end

                
                if log.is_shifting then
                    log.y_pos = log.y_pos + (log.target_y - log.y_pos) * 0.1
                    if math.abs(log.y_pos - log.target_y) < 0.5 then
                        log.y_pos = log.target_y
                        log.is_shifting = false
                    end
                end

                
                if time_diff > fade_time then
                    table.remove(visuals.aimbot_logs.logs, i)
                end
            end
        end

        visuals.aimbot_logs.render = function()
            if not ctx.menu.other.visuals.aimbot_logs:get() then return end

            if not ctx.menu.other.visuals.aimbot_logs.output:get("Event") then return end

            if ctx.menu.other.visuals.aimbot_logs.event_style:get() == "Default" then
                return
            end

            local bg_color = ctx.menu.other.visuals.watermark.background_color:get()

            for _, log in ipairs(visuals.aimbot_logs.logs) do
                local alpha = math.clamp(log.alpha, 0, 255)
                if alpha <= 0 then goto continue end

                local text_width = render.measure_text(1, nil, log.text).x
                local box_width = text_width + 16
                local box_height = 18
                local start_x = log.x_pos
                local center_x = start_x + (box_width / 2)

                
                local bg_alpha = alpha * 0.8
                local bg_color_with_alpha = color(bg_color.r, bg_color.g, bg_color.b, bg_alpha)
                local bg_color_transparent = color(bg_color.r, bg_color.g, bg_color.b, 0)

                render.gradient(
                    vector(start_x, log.y_pos),
                    vector(center_x, log.y_pos + box_height),
                    bg_color_transparent, bg_color_with_alpha,
                    bg_color_transparent, bg_color_with_alpha,
                    true
                )

                render.gradient(
                    vector(center_x, log.y_pos),
                    vector(start_x + box_width, log.y_pos + box_height),
                    bg_color_with_alpha, bg_color_transparent,
                    bg_color_with_alpha, bg_color_transparent,
                    true
                )

                render.text(1, vector(start_x + 8, log.y_pos + 3), color(255, 255, 255, alpha), nil, log.text)

                ::continue::
            end
        end

        visuals.aimbot_logs.initialize = function()
            visuals.aimbot_logs.logs = {}

            events.aim_ack:set(function(shot)
                if not ctx.menu.other.visuals.aimbot_logs:get() then return end

                local target = entity.get(shot.target)
                if not target then return end

                local hitbox_name = visuals.aimbot_logs.hitbox_names[shot.hitgroup]
                local wanted_hitbox = visuals.aimbot_logs.hitbox_names[shot.wanted_hitgroup]

                if shot.state == nil then
                    local hit_color = ctx.menu.other.visuals.aimbot_logs.hit_color:get()

                    local log_text = string.format(
                        "\aFFFFFFFFHit \a%s%s\aFFFFFFFF's \a%s%s\aFFFFFFFF for \a%s%d\aFFFFFFFF damage [wanted: \a%s%s\aFFFFFFFF | dmg: \a%s%d\aFFFFFFFF | hc: \a%s%d%%\aFFFFFFFF | bt: \a%s%dt\aFFFFFFFF]",
                        hit_color:to_hex(), target:get_name(),
                        hit_color:to_hex(), hitbox_name,
                        hit_color:to_hex(), shot.damage,
                        hit_color:to_hex(), wanted_hitbox,
                        hit_color:to_hex(), shot.wanted_damage or 0,
                        hit_color:to_hex(), shot.hitchance or 0,
                        hit_color:to_hex(), shot.backtrack or 0
                    )

                    if ctx.menu.other.visuals.aimbot_logs.output:get("Event") then
                        if ctx.menu.other.visuals.aimbot_logs.event_style:get() == "Default" then
                            print_dev(log_text)
                        else
                            visuals.aimbot_logs.add(log_text, hit_color)
                        end
                    end

                    if ctx.menu.other.visuals.aimbot_logs.output:get("Notify") then
                        show_notification(string.format(
                            "\aFFFFFFFFHit \a%s%s\aFFFFFFFF's \a%s%s\aFFFFFFFF for \a%s%d\aFFFFFFFF damage",
                            hit_color:to_hex(), target:get_name(),
                            hit_color:to_hex(), hitbox_name,
                            hit_color:to_hex(), shot.damage
                        ), {hit_color.r, hit_color.g, hit_color.b, 255})
                    end
                else
                    local miss_color = ctx.menu.other.visuals.aimbot_logs.miss_color:get()
                    local log_text = string.format(
                        "\aFFFFFFFFMissed \a%s%s\aFFFFFFFF's \a%s%s\aFFFFFFFF due to \a%s%s\aFFFFFFFF [hc: \a%s%d%%\aFFFFFFFF | dmg: \a%s%d\aFFFFFFFF | bt: \a%s%d\aFFFFFFFF]",
                        miss_color:to_hex(), target:get_name(),
                        miss_color:to_hex(), wanted_hitbox,
                        miss_color:to_hex(), shot.state,
                        miss_color:to_hex(), shot.hitchance or 0,
                        miss_color:to_hex(), shot.wanted_damage or 0,
                        miss_color:to_hex(), shot.backtrack or 0
                    )

                    if ctx.menu.other.visuals.aimbot_logs.output:get("Event") then
                        if ctx.menu.other.visuals.aimbot_logs.event_style:get() == "Default" then
                            print_dev(log_text)
                        else
                            visuals.aimbot_logs.add(log_text, miss_color)
                        end
                    end

                    if ctx.menu.other.visuals.aimbot_logs.output:get("Notify") then
                        show_notification(string.format(
                            "\aFFFFFFFFMissed \a%s%s\aFFFFFFFF's \a%s%s\aFFFFFFFF due to \a%s%s\aFFFFFFFF",
                            miss_color:to_hex(), target:get_name(),
                            miss_color:to_hex(), wanted_hitbox,
                            miss_color:to_hex(), shot.state
                        ), {60, 180, 225, 255})
                    end
                end
            end)

            events.player_hurt:set(function(e)
                if not ctx.menu.other.visuals.aimbot_logs:get() then return end

                local me = entity.get_local_player()
                local attacker = entity.get(e.attacker, true)
                if attacker ~= me then return end

                local victim = entity.get(e.userid, true)
                if victim == me then return end

                local action = visuals.aimbot_logs.weapon_actions[e.weapon]
                if not action then return end

                local hit_color = ctx.menu.other.visuals.aimbot_logs.hit_color:get()
                local log_text = string.format(
                    "\aFFFFFFFF%s \a%s%s\aFFFFFFFF for \a%s%d\aFFFFFFFF damage [\a%s%d\aFFFFFFFF health remaining]",
                    action,
                    hit_color:to_hex(), victim:get_name(),
                    hit_color:to_hex(), e.dmg_health,
                    hit_color:to_hex(), e.health
                )

                if ctx.menu.other.visuals.aimbot_logs.event_style:get() == "Default" then
                    print_dev(log_text)
                else
                    visuals.aimbot_logs.add(log_text, hit_color)
                end
            end)
        end
    end
end

local misc = { } do
    misc.aspect_ratio = { } do
        misc.aspect_ratio.original_aspect_ratio = cvar.r_aspectratio:float()

        ctx.menu.other.misc.view.aspect_ratio:set_callback(function(item)
                if item:get() then
                local ratio = ctx.menu.other.misc.view.aspect_ratio.ratio_amount:get() / 100
                    cvar.r_aspectratio:float(ratio)
                else
                cvar.r_aspectratio:float(misc.aspect_ratio.original_aspect_ratio)
                end
            end, true)

        ctx.menu.other.misc.view.aspect_ratio.ratio_amount:set_callback(function()
            if ctx.menu.other.misc.view.aspect_ratio:get() then
                local ratio = ctx.menu.other.misc.view.aspect_ratio.ratio_amount:get() / 100
                    cvar.r_aspectratio:float(ratio)
                end
            end, true)
        end

    misc.viewmodel = { } do
        misc.viewmodel.original_values = {
                fov = cvar.viewmodel_fov:float(),
                x = cvar.viewmodel_offset_x:float(),
                y = cvar.viewmodel_offset_y:float(),
                z = cvar.viewmodel_offset_z:float()
            }

        misc.viewmodel.update = function()
            if ctx.menu.other.misc.view.viewmodel:get() then
                cvar.viewmodel_fov:float(ctx.menu.other.misc.view.viewmodel.viewmodel_fov:get() / 100, true)
                cvar.viewmodel_offset_x:float(ctx.menu.other.misc.view.viewmodel.viewmodel_x:get() / 100, true)
                cvar.viewmodel_offset_y:float(ctx.menu.other.misc.view.viewmodel.viewmodel_y:get() / 100, true)
                cvar.viewmodel_offset_z:float(ctx.menu.other.misc.view.viewmodel.viewmodel_z:get() / 100, true)
            else
                cvar.viewmodel_fov:float(misc.viewmodel.original_values.fov)
                cvar.viewmodel_offset_x:float(misc.viewmodel.original_values.x)
                cvar.viewmodel_offset_y:float(misc.viewmodel.original_values.y)
                cvar.viewmodel_offset_z:float(misc.viewmodel.original_values.z)
            end
        end
    end

    misc.ping_unlocker = { } do
        misc.ping_unlocker.update = function()
            if ctx.menu.other.misc.in_game.ping_unlocker:get() then
                cvar.sv_maxunlag:float(0.400)
                refs.fake_latency:override(ctx.menu.other.misc.in_game.ping_unlocker.ping_amount:get())
            else
                refs.fake_latency:override(0)
            end
        end
    end

    misc.trashtalk = { } do
        misc.trashtalk.phrases = {
            "˚₊‧꒰ა ＡＮＤＲＯＭＥＤＡ ໒꒱ ‧₊˚",
            ">⩊<",
            "⋆.˚✮ВАС ТРАХАЕТ ANDROMEDA✮˚.⋆",
            "✩♬ ₊˚.🎧⋆☾⋆⁺₊✧ ARLEKIN MUSIC В УШАХ БРАТЕЛЬНИК",
            "ARLEKIN MUSIC MAKES ME FELL LIKE A EVILDEALER",
            "FRIDAY 13TH",
            "𝐚𝐧𝐝𝐫𝐨𝐦𝐞𝐝𝐚 > 𝐚𝐥𝐥",
            "ОБХОДЫ VINTED ➜ safronov_exclusive",
            "это не шутки красивая сука в маршрутке",
            "у меня рекордный лонгджамп 250 пб",
            "arlekin 40 000 ambassador",
            "(╥﹏╥) этя тупа я щя катори без андромеда",
            "⛧°. ⋆༺ＤＡＮＣＥＣＯＣＡＣＯＬＡ༻⋆. °⛧",
            "eXpidors.Ru | HVH | ONLY SCOUT | MIRAGE | Roll",
            "ANDROMEDA VS REBELLION [ЛЕГЕНДАРНЫЙ ПОЕДИНОК 2025 ВЕКА НАХУЙ ГОДА МНЕ ПОХУЙ БЛЯ]",
            "𝒈𝒐𝒐𝒈 𝒍𝒖𝒄𝒌 𝒃𝒂𝒃𝒆!",
            "⋆｡‧₊°♱༺𓆩❦︎𓆪༻♱༉‧₊˚. ＡＮＤＲＯＭＥＤＡ   ＭＯＤＥ",
            "⪩. .⪨ я милашка стесняшка ft. testarossa.secret",
            "HVH HIGHLIGHTS FT. ANDROMEDA EVILDEALER",
            "800x600 gameplay (safronov pov)",
            "࣪𖤐 ⋆｡˚ｔｏｔａｌｌｙ ｄｏｍｉｎａｔｉｏｎ ｂｙ ａｎｄｒｏｍｅｄａ ⋆｡˚࣪𖤐",
            "࣪﷽",
            "࣪𝐋𝐮𝐜𝐢𝐟𝐞𝐫",
            "▄︻デ══━一💥",
            "𝖘𝖍𝖚𝖙 𝖚𝖕 𝖋𝖆𝖌𝖌𝖔𝖙",
            "✞︎𝖛𝖆𝖒𝖕𝖎𝖗𝖊✞︎",
            "𝐰𝐨𝐦𝐩 𝐰𝐨𝐦𝐩",
            "I know your 𝑔𝑎𝑦~",
            " ☠︎︎  ☠︎︎  ☠︎︎ ",
            "L☹︎VE",
            "Adolf $hitler",
            "+888",
            "ОБХОДЫ НА ВСЕ БЛЯ > 9 ДЕВЯТОК НАБЕРИКА",
            "▶︎ •၊၊||၊|။||||| 0:10",
            "𝕊𝕌𝕊𝕊𝕐 𝔹𝔸𝕂𝔸",
            "( ≖‿  ≖ )Heehee",
            "𝗖𝗘𝗢 𝗢𝗙 𝗢𝗛𝗜𝗢",
            "꧁ঔৣ☬✞𝐀𝐍𝐃𝐑𝐎𝐌𝐄𝐃𝐀✞☬ঔৣ꧂",
            "ඞඞඞඞඞඞඞඞඞඞ",
            "𝒱ℯ𝓇𝓎 𝒹ℯ𝓂𝓊𝓇ℯ",
            "HARDER!~ AH!~",
            "bruh ur so sus",
            "(≧ᗜ≦)",
            "▄︻デ══━一 ХЕДШОТИКИ",
            "𝑩𝑴𝑾☢",
            "▄︻╦芫≡══",
            "/̵͇̿̿/'̿'̿ ̿ ̿̿ ̿̿ ̿̿💥",
            "  ﷲ ﷽",
            "✙N-A-Z-I ✙",
            "▬▬ι════════ﺤ",
            "🗝suck my cock",
            "≽^•⩊•^≼ ₊˚⊹♡",
            "(つ⁎ᵕ ᴗ ᵕ⁎)つლ(ಥ益ಥლ)",
            "/ᐠ≽•ヮ•≼マ",
            "𝐍𝐈𝐑𝐕𝐀𝐍𝐀",
        }

        misc.trashtalk.last_phrase = ""

        misc.trashtalk.initialize = function()
            events.player_death:set(function(e)
                if not ctx.menu.other.misc.in_game.trashtalk:get() then return end

                local me = entity.get_local_player()
                if not me then return end

                local attacker = entity.get(e.attacker, true)
                if not attacker or attacker ~= me then return end

                local victim = entity.get(e.userid, true)
                if not victim or victim == me then return end

                
                local phrases_count = #misc.trashtalk.phrases
                if phrases_count == 0 then return end

                
                local random_index = math.random(1, phrases_count)
                local text = misc.trashtalk.phrases[random_index]

                
                if text == misc.trashtalk.last_phrase and phrases_count > 1 then
                    repeat
                        random_index = math.random(1, phrases_count)
                        text = misc.trashtalk.phrases[random_index]
                    until text ~= misc.trashtalk.last_phrase
                end

                
                misc.trashtalk.last_phrase = text

                
                local delay = utils.random_float(1.0, 3.0)
                utils.execute_after(delay, function()
                    utils.console_exec("say " .. text)
                end)
            end)
        end
    end

    misc.clantag = { } do
        misc.clantag.text = "andromeda"
        misc.clantag.last_time = 0
        misc.clantag.last_tag = ""

        misc.clantag.animate = function(text, speed)
            local animations = {}
            local length = #text

            
            
            for i = 0, length do
                table.insert(animations, text:sub(1, i))
            end

            
            for i = length - 1, 1, -1 do
                table.insert(animations, text:sub(1, i))
            end

            
            table.insert(animations, "")

            return animations
        end

        misc.clantag.initialize = function()
            
            misc.clantag.tags = misc.clantag.animate(misc.clantag.text, 0.5)

            events.net_update_end:set(function()
                if not ctx.menu.other.misc.in_game.clantag:get() then
                    if misc.clantag.last_tag ~= "" then
                        common.set_clan_tag("")
                        misc.clantag.last_tag = ""
                    end
                    return
                end

                local curtime = globals.curtime
                if curtime - misc.clantag.last_time < 0.5 then return end

                misc.clantag.last_time = curtime
                local index = math.floor(globals.curtime * 2) % #misc.clantag.tags + 1
                local tag = misc.clantag.tags[index]

                if tag ~= misc.clantag.last_tag then
                    common.set_clan_tag(tag)
                    misc.clantag.last_tag = tag
                end
            end)
        end
    end

    misc.fast_ladder = { } do
        misc.fast_ladder.initialize = function()
            local MOVETYPE_LADDER = 9

            local function update_ladder_movement(e)
                local pitch = render.camera_angles().x

                if e.forwardmove > 0 then
                    if pitch < 45 then
                        e.view_angles.x = 89

                        e.in_moveright = 1
                        e.in_moveleft = 0
                        e.in_forward = 0
                        e.in_back = 1

                        if e.sidemove == 0 then
                            e.view_angles.y = e.view_angles.y + 90
                        end

                        if e.sidemove < 0 then
                            e.view_angles.y = e.view_angles.y + 150
                        end

                        if e.sidemove > 0 then
                            e.view_angles.y = e.view_angles.y + 30
                        end
                    end
                end

                if e.forwardmove < 0 then
                    e.view_angles.x = 89

                    e.in_moveleft = 1
                    e.in_moveright = 0
                    e.in_forward = 1
                    e.in_back = 0

                    if e.sidemove == 0 then
                        e.view_angles.y = e.view_angles.y + 90
                    end

                    if e.sidemove > 0 then
                        e.view_angles.y = e.view_angles.y + 150
                    end

                    if e.sidemove < 0 then
                        e.view_angles.y = e.view_angles.y + 30
                    end
                end
            end

            events.createmove:set(function(e)
                if not ctx.menu.other.misc.movement.fast_ladder:get() then return end

                local me = entity.get_local_player()
                if me == nil then return end

                local movetype = me.m_MoveType
                if movetype ~= MOVETYPE_LADDER then return end

                update_ladder_movement(e)
            end)
        end
    end

    misc.no_fall_damage = { } do
        misc.no_fall_damage.initialize = function()
            local state = false

            local MATH_TAU = math.pi * 2.0
            local STEP = MATH_TAU / 8

            local function trace_fall(player, length)
                local origin = player:get_origin()

                for i = 0, MATH_TAU, STEP do
                    local sin = math.sin(i)
                    local cos = math.cos(i)

                    local x = origin.x + cos * 10
                    local y = origin.y + sin * 10

                    local start_pos = vector(x, y, origin.z)
                    local end_pos = start_pos:clone()

                    end_pos.z = end_pos.z - length

                    local trace = utils.trace_line(start_pos, end_pos, player)

                    if trace.fraction ~= 1 then
                        return true
                    end
                end

                return false
            end

            events.createmove:set(function(cmd)
                if not ctx.menu.other.misc.movement.no_fall_damage:get() then return end

                local player = entity.get_local_player()
                if not player or not player:is_alive() then return end

                local velocity = player.m_vecVelocity

                if velocity.z >= -500 then
                    state = false
                    return
                end

                if trace_fall(player, 15) then
                    state = false
                elseif trace_fall(player, 75) then
                    state = true
                end

                cmd.in_duck = state
            end)
        end
    end

    misc.super_toss = { } do
        misc.super_toss.initialize = function()
            local ui_overridden = false

            local ui_elements = {
                air_strafe = ui.find("Miscellaneous", "Main", "Movement", "Air Strafe"),
                strafe_assist = ui.find("Miscellaneous", "Main", "Movement", "Strafe Assist")
            }

            local last_throw_time = 0

            local function is_holding_grenade()
                local player = entity.get_local_player()
                if not player or not player:is_alive() then return false end

                local weapon = player:get_player_weapon()
                if not weapon then return false end

                local weapon_info = weapon:get_weapon_info()
                if not weapon_info then return false end

                return weapon_info.weapon_type == 9
            end

            local function resolve_grenade_throw(goal_angles, throw_speed, throw_strength, player_velocity)
                local goal_forward = vector():angles(goal_angles.x - 10 + math.abs(goal_angles.x) / 9, goal_angles.y)

                local player_velocity_multiplied = player_velocity * 1.25

                local grenade_speed = math.clamp(throw_speed * 0.9, 15, 750) *
                                    (math.clamp(throw_strength, 0, 1) * 0.7 + 0.3) *
                                    (100 / 100)

                local new_forward = goal_forward

                for _ = 1, 8 do
                    new_forward = (goal_forward * (new_forward * grenade_speed + player_velocity_multiplied):length() - player_velocity_multiplied) / grenade_speed
                    new_forward:normalize()
                end

                local new_angles = new_forward:angles()

                if new_angles.x > -10 then
                    new_angles.x = 0.9 * new_angles.x + 9
                else
                    new_angles.x = 1.125 * new_angles.x + 11.25
                end

                return new_angles
            end

            local function is_on_ground(player)
                if not player then return false end
                return bit.band(player.m_fFlags, 1) == 1
            end

            events.grenade_override_view:set(function(grenade)
                if not ctx.menu.other.misc.movement.super_toss:get() then return end

                local player = entity.get_local_player()
                if not player then return end

                local weapon = player:get_player_weapon()
                if not weapon then return end

                local weapon_info = weapon:get_weapon_info()
                if not weapon_info then return end

                grenade.angles = resolve_grenade_throw(
                    grenade.angles,
                    weapon_info.throw_velocity,
                    weapon.m_flThrowStrength,
                    grenade.velocity
                )

                last_throw_time = globals.curtime
            end)

            events.createmove:set(function(cmd)
                if ui_overridden then
                    if ui_elements.air_strafe then ui_elements.air_strafe:override() end
                    if ui_elements.strafe_assist then ui_elements.strafe_assist:override() end
                    ui_overridden = false
                end

                if not ctx.menu.other.misc.movement.super_toss:get() then return end

                if cmd.jitter_move ~= true then return end

                local local_player = entity.get_local_player()
                if not local_player or not local_player:is_alive() then return end

                local weapon = local_player:get_player_weapon()
                if not weapon then return end

                local weapon_info = weapon:get_weapon_info()
                if not weapon_info or weapon_info.weapon_type ~= 9 then return end

                local exploit_value = rage.exploit and rage.exploit:get() or 0
                if not (weapon.m_fThrowTime > 0 and weapon.m_fThrowTime - 0.1 * exploit_value <= globals.curtime) then
                    return
                end

                if not is_on_ground(player) then
                    if ui_elements.air_strafe then ui_elements.air_strafe:override(false) end
                    if ui_elements.strafe_assist then ui_elements.strafe_assist:override(false) end
                    ui_overridden = true
                end

                local simulated_local_player = local_player:simulate_movement()
                if simulated_local_player then
                    simulated_local_player:think()

                    cmd.view_angles = resolve_grenade_throw(
                        cmd.view_angles,
                        weapon_info.throw_velocity,
                        weapon.m_flThrowStrength,
                        simulated_local_player.velocity
                    )
                end
            end)

            events.shutdown:set(function()
                if ui_overridden then
                    if ui_elements.air_strafe then ui_elements.air_strafe:override() end
                    if ui_elements.strafe_assist then ui_elements.strafe_assist:override() end
                    ui_overridden = false
                end
            end)
        end
    end
end

function show_notification(text, color)
    visuals.notifications.add(text, color or {200, 200, 255, 255}, 5.0)
end

local config_system = { } do
    local config = pui.setup({ ctx.menu }, true)

    configdata = db.gangsta_code_here or { }
    configdata.cfg_list = configdata.cfg_list or {{'Default', 'W3siYW50aV9haW0iOnsiYW50aV9icnV0ZWZvcmNlIjpmYWxzZSwiYXZvaWRfYmFja3N0YWIiOnRydWUsImJ1aWxkZXIiOlt7ImFub21hbHlfeWF3IjpmYWxzZSwiYm9keV95YXciOiJPZmYiLCJmb3JjZV9kZWZlbnNpdmUiOmZhbHNlLCJoaWRkZW5fcGl0Y2giOmZhbHNlLCJoaWRkZW5feWF3IjpmYWxzZSwiaml0dGVyX21vZGUiOiJEZWZhdWx0IiwibWF4aW11bV95YXciOjAuMCwibWluaW11bV95YXciOjAuMCwib3ZlcnJpZGUiOmZhbHNlLCJyYW5kb21pemF0aW9uIjpmYWxzZSwic3RlcF9zaXplIjoxNS4wLCJ5YXciOjAuMCwieWF3X3NlcGVyYXRpb24iOjAuMCwieWF3X3NwaW4iOmZhbHNlLCJ5YXdfd2FycCI6MC4wLCJ+Ym9keV95YXciOnsiZGVsYXlfdHlwZSI6IkRlZmF1bHQiLCJob2xkX3RpY2tzIjowLjAsImppdHRlcl9zcGVlZCI6MS4wLCJtYXhfc3BlZWQiOjguMCwibWluX3NwZWVkIjoxLjAsInJhbmRvbWl6YXRpb24iOjAuMH0sIn5oaWRkZW5fcGl0Y2giOnsiY3VzdG9tIjowLjAsIm1heF9hbW91bnQiOjM1LjAsIm1pbl9hbW91bnQiOi0zNS4wLCJzZWxlY3RfdHlwZSI6Ik9mZiIsInN3YXlfbWF4Ijo2MC4wLCJzd2F5X21pbiI6LTYwLjAsInN3YXlfc3BlZWQiOjMuMH0sIn5oaWRkZW5feWF3Ijp7ImFtb3VudCI6MC4wLCJkZWxheSI6MS4wLCJkaXN0b3J0aW9uX2ZyZXF1ZW5jeSI6MjUuMCwiZGlzdG9ydGlvbl9yYW5nZSI6OTAuMCwiZGlzdG9ydGlvbl9zdGVwIjo1LjAsImxlZnRfdmFsdWUiOi0xMjAuMCwibWF4X2Ftb3VudCI6MzUuMCwibWluX2Ftb3VudCI6LTM1LjAsInJpZ2h0X3ZhbHVlIjoxMjAuMCwic2VsZWN0X3R5cGUiOiJTdGF0aWMiLCJzcGVlZCI6MTAuMH0sIn5yYW5kb21pemF0aW9uIjp7InJhbmRvbWl6YXRpb25fdmFsdWUiOjAuMH0sIn55YXdfc3BpbiI6eyJzbW9vdGgiOmZhbHNlLCJzcGVlZCI6MjAuMH19LHsiYW5vbWFseV95YXciOmZhbHNlLCJib2R5X3lhdyI6IkppdHRlciIsImZvcmNlX2RlZmVuc2l2ZSI6ZmFsc2UsImhpZGRlbl9waXRjaCI6ZmFsc2UsImhpZGRlbl95YXciOmZhbHNlLCJqaXR0ZXJfbW9kZSI6IkRlZmF1bHQiLCJtYXhpbXVtX3lhdyI6MC4wLCJtaW5pbXVtX3lhdyI6MC4wLCJvdmVycmlkZSI6dHJ1ZSwicmFuZG9taXphdGlvbiI6ZmFsc2UsInN0ZXBfc2l6ZSI6MTUuMCwieWF3IjotNS4wLCJ5YXdfc2VwZXJhdGlvbiI6NDQuMCwieWF3X3NwaW4iOmZhbHNlLCJ5YXdfd2FycCI6LTE3LjAsIn5ib2R5X3lhdyI6eyJkZWxheV90eXBlIjoiRGVmYXVsdCIsImhvbGRfdGlja3MiOjAuMCwiaml0dGVyX3NwZWVkIjoxLjAsIm1heF9zcGVlZCI6OC4wLCJtaW5fc3BlZWQiOjEuMCwicmFuZG9taXphdGlvbiI6MC4wfSwifmhpZGRlbl9waXRjaCI6eyJjdXN0b20iOjAuMCwibWF4X2Ftb3VudCI6MzUuMCwibWluX2Ftb3VudCI6LTM1LjAsInNlbGVjdF90eXBlIjoiT2ZmIiwic3dheV9tYXgiOjYwLjAsInN3YXlfbWluIjotNjAuMCwic3dheV9zcGVlZCI6My4wfSwifmhpZGRlbl95YXciOnsiYW1vdW50IjowLjAsImRlbGF5IjoxLjAsImRpc3RvcnRpb25fZnJlcXVlbmN5IjoyNS4wLCJkaXN0b3J0aW9uX3JhbmdlIjo5MC4wLCJkaXN0b3J0aW9uX3N0ZXAiOjUuMCwibGVmdF92YWx1ZSI6LTEyMC4wLCJtYXhfYW1vdW50IjozNS4wLCJtaW5fYW1vdW50IjotMzUuMCwicmlnaHRfdmFsdWUiOjEyMC4wLCJzZWxlY3RfdHlwZSI6IlN0YXRpYyIsInNwZWVkIjoxMC4wfSwifnJhbmRvbWl6YXRpb24iOnsicmFuZG9taXphdGlvbl92YWx1ZSI6MC4wfSwifnlhd19zcGluIjp7InNtb290aCI6ZmFsc2UsInNwZWVkIjoyMC4wfX0seyJhbm9tYWx5X3lhdyI6ZmFsc2UsImJvZHlfeWF3IjoiSml0dGVyIiwiZm9yY2VfZGVmZW5zaXZlIjpmYWxzZSwiaGlkZGVuX3BpdGNoIjpmYWxzZSwiaGlkZGVuX3lhdyI6ZmFsc2UsImppdHRlcl9tb2RlIjoiRGVmYXVsdCIsIm1heGltdW1feWF3IjowLjAsIm1pbmltdW1feWF3IjowLjAsIm92ZXJyaWRlIjp0cnVlLCJyYW5kb21pemF0aW9uIjpmYWxzZSwic3RlcF9zaXplIjoxNS4wLCJ5YXciOjUuMCwieWF3X3NlcGVyYXRpb24iOjM0LjAsInlhd19zcGluIjpmYWxzZSwieWF3X3dhcnAiOi0xMC4wLCJ+Ym9keV95YXciOnsiZGVsYXlfdHlwZSI6IkRlZmF1bHQiLCJob2xkX3RpY2tzIjowLjAsImppdHRlcl9zcGVlZCI6Mi4wLCJtYXhfc3BlZWQiOjguMCwibWluX3NwZWVkIjoxLjAsInJhbmRvbWl6YXRpb24iOjAuMH0sIn5oaWRkZW5fcGl0Y2giOnsiY3VzdG9tIjowLjAsIm1heF9hbW91bnQiOjM1LjAsIm1pbl9hbW91bnQiOi0zNS4wLCJzZWxlY3RfdHlwZSI6Ik9mZiIsInN3YXlfbWF4Ijo2MC4wLCJzd2F5X21pbiI6LTYwLjAsInN3YXlfc3BlZWQiOjMuMH0sIn5oaWRkZW5feWF3Ijp7ImFtb3VudCI6MC4wLCJkZWxheSI6MS4wLCJkaXN0b3J0aW9uX2ZyZXF1ZW5jeSI6MjUuMCwiZGlzdG9ydGlvbl9yYW5nZSI6OTAuMCwiZGlzdG9ydGlvbl9zdGVwIjo1LjAsImxlZnRfdmFsdWUiOi0xMjAuMCwibWF4X2Ftb3VudCI6MzUuMCwibWluX2Ftb3VudCI6LTM1LjAsInJpZ2h0X3ZhbHVlIjoxMjAuMCwic2VsZWN0X3R5cGUiOiJTdGF0aWMiLCJzcGVlZCI6MTAuMH0sIn5yYW5kb21pemF0aW9uIjp7InJhbmRvbWl6YXRpb25fdmFsdWUiOjEuMH0sIn55YXdfc3BpbiI6eyJzbW9vdGgiOmZhbHNlLCJzcGVlZCI6MjAuMH19LHsiYW5vbWFseV95YXciOmZhbHNlLCJib2R5X3lhdyI6IkppdHRlciIsImZvcmNlX2RlZmVuc2l2ZSI6dHJ1ZSwiaGlkZGVuX3BpdGNoIjpmYWxzZSwiaGlkZGVuX3lhdyI6ZmFsc2UsImppdHRlcl9tb2RlIjoiRGVmYXVsdCIsIm1heGltdW1feWF3IjowLjAsIm1pbmltdW1feWF3IjowLjAsIm92ZXJyaWRlIjp0cnVlLCJyYW5kb21pemF0aW9uIjpmYWxzZSwic3RlcF9zaXplIjoxNS4wLCJ5YXciOjUuMCwieWF3X3NlcGVyYXRpb24iOjQyLjAsInlhd19zcGluIjpmYWxzZSwieWF3X3dhcnAiOi0yNC4wLCJ+Ym9keV95YXciOnsiZGVsYXlfdHlwZSI6IkRlZmF1bHQiLCJob2xkX3RpY2tzIjoyLjAsImppdHRlcl9zcGVlZCI6NC4wLCJtYXhfc3BlZWQiOjguMCwibWluX3NwZWVkIjoxLjAsInJhbmRvbWl6YXRpb24iOjEuMH0sIn5oaWRkZW5fcGl0Y2giOnsiY3VzdG9tIjowLjAsIm1heF9hbW91bnQiOjM1LjAsIm1pbl9hbW91bnQiOi0zNS4wLCJzZWxlY3RfdHlwZSI6Ik9mZiIsInN3YXlfbWF4Ijo2MC4wLCJzd2F5X21pbiI6LTYwLjAsInN3YXlfc3BlZWQiOjMuMH0sIn5oaWRkZW5feWF3Ijp7ImFtb3VudCI6MC4wLCJkZWxheSI6MS4wLCJkaXN0b3J0aW9uX2ZyZXF1ZW5jeSI6NjAuMCwiZGlzdG9ydGlvbl9yYW5nZSI6MTgwLjAsImRpc3RvcnRpb25fc3RlcCI6MTAuMCwibGVmdF92YWx1ZSI6LTEyMC4wLCJtYXhfYW1vdW50IjozNS4wLCJtaW5fYW1vdW50IjotMzUuMCwicmlnaHRfdmFsdWUiOjEyMC4wLCJzZWxlY3RfdHlwZSI6IiIsInNwZWVkIjoxMC4wfSwifnJhbmRvbWl6YXRpb24iOnsicmFuZG9taXphdGlvbl92YWx1ZSI6MC4wfSwifnlhd19zcGluIjp7InNtb290aCI6ZmFsc2UsInNwZWVkIjoyMC4wfX0seyJhbm9tYWx5X3lhdyI6ZmFsc2UsImJvZHlfeWF3IjoiSml0dGVyIiwiZm9yY2VfZGVmZW5zaXZlIjp0cnVlLCJoaWRkZW5fcGl0Y2giOmZhbHNlLCJoaWRkZW5feWF3IjpmYWxzZSwiaml0dGVyX21vZGUiOiJEZWZhdWx0IiwibWF4aW11bV95YXciOjM1LjAsIm1pbmltdW1feWF3IjotMjAuMCwib3ZlcnJpZGUiOnRydWUsInJhbmRvbWl6YXRpb24iOmZhbHNlLCJzdGVwX3NpemUiOjIwLjAsInlhdyI6NS4wLCJ5YXdfc2VwZXJhdGlvbiI6MzguMCwieWF3X3NwaW4iOmZhbHNlLCJ5YXdfd2FycCI6LTYuMCwifmJvZHlfeWF3Ijp7ImRlbGF5X3R5cGUiOiJEZWZhdWx0IiwiaG9sZF90aWNrcyI6NTAuMCwiaml0dGVyX3NwZWVkIjoyLjAsIm1heF9zcGVlZCI6MTEuMCwibWluX3NwZWVkIjo0LjAsInJhbmRvbWl6YXRpb24iOjAuMH0sIn5oaWRkZW5fcGl0Y2giOnsiY3VzdG9tIjowLjAsIm1heF9hbW91bnQiOjM1LjAsIm1pbl9hbW91bnQiOi0zNS4wLCJzZWxlY3RfdHlwZSI6IlN3YXkiLCJzd2F5X21heCI6ODkuMCwic3dheV9taW4iOi0xLjAsInN3YXlfc3BlZWQiOjEuMH0sIn5oaWRkZW5feWF3Ijp7ImFtb3VudCI6MC4wLCJkZWxheSI6MTQuMCwiZGlzdG9ydGlvbl9mcmVxdWVuY3kiOjI1LjAsImRpc3RvcnRpb25fcmFuZ2UiOjkwLjAsImRpc3RvcnRpb25fc3RlcCI6NS4wLCJsZWZ0X3ZhbHVlIjotMTE1LjAsIm1heF9hbW91bnQiOjM1LjAsIm1pbl9hbW91bnQiOi0zNS4wLCJyaWdodF92YWx1ZSI6ODAuMCwic2VsZWN0X3R5cGUiOiJKaXR0ZXIiLCJzcGVlZCI6MTAuMH0sIn5yYW5kb21pemF0aW9uIjp7InJhbmRvbWl6YXRpb25fdmFsdWUiOjEuMH0sIn55YXdfc3BpbiI6eyJzbW9vdGgiOnRydWUsInNwZWVkIjo4LjB9fSx7ImFub21hbHlfeWF3IjpmYWxzZSwiYm9keV95YXciOiJKaXR0ZXIiLCJmb3JjZV9kZWZlbnNpdmUiOmZhbHNlLCJoaWRkZW5fcGl0Y2giOmZhbHNlLCJoaWRkZW5feWF3IjpmYWxzZSwiaml0dGVyX21vZGUiOiJEZWZhdWx0IiwibWF4aW11bV95YXciOjAuMCwibWluaW11bV95YXciOjAuMCwib3ZlcnJpZGUiOnRydWUsInJhbmRvbWl6YXRpb24iOmZhbHNlLCJzdGVwX3NpemUiOjE1LjAsInlhdyI6MC4wLCJ5YXdfc2VwZXJhdGlvbiI6MjIuMCwieWF3X3NwaW4iOmZhbHNlLCJ5YXdfd2FycCI6MC4wLCJ+Ym9keV95YXciOnsiZGVsYXlfdHlwZSI6IkRlZmF1bHQiLCJob2xkX3RpY2tzIjowLjAsImppdHRlcl9zcGVlZCI6NC4wLCJtYXhfc3BlZWQiOjguMCwibWluX3NwZWVkIjoxLjAsInJhbmRvbWl6YXRpb24iOjAuMH0sIn5oaWRkZW5fcGl0Y2giOnsiY3VzdG9tIjowLjAsIm1heF9hbW91bnQiOjM1LjAsIm1pbl9hbW91bnQiOi0zNS4wLCJzZWxlY3RfdHlwZSI6Ik9mZiIsInN3YXlfbWF4Ijo2MC4wLCJzd2F5X21pbiI6LTYwLjAsInN3YXlfc3BlZWQiOjMuMH0sIn5oaWRkZW5feWF3Ijp7ImFtb3VudCI6MC4wLCJkZWxheSI6MS4wLCJkaXN0b3J0aW9uX2ZyZXF1ZW5jeSI6MjUuMCwiZGlzdG9ydGlvbl9yYW5nZSI6OTAuMCwiZGlzdG9ydGlvbl9zdGVwIjo1LjAsImxlZnRfdmFsdWUiOi0xMjAuMCwibWF4X2Ftb3VudCI6MzUuMCwibWluX2Ftb3VudCI6LTM1LjAsInJpZ2h0X3ZhbHVlIjoxMjAuMCwic2VsZWN0X3R5cGUiOiJTdGF0aWMiLCJzcGVlZCI6MTAuMH0sIn5yYW5kb21pemF0aW9uIjp7InJhbmRvbWl6YXRpb25fdmFsdWUiOjAuMH0sIn55YXdfc3BpbiI6eyJzbW9vdGgiOmZhbHNlLCJzcGVlZCI6MjAuMH19LHsiYW5vbWFseV95YXciOmZhbHNlLCJib2R5X3lhdyI6IkppdHRlciIsImZvcmNlX2RlZmVuc2l2ZSI6ZmFsc2UsImhpZGRlbl9waXRjaCI6ZmFsc2UsImhpZGRlbl95YXciOmZhbHNlLCJqaXR0ZXJfbW9kZSI6IkRlZmF1bHQiLCJtYXhpbXVtX3lhdyI6MC4wLCJtaW5pbXVtX3lhdyI6MC4wLCJvdmVycmlkZSI6dHJ1ZSwicmFuZG9taXphdGlvbiI6ZmFsc2UsInN0ZXBfc2l6ZSI6MTUuMCwieWF3IjowLjAsInlhd19zZXBlcmF0aW9uIjoxOC4wLCJ5YXdfc3BpbiI6ZmFsc2UsInlhd193YXJwIjowLjAsIn5ib2R5X3lhdyI6eyJkZWxheV90eXBlIjoiRGVmYXVsdCIsImhvbGRfdGlja3MiOjAuMCwiaml0dGVyX3NwZWVkIjo5LjAsIm1heF9zcGVlZCI6OC4wLCJtaW5fc3BlZWQiOjEuMCwicmFuZG9taXphdGlvbiI6MC4wfSwifmhpZGRlbl9waXRjaCI6eyJjdXN0b20iOjAuMCwibWF4X2Ftb3VudCI6MzUuMCwibWluX2Ftb3VudCI6LTM1LjAsInNlbGVjdF90eXBlIjoiT2ZmIiwic3dheV9tYXgiOjYwLjAsInN3YXlfbWluIjotNjAuMCwic3dheV9zcGVlZCI6My4wfSwifmhpZGRlbl95YXciOnsiYW1vdW50IjowLjAsImRlbGF5IjoxLjAsImRpc3RvcnRpb25fZnJlcXVlbmN5IjoyNS4wLCJkaXN0b3J0aW9uX3JhbmdlIjo5MC4wLCJkaXN0b3J0aW9uX3N0ZXAiOjUuMCwibGVmdF92YWx1ZSI6LTEyMC4wLCJtYXhfYW1vdW50IjozNS4wLCJtaW5fYW1vdW50IjotMzUuMCwicmlnaHRfdmFsdWUiOjEyMC4wLCJzZWxlY3RfdHlwZSI6IlN0YXRpYyIsInNwZWVkIjoxMC4wfSwifnJhbmRvbWl6YXRpb24iOnsicmFuZG9taXphdGlvbl92YWx1ZSI6MC4wfSwifnlhd19zcGluIjp7InNtb290aCI6ZmFsc2UsInNwZWVkIjoyMC4wfX0seyJhbm9tYWx5X3lhdyI6ZmFsc2UsImJvZHlfeWF3IjoiSml0dGVyIiwiZm9yY2VfZGVmZW5zaXZlIjp0cnVlLCJoaWRkZW5fcGl0Y2giOmZhbHNlLCJoaWRkZW5feWF3IjpmYWxzZSwiaml0dGVyX21vZGUiOiJEZWZhdWx0IiwibWF4aW11bV95YXciOjAuMCwibWluaW11bV95YXciOjAuMCwib3ZlcnJpZGUiOnRydWUsInJhbmRvbWl6YXRpb24iOmZhbHNlLCJzdGVwX3NpemUiOjE1LjAsInlhdyI6My4wLCJ5YXdfc2VwZXJhdGlvbiI6LTI5LjAsInlhd19zcGluIjpmYWxzZSwieWF3X3dhcnAiOi02LjAsIn5ib2R5X3lhdyI6eyJkZWxheV90eXBlIjoiRGVmYXVsdCIsImhvbGRfdGlja3MiOjAuMCwiaml0dGVyX3NwZWVkIjo1LjAsIm1heF9zcGVlZCI6OC4wLCJtaW5fc3BlZWQiOjEuMCwicmFuZG9taXphdGlvbiI6MC4wfSwifmhpZGRlbl9waXRjaCI6eyJjdXN0b20iOi04OS4wLCJtYXhfYW1vdW50IjozNS4wLCJtaW5fYW1vdW50IjotMzUuMCwic2VsZWN0X3R5cGUiOiJPZmYiLCJzd2F5X21heCI6NjAuMCwic3dheV9taW4iOi02MC4wLCJzd2F5X3NwZWVkIjozLjB9LCJ+aGlkZGVuX3lhdyI6eyJhbW91bnQiOjAuMCwiZGVsYXkiOjEzLjAsImRpc3RvcnRpb25fZnJlcXVlbmN5IjoyNS4wLCJkaXN0b3J0aW9uX3JhbmdlIjo5MC4wLCJkaXN0b3J0aW9uX3N0ZXAiOjUuMCwibGVmdF92YWx1ZSI6LTEzNS4wLCJtYXhfYW1vdW50IjozNS4wLCJtaW5fYW1vdW50IjotMzUuMCwicmlnaHRfdmFsdWUiOjcxLjAsInNlbGVjdF90eXBlIjoiSml0dGVyIiwic3BlZWQiOjEwLjB9LCJ+cmFuZG9taXphdGlvbiI6eyJyYW5kb21pemF0aW9uX3ZhbHVlIjowLjB9LCJ+eWF3X3NwaW4iOnsic21vb3RoIjpmYWxzZSwic3BlZWQiOjIwLjB9fSx7ImFub21hbHlfeWF3IjpmYWxzZSwiYm9keV95YXciOiJKaXR0ZXIiLCJmb3JjZV9kZWZlbnNpdmUiOmZhbHNlLCJoaWRkZW5fcGl0Y2giOmZhbHNlLCJoaWRkZW5feWF3IjpmYWxzZSwiaml0dGVyX21vZGUiOiJEZWZhdWx0IiwibWF4aW11bV95YXciOjAuMCwibWluaW11bV95YXciOjAuMCwib3ZlcnJpZGUiOnRydWUsInJhbmRvbWl6YXRpb24iOmZhbHNlLCJzdGVwX3NpemUiOjE1LjAsInlhdyI6MC4wLCJ5YXdfc2VwZXJhdGlvbiI6MC4wLCJ5YXdfc3BpbiI6ZmFsc2UsInlhd193YXJwIjowLjAsIn5ib2R5X3lhdyI6eyJkZWxheV90eXBlIjoiRGVmYXVsdCIsImhvbGRfdGlja3MiOjUwLjAsImppdHRlcl9zcGVlZCI6Ny4wLCJtYXhfc3BlZWQiOjIwLjAsIm1pbl9zcGVlZCI6MjAuMCwicmFuZG9taXphdGlvbiI6MTAuMH0sIn5oaWRkZW5fcGl0Y2giOnsiY3VzdG9tIjowLjAsIm1heF9hbW91bnQiOjM1LjAsIm1pbl9hbW91bnQiOi0zNS4wLCJzZWxlY3RfdHlwZSI6Ik9mZiIsInN3YXlfbWF4Ijo2MC4wLCJzd2F5X21pbiI6LTYwLjAsInN3YXlfc3BlZWQiOjMuMH0sIn5oaWRkZW5feWF3Ijp7ImFtb3VudCI6MC4wLCJkZWxheSI6MS4wLCJkaXN0b3J0aW9uX2ZyZXF1ZW5jeSI6MjUuMCwiZGlzdG9ydGlvbl9yYW5nZSI6OTAuMCwiZGlzdG9ydGlvbl9zdGVwIjo1LjAsImxlZnRfdmFsdWUiOi0xMjAuMCwibWF4X2Ftb3VudCI6MzUuMCwibWluX2Ftb3VudCI6LTM1LjAsInJpZ2h0X3ZhbHVlIjoxMjAuMCwic2VsZWN0X3R5cGUiOiJTdGF0aWMiLCJzcGVlZCI6MTAuMH0sIn5yYW5kb21pemF0aW9uIjp7InJhbmRvbWl6YXRpb25fdmFsdWUiOjAuMH0sIn55YXdfc3BpbiI6eyJzbW9vdGgiOnRydWUsInNwZWVkIjozOS4wfX0seyJhbm9tYWx5X3lhdyI6ZmFsc2UsImJvZHlfeWF3IjoiU3RhdGljIiwiZm9yY2VfZGVmZW5zaXZlIjpmYWxzZSwiaGlkZGVuX3BpdGNoIjpmYWxzZSwiaGlkZGVuX3lhdyI6ZmFsc2UsImppdHRlcl9tb2RlIjoiRGVmYXVsdCIsIm1heGltdW1feWF3IjowLjAsIm1pbmltdW1feWF3IjowLjAsIm92ZXJyaWRlIjp0cnVlLCJyYW5kb21pemF0aW9uIjpmYWxzZSwic3RlcF9zaXplIjoxNS4wLCJ5YXciOi0xLjAsInlhd19zZXBlcmF0aW9uIjoxLjAsInlhd19zcGluIjpmYWxzZSwieWF3X3dhcnAiOi0xLjAsIn5ib2R5X3lhdyI6eyJkZWxheV90eXBlIjoiRGVmYXVsdCIsImhvbGRfdGlja3MiOjAuMCwiaml0dGVyX3NwZWVkIjoxLjAsIm1heF9zcGVlZCI6OC4wLCJtaW5fc3BlZWQiOjEuMCwicmFuZG9taXphdGlvbiI6MC4wfSwifmhpZGRlbl9waXRjaCI6eyJjdXN0b20iOjYwLjAsIm1heF9hbW91bnQiOjM1LjAsIm1pbl9hbW91bnQiOi0zNS4wLCJzZWxlY3RfdHlwZSI6IkRvd24iLCJzd2F5X21heCI6NTAuMCwic3dheV9taW4iOjg5LjAsInN3YXlfc3BlZWQiOjEuMH0sIn5oaWRkZW5feWF3Ijp7ImFtb3VudCI6MC4wLCJkZWxheSI6MjAuMCwiZGlzdG9ydGlvbl9mcmVxdWVuY3kiOjEwMC4wLCJkaXN0b3J0aW9uX3JhbmdlIjoyNS4wLCJkaXN0b3J0aW9uX3N0ZXAiOjMwLjAsImxlZnRfdmFsdWUiOi04MC4wLCJtYXhfYW1vdW50IjozNS4wLCJtaW5fYW1vdW50IjotMzUuMCwicmlnaHRfdmFsdWUiOjgyLjAsInNlbGVjdF90eXBlIjoiSml0dGVyIiwic3BlZWQiOjEwLjB9LCJ+cmFuZG9taXphdGlvbiI6eyJyYW5kb21pemF0aW9uX3ZhbHVlIjoxLjB9LCJ+eWF3X3NwaW4iOnsic21vb3RoIjp0cnVlLCJzcGVlZCI6MS4wfX1dLCJjdXJyZW50X3N0YXRlIjoiQWlyIENyb3VjaCIsImN1c3RvbV9waGFzZV9vZmZzZXRzIjp7InBoYXNlXzEiOjI1LjAsInBoYXNlXzIiOi0xNS4wLCJwaGFzZV8zIjo0MC4wLCJwaGFzZV80IjotMzUuMCwicGhhc2VfNSI6MC4wfSwiZnJlZXN0YW5kaW5nIjpmYWxzZSwiaGVpZ2h0X2RpZmZlcmVuY2UiOjEyMC4wLCJtYW51YWxfeWF3IjoiRGlzYWJsZWQiLCJzYWZlX2hlYWRfdHJpZ2dlcnMiOlsiS25pZmUiLCJUYXNlciIsIn4iXSwic2VjdGlvbiI6MS4wLCJ0d2Vha3MiOlsiV2FybXVwIEFBIiwiU2FmZS1IZWFkIiwifiJdLCJ+YW50aV9icnV0ZWZvcmNlIjp7ImN1c3RvbV9vZmZzZXRzIjp0cnVlLCJkZXRlY3Rpb25fY29vbGRvd24iOjEuMCwiZGV0ZWN0aW9uX3JhbmdlIjoxNTAuMH0sIn5mcmVlc3RhbmRpbmciOnsiYm9keV9mcmVlc3RhbmRpbmciOmZhbHNlLCJkaXNhYmxlX3lhd19tb2RpZmllcnMiOmZhbHNlfX0sIm90aGVyIjp7Im1pc2MiOnsiaW5fZ2FtZSI6eyJjbGFudGFnIjp0cnVlLCJwaW5nX3VubG9ja2VyIjpmYWxzZSwidHJhc2h0YWxrIjp0cnVlLCJ+cGluZ191bmxvY2tlciI6eyJwaW5nX2Ftb3VudCI6MTcwLjB9fSwibW92ZW1lbnQiOnsiZmFzdF9sYWRkZXIiOnRydWUsIm5vX2ZhbGxfZGFtYWdlIjp0cnVlLCJzdXBlcl90b3NzIjp0cnVlfSwic2VjdGlvbiI6Mi4wLCJ2aWV3Ijp7ImFzcGVjdF9yYXRpbyI6dHJ1ZSwidmlld21vZGVsIjp0cnVlLCJ+YXNwZWN0X3JhdGlvIjp7InJhdGlvX2Ftb3VudCI6MTYwLjB9LCJ+dmlld21vZGVsIjp7InZpZXdtb2RlbF9mb3YiOjY4MDAuMCwidmlld21vZGVsX3giOjI1MC4wLCJ2aWV3bW9kZWxfeSI6MC4wLCJ2aWV3bW9kZWxfeiI6LTE1MC4wfX19LCJ2aXN1YWxzIjp7ImFpbWJvdF9sb2dzIjp0cnVlLCJjZW50ZXJlZF9pbmRpY2F0b3JzIjpmYWxzZSwiZGFtYWdlX2luZGljYXRvciI6dHJ1ZSwiZmVhdHVyZV9pbmRpY2F0b3JzIjp0cnVlLCJxdWlja19rbmlmZV9zd2l0Y2giOmZhbHNlLCJ3YXRlcm1hcmsiOnsiYWNjZW50X2NvbG9yIjoiIzdDQzExNUZGIiwiYmFja2dyb3VuZF9jb2xvciI6IiMxMTExMTFBQSIsInJhaW5ib3ciOmZhbHNlLCJyYWluYm93X2JyaWdodG5lc3MiOjEwMC4wLCJyYWluYm93X3NhdHVyYXRpb24iOjEwMC4wLCJyYWluYm93X3NwZWVkIjo0MC4wLCJzdHlsZSI6IkdyYWRpZW50In0sIn5haW1ib3RfbG9ncyI6eyJldmVudF9zdHlsZSI6IlJlbmRlciIsImhpdF9jb2xvciI6IiM3Q0MzMERGRiIsIm1heF9sb2dzIjo1LjAsIm1pc3NfY29sb3IiOiIjRkYzMjMyRkYiLCJvdXRwdXQiOlsiQ29uc29sZSIsIkV2ZW50IiwifiJdLCJ0aW1lIjozLjB9LCJ+Y2VudGVyZWRfaW5kaWNhdG9ycyI6eyJjZW50ZXJlZF9pbmRpY2F0b3JzX2NvbG9yIjoiI0ZGNjRGRkZGIiwib2Zmc2V0IjowLjB9LCJ+ZGFtYWdlX2luZGljYXRvciI6eyJvbmx5X3doZW5fb3ZlcnJpZGVkIjp0cnVlLCJzZWxlY3RfZm9udCI6IlZlcmRhbmEifSwifmZlYXR1cmVfaW5kaWNhdG9ycyI6eyJlbmFibGVkX2luZGljYXRvcnMiOlsiRFQiLCJIUyIsIkRVQ0siLCJTUCIsIkJPRFkiLCJNRCIsIkZTIiwiQk9NQiIsIn4iXX19fX1d'}}
    configdata.menu_list = configdata.menu_list or {'Default'}

    configdata.cfg_list[1][2] = "W3siYW50aV9haW0iOnsiYW50aV9icnV0ZWZvcmNlIjpmYWxzZSwiYXZvaWRfYmFja3N0YWIiOnRydWUsImJ1aWxkZXIiOlt7ImFub21hbHlfeWF3IjpmYWxzZSwiYm9keV95YXciOiJPZmYiLCJmb3JjZV9kZWZlbnNpdmUiOmZhbHNlLCJoaWRkZW5fcGl0Y2giOmZhbHNlLCJoaWRkZW5feWF3IjpmYWxzZSwiaml0dGVyX21vZGUiOiJEZWZhdWx0IiwibWF4aW11bV95YXciOjAuMCwibWluaW11bV95YXciOjAuMCwib3ZlcnJpZGUiOmZhbHNlLCJyYW5kb21pemF0aW9uIjpmYWxzZSwic3RlcF9zaXplIjoxNS4wLCJ5YXciOjAuMCwieWF3X3NlcGVyYXRpb24iOjAuMCwieWF3X3NwaW4iOmZhbHNlLCJ5YXdfd2FycCI6MC4wLCJ+Ym9keV95YXciOnsiZGVsYXlfdHlwZSI6IkRlZmF1bHQiLCJob2xkX3RpY2tzIjowLjAsImppdHRlcl9zcGVlZCI6MS4wLCJtYXhfc3BlZWQiOjguMCwibWluX3NwZWVkIjoxLjAsInJhbmRvbWl6YXRpb24iOjAuMH0sIn5oaWRkZW5fcGl0Y2giOnsiY3VzdG9tIjowLjAsIm1heF9hbW91bnQiOjM1LjAsIm1pbl9hbW91bnQiOi0zNS4wLCJzZWxlY3RfdHlwZSI6Ik9mZiIsInN3YXlfbWF4Ijo2MC4wLCJzd2F5X21pbiI6LTYwLjAsInN3YXlfc3BlZWQiOjMuMH0sIn5oaWRkZW5feWF3Ijp7ImFtb3VudCI6MC4wLCJkZWxheSI6MS4wLCJkaXN0b3J0aW9uX2ZyZXF1ZW5jeSI6MjUuMCwiZGlzdG9ydGlvbl9yYW5nZSI6OTAuMCwiZGlzdG9ydGlvbl9zdGVwIjo1LjAsImxlZnRfdmFsdWUiOi0xMjAuMCwibWF4X2Ftb3VudCI6MzUuMCwibWluX2Ftb3VudCI6LTM1LjAsInJpZ2h0X3ZhbHVlIjoxMjAuMCwic2VsZWN0X3R5cGUiOiJTdGF0aWMiLCJzcGVlZCI6MTAuMH0sIn5yYW5kb21pemF0aW9uIjp7InJhbmRvbWl6YXRpb25fdmFsdWUiOjAuMH0sIn55YXdfc3BpbiI6eyJzbW9vdGgiOmZhbHNlLCJzcGVlZCI6MjAuMH19LHsiYW5vbWFseV95YXciOmZhbHNlLCJib2R5X3lhdyI6IkppdHRlciIsImZvcmNlX2RlZmVuc2l2ZSI6ZmFsc2UsImhpZGRlbl9waXRjaCI6ZmFsc2UsImhpZGRlbl95YXciOmZhbHNlLCJqaXR0ZXJfbW9kZSI6IkRlZmF1bHQiLCJtYXhpbXVtX3lhdyI6MC4wLCJtaW5pbXVtX3lhdyI6MC4wLCJvdmVycmlkZSI6dHJ1ZSwicmFuZG9taXphdGlvbiI6ZmFsc2UsInN0ZXBfc2l6ZSI6MTUuMCwieWF3IjotNS4wLCJ5YXdfc2VwZXJhdGlvbiI6NDQuMCwieWF3X3NwaW4iOmZhbHNlLCJ5YXdfd2FycCI6LTE3LjAsIn5ib2R5X3lhdyI6eyJkZWxheV90eXBlIjoiRGVmYXVsdCIsImhvbGRfdGlja3MiOjAuMCwiaml0dGVyX3NwZWVkIjoxLjAsIm1heF9zcGVlZCI6OC4wLCJtaW5fc3BlZWQiOjEuMCwicmFuZG9taXphdGlvbiI6MC4wfSwifmhpZGRlbl9waXRjaCI6eyJjdXN0b20iOjAuMCwibWF4X2Ftb3VudCI6MzUuMCwibWluX2Ftb3VudCI6LTM1LjAsInNlbGVjdF90eXBlIjoiT2ZmIiwic3dheV9tYXgiOjYwLjAsInN3YXlfbWluIjotNjAuMCwic3dheV9zcGVlZCI6My4wfSwifmhpZGRlbl95YXciOnsiYW1vdW50IjowLjAsImRlbGF5IjoxLjAsImRpc3RvcnRpb25fZnJlcXVlbmN5IjoyNS4wLCJkaXN0b3J0aW9uX3JhbmdlIjo5MC4wLCJkaXN0b3J0aW9uX3N0ZXAiOjUuMCwibGVmdF92YWx1ZSI6LTEyMC4wLCJtYXhfYW1vdW50IjozNS4wLCJtaW5fYW1vdW50IjotMzUuMCwicmlnaHRfdmFsdWUiOjEyMC4wLCJzZWxlY3RfdHlwZSI6IlN0YXRpYyIsInNwZWVkIjoxMC4wfSwifnJhbmRvbWl6YXRpb24iOnsicmFuZG9taXphdGlvbl92YWx1ZSI6MC4wfSwifnlhd19zcGluIjp7InNtb290aCI6ZmFsc2UsInNwZWVkIjoyMC4wfX0seyJhbm9tYWx5X3lhdyI6ZmFsc2UsImJvZHlfeWF3IjoiSml0dGVyIiwiZm9yY2VfZGVmZW5zaXZlIjpmYWxzZSwiaGlkZGVuX3BpdGNoIjpmYWxzZSwiaGlkZGVuX3lhdyI6ZmFsc2UsImppdHRlcl9tb2RlIjoiRGVmYXVsdCIsIm1heGltdW1feWF3IjowLjAsIm1pbmltdW1feWF3IjowLjAsIm92ZXJyaWRlIjp0cnVlLCJyYW5kb21pemF0aW9uIjpmYWxzZSwic3RlcF9zaXplIjoxNS4wLCJ5YXciOjUuMCwieWF3X3NlcGVyYXRpb24iOjM0LjAsInlhd19zcGluIjpmYWxzZSwieWF3X3dhcnAiOi0xMC4wLCJ+Ym9keV95YXciOnsiZGVsYXlfdHlwZSI6IkRlZmF1bHQiLCJob2xkX3RpY2tzIjowLjAsImppdHRlcl9zcGVlZCI6Mi4wLCJtYXhfc3BlZWQiOjguMCwibWluX3NwZWVkIjoxLjAsInJhbmRvbWl6YXRpb24iOjAuMH0sIn5oaWRkZW5fcGl0Y2giOnsiY3VzdG9tIjowLjAsIm1heF9hbW91bnQiOjM1LjAsIm1pbl9hbW91bnQiOi0zNS4wLCJzZWxlY3RfdHlwZSI6Ik9mZiIsInN3YXlfbWF4Ijo2MC4wLCJzd2F5X21pbiI6LTYwLjAsInN3YXlfc3BlZWQiOjMuMH0sIn5oaWRkZW5feWF3Ijp7ImFtb3VudCI6MC4wLCJkZWxheSI6MS4wLCJkaXN0b3J0aW9uX2ZyZXF1ZW5jeSI6MjUuMCwiZGlzdG9ydGlvbl9yYW5nZSI6OTAuMCwiZGlzdG9ydGlvbl9zdGVwIjo1LjAsImxlZnRfdmFsdWUiOi0xMjAuMCwibWF4X2Ftb3VudCI6MzUuMCwibWluX2Ftb3VudCI6LTM1LjAsInJpZ2h0X3ZhbHVlIjoxMjAuMCwic2VsZWN0X3R5cGUiOiJTdGF0aWMiLCJzcGVlZCI6MTAuMH0sIn5yYW5kb21pemF0aW9uIjp7InJhbmRvbWl6YXRpb25fdmFsdWUiOjEuMH0sIn55YXdfc3BpbiI6eyJzbW9vdGgiOmZhbHNlLCJzcGVlZCI6MjAuMH19LHsiYW5vbWFseV95YXciOmZhbHNlLCJib2R5X3lhdyI6IkppdHRlciIsImZvcmNlX2RlZmVuc2l2ZSI6dHJ1ZSwiaGlkZGVuX3BpdGNoIjpmYWxzZSwiaGlkZGVuX3lhdyI6ZmFsc2UsImppdHRlcl9tb2RlIjoiRGVmYXVsdCIsIm1heGltdW1feWF3IjowLjAsIm1pbmltdW1feWF3IjowLjAsIm92ZXJyaWRlIjp0cnVlLCJyYW5kb21pemF0aW9uIjpmYWxzZSwic3RlcF9zaXplIjoxNS4wLCJ5YXciOjUuMCwieWF3X3NlcGVyYXRpb24iOjQyLjAsInlhd19zcGluIjpmYWxzZSwieWF3X3dhcnAiOi0yNC4wLCJ+Ym9keV95YXciOnsiZGVsYXlfdHlwZSI6IkRlZmF1bHQiLCJob2xkX3RpY2tzIjoyLjAsImppdHRlcl9zcGVlZCI6NC4wLCJtYXhfc3BlZWQiOjguMCwibWluX3NwZWVkIjoxLjAsInJhbmRvbWl6YXRpb24iOjEuMH0sIn5oaWRkZW5fcGl0Y2giOnsiY3VzdG9tIjowLjAsIm1heF9hbW91bnQiOjM1LjAsIm1pbl9hbW91bnQiOi0zNS4wLCJzZWxlY3RfdHlwZSI6Ik9mZiIsInN3YXlfbWF4Ijo2MC4wLCJzd2F5X21pbiI6LTYwLjAsInN3YXlfc3BlZWQiOjMuMH0sIn5oaWRkZW5feWF3Ijp7ImFtb3VudCI6MC4wLCJkZWxheSI6MS4wLCJkaXN0b3J0aW9uX2ZyZXF1ZW5jeSI6NjAuMCwiZGlzdG9ydGlvbl9yYW5nZSI6MTgwLjAsImRpc3RvcnRpb25fc3RlcCI6MTAuMCwibGVmdF92YWx1ZSI6LTEyMC4wLCJtYXhfYW1vdW50IjozNS4wLCJtaW5fYW1vdW50IjotMzUuMCwicmlnaHRfdmFsdWUiOjEyMC4wLCJzZWxlY3RfdHlwZSI6IiIsInNwZWVkIjoxMC4wfSwifnJhbmRvbWl6YXRpb24iOnsicmFuZG9taXphdGlvbl92YWx1ZSI6MC4wfSwifnlhd19zcGluIjp7InNtb290aCI6ZmFsc2UsInNwZWVkIjoyMC4wfX0seyJhbm9tYWx5X3lhdyI6ZmFsc2UsImJvZHlfeWF3IjoiSml0dGVyIiwiZm9yY2VfZGVmZW5zaXZlIjp0cnVlLCJoaWRkZW5fcGl0Y2giOmZhbHNlLCJoaWRkZW5feWF3IjpmYWxzZSwiaml0dGVyX21vZGUiOiJEZWZhdWx0IiwibWF4aW11bV95YXciOjM1LjAsIm1pbmltdW1feWF3IjotMjAuMCwib3ZlcnJpZGUiOnRydWUsInJhbmRvbWl6YXRpb24iOmZhbHNlLCJzdGVwX3NpemUiOjIwLjAsInlhdyI6NS4wLCJ5YXdfc2VwZXJhdGlvbiI6MzguMCwieWF3X3NwaW4iOmZhbHNlLCJ5YXdfd2FycCI6LTYuMCwifmJvZHlfeWF3Ijp7ImRlbGF5X3R5cGUiOiJEZWZhdWx0IiwiaG9sZF90aWNrcyI6NTAuMCwiaml0dGVyX3NwZWVkIjoyLjAsIm1heF9zcGVlZCI6MTEuMCwibWluX3NwZWVkIjo0LjAsInJhbmRvbWl6YXRpb24iOjAuMH0sIn5oaWRkZW5fcGl0Y2giOnsiY3VzdG9tIjowLjAsIm1heF9hbW91bnQiOjM1LjAsIm1pbl9hbW91bnQiOi0zNS4wLCJzZWxlY3RfdHlwZSI6IlN3YXkiLCJzd2F5X21heCI6ODkuMCwic3dheV9taW4iOi0xLjAsInN3YXlfc3BlZWQiOjEuMH0sIn5oaWRkZW5feWF3Ijp7ImFtb3VudCI6MC4wLCJkZWxheSI6MTQuMCwiZGlzdG9ydGlvbl9mcmVxdWVuY3kiOjI1LjAsImRpc3RvcnRpb25fcmFuZ2UiOjkwLjAsImRpc3RvcnRpb25fc3RlcCI6NS4wLCJsZWZ0X3ZhbHVlIjotMTE1LjAsIm1heF9hbW91bnQiOjM1LjAsIm1pbl9hbW91bnQiOi0zNS4wLCJyaWdodF92YWx1ZSI6ODAuMCwic2VsZWN0X3R5cGUiOiJKaXR0ZXIiLCJzcGVlZCI6MTAuMH0sIn5yYW5kb21pemF0aW9uIjp7InJhbmRvbWl6YXRpb25fdmFsdWUiOjEuMH0sIn55YXdfc3BpbiI6eyJzbW9vdGgiOnRydWUsInNwZWVkIjo4LjB9fSx7ImFub21hbHlfeWF3IjpmYWxzZSwiYm9keV95YXciOiJKaXR0ZXIiLCJmb3JjZV9kZWZlbnNpdmUiOmZhbHNlLCJoaWRkZW5fcGl0Y2giOmZhbHNlLCJoaWRkZW5feWF3IjpmYWxzZSwiaml0dGVyX21vZGUiOiJEZWZhdWx0IiwibWF4aW11bV95YXciOjAuMCwibWluaW11bV95YXciOjAuMCwib3ZlcnJpZGUiOnRydWUsInJhbmRvbWl6YXRpb24iOmZhbHNlLCJzdGVwX3NpemUiOjE1LjAsInlhdyI6MC4wLCJ5YXdfc2VwZXJhdGlvbiI6MjIuMCwieWF3X3NwaW4iOmZhbHNlLCJ5YXdfd2FycCI6MC4wLCJ+Ym9keV95YXciOnsiZGVsYXlfdHlwZSI6IkRlZmF1bHQiLCJob2xkX3RpY2tzIjowLjAsImppdHRlcl9zcGVlZCI6NC4wLCJtYXhfc3BlZWQiOjguMCwibWluX3NwZWVkIjoxLjAsInJhbmRvbWl6YXRpb24iOjAuMH0sIn5oaWRkZW5fcGl0Y2giOnsiY3VzdG9tIjowLjAsIm1heF9hbW91bnQiOjM1LjAsIm1pbl9hbW91bnQiOi0zNS4wLCJzZWxlY3RfdHlwZSI6Ik9mZiIsInN3YXlfbWF4Ijo2MC4wLCJzd2F5X21pbiI6LTYwLjAsInN3YXlfc3BlZWQiOjMuMH0sIn5oaWRkZW5feWF3Ijp7ImFtb3VudCI6MC4wLCJkZWxheSI6MS4wLCJkaXN0b3J0aW9uX2ZyZXF1ZW5jeSI6MjUuMCwiZGlzdG9ydGlvbl9yYW5nZSI6OTAuMCwiZGlzdG9ydGlvbl9zdGVwIjo1LjAsImxlZnRfdmFsdWUiOi0xMjAuMCwibWF4X2Ftb3VudCI6MzUuMCwibWluX2Ftb3VudCI6LTM1LjAsInJpZ2h0X3ZhbHVlIjoxMjAuMCwic2VsZWN0X3R5cGUiOiJTdGF0aWMiLCJzcGVlZCI6MTAuMH0sIn5yYW5kb21pemF0aW9uIjp7InJhbmRvbWl6YXRpb25fdmFsdWUiOjAuMH0sIn55YXdfc3BpbiI6eyJzbW9vdGgiOmZhbHNlLCJzcGVlZCI6MjAuMH19LHsiYW5vbWFseV95YXciOmZhbHNlLCJib2R5X3lhdyI6IkppdHRlciIsImZvcmNlX2RlZmVuc2l2ZSI6ZmFsc2UsImhpZGRlbl9waXRjaCI6ZmFsc2UsImhpZGRlbl95YXciOmZhbHNlLCJqaXR0ZXJfbW9kZSI6IkRlZmF1bHQiLCJtYXhpbXVtX3lhdyI6MC4wLCJtaW5pbXVtX3lhdyI6MC4wLCJvdmVycmlkZSI6dHJ1ZSwicmFuZG9taXphdGlvbiI6ZmFsc2UsInN0ZXBfc2l6ZSI6MTUuMCwieWF3IjowLjAsInlhd19zZXBlcmF0aW9uIjoxOC4wLCJ5YXdfc3BpbiI6ZmFsc2UsInlhd193YXJwIjowLjAsIn5ib2R5X3lhdyI6eyJkZWxheV90eXBlIjoiRGVmYXVsdCIsImhvbGRfdGlja3MiOjAuMCwiaml0dGVyX3NwZWVkIjo5LjAsIm1heF9zcGVlZCI6OC4wLCJtaW5fc3BlZWQiOjEuMCwicmFuZG9taXphdGlvbiI6MC4wfSwifmhpZGRlbl9waXRjaCI6eyJjdXN0b20iOjAuMCwibWF4X2Ftb3VudCI6MzUuMCwibWluX2Ftb3VudCI6LTM1LjAsInNlbGVjdF90eXBlIjoiT2ZmIiwic3dheV9tYXgiOjYwLjAsInN3YXlfbWluIjotNjAuMCwic3dheV9zcGVlZCI6My4wfSwifmhpZGRlbl95YXciOnsiYW1vdW50IjowLjAsImRlbGF5IjoxLjAsImRpc3RvcnRpb25fZnJlcXVlbmN5IjoyNS4wLCJkaXN0b3J0aW9uX3JhbmdlIjo5MC4wLCJkaXN0b3J0aW9uX3N0ZXAiOjUuMCwibGVmdF92YWx1ZSI6LTEyMC4wLCJtYXhfYW1vdW50IjozNS4wLCJtaW5fYW1vdW50IjotMzUuMCwicmlnaHRfdmFsdWUiOjEyMC4wLCJzZWxlY3RfdHlwZSI6IlN0YXRpYyIsInNwZWVkIjoxMC4wfSwifnJhbmRvbWl6YXRpb24iOnsicmFuZG9taXphdGlvbl92YWx1ZSI6MC4wfSwifnlhd19zcGluIjp7InNtb290aCI6ZmFsc2UsInNwZWVkIjoyMC4wfX0seyJhbm9tYWx5X3lhdyI6ZmFsc2UsImJvZHlfeWF3IjoiSml0dGVyIiwiZm9yY2VfZGVmZW5zaXZlIjp0cnVlLCJoaWRkZW5fcGl0Y2giOmZhbHNlLCJoaWRkZW5feWF3IjpmYWxzZSwiaml0dGVyX21vZGUiOiJEZWZhdWx0IiwibWF4aW11bV95YXciOjAuMCwibWluaW11bV95YXciOjAuMCwib3ZlcnJpZGUiOnRydWUsInJhbmRvbWl6YXRpb24iOmZhbHNlLCJzdGVwX3NpemUiOjE1LjAsInlhdyI6My4wLCJ5YXdfc2VwZXJhdGlvbiI6LTI5LjAsInlhd19zcGluIjpmYWxzZSwieWF3X3dhcnAiOi02LjAsIn5ib2R5X3lhdyI6eyJkZWxheV90eXBlIjoiRGVmYXVsdCIsImhvbGRfdGlja3MiOjAuMCwiaml0dGVyX3NwZWVkIjo1LjAsIm1heF9zcGVlZCI6OC4wLCJtaW5fc3BlZWQiOjEuMCwicmFuZG9taXphdGlvbiI6MC4wfSwifmhpZGRlbl9waXRjaCI6eyJjdXN0b20iOi04OS4wLCJtYXhfYW1vdW50IjozNS4wLCJtaW5fYW1vdW50IjotMzUuMCwic2VsZWN0X3R5cGUiOiJPZmYiLCJzd2F5X21heCI6NjAuMCwic3dheV9taW4iOi02MC4wLCJzd2F5X3NwZWVkIjozLjB9LCJ+aGlkZGVuX3lhdyI6eyJhbW91bnQiOjAuMCwiZGVsYXkiOjEzLjAsImRpc3RvcnRpb25fZnJlcXVlbmN5IjoyNS4wLCJkaXN0b3J0aW9uX3JhbmdlIjo5MC4wLCJkaXN0b3J0aW9uX3N0ZXAiOjUuMCwibGVmdF92YWx1ZSI6LTEzNS4wLCJtYXhfYW1vdW50IjozNS4wLCJtaW5fYW1vdW50IjotMzUuMCwicmlnaHRfdmFsdWUiOjcxLjAsInNlbGVjdF90eXBlIjoiSml0dGVyIiwic3BlZWQiOjEwLjB9LCJ+cmFuZG9taXphdGlvbiI6eyJyYW5kb21pemF0aW9uX3ZhbHVlIjowLjB9LCJ+eWF3X3NwaW4iOnsic21vb3RoIjpmYWxzZSwic3BlZWQiOjIwLjB9fSx7ImFub21hbHlfeWF3IjpmYWxzZSwiYm9keV95YXciOiJKaXR0ZXIiLCJmb3JjZV9kZWZlbnNpdmUiOmZhbHNlLCJoaWRkZW5fcGl0Y2giOmZhbHNlLCJoaWRkZW5feWF3IjpmYWxzZSwiaml0dGVyX21vZGUiOiJEZWZhdWx0IiwibWF4aW11bV95YXciOjAuMCwibWluaW11bV95YXciOjAuMCwib3ZlcnJpZGUiOnRydWUsInJhbmRvbWl6YXRpb24iOmZhbHNlLCJzdGVwX3NpemUiOjE1LjAsInlhdyI6MC4wLCJ5YXdfc2VwZXJhdGlvbiI6MC4wLCJ5YXdfc3BpbiI6ZmFsc2UsInlhd193YXJwIjowLjAsIn5ib2R5X3lhdyI6eyJkZWxheV90eXBlIjoiRGVmYXVsdCIsImhvbGRfdGlja3MiOjUwLjAsImppdHRlcl9zcGVlZCI6Ny4wLCJtYXhfc3BlZWQiOjIwLjAsIm1pbl9zcGVlZCI6MjAuMCwicmFuZG9taXphdGlvbiI6MTAuMH0sIn5oaWRkZW5fcGl0Y2giOnsiY3VzdG9tIjowLjAsIm1heF9hbW91bnQiOjM1LjAsIm1pbl9hbW91bnQiOi0zNS4wLCJzZWxlY3RfdHlwZSI6Ik9mZiIsInN3YXlfbWF4Ijo2MC4wLCJzd2F5X21pbiI6LTYwLjAsInN3YXlfc3BlZWQiOjMuMH0sIn5oaWRkZW5feWF3Ijp7ImFtb3VudCI6MC4wLCJkZWxheSI6MS4wLCJkaXN0b3J0aW9uX2ZyZXF1ZW5jeSI6MjUuMCwiZGlzdG9ydGlvbl9yYW5nZSI6OTAuMCwiZGlzdG9ydGlvbl9zdGVwIjo1LjAsImxlZnRfdmFsdWUiOi0xMjAuMCwibWF4X2Ftb3VudCI6MzUuMCwibWluX2Ftb3VudCI6LTM1LjAsInJpZ2h0X3ZhbHVlIjoxMjAuMCwic2VsZWN0X3R5cGUiOiJTdGF0aWMiLCJzcGVlZCI6MTAuMH0sIn5yYW5kb21pemF0aW9uIjp7InJhbmRvbWl6YXRpb25fdmFsdWUiOjAuMH0sIn55YXdfc3BpbiI6eyJzbW9vdGgiOnRydWUsInNwZWVkIjozOS4wfX0seyJhbm9tYWx5X3lhdyI6ZmFsc2UsImJvZHlfeWF3IjoiU3RhdGljIiwiZm9yY2VfZGVmZW5zaXZlIjpmYWxzZSwiaGlkZGVuX3BpdGNoIjpmYWxzZSwiaGlkZGVuX3lhdyI6ZmFsc2UsImppdHRlcl9tb2RlIjoiRGVmYXVsdCIsIm1heGltdW1feWF3IjowLjAsIm1pbmltdW1feWF3IjowLjAsIm92ZXJyaWRlIjp0cnVlLCJyYW5kb21pemF0aW9uIjpmYWxzZSwic3RlcF9zaXplIjoxNS4wLCJ5YXciOi0xLjAsInlhd19zZXBlcmF0aW9uIjoxLjAsInlhd19zcGluIjpmYWxzZSwieWF3X3dhcnAiOi0xLjAsIn5ib2R5X3lhdyI6eyJkZWxheV90eXBlIjoiRGVmYXVsdCIsImhvbGRfdGlja3MiOjAuMCwiaml0dGVyX3NwZWVkIjoxLjAsIm1heF9zcGVlZCI6OC4wLCJtaW5fc3BlZWQiOjEuMCwicmFuZG9taXphdGlvbiI6MC4wfSwifmhpZGRlbl9waXRjaCI6eyJjdXN0b20iOjYwLjAsIm1heF9hbW91bnQiOjM1LjAsIm1pbl9hbW91bnQiOi0zNS4wLCJzZWxlY3RfdHlwZSI6IkRvd24iLCJzd2F5X21heCI6NTAuMCwic3dheV9taW4iOjg5LjAsInN3YXlfc3BlZWQiOjEuMH0sIn5oaWRkZW5feWF3Ijp7ImFtb3VudCI6MC4wLCJkZWxheSI6MjAuMCwiZGlzdG9ydGlvbl9mcmVxdWVuY3kiOjEwMC4wLCJkaXN0b3J0aW9uX3JhbmdlIjoyNS4wLCJkaXN0b3J0aW9uX3N0ZXAiOjMwLjAsImxlZnRfdmFsdWUiOi04MC4wLCJtYXhfYW1vdW50IjozNS4wLCJtaW5fYW1vdW50IjotMzUuMCwicmlnaHRfdmFsdWUiOjgyLjAsInNlbGVjdF90eXBlIjoiSml0dGVyIiwic3BlZWQiOjEwLjB9LCJ+cmFuZG9taXphdGlvbiI6eyJyYW5kb21pemF0aW9uX3ZhbHVlIjoxLjB9LCJ+eWF3X3NwaW4iOnsic21vb3RoIjp0cnVlLCJzcGVlZCI6MS4wfX1dLCJjdXJyZW50X3N0YXRlIjoiQWlyIENyb3VjaCIsImN1c3RvbV9waGFzZV9vZmZzZXRzIjp7InBoYXNlXzEiOjI1LjAsInBoYXNlXzIiOi0xNS4wLCJwaGFzZV8zIjo0MC4wLCJwaGFzZV80IjotMzUuMCwicGhhc2VfNSI6MC4wfSwiZnJlZXN0YW5kaW5nIjpmYWxzZSwiaGVpZ2h0X2RpZmZlcmVuY2UiOjEyMC4wLCJtYW51YWxfeWF3IjoiRGlzYWJsZWQiLCJzYWZlX2hlYWRfdHJpZ2dlcnMiOlsiS25pZmUiLCJUYXNlciIsIn4iXSwic2VjdGlvbiI6MS4wLCJ0d2Vha3MiOlsiV2FybXVwIEFBIiwiU2FmZS1IZWFkIiwifiJdLCJ+YW50aV9icnV0ZWZvcmNlIjp7ImN1c3RvbV9vZmZzZXRzIjp0cnVlLCJkZXRlY3Rpb25fY29vbGRvd24iOjEuMCwiZGV0ZWN0aW9uX3JhbmdlIjoxNTAuMH0sIn5mcmVlc3RhbmRpbmciOnsiYm9keV9mcmVlc3RhbmRpbmciOmZhbHNlLCJkaXNhYmxlX3lhd19tb2RpZmllcnMiOmZhbHNlfX0sIm90aGVyIjp7Im1pc2MiOnsiaW5fZ2FtZSI6eyJjbGFudGFnIjp0cnVlLCJwaW5nX3VubG9ja2VyIjpmYWxzZSwidHJhc2h0YWxrIjp0cnVlLCJ+cGluZ191bmxvY2tlciI6eyJwaW5nX2Ftb3VudCI6MTcwLjB9fSwibW92ZW1lbnQiOnsiZmFzdF9sYWRkZXIiOnRydWUsIm5vX2ZhbGxfZGFtYWdlIjp0cnVlLCJzdXBlcl90b3NzIjp0cnVlfSwic2VjdGlvbiI6Mi4wLCJ2aWV3Ijp7ImFzcGVjdF9yYXRpbyI6dHJ1ZSwidmlld21vZGVsIjp0cnVlLCJ+YXNwZWN0X3JhdGlvIjp7InJhdGlvX2Ftb3VudCI6MTYwLjB9LCJ+dmlld21vZGVsIjp7InZpZXdtb2RlbF9mb3YiOjY4MDAuMCwidmlld21vZGVsX3giOjI1MC4wLCJ2aWV3bW9kZWxfeSI6MC4wLCJ2aWV3bW9kZWxfeiI6LTE1MC4wfX19LCJ2aXN1YWxzIjp7ImFpbWJvdF9sb2dzIjp0cnVlLCJjZW50ZXJlZF9pbmRpY2F0b3JzIjpmYWxzZSwiZGFtYWdlX2luZGljYXRvciI6dHJ1ZSwiZmVhdHVyZV9pbmRpY2F0b3JzIjp0cnVlLCJxdWlja19rbmlmZV9zd2l0Y2giOmZhbHNlLCJ3YXRlcm1hcmsiOnsiYWNjZW50X2NvbG9yIjoiIzdDQzExNUZGIiwiYmFja2dyb3VuZF9jb2xvciI6IiMxMTExMTFBQSIsInJhaW5ib3ciOmZhbHNlLCJyYWluYm93X2JyaWdodG5lc3MiOjEwMC4wLCJyYWluYm93X3NhdHVyYXRpb24iOjEwMC4wLCJyYWluYm93X3NwZWVkIjo0MC4wLCJzdHlsZSI6IkdyYWRpZW50In0sIn5haW1ib3RfbG9ncyI6eyJldmVudF9zdHlsZSI6IlJlbmRlciIsImhpdF9jb2xvciI6IiM3Q0MzMERGRiIsIm1heF9sb2dzIjo1LjAsIm1pc3NfY29sb3IiOiIjRkYzMjMyRkYiLCJvdXRwdXQiOlsiQ29uc29sZSIsIkV2ZW50IiwifiJdLCJ0aW1lIjozLjB9LCJ+Y2VudGVyZWRfaW5kaWNhdG9ycyI6eyJjZW50ZXJlZF9pbmRpY2F0b3JzX2NvbG9yIjoiI0ZGNjRGRkZGIiwib2Zmc2V0IjowLjB9LCJ+ZGFtYWdlX2luZGljYXRvciI6eyJvbmx5X3doZW5fb3ZlcnJpZGVkIjp0cnVlLCJzZWxlY3RfZm9udCI6IlZlcmRhbmEifSwifmZlYXR1cmVfaW5kaWNhdG9ycyI6eyJlbmFibGVkX2luZGljYXRvcnMiOlsiRFQiLCJIUyIsIkRVQ0siLCJTUCIsIkJPRFkiLCJNRCIsIkZTIiwiQk9NQiIsIn4iXX19fX1d"
    
    local base64_encode = base64.encode
    local base64_decode = base64.decode
    local json_stringify = json.stringify
    local json_parse = json.parse
    local table_insert = table.insert
    local table_remove = table.remove
    
    local function play_sound()
        cvar.play:call("ambient\\tones\\elev1")
    end

    config_system.create_config = function(name)
        for i, cfg in ipairs(configdata.cfg_list) do
            if cfg[1] == name then
                return i 
            end
        end
        
        local new_id = #configdata.cfg_list + 1
        table_insert(configdata.cfg_list, {name, ""})
        table_insert(configdata.menu_list, name)
        db.gangsta_code_here = configdata
        return new_id
    end

    config_system.save_config = function(id)
        if id == 1 then return end
        local raw = config:save()
        configdata.cfg_list[id][2] = base64_encode(json_stringify(raw))
        play_sound()
        db.gangsta_code_here = configdata
    end

    config_system.update_values = function(id)
        local name = configdata.cfg_list[id][1]
        
        for k, v in ipairs(configdata.cfg_list) do
            configdata.menu_list[k] = v[1]
        end

        configdata.menu_list[id] = name .. "\a{Link Active}  [Loaded]"
    end

    config_system.remove_config = function(id)
        if id == 1 then return end

        table_remove(configdata.cfg_list, id)
        table_remove(configdata.menu_list, id)
        db.gangsta_code_here = configdata
    end

    config_system.load_config = function(id)
        local cfg_data = configdata.cfg_list[id][2]
        if not cfg_data or cfg_data == '' or id > #configdata.cfg_list then
            print("Error[data_base[".. id .."]]")
            return
        end

        config:load(json_parse(base64_decode(cfg_data)))
        play_sound()
    end

    configs = {
        cfg_selector = groups.home.configs:list('', configdata.menu_list),
        name = groups.home.configs:input("\v\f<file-pen>\r" .. "  Config name"),

        load = groups.home.configs:button("\v\f<upload>\r  Load", function()
            local id = configs.cfg_selector:get()
            config_system.update_values(id)
            config_system.load_config(id)
            configs.cfg_selector:update(configdata.menu_list)
        end, true),

        save = groups.home.configs:button("\v\f<floppy-disk>\r  Save", function()
            local id = configs.cfg_selector:get()
            local name = configs.name:get()
            
            if id == 1 and name and name ~= '' and name ~= ' ' then
                id = config_system.create_config(name)
                configs.cfg_selector:set(id)
                configs.cfg_selector:update(configdata.menu_list)
            elseif name and name ~= '' and name ~= ' ' then
                
                local exists = false
                for i, cfg in ipairs(configdata.cfg_list) do
                    if cfg[1] == name then
                        exists = true
                        id = i
                        configs.cfg_selector:set(id)
                        break
                    end
                end

                if not exists then
                    id = config_system.create_config(name)
                    configs.cfg_selector:set(id)
                    configs.cfg_selector:update(configdata.menu_list)
                end
            end

            config_system.save_config(id)
        end, true),

        remove = groups.home.configs:button("\aFF0000FF\f<trash-xmark>\aDEFAULT  Remove", function()
            config_system.remove_config(configs.cfg_selector:get())
            configs.cfg_selector:update(configdata.menu_list)
        end, true),

        import = groups.home.configs:button("\v\f<file-import>\r", function()
            config:load(json_parse(base64_decode(clipboard.get())))
            play_sound()
        end, true),

        export = groups.home.configs:button("\v\f<file-export>\r", function()
            clipboard.set(base64_encode(json_stringify(config:save())))
            play_sound()
        end, true),
    }

    configs.import:tooltip("• Import config from clipboard.")
    configs.export:tooltip("• Export config to clipboard.")
end

visuals.notifications.initialize()
visuals.aimbot_logs.initialize()
misc.trashtalk.initialize()
misc.clantag.initialize()
misc.fast_ladder.initialize()
misc.no_fall_damage.initialize()
misc.super_toss.initialize()

events.render:set(function()
    local player_data = anti_aim.data.player_data

    anti_aim.data.player_data.update(player_data)
    anti_aim.data.anti_aim_data.update_values()
    
    visuals.watermark.update()
    
    visuals.aimbot_logs.update()
    visuals.aimbot_logs.render()
    
    misc.viewmodel.update()
    misc.ping_unlocker.update()
    
    visuals.centered_indicators.render()
    visuals.damage_indicator.render()
    visuals.feature_indicators.render()
    
    visuals.notifications.think(render.screen_size(), "thin")
    
    visuals.watermark.render()
end)

events.createmove:set(function(cmd)
    anti_aim.create_move.run(cmd)
end)

anti_aim.create_move.quick_knife_switch()

events.round_start:set(function()
    anti_aim.data.anti_aim_data.reset_values()
end)

events.shutdown:set(function()
    cvar.r_aspectratio:float(misc.aspect_ratio.original_aspect_ratio)
    cvar.viewmodel_fov:float(misc.viewmodel.original_values.fov)
    cvar.viewmodel_offset_x:float(misc.viewmodel.original_values.x)
    cvar.viewmodel_offset_y:float(misc.viewmodel.original_values.y)
    cvar.viewmodel_offset_z:float(misc.viewmodel.original_values.z)
    refs.fake_latency:set(0)
    common.set_clan_tag("")
end)