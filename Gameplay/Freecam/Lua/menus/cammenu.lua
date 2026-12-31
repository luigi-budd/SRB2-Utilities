local ML = MenuLib

local Items = {objects = {}, maxpages = 0}

local function addItem(props)
	local page = props.page or 1
	Items.maxpages = max($, page)
	if Items.objects[page] == nil then Items.objects[page] = {}; end
	
	props.originalvalue = freecam_vars[props.attrib]
	table.insert(Items.objects[page], props)
end

do -- page 1
	local ROTATE_CAP = 170
	addItem({
		type = "slider",
		attrib = "rotation",
		label = "View Rotation",
		fixed_t = false,
		
		range = {MIN = -ROTATE_CAP, MAX = ROTATE_CAP},
		width = 232, page = 1
	})

	local cv_fov = CV_FindVar("fov")
	local FOV_MAX = 170
	local FOV_MIN = 5
	addItem({
		type = "slider",
		attrib = "fov",
		label = "Field of View",
		fixed_t = false,
		
		range = {MIN = 0, MAX = 1},
		dynaRange = function(self)
			local newmin = FOV_MIN - cv_fov.value/FU
			local newmax = FOV_MAX - cv_fov.value/FU
			
			self.range.MIN = newmin 
			self.range.MAX = newmax
		end,
		dynaLabel = function(self, current, value)
			return ("%d"):format(cv_fov.value/FU + value)
		end,
		dynaInput = function(self, value, buf)
			return value - (cv_fov.value/FU)
		end,
		
		width = 232, page = 1
	})

	addItem({
		type = "slider",
		attrib = "speed",
		label = "Camera Speed",
		fixed_t = true,
		
		range = {MIN = 2*FU, MAX = 200*FU},
		width = 232, page = 1
	})

	addItem({
		type = "slider",
		attrib = "friction",
		label = "Move Stiffness",
		fixed_t = true,
		
		dynaLabel = function(self, current, value)
			return ("%.1f"):format(FU - value)
		end,
		
		range = {MIN = 0, MAX = FU},
		width = 232, page = 1
	})
	addItem({
		type = "slider",
		attrib = "panfric",
		label = "Panning Stiffness",
		fixed_t = true,
		
		range = {MIN = 0, MAX = FU},
		width = 232, page = 1
	})

	addItem({
		type = "boolean",
		attrib = "noclip",
		label = "Noclipping",
		
		onstring = "On", offstring = "Off",
		buttonwidth = 34,
		width = 232, page = 1
	})

	addItem({
		type = "boolean",
		attrib = "frozen",
		label = "Freeze Camera",
		
		onstring = "Yes", offstring = "No",
		buttonwidth = 34,
		width = 232, page = 1
	})
end

do -- page 2
	addItem({
		type = "boolean",
		attrib = "hidehud",
		label = "Hide All Camera UI",
		
		onstring = "Yes", offstring = "No",
		buttonwidth = 34,
		width = 232, page = 2
	})
	addItem({
		type = "boolean",
		attrib = "drawcontrols",
		label = "Hide Controls And Position",
		
		onstring = "Yes", offstring = "No",
		buttonwidth = 34,
		width = 232, page = 2
	})

	addItem({
		type = "spacer", attrib = "", label = "",
		width = 232, page = 2
	})
	
	-- THESE NEED A TOOLTIP!!!!
	addItem({
		type = "",
		attrib = "",
		label = "Save Current Settings As...",
		
		-- this will let the user type a file name to save to
		-- itll save to like luafiles/clients/sutil-freecam or whatever
		-- this should also let the user know if this file already exists and whatever
		width = 232, page = 2
	})
	addItem({
		type = "",
		attrib = "",
		label = "Load Settings From File",
		
		-- ditto! but for loading
		width = 232, page = 2
	})
end

do -- page 3
	local function modebutton(v, menu, item, right,y, w, str, value)
		local c = freecam_vars.mode == value and (-48 + 16) or 0
		local hover = ML.mouseInZone(right-w, y, w,10) and not sld_grabbed
		if hover						
			c = $ + ((ML.client.mouseHeld > 0) and 4 or 2)
			ML.client.canPressSomething = true
			if (ML.client.mouseHeld == -1)
				S_StartSound(nil,sfx_menu1)
				freecam_vars.mode = value
				-- lol
				if value == FCAM_ATTACH and (freecam_vars.target and freecam_vars.target.valid)
					local char = freecam_vars.target.realmo or freecam_vars.target.mo
					local cam = freecam_vars.camera
					freecam_vars.disp.x = cam.x - char.x
					freecam_vars.disp.y = cam.y - char.y
					freecam_vars.disp.z = cam.z - char.z
				end
			end
		end
		v.drawFill((right - w),		y,   w,   10, 21 - c)
		v.drawFill((right - w)+1,	y+1, w-2, 1,  25 - c)
		v.drawFill((right - w)+1,	y+8, w-2, 1,  25 - c)
		v.drawFill((right - w+1),	y+1, 1,   8,  25 - c)
		v.drawFill((right - 2),		y+1, 1,   8,  25 - c)
		
		v.drawString(right - w/2, y + 3, str, V_ALLOWLOWERCASE, "small-thin-center")
		return w + 2
	end
	
	local function DoResetButton(v,menu,item,x,y)
		S_StartSound(nil, sfx_menu1)
		if LDemo and LDemo.ghosts[1]
			freecam_vars.target = LDemo.ghosts[1]
		else
			freecam_vars.target = consoleplayer
		end
		
		if freecam_vars.mode == FCAM_ATTACH
			local char = freecam_vars.target.realmo or freecam_vars.target.mo
			local cam = freecam_vars.camera
			freecam_vars.disp.x = cam.x - char.x
			freecam_vars.disp.y = cam.y - char.y
			freecam_vars.disp.z = cam.z - char.z
		end
	end
	local function ResetButtonName(v,menu,item,x,y)
		if LDemo and LDemo.ghosts[1]
			return LDemo.ghosts[1].name .. "\x87 (Replay Ghost)"
		else
			return "Track yourself"
		end
	end
	addItem({
		type = "custom",
		label = "Camera Mode",
		
		drawFunc = function(v, menu, item, x,y)
			local right = (x + item.width) - 4
			local buttonwidth = 50
			y = $ - 1
			
			right = $ - modebutton(v, menu, item, right, y, buttonwidth, "Player-Tracker", FCAM_TARGET)
			right = $ - modebutton(v, menu, item, right, y, buttonwidth, "Attached-Cam", FCAM_ATTACH)
			right = $ - modebutton(v, menu, item, right, y, buttonwidth, "Free-Cam", FCAM_FREE)
			y = $ + 11
			
			v.drawString(x + 4,y, "Change Tracking Player", V_ALLOWLOWERCASE, "left")
			y = $ + 10
			
			-- we have 224 px of work area now
			x = $ + 4
			local left = x
			local top = y
			local wid = 18
			
			local hilite = 64 + (7 * (sin(FixedAngle(leveltime*FU*6)) + FU)/2)/FU
			local selecting = -1
			if (freecam_vars.mode ~= FCAM_FREE)
				for i = 0, 31
					local play = players[i]
					if ML.mouseInZone(x,y, wid,wid)
					and (play and play.valid)
						selecting = i
						break
					end
					
					x = $ + wid + 1
					if (i + 1) % 11 == 0
						x = left
						y = $ + wid + 1
					end
				end
				x = left; y = top
			elseif ML.mouseInZone(x,y, 224,(wid + 1)*3)
				selecting = -2
			end
			ML.interpolate(v, false)
			
			for i = 0, 31
				local play = players[i]
				if not (play and play.valid)
					v.drawFill(x,y, wid, wid, 28)
					v.drawFill(x + 1,y + 1, wid - 2, wid - 2, 26)
				else
					local thisisme = (i == #freecam_vars.target)
					v.drawFill(x,y, wid, wid, thisisme and hilite or 0)
					
					local alpha = 0
					if not thisisme
						alpha = (selecting ~= i) and V_50TRANS or 0
					end
					
					v.drawScaled((x + 1)*FU,(y + 1)*FU, FU / 2,
						v.getSprite2Patch(play.skin, SPR2_XTRA, false, 0, 0, 0), alpha,
						v.getColormap(play.skin, play.skincolor + i)
					)
					
					if (selecting >= 0)
						if selecting ~= i
							v.drawFill(x,y, wid,wid, 31|V_30TRANS)
						else
							ML.client.canPressSomething = true
							if ML.client.mouseHeld == -1
								S_StartSound(nil, sfx_menu1)
								freecam_vars.target = players[i]
								
								if freecam_vars.mode == FCAM_ATTACH
									local char = freecam_vars.target.realmo or freecam_vars.target.mo
									local cam = freecam_vars.camera
									freecam_vars.disp.x = cam.x - char.x
									freecam_vars.disp.y = cam.y - char.y
									freecam_vars.disp.z = cam.z - char.z
								end
							end
						end
					elseif not thisisme
						v.drawFill(x,y, wid,wid, 31|V_50TRANS)
					end
					
					if freecam_vars.mode == FCAM_FREE
						v.drawFill(x,y, wid,wid, 31|V_20TRANS)
					end
				end
				
				x = $ + wid + 1
				if (i + 1) % 11 == 0
					x = left
					y = $ + wid + 1
				end
			end
			do -- reset button
				v.drawFill(x,y, wid,wid, 25)
				v.drawFill(x + 1,y + 1, wid - 2, wid - 2, 21)
				v.drawScaled((x + 1)*FU,(y + 1)*FU, FU / 2,
					v.cachePatch("FRCAM_RESET"), 0
				)
				if selecting == -1
					if ML.mouseInZone(x,y, wid,wid)
						selecting = -3
						ML.client.canPressSomething = true
						if ML.client.mouseHeld == -1
							DoResetButton(v,menu,item,x,y)
						end
					end
				end
			end
			
			if selecting == -2
				local cx = left + 224/2
				local cy = top + (wid + 1)*3/2 - 8
				local lol = 150
				v.drawFill(cx - lol/2, cy - 4, lol, 24, 31|V_10TRANS)
				v.drawString(cx, cy, "You can't track players while\nin Free-Cam mode.", V_RETURN8|V_ALLOWLOWERCASE, "thin-center")
			elseif selecting ~= -1 or selecting == -3
				local px = (ML.client.mouse_x / FU) + 6
				local py = (ML.client.mouse_y / FU) + 2
				local name = ""
				if selecting ~= -3
					name = players[selecting].name
					if (selecting == #freecam_vars.target)
						name = $ .. "\x82 (Tracking)"
					end
					if (selecting == #consoleplayer)
						name = $ .. "\x82 (You!)"
					end
				else
					name = ResetButtonName(v,menu,item,x,y)
				end
				local len = v.stringWidth(name, 0, "thin") / 2
				
				v.drawFill(px - 1,py - 1, len + 2, 6, 28)
				v.drawString(px,py, name, V_ALLOWLOWERCASE, "small-thin")
			end
		end,
		width = 232, page = 3
	})
end

local sld_id = 0
local sld_grabbed = false
local sld_grabid = 0
local sld_lastvalue = 0
local sld_display = {
	id = -1, progress = 0, tics = 0
}

local widths = {
	["BIG"] = 12,
	["MEDIUM"] = 10,
	["SMALL"] = 8
}
local drawRounded = function(v, x,y, w, size, clr)
	local wd = widths[size]
	if wd == nil then return end
	v.draw(x,y, v.cachePatch("SMENU_CIRC_"..size), 0, clr)
	v.drawStretched((x+(wd/2))*FU, y*FU, (w - wd)*FU, FU, v.cachePatch("SMENU_FILL_"..size),0, clr)
	v.draw(x+w,y, v.cachePatch("SMENU_CIRC_"..size), V_FLIP, clr)
end

local highlite_index = 16
local highlite_strong = V_80TRANS
local highlite_weak = V_90TRANS

local menu_buf = ""
local menu_bufid = MenuLib.newBufferID()

local currentitem
local Item_Slider_TextInput = function()
	local value
	if fixed
		value = tofixed(ML.client.textbuffer)
	else
		value = tonumber(ML.client.textbuffer)
	end
	if value == nil then return end
	if currentitem.dynaInput then value = currentitem.dynaInput(currentitem, value, ML.client.textbuffer); end
	value = clamp(currentitem.range.MIN, $, currentitem.range.MAX)
	
	freecam_vars[currentitem.attrib] = value
	menu_buf = ""
end

local function Item_Slider(v, menu, item, x,y)
	local right = (x + item.width) - 4
	local hover = false
	local fixed = item.fixed_t
	local attrib = freecam_vars[item.attrib]
	sld_id = $ + 1
	y = $ - 1
	
	if item.dynaRange then item.dynaRange(item); end
	
	-- text input button
	do
		local w = 20
		hover = ML.mouseInZone(right-w, y, w,10) and not sld_grabbed
		local c = 0
		if hover						
			c = (ML.client.mouseHeld > 0) and 4 or 2
			ML.client.canPressSomething = true
			if (ML.client.mouseHeld == -1)
				S_StartSound(nil,sfx_menu1)
				currentitem = item
				ML.startTextInput(menu_buf,menu_bufid, {
					onenter = Item_Slider_TextInput,
					tooltip = item.label.." \x86<"..(fixed and "decimal" or "integer")..">",
					--typesound = sfx_oldrad
				})
			end
		end
		v.drawFill((right - w),		y,   w,   10, 159 - c)
		v.drawFill((right - w)+1,	y+1, w-2, 1,  156 - c)
		v.drawFill((right - w)+1,	y+8, w-2, 1,  156 - c)
		v.drawFill((right - w+1),	y+1, 1,   8,  156 - c)
		v.drawFill((right - 2),		y+1, 1,   8,  156 - c)
		v.drawString(right - w/2, y, "...",0,"thin-center")
		right = $ - w
	end
	-- reset button
	do
		local w = 10
		local c = 0
		local hover = ML.mouseInZone(right-w, y, w,10) and not sld_grabbed
		if attrib == item.originalvalue
			c = -12
		elseif hover
			c = (ML.client.mouseHeld > 0) and 4 or 2
			ML.client.canPressSomething = true
			if (ML.client.mouseHeld == -1)
				S_StartSound(nil,sfx_menu1)
				freecam_vars[item.attrib] = item.originalvalue
			end
		end
		
		v.drawFill((right - w),		y,   w,   10, 12 - c)
		v.drawFill((right - w)+1,	y+1, w-2, 1,  18 - c)
		v.drawFill((right - w)+1,	y+8, w-2, 1,  18 - c)
		v.drawFill((right - w+1),	y+1, 1,   8,  18 - c)
		v.drawFill((right - 2),		y+1, 1,   8,  18 - c)
		v.drawString(right - w/2, y + 1, "<",(c == -12 and V_30TRANS or 0),"thin-center")
		right = $ - w
	end
	
	local slider_w = 80
	local slider_h = 10
	
	local str = (fixed and "%.1f" or "%d"):format(attrib)
	local slider_move = 0
	local hovering = false
	do
		local startx = (right - slider_w)*FU
		local endx = (slider_w - 2)*FU
		local MIN = item.range.MIN
		local MAX = item.range.MAX
		if not fixed
			MIN = $ * FU
			MAX = $ * FU
		end
		
		if not sld_grabbed
			if ML.mouseInZone(startx, y*FU, slider_w*FU, slider_h*FU, true)
				hovering = true
				ML.client.mouse_graphic = "ML_RBLX_DHOVER"
				if ML.client.mouseHeld == 1
					sld_grabbed = true
					sld_grabid = sld_id
				end
			end
		elseif /*ML.client.mouseHeld == -1
		and*/ sld_grabid == sld_id
			if ML.client.mouseHeld == -1
				sld_grabbed = false
				/*
				sld_display.id = sld_id
				sld_display.tics = consoleplayer.cmd.latency + 1
				sld_display.progress = FixedDiv(sld_lastvalue - MIN, MAX - MIN)
				*/
				sld_grabid = -1
			end
			
			if not fixed then sld_lastvalue = $/FU; end
			--ML.client.commandbuffer = cv_name.." "..(fixed and "%.1f" or "%d"):format(sld_lastvalue)
			freecam_vars[item.attrib] = sld_lastvalue
		end
		
		if sld_grabbed and sld_grabid == sld_id
			ML.client.mouse_graphic = "ML_RBLX_DGRAB"
			local progress = ML.clamp(0, FixedDiv(ML.client.mouse_x - startx, endx), FU)
			slider_move = FixedMul(progress, endx)
			
			local final = MIN + FixedMul(MAX - MIN, progress)
			sld_lastvalue = final
			if not fixed then final = $/FU; end
			str = (fixed and "%.1f" or "%d"):format(final)
			if item.dynaLabel then str = item.dynaLabel(item, str, final); end
		else
			local value = attrib
			if not fixed then value = $ * FU; end
			local progress = ML.clamp(0, FixedDiv(value - MIN, MAX - MIN), FU)
			if item.dynaLabel then str = item.dynaLabel(item, str, attrib); end
			
			/*
			if sld_display.tics and sld_display.id == sld_id
				progress = sld_display.progress
				local final = MIN + FixedMul(MAX - MIN, progress)
				if not fixed then final = $/FU; end
				str = (fixed and "%.1f" or "%d"):format(final)
				if item.dynaLabel then str = item.dynaLabel(item, str, final); end
			else
			end
			*/
			
			slider_move = FixedMul(progress, endx)				
		end
	end
	
	local strw = v.stringWidth(str,0,"thin")
	v.draw(right - slider_w - 1 - strw - widths["MEDIUM"]/2, y, v.cachePatch("SMENU_CIRC_MEDIUM"), 0, v.getColormap(TC_DEFAULT,SKINCOLOR_BLACK))
	v.drawFill(right - slider_w - 1 - strw, y, slider_w+strw + 1, slider_h, 28)
	if hovering
	or (sld_grabbed and sld_grabid == sld_id)
		for i = 1,10
			local x = right - slider_w - 1 - strw - widths["MEDIUM"]/2
			local w = slider_w+strw + 1 + widths["MEDIUM"]/2
			if (i == 1 or i == 10)
				x = $ + 3
				w = $ - 3
			elseif (i == 2 or i == 9)
				x = $ + 2
				w = $ - 2
			elseif (i == 3 or i == 8)
				x = $ + 1
				w = $ - 1
			end
			v.drawFill(x,y+i - 1, w,1, (sld_grabid == sld_id and 31|V_40TRANS or highlite_index|highlite_weak))
		end
	end
	
	v.drawFill(right - slider_w - 1, y + 1, 1, slider_h - 2, 22)
	v.drawFill(right - 2, y + 1, 1, slider_h - 2, 22)
	v.drawFill(right - slider_w - 1, y + 1, slider_w, 1, 22)
	v.drawFill(right - slider_w - 1, y + slider_h - 2, slider_w, 1, 22)
	for i = 1, 3
		local nudge = (slider_w * i)/4
		v.drawFill(right - slider_w - 2 + nudge, y + 3, 1, slider_h - 6, 24)
	end
	
	ML.interpolate(v, sld_id)
	v.drawScaled((right - slider_w - 2)*FU + slider_move, y*FU, FU,v.cachePatch("SMENU_SLIDER"),0)
	ML.interpolate(v, false)
	v.drawString(right - slider_w - 2, y+1, str, V_YELLOWMAP,"thin-right")
	y = $ + 1
end

local function Item_Boolean(v, menu, item, x,y)
	x = $ - 2
	y = $ - 2
	
	local bwid = item.buttonwidth or 29
	local bhalf = bwid - (10 + 2)
	local width = item.width
	local left = x + width - (bwid + 2)
	local hover = false
	if ML.mouseInZone(left,y+1, bwid,widths["MEDIUM"], false) and not sld_grabbed
		ML.client.canPressSomething = true
		hover = true
	end
	
	drawRounded(v, left, y + 1, bwid, "MEDIUM", v.getColormap(TC_DEFAULT,SKINCOLOR_BLACK))
	if hover
		for i = 1,10
			local x = left
			local w = bwid
			if (i == 1 or i == 10)
				x = $ + 3
				w = $ - 6
			elseif (i == 2 or i == 9)
				x = $ + 2
				w = $ - 4
			elseif (i == 3 or i == 8)
				x = $ + 1
				w = $ - 2
			end
			v.drawFill(x,y+i, w,1, highlite_index|((ML.client.mouseHeld > 0) and highlite_strong or highlite_weak))
		end
		if (ML.client.mouseHeld == -1)
			freecam_vars[item.attrib] = not $
			S_StartSound(nil,sfx_menu1)
		end
	end
	local adjust = (freecam_vars[item.attrib] and 1 or 0)
	drawRounded(v, left + 1 + (bhalf*adjust), y + 2, 10, "SMALL", v.getColormap(TC_DEFAULT,(adjust) and SKINCOLOR_GREEN or SKINCOLOR_RED))
	v.drawString(left+3 + ((bhalf+7)*(1 - adjust)),y+3, adjust and item.onstring or item.offstring, V_ALLOWLOWERCASE|V_YELLOWMAP,adjust and "thin" or "thin-right")
end

local function HandleItem(v, menu, item, coords)
	local x = coords.x
	local y = coords.y
	
	if item.type == "slider"
		Item_Slider(v, menu, item, x,y)
	elseif item.type == "boolean"
		Item_Boolean(v, menu, item, x,y)
	elseif item.type == "custom"
		item.drawFunc(v, menu, item, x,y)
	end
end

ML.addMenu({
	stringId = "freecam_settings",
	x = 0, y = 0,
	width = 232,
	height = 100,
	
	color = 31|V_30TRANS,
	title = "",
	ps_flags = PS_NOSLIDEIN|PS_NOFADE,
	
	page = 1,
	pagenames = {
		[1] = "General Settings",
		[2] = "UI Settings",
		[3] = "Tracking Settings",
	},
	
	drawer = function(v, ML, menu, props)
		local x = props.corner_x
		local y = props.corner_y
		ML.interpolate(v, false)
		
		do
			local x = x + menu.width*4/5
			local y = y + 3
			local spacing = 20
			
			if (menu.page > 1)
				local hover = ML.mouseInZone(x - spacing - 4, y, 8,8) and not sld_grabbed
				if hover
					ML.client.canPressSomething = true
					if ML.client.mouseHeld == -1
						menu.page = max($ - 1, 1)
						S_StartSound(nil,sfx_menu1)
					end
				end
				v.drawString(x - spacing, y, "<", (hover and V_YELLOWMAP or 0), "thin-center")
			else
				v.drawString(x - spacing, y, "<", V_60TRANS, "thin-center")
			end
			if (menu.page < Items.maxpages)
				local hover = ML.mouseInZone(x + spacing - 4, y, 8,8) and not sld_grabbed
				if hover
					ML.client.canPressSomething = true
					if ML.client.mouseHeld == -1
						menu.page = min($ + 1, Items.maxpages)
						S_StartSound(nil,sfx_menu1)
					end
				end
				v.drawString(x + spacing, y, ">", (hover and V_YELLOWMAP or 0), "thin-center")
			else
				v.drawString(x + spacing, y, ">", V_60TRANS, "thin-center")
			end
			v.drawString(x, y, menu.page .. " / " .. Items.maxpages, 0, "thin-center")
		end
		v.drawString(x + 2, y + 2, menu.pagenames[menu.page], V_YELLOWMAP|V_ALLOWLOWERCASE, "left")
		
		y = $ + 16
		local coords = {x = x, y = y}
		sld_id = 0
		
		for k, item in ipairs(Items.objects[menu.page])
			v.drawString(coords.x + 4, coords.y + 1, item.label, V_ALLOWLOWERCASE, "thin")
			
			HandleItem(v, menu, item, coords)
			ML.interpolate(v, false)
			coords.y = $ + 11
		end
	end
})