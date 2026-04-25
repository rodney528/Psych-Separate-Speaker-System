---@class GFSpeakerData
local class_GFSpeakerData = {
	tag = 'gf',
	speaker = 'speaker'
}
---@class SpeakerData
local class_SpeakerData = {
	-- Where you handle speaker creation and animation setup.
	---@param tag string The speaker's object tag. THE TAG SHOULD ALWAYS BE "speaker" FOR CONSISTENCY!!!
	---@param x number The speaker X position.
	---@param y number The speaker Y position.
	init = function(tag, x, y) end,

	-- The speaker position offset.
	position = {
		-- The speaker's X position offset.
		---@type number
		x = 0,
		-- The speaker's Y position offset.
		---@type number
		y = 0,
	},

	-- GF's extra position offset.
	offset = {
		-- GF's extra X offset.
		---@type number
		x = 0,
		-- GF's extra Y offset.
		---@type number
		y = 0,
	}
}
-- V main code V

-- The gf's who will gain a speaker as a separate object.
---@type table<GFSpeakerData>
local charsWithSpeakers = {
	{tag = 'gf-speakerless', speaker = 'speaker'},
	{tag = 'gf-car-speakerless', speaker = 'speaker'},
	-- {tag = 'gf-christmas-speakerless', speaker = 'speaker-christmas'},
	-- {tag = 'gf-pixel-speakerless', speaker = 'speaker-pixel'},
	-- {tag = 'gf-tankmen-speakerless', speaker = 'speaker-tankmen'},
	-- {tag = 'nene-speakerless', speaker = 'abot'}
}
-- Information about different speakers.
---@type table<SpeakerData>
local speakerData = {
	['speaker'] = {
		init = function(tag, x, y)
			makeAnimatedLuaSprite(tag, 'speakers/speaker', x, y)
			addAnimationByPrefix(tag, 'idle', 'speakers', 24, false)
			addOffset(tag, 'idle', 0, 0)
		end,
		position = {x = -3, y = 305},
		offset = {x = 0, y = -348.5}
	}
}

-- The current selected speaker data.
---@type SpeakerData
local currentSpeakerData = nil

local function createSpeaker()
	local createSpeaker = false
	for index, value in pairs(charsWithSpeakers) do
		if (stringStartsWith(dadName, 'gf') and value.tag == dadName) or value.tag == gfName then
			createSpeaker = true
			currentSpeakerData = speakerData[value.speaker]
			break
		end
	end
	return createSpeaker
end

local function initSpeaker()
	function create()
		local charTag = stringStartsWith(dadName, 'gf') and 'dad' or 'gf'

		local data = currentSpeakerData
		data.init('speaker', defaultGirlfriendX + data.position.x, defaultGirlfriendY + data.position.y) -- init speaker
		setScrollFactor('speaker', getProperty(charTag .. '.scrollFactor.x'), getProperty(charTag .. '.scrollFactor.y')) -- jic it gets changed
		setObjectOrder('speaker', getObjectOrder(charTag .. 'Group')) -- set the speaker behind GF

		-- Applying the extra position offset.
		setProperty(charTag .. '.x', defaultGirlfriendX + getProperty(charTag .. '.positionArray')[1] + data.offset.x)
		setProperty(charTag .. '.y', defaultGirlfriendY + getProperty(charTag .. '.positionArray')[2] + data.offset.y)
	end

	if luaSpriteExists('speaker') then
		removeLuaSprite('speaker')
		create()
	else
		create()
	end
end

function onCreatePost()
	if createSpeaker() then
		initSpeaker()
	end
end

function onEvent(name, value1, value2)
	if name == 'Change Character' then
		local charType = 0
		if stringTrim(value1:lower()) == 'gf' or stringTrim(value1:lower()) == 'girlfriend' then
			charType = 2
		elseif stringTrim(value1:lower()) == 'dad' or stringTrim(value1:lower()) == 'opponent' then
			charType = 1
		else
			charType = tonumber(value1)
			if type(charType) ~= 'number' then
				charType = 0
			end
		end

		if charType == 2 then
			if createSpeaker() then
				initSpeaker()
			else
				if luaSpriteExists('speaker') then
					setProperty('gf.x', defaultGirlfriendX + getProperty('gf.positionArray')[1])
					setProperty('gf.y', defaultGirlfriendY + getProperty('gf.positionArray')[2])
					removeLuaSprite('speaker')
				end
			end
		end
	end
end

local function onSpeakerBop(tick)
	playAnim('speaker', 'idle', true)
end
function onCountdownTick(counter)
	if luaSpriteExists('speaker') then
		onSpeakerBop(counter)
	end
end
function onBeatHit()
	if luaSpriteExists('speaker') then
		onSpeakerBop(curBeat)
	end
end