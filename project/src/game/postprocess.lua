if jit then
	jit.off(true, true)
end

local M = {}
-- 全屏后处理 GLSL 着色器：暖色调微调 + 柔和暗角 + 低开销交错梯度胶片颗粒
local POSTPROCESS_SHADER_SRC = "    extern number time;\n    \n    // Settings\n    const float VIGNETTE_INTENSITY = 0.15;\n    const float VIGNETTE_ROUNDNESS = 0.5;\n    const float GRAIN_INTENSITY = 0.02;\n    const float CONTRAST = 1.0;\n    const float SATURATION = 1.0;\n    const float BRIGHTNESS = 1.0;\n    \n    // Interleaved gradient noise avoids a transcendental sin() for every\n    // physical screen pixel. At 4K/240 Hz that old hash alone executed almost\n    // two billion expensive shader operations per second.\n    float random(vec2 pixel, float seed) {\n        return fract(52.9829189 * fract(\n            dot(pixel, vec2(0.06711056, 0.00583715)) + seed));\n    }\n\n    // Color grading: Very subtle adjustment to unify tones\n    vec3 colorGrade(vec3 color) {\n        // Extremely subtle warm tint for a polished feel, but barely noticeable\n        vec3 tint = vec3(1.01, 1.005, 1.0);\n        return color * tint;\n    }\n\n    vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {\n        // 1. Sample the texture (Clean fetch)\n        vec4 texColor = Texel(texture, texture_coords);\n        vec3 rgb = texColor.rgb;\n\n        // 2. Contrast & Brightness\n        rgb = (rgb - 0.5) * CONTRAST + 0.5;\n        rgb = rgb * BRIGHTNESS;\n\n        // 3. Saturation\n        float gray = dot(rgb, vec3(0.299, 0.587, 0.114));\n        rgb = mix(vec3(gray), rgb, SATURATION);\n\n        // 4. Color Grading (Subtle)\n        rgb = colorGrade(rgb);\n\n        // 5. Vignette (Soft edges)\n        vec2 uv = texture_coords * (1.0 - texture_coords.yx);\n        float vig = uv.x * uv.y * 15.0;\n        vig = pow(vig, VIGNETTE_ROUNDNESS);\n        rgb *= mix(1.0, vig, VIGNETTE_INTENSITY);\n\n        // 6. Film Grain (Dithering)\n        float noise = random(screen_coords, fract(time * 0.013));\n        rgb += (noise - 0.5) * GRAIN_INTENSITY;\n\n        return vec4(rgb, texColor.a) * color;\n    }\n"
local shaderObj
local shaderTime = 0
local shaderFailed = false

function M.load()
	shaderFailed = false

	local ok, res = pcall(love.graphics.newShader, POSTPROCESS_SHADER_SRC)

	shaderObj = ok and res or nil

	if not shaderObj then
		shaderFailed = true
	end

	return shaderObj ~= nil
end

function M.update(dt)
	shaderTime = shaderTime + dt

	if shaderTime > 1000 then
		shaderTime = shaderTime % 1000
	end
end

local function drawFallbackCanvas(img)
	love.graphics.setShader()
	love.graphics.setColor(1, 1, 1, 1)

	local minFilter, magFilter = img:getFilter()

	img:setFilter("nearest", "nearest")
	love.graphics.draw(img, 0, 0)
	img:setFilter(minFilter, magFilter)
end

-- 使用后处理着色器绘制主画布（支持 Shader 编译/传参失败时自动无损回退）
function M.draw(img)
	if not shaderObj and not shaderFailed then
		M.load()
	end

	if not shaderObj then
		drawFallbackCanvas(img)

		return
	end

	if not pcall(shaderObj.send, shaderObj, "time", shaderTime) then
		shaderObj = nil
		shaderFailed = true

		drawFallbackCanvas(img)

		return
	end

	love.graphics.setShader(shaderObj)
	love.graphics.setColor(1, 1, 1, 1)

	local minFilter, magFilter = img:getFilter()

	img:setFilter("nearest", "nearest")
	love.graphics.draw(img, 0, 0)
	img:setFilter(minFilter, magFilter)
	love.graphics.setShader()
end

return M
