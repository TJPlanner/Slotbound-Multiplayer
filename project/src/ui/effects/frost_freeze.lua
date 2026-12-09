-- Submodule: src.ui.effects.frost_freeze

local M = {}
local s1

function M.active(unit)
	return unit and unit.alive and not unit.dying and (unit._frostSpikeFreezeT or 0) > 0
end

function M.draw(unit, img, a1, a2, a3, a4, a5, a6, a7, a8)
	if not M.active(unit) or not img or not a1 then
		return
	end

	local lg = love.graphics

	if not s1 then
		s1 = lg.newShader("      extern vec2 sheetSize;\n      extern vec2 frameOrigin;\n      extern vec2 frameSize;\n      vec4 effect(vec4 color, Image tex, vec2 tc, vec2 screen) {\n        vec4 src=Texel(tex,tc);\n        if(src.a<=0.001) return vec4(0.0);\n        vec2 p=floor(tc*sheetSize-frameOrigin);\n        vec2 texel=1.0/sheetSize;\n        float left=p.x<1.0 ? 0.0 : Texel(tex,tc-vec2(texel.x,0.0)).a;\n        float right=p.x>=frameSize.x-1.0 ? 0.0 : Texel(tex,tc+vec2(texel.x,0.0)).a;\n        float up=p.y<1.0 ? 0.0 : Texel(tex,tc-vec2(0.0,texel.y)).a;\n        float down=p.y>=frameSize.y-1.0 ? 0.0 : Texel(tex,tc+vec2(0.0,texel.y)).a;\n        float rim=1.0-min(min(left,right),min(up,down));\n        float facet=step(5.0,mod(p.x+p.y*2.0,13.0));\n        float frost=step(8.0,mod(p.x*7.0+p.y*11.0,23.0));\n        float shine=1.0-step(1.0,mod(p.x-p.y+frameSize.y,11.0));\n        float luma=dot(src.rgb,vec3(0.299,0.587,0.114));\n        vec3 ice=mix(vec3(0.17,0.51,0.77),vec3(0.57,0.86,0.98),luma*.65+facet*.35);\n        ice=mix(ice,vec3(0.90,0.98,1.0),clamp(rim*.75+shine*.5+frost*.10,0.0,.9));\n        return vec4(ice,src.a*color.a);\n      }\n    ")
	end

	local prevR, prevG, prevB, prevA = lg.getColor()
	local qx, qy, qw, qh = a1:getViewport()

	lg.push("all")
	lg.setBlendMode("alpha", "alphamultiply")
	lg.setShader(s1)
	s1:send("sheetSize", {
		img:getDimensions()
	})
	s1:send("frameOrigin", {
		qx,
		qy
	})
	s1:send("frameSize", {
		qw,
		qh
	})
	lg.setColor(1, 1, 1, prevA * 0.92 * math.min(1, unit._frostSpikeFreezeT / 0.1))
	lg.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7 or 0, a8 or 0)
	lg.pop()
end

return M
