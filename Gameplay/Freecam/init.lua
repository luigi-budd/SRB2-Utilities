rawset(_G,"MENULIB_ROOT","MenuLib/")
dofile(MENULIB_ROOT .. "exec.lua")

for _, file in ipairs({
	"Vec3",
	"Vec2",
	"main",
	
	"menus/options",
})
	dofile(file .. ".lua")
end