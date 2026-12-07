
--==================================================
-- CUSTOM CHARACTER FIERY AURA
-- IMAGE-ONLY BADGES + NAME TAGS
-- BOTH BADGE AND NAMETAG CAN BE ACTIVE TOGETHER
-- TEAVR EXCLUSIVE RAINBOW DROPDOWN LABEL
-- OWNER CHAT TITLE TOGGLE
-- CUSTOM MENU KEYBIND
-- FULL LOCAL SCRIPT
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContentProvider = game:GetService("ContentProvider")

local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

--==================================================
-- CONFIGURATION
--==================================================

local CONFIG = {
    AuraName = "LocalDevAura",
    CharacterFolder = "RemotePlayers",

    Enabled = false,
    SizeMultiplier = 1,
    MainColor = Color3.fromRGB(235, 25, 25),

    SweepEnabled = true,
    SweepDuration = 8,
    HeightOffset = 0.07,

    BadgeHeight = 2.5,
    BadgeVerticalOffset = 0,
    BadgeForwardOffset = 0,
    BadgePixelHeight = 56,
    BadgeSizeMultiplier = 2.5,
    BadgeMaxDistance = 150,

    NameTagHeight = 3.35,
    NameTagVerticalOffset = 0,
    NameTagForwardOffset = 0,
    NameTagPixelHeight = 56,
    NameTagSizeMultiplier = 2.5,
    NameTagMaxDistance = 150,

    BadgeDebug = true,

    OwnerChatTitle = "OWNER|FF5A5A,FFB13B,FFF35C,5CFF7A,4DC3FF,B36BFF|0.25",
    HideOverheadCreatorTag = true,
}

local function badgeLog(...)
    if CONFIG.BadgeDebug then
        print("[OVERHEAD DEBUG]", ...)
    end
end

local function badgeWarn(...)
    warn("[OVERHEAD DEBUG]", ...)
end

--==================================================
-- CLEANUP PREVIOUS EXECUTION
--==================================================

if _G.CustomOwnerChatTitleDisable then
    pcall(_G.CustomOwnerChatTitleDisable)
end

for _, name in ipairs({
    "CustomMenuKeyConnection",
    "CustomAuraConnection",
    "CustomBadgeConnection",
    "CustomCharacterWatchConnection",
}) do
    if _G[name] then
        _G[name]:Disconnect()
        _G[name] = nil
    end
end

for _, name in ipairs({
    "CustomAuraFolder",
    "CustomAuraGui",
    "CustomBadgeGui",
    "CustomBadgeAttachment",
    "CustomNameTagGui",
    "CustomNameTagAttachment",
}) do
    if _G[name] then
        _G[name]:Destroy()
        _G[name] = nil
    end
end

--==================================================
-- OWNER CHAT TITLE
--==================================================

local ownerChatTitleEnabled = false
local originalTitleAttribute = LocalPlayer:GetAttribute("Title")
local hiddenCreatorTags = {}
local ownerChatTitleConnection

local function hideCreatorTag(instance)
    if not CONFIG.HideOverheadCreatorTag then return end
    if not instance:IsA("TextLabel") then return end
    if instance.Name ~= "CreatorTag" then return end
    if hiddenCreatorTags[instance] ~= nil then return end

    hiddenCreatorTags[instance] = instance.Visible
    instance.Visible = false
end

local function restoreCreatorTags()
    for instance, visible in pairs(hiddenCreatorTags) do
        if instance and instance.Parent then
            instance.Visible = visible
        end
    end

    table.clear(hiddenCreatorTags)
end

local function enableOwnerChatTitle()
    if ownerChatTitleEnabled then return end

    ownerChatTitleEnabled = true
    LocalPlayer:SetAttribute("Title", CONFIG.OwnerChatTitle)

    if CONFIG.HideOverheadCreatorTag then
        for _, descendant in ipairs(game:GetDescendants()) do
            hideCreatorTag(descendant)
        end

        ownerChatTitleConnection = game.DescendantAdded:Connect(hideCreatorTag)
    end

    print("[Owner Chat Title] Enabled.")
end

local function disableOwnerChatTitle()
    if not ownerChatTitleEnabled then return end

    ownerChatTitleEnabled = false

    if ownerChatTitleConnection then
        ownerChatTitleConnection:Disconnect()
        ownerChatTitleConnection = nil
    end

    restoreCreatorTags()
    LocalPlayer:SetAttribute("Title", originalTitleAttribute)

    print("[Owner Chat Title] Disabled.")
end

_G.CustomOwnerChatTitleDisable = disableOwnerChatTitle

local function setOwnerChatTitleEnabled(enabled)
    if enabled then
        enableOwnerChatTitle()
    else
        disableOwnerChatTitle()
    end
end

--==================================================
-- PARTICLE HELPERS
--==================================================

local function seq(points)
    local result = {}

    for _, point in ipairs(points) do
        table.insert(result, NumberSequenceKeypoint.new(point[1], point[2]))
    end

    return NumberSequence.new(result)
end

local function colors(points)
    local result = {}

    for _, point in ipairs(points) do
        table.insert(result, ColorSequenceKeypoint.new(point[1], point[2]))
    end

    return ColorSequence.new(result)
end

--==================================================
-- PARTICLE EMITTER
--==================================================

local function emitter(parent, name, properties)
    local particle = Instance.new("ParticleEmitter")

    particle.Name = name
    particle.Texture = "rbxassetid://118577455647995"
    particle.Rotation = NumberRange.new(0, 0)
    particle.RotSpeed = NumberRange.new(0, 0)
    particle.LightInfluence = 0
    particle.Orientation = Enum.ParticleOrientation.FacingCamera
    particle.ZOffset = 0

    particle.Shape = Enum.ParticleEmitterShape.Disc
    particle.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
    particle.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
    particle.EmissionDirection = Enum.NormalId.Top
    particle.Speed = NumberRange.new(0, 0)

    for property, value in pairs(properties) do
        particle[property] = value
    end

    local rate = particle.Rate
    particle.Rate = 0
    particle.Parent = parent

    return {
        Emitter = particle,
        Rate = rate,
        Owed = 0,
    }
end

--==================================================
-- BUILD AURA
--==================================================

local function buildAura(size)
    local model = Instance.new("Model")
    model.Name = CONFIG.AuraName

    local feet = Instance.new("Part")
    feet.Name = "Feet"
    feet.Anchored = true
    feet.CanCollide = false
    feet.CanQuery = false
    feet.CanTouch = false
    feet.CastShadow = false
    feet.Transparency = 1
    feet.Locked = true
    feet.Size = Vector3.new(size * 0.62, size * 0.02, size * 0.62)
    feet.Parent = model

    local emitters = {}

    table.insert(emitters, emitter(feet, "Cloud", {
        Rate = 34,
        Drag = 0,
        LightEmission = 0.15,
        Brightness = 1.4,

        Shape = Enum.ParticleEmitterShape.Disc,
        ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,

        Lifetime = NumberRange.new(0.9, 1.2),
        Acceleration = Vector3.new(0, size * 1.1, 0),

        Size = seq({
            {0, size * 0.07},
            {0.5, size * 0.05},
            {1, size * 0.015},
        }),

        Color = colors({
            {0, Color3.fromRGB(6, 0, 0)},
            {0.4, Color3.fromRGB(14, 0, 1)},
            {0.7, Color3.fromRGB(130, 6, 8)},
            {1, Color3.fromRGB(255, 40, 30)},
        }),

        Transparency = seq({
            {0, 0.2},
            {0.1, 0.05},
            {0.75, 0.15},
            {1, 1},
        }),
    }))

    table.insert(emitters, emitter(feet, "Embers", {
        Rate = 6,
        Drag = 0,
        LightEmission = 0.5,
        Brightness = 2,

        Shape = Enum.ParticleEmitterShape.Disc,
        ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,

        Lifetime = NumberRange.new(0.7, 1),
        Acceleration = Vector3.new(0, size * 1.6, 0),
        Rotation = NumberRange.new(0, 90),
        RotSpeed = NumberRange.new(-200, 200),

        Size = seq({
            {0, size * 0.025},
            {1, 0},
        }),

        Color = colors({
            {0, CONFIG.MainColor},
            {0.45, Color3.fromRGB(255, 120, 20)},
            {1, Color3.fromRGB(255, 230, 80)},
        }),

        Transparency = seq({
            {0, 0},
            {0.8, 0.1},
            {1, 1},
        }),
    }))

    table.insert(emitters, emitter(feet, "Flames", {
        Rate = 14,
        Drag = 0,
        LightEmission = 0.55,
        Brightness = 2,

        Shape = Enum.ParticleEmitterShape.Disc,
        ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,

        Lifetime = NumberRange.new(0.6, 0.9),
        Acceleration = Vector3.new(0, size * 1.4, 0),
        Rotation = NumberRange.new(0, 90),
        RotSpeed = NumberRange.new(-160, 160),

        Size = seq({
            {0, size * 0.05},
            {0.5, size * 0.04},
            {1, size * 0.01},
        }),

        Color = colors({
            {0, Color3.fromRGB(120, 6, 4)},
            {0.35, Color3.fromRGB(240, 60, 15)},
            {0.7, Color3.fromRGB(255, 150, 25)},
            {1, Color3.fromRGB(255, 235, 90)},
        }),

        Transparency = seq({
            {0, 0.1},
            {0.7, 0.15},
            {1, 1},
        }),
    }))

    for i = 1, 2 do
        local attachment = Instance.new("Attachment")
        attachment.Name = "Spin" .. i
        attachment.Parent = feet

        table.insert(emitters, emitter(attachment, "Trail", {
            Rate = 40,
            Drag = 0,
            LightEmission = 0.6,
            Brightness = 2,

            Shape = Enum.ParticleEmitterShape.Box,
            ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,

            Lifetime = NumberRange.new(0.8, 1),
            Acceleration = Vector3.new(0, size * 0.15, 0),

            Size = seq({
                {0, size * 0.04},
                {0.6, size * 0.03},
                {1, 0},
            }),

            Color = colors({
                {0, Color3.fromRGB(255, 70, 50)},
                {0.5, CONFIG.MainColor},
                {1, Color3.fromRGB(20, 0, 0)},
            }),

            Transparency = seq({
                {0, 0},
                {0.7, 0.2},
                {1, 1},
            }),
        }))
    end

    local glow = Instance.new("PointLight")
    glow.Name = "Glow"
    glow.Color = CONFIG.MainColor
    glow.Brightness = 0.5
    glow.Range = size * 0.9
    glow.Shadows = false
    glow.Parent = feet

    model.PrimaryPart = feet

    return model, emitters
end

--==================================================
-- CHARACTER DETECTION
--==================================================

local lastDetectedCharacter

local function getLocalCharacter()
    local folder = workspace:FindFirstChild(CONFIG.CharacterFolder)

    if not folder then
        if lastDetectedCharacter ~= "NO_FOLDER" then
            badgeWarn("Could not find workspace." .. CONFIG.CharacterFolder)
            lastDetectedCharacter = "NO_FOLDER"
        end
        return nil
    end

    local camera = workspace.CurrentCamera
    local subject = camera and camera.CameraSubject
    local models = {}

    for _, object in ipairs(folder:GetChildren()) do
        if object:IsA("Model") then
            local success, cf, size = pcall(function()
                return object:GetBoundingBox()
            end)

            if success and size.Magnitude > 0 then
                local distance = math.huge

                if camera then
                    distance = (cf.Position - camera.Focus.Position).Magnitude
                end

                table.insert(models, {
                    Model = object,
                    Distance = distance,
                    IsCameraSubject = subject and object:IsAncestorOf(subject),
                })
            end
        end
    end

    if #models == 0 then
        if lastDetectedCharacter ~= "NO_MODELS" then
            badgeWarn("No valid custom character models found.")
            lastDetectedCharacter = "NO_MODELS"
        end
        return nil
    end

    local selectedCharacter

    for _, data in ipairs(models) do
        if data.IsCameraSubject then
            selectedCharacter = data.Model
            break
        end
    end

    if not selectedCharacter then
        table.sort(models, function(a, b)
            return a.Distance < b.Distance
        end)

        selectedCharacter = models[1].Model
    end

    if lastDetectedCharacter ~= selectedCharacter then
        badgeLog("Selected custom character:", selectedCharacter:GetFullName())
        lastDetectedCharacter = selectedCharacter
    end

    return selectedCharacter
end

--==================================================
-- BADGE AND NAME TAG IMAGES
--==================================================

local BADGE_IMAGES = {
    dev = {
        Image = "rbxassetid://8471464965859",
        DisplayName = "Dev",
        AspectRatio = 0.9375,
    },

    vip = {
        Image = "rbxassetid://104485567026891",
        DisplayName = "VIP",
        AspectRatio = 1,
    },

    admin = {
        Image = "rbxassetid://88419864358342",
        DisplayName = "Admin",
        AspectRatio = 0.8727272727272727,
    },
}

local NAMETAG_IMAGES = {
    ["Owner"] = {
        Image = "rbxassetid://121494315879027",
        DisplayName = "Owner",
        AspectRatio = 1,
    },

    ["Developer"] = {
        Image = "rbxassetid://114868564792493",
        DisplayName = "Developer",
        AspectRatio = 1,
    },

    ["Admin"] = {
        Image = "rbxassetid://128731378865899",
        DisplayName = "Admin",
        AspectRatio = 1,
    },

    ["VIP"] = {
        Image = "rbxassetid://71733239802080",
        DisplayName = "VIP",
        AspectRatio = 1,
    },

    ["TeaVR"] = {
        Image = "rbxassetid://129854404848550",
        DisplayName = "TeaVR",
        AspectRatio = 1,
        Exclusive = true,
    },
}

-- NameBadge uses its own attribute.
-- NameTag uses independent local selection state.
-- Neither selection removes the other.

local selectedBadge = LocalPlayer:GetAttribute("NameBadge") or "None"
local selectedNameTag = "None"

--==================================================
-- OVERHEAD REFERENCES
--==================================================

local badgeAttachment
local badgeBillboard
local badgeCharacter
local currentBadgeKind

local nameTagAttachment
local nameTagBillboard
local nameTagCharacter
local currentNameTagKind

local lastHeadFailureCharacter

--==================================================
-- HEAD FINDER
--==================================================

local function getCustomHead(character)
    if not character then return nil end

    local head = character:FindFirstChild("Bip001 Head", true)

    if not head then
        if lastHeadFailureCharacter ~= character then
            badgeWarn("'Bip001 Head' was not found in:", character:GetFullName())
            lastHeadFailureCharacter = character
        end
        return nil
    end

    if not head:IsA("BasePart") then
        badgeWarn("'Bip001 Head' is not a BasePart.")
        return nil
    end

    lastHeadFailureCharacter = nil
    return head
end

--==================================================
-- OVERHEAD POSITION
--==================================================

local function getOverheadLocalPosition(head, height, verticalOffset, forwardOffset)
    local worldOffset =
        Vector3.new(0, height + verticalOffset, 0)
        + head.CFrame.LookVector * forwardOffset

    return head.CFrame:VectorToObjectSpace(worldOffset)
end

--==================================================
-- IMAGE PRELOADING
--==================================================

local function preloadImage(imageLabel)
    task.spawn(function()
        pcall(function()
            ContentProvider:PreloadAsync({imageLabel})
        end)
    end)
end

--==================================================
-- CREATE IMAGE-ONLY OVERHEAD
--==================================================

local function createOverheadRow(kind, head, info)
    local isTag = kind == "NameTag"

    local height = isTag and CONFIG.NameTagHeight or CONFIG.BadgeHeight
    local verticalOffset = isTag and CONFIG.NameTagVerticalOffset or CONFIG.BadgeVerticalOffset
    local forwardOffset = isTag and CONFIG.NameTagForwardOffset or CONFIG.BadgeForwardOffset
    local pixelHeight = isTag and CONFIG.NameTagPixelHeight or CONFIG.BadgePixelHeight
    local sizeMultiplier = isTag and CONFIG.NameTagSizeMultiplier or CONFIG.BadgeSizeMultiplier
    local maxDistance = isTag and CONFIG.NameTagMaxDistance or CONFIG.BadgeMaxDistance

    local attachment = Instance.new("Attachment")
    attachment.Name = isTag and "LocalNameTagAttachment" or "LocalBadgeAttachment"

    attachment.Position = getOverheadLocalPosition(
        head,
        height,
        verticalOffset,
        forwardOffset
    )

    attachment.Parent = head

    local imageHeight = pixelHeight * sizeMultiplier
    local imageWidth = imageHeight * info.AspectRatio

    local billboard = Instance.new("BillboardGui")
    billboard.Name = isTag and "LocalNameTag" or "LocalNameBadge"
    billboard.Adornee = attachment
    billboard.AlwaysOnTop = true
    billboard.LightInfluence = 0
    billboard.MaxDistance = maxDistance
    billboard.Size = UDim2.fromOffset(imageWidth, imageHeight)
    billboard.StudsOffset = Vector3.zero
    billboard.Enabled = true
    billboard.Parent = playerGui

    local image = Instance.new("ImageLabel")
    image.Name = isTag and "NameTagImage" or "BadgeImage"
    image.BackgroundTransparency = 1
    image.AnchorPoint = Vector2.new(0.5, 0.5)
    image.Position = UDim2.fromScale(0.5, 0.5)
    image.Size = UDim2.fromScale(1, 1)
    image.Image = info.Image
    image.ScaleType = Enum.ScaleType.Fit
    image.Parent = billboard

    preloadImage(image)

    return attachment, billboard
end

--==================================================
-- CLEAR OVERHEAD DISPLAYS
--==================================================

local function clearOverheadBadge(reason)
    if badgeBillboard then
        badgeBillboard:Destroy()
        badgeBillboard = nil
    end

    if badgeAttachment then
        badgeAttachment:Destroy()
        badgeAttachment = nil
    end

    badgeCharacter = nil
    currentBadgeKind = nil

    _G.CustomBadgeGui = nil
    _G.CustomBadgeAttachment = nil

    if reason then
        badgeLog("Badge cleared:", reason)
    end
end

local function clearOverheadNameTag(reason)
    if nameTagBillboard then
        nameTagBillboard:Destroy()
        nameTagBillboard = nil
    end

    if nameTagAttachment then
        nameTagAttachment:Destroy()
        nameTagAttachment = nil
    end

    nameTagCharacter = nil
    currentNameTagKind = nil

    _G.CustomNameTagGui = nil
    _G.CustomNameTagAttachment = nil

    if reason then
        badgeLog("Name Tag cleared:", reason)
    end
end

--==================================================
-- UPDATE BADGE
--==================================================

local function updateOverheadBadge(character)
    local selected = LocalPlayer:GetAttribute("NameBadge")
    local normalized

    if type(selected) == "string" then
        normalized = string.lower(selected)
    end

    local info = normalized and BADGE_IMAGES[normalized]

    if not info then
        if badgeBillboard or badgeAttachment then
            clearOverheadBadge("Badge selection is None or invalid")
        end
        return
    end

    selectedBadge = selected

    character = character or getLocalCharacter()

    if not character then
        clearOverheadBadge("No custom character")
        return
    end

    local head = getCustomHead(character)

    if not head then
        clearOverheadBadge("Head not found")
        return
    end

    if badgeCharacter == character
        and currentBadgeKind == normalized
        and badgeAttachment
        and badgeAttachment.Parent == head
        and badgeBillboard
        and badgeBillboard.Parent == playerGui then
        return
    end

    clearOverheadBadge("Rebuilding badge")

    badgeAttachment, badgeBillboard =
        createOverheadRow("Badge", head, info)

    badgeCharacter = character
    currentBadgeKind = normalized

    _G.CustomBadgeGui = badgeBillboard
    _G.CustomBadgeAttachment = badgeAttachment

    badgeLog("Badge displayed:", normalized)
end

--==================================================
-- UPDATE NAME TAG
--==================================================

local function updateOverheadNameTag(character)
    -- Name Tags use local selection state, NOT an attribute.
    local selected = selectedNameTag
    local info = type(selected) == "string" and NAMETAG_IMAGES[selected]

    if not info then
        if nameTagBillboard or nameTagAttachment then
            clearOverheadNameTag("Name Tag selection is None or invalid")
        end
        return
    end

    character = character or getLocalCharacter()

    if not character then
        clearOverheadNameTag("No custom character")
        return
    end

    local head = getCustomHead(character)

    if not head then
        clearOverheadNameTag("Head not found")
        return
    end

    if nameTagCharacter == character
        and currentNameTagKind == selected
        and nameTagAttachment
        and nameTagAttachment.Parent == head
        and nameTagBillboard
        and nameTagBillboard.Parent == playerGui then
        return
    end

    clearOverheadNameTag("Rebuilding Name Tag")

    nameTagAttachment, nameTagBillboard =
        createOverheadRow("NameTag", head, info)

    nameTagCharacter = character
    currentNameTagKind = selected

    _G.CustomNameTagGui = nameTagBillboard
    _G.CustomNameTagAttachment = nameTagAttachment

    badgeLog("Name Tag displayed:", selected)
end

--==================================================
-- REFRESH OVERHEAD APPEARANCE
--==================================================

local function refreshBadgeAppearance()
    if not badgeAttachment or not badgeBillboard then return end

    local head = badgeAttachment.Parent
    if not head or not head:IsA("BasePart") then return end

    badgeAttachment.Position = getOverheadLocalPosition(
        head,
        CONFIG.BadgeHeight,
        CONFIG.BadgeVerticalOffset,
        CONFIG.BadgeForwardOffset
    )

    local info = BADGE_IMAGES[currentBadgeKind]

    if info then
        local h = CONFIG.BadgePixelHeight * CONFIG.BadgeSizeMultiplier
        local w = h * info.AspectRatio
        badgeBillboard.Size = UDim2.fromOffset(w, h)
    end
end

local function refreshNameTagAppearance()
    if not nameTagAttachment or not nameTagBillboard then return end

    local head = nameTagAttachment.Parent
    if not head or not head:IsA("BasePart") then return end

    nameTagAttachment.Position = getOverheadLocalPosition(
        head,
        CONFIG.NameTagHeight,
        CONFIG.NameTagVerticalOffset,
        CONFIG.NameTagForwardOffset
    )

    local info = NAMETAG_IMAGES[currentNameTagKind]

    if info then
        local h = CONFIG.NameTagPixelHeight * CONFIG.NameTagSizeMultiplier
        local w = h * info.AspectRatio
        nameTagBillboard.Size = UDim2.fromOffset(w, h)
    end
end

--==================================================
-- GLOBAL OVERHEAD CONTROLS
--==================================================

_G.SetCustomBadgeVerticalOffset = function(value)
    CONFIG.BadgeVerticalOffset = tonumber(value) or 0
    refreshBadgeAppearance()
end

_G.SetCustomBadgeForwardOffset = function(value)
    CONFIG.BadgeForwardOffset = tonumber(value) or 0
    refreshBadgeAppearance()
end

_G.SetCustomBadgeSize = function(value)
    CONFIG.BadgeSizeMultiplier = math.max(0.1, tonumber(value) or 1)
    refreshBadgeAppearance()
end

_G.RefreshCustomBadge = refreshBadgeAppearance

_G.SetCustomNameTagVerticalOffset = function(value)
    CONFIG.NameTagVerticalOffset = tonumber(value) or 0
    refreshNameTagAppearance()
end

_G.SetCustomNameTagForwardOffset = function(value)
    CONFIG.NameTagForwardOffset = tonumber(value) or 0
    refreshNameTagAppearance()
end

_G.SetCustomNameTagSize = function(value)
    CONFIG.NameTagSizeMultiplier = math.max(0.1, tonumber(value) or 1)
    refreshNameTagAppearance()
end

_G.RefreshCustomNameTag = refreshNameTagAppearance

--==================================================
-- ATTRIBUTE CONNECTION
--==================================================

-- Only NameBadge has an attribute connection.
-- Updating it never changes the local NameTag selection.

_G.CustomBadgeConnection =
    LocalPlayer:GetAttributeChangedSignal("NameBadge"):Connect(function()
        local character = getLocalCharacter()

        selectedBadge = LocalPlayer:GetAttribute("NameBadge") or "None"

        updateOverheadBadge(character)
    end)

--==================================================
-- AURA CONTROLLER
--==================================================

local auraFolder = Instance.new("Folder")
auraFolder.Name = "LocalAuraEffects"
auraFolder.Parent = workspace

_G.CustomAuraFolder = auraFolder

local auraModel
local auraEmitters = {}
local currentCharacter
local currentHeight = 0
local auraStartTime = os.clock()

local nextAuraBuildAttempt = 0
local auraBuildErrorReported = false

local function clearAura()
    if auraModel then
        auraModel:Destroy()
        auraModel = nil
    end

    auraEmitters = {}
    currentHeight = 0
end

local function setupCharacter(character)
    if not character or not character:IsA("Model") then return end
    if os.clock() < nextAuraBuildAttempt then return end

    clearAura()
    currentCharacter = character

    local success, cf, size = pcall(function()
        return character:GetBoundingBox()
    end)

    if not success or size.Magnitude <= 0 then
        currentCharacter = nil
        return
    end

    local height = size.Y * CONFIG.SizeMultiplier

    if height <= 0 then
        currentCharacter = nil
        return
    end

    local buildSuccess, model, emitters = pcall(function()
        return buildAura(height)
    end)

    if not buildSuccess then
        currentCharacter = nil
        nextAuraBuildAttempt = os.clock() + 2

        if not auraBuildErrorReported then
            warn("[Aura] Build failed:", model)
            auraBuildErrorReported = true
        end

        return
    end

    auraBuildErrorReported = false
    nextAuraBuildAttempt = 0

    auraModel = model
    auraEmitters = emitters
    currentHeight = height
    auraStartTime = os.clock()

    model.Parent = auraFolder

    print("[Aura] Created aura for:", character.Name)
end

local function getSweepProgress()
    local duration = math.max(CONFIG.SweepDuration, 0.1)
    local progress = ((os.clock() - auraStartTime) % duration) / duration

    return (1 - math.cos(progress * math.pi * 2)) / 2
end

local function updateAura(dt, character)
    if not CONFIG.Enabled or not character then
        if auraModel then clearAura() end
        currentCharacter = nil
        return
    end

    if character ~= currentCharacter or not auraModel or not auraModel.Parent then
        setupCharacter(character)
        return
    end

    local success, cf, size = pcall(function()
        return character:GetBoundingBox()
    end)

    if not success then return end

    local bottom = cf.Position.Y - size.Y / 2
    local top = cf.Position.Y + size.Y / 2
    local feet = auraModel:FindFirstChild("Feet")

    if not feet then return end

    local auraY

    if CONFIG.SweepEnabled then
        local progress = getSweepProgress()
        local bottomTarget = bottom + currentHeight * CONFIG.HeightOffset
        auraY = bottomTarget + (top - bottomTarget) * progress
    else
        auraY = bottom + currentHeight * CONFIG.HeightOffset
    end

    feet.CFrame = CFrame.new(cf.Position.X, auraY, cf.Position.Z)

    local now = os.clock()
    feet.Glow.Brightness = math.sin(now * 4) * 0.15 + 0.45

    local radius = currentHeight * 0.31

    for i = 1, 2 do
        local attachment = feet:FindFirstChild("Spin" .. i)

        if attachment then
            local angle = now * 2.4 + (i * math.pi)

            attachment.Position = Vector3.new(
                math.cos(angle) * radius,
                0,
                math.sin(angle) * radius
            )
        end
    end

    local delta = math.clamp(dt, 0, 0.1)

    for _, data in ipairs(auraEmitters) do
        if data.Emitter.Parent then
            data.Owed += data.Rate * delta

            local amount = math.floor(data.Owed)

            if amount > 0 then
                data.Owed -= amount
                data.Emitter:Emit(amount)
            end
        end
    end
end

--==================================================
-- GUI CREATION
--==================================================

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DevControlPanel"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

_G.CustomAuraGui = screenGui

local frame = Instance.new("Frame")
frame.Name = "MainFrame"
frame.Size = UDim2.fromOffset(330, 378)
frame.Position = UDim2.new(0.5, 863, 0.22, -189)
frame.BackgroundColor3 = Color3.fromRGB(17, 18, 24)
frame.BorderSizePixel = 0
frame.ClipsDescendants = true
frame.Parent = screenGui

local function addCorner(object, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 8)
    corner.Parent = object
    return corner
end

local function addStroke(object, color)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Transparency = 0.2
    stroke.Thickness = 1
    stroke.Parent = object
    return stroke
end

addCorner(frame, 12)

local frameStroke = addStroke(frame, Color3.fromRGB(55, 58, 72))
frameStroke.Transparency = 0.15

local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 64)
topBar.BackgroundColor3 = Color3.fromRGB(23, 24, 32)
topBar.BorderSizePixel = 0
topBar.Parent = frame

addCorner(topBar, 12)

local topCover = Instance.new("Frame")
topCover.Size = UDim2.new(1, 0, 0, 14)
topCover.Position = UDim2.new(0, 0, 1, -14)
topCover.BackgroundColor3 = topBar.BackgroundColor3
topCover.BorderSizePixel = 0
topCover.Parent = topBar

local title = Instance.new("TextLabel")
title.Position = UDim2.fromOffset(17, 10)
title.Size = UDim2.new(1, -34, 0, 23)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = "Client Settings"
title.TextColor3 = Color3.fromRGB(245, 246, 250)
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = topBar

local subtitle = Instance.new("TextLabel")
subtitle.Position = UDim2.fromOffset(18, 34)
subtitle.Size = UDim2.new(1, -36, 0, 16)
subtitle.BackgroundTransparency = 1
subtitle.Font = Enum.Font.Gotham
subtitle.Text = "Dev Toggles  •  Badges  •  Name Tags"
subtitle.TextColor3 = Color3.fromRGB(145, 149, 164)
subtitle.TextSize = 10
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = topBar

local status = Instance.new("TextLabel")
status.Name = "AuraStatus"
status.Position = UDim2.fromOffset(18, 77)
status.Size = UDim2.new(1, -36, 0, 18)
status.BackgroundTransparency = 1
status.Font = Enum.Font.GothamMedium
status.TextSize = 11
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = frame

--==================================================
-- CLICK INDICATOR
--==================================================

local function addClickIndicator(button)
    button.ClipsDescendants = true

    button.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        local x = input.Position.X - button.AbsolutePosition.X
        local y = input.Position.Y - button.AbsolutePosition.Y

        local ripple = Instance.new("Frame")
        ripple.Name = "ClickIndicator"
        ripple.AnchorPoint = Vector2.new(0.5, 0.5)
        ripple.Position = UDim2.fromOffset(x, y)
        ripple.Size = UDim2.fromOffset(0, 0)
        ripple.BackgroundColor3 = Color3.new(1, 1, 1)
        ripple.BackgroundTransparency = 0.86
        ripple.BorderSizePixel = 0
        ripple.ZIndex = button.ZIndex + 1
        ripple.Parent = button

        addCorner(ripple, 999)

        local diameter = math.sqrt(
            button.AbsoluteSize.X ^ 2 + button.AbsoluteSize.Y ^ 2
        ) * 1.5

        local tween = TweenService:Create(
            ripple,
            TweenInfo.new(0.48, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            {
                Size = UDim2.fromOffset(diameter, diameter),
                BackgroundTransparency = 1,
            }
        )

        tween:Play()

        tween.Completed:Connect(function()
            ripple:Destroy()
        end)
    end)
end

--==================================================
-- BUTTON HELPER
--==================================================

local function createButton(name, text, y)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Position = UDim2.fromOffset(17, y)
    button.Size = UDim2.new(1, -34, 0, 38)
    button.BackgroundColor3 = Color3.fromRGB(29, 31, 41)
    button.BorderSizePixel = 0
    button.AutoButtonColor = false
    button.Font = Enum.Font.GothamSemibold
    button.Text = text
    button.TextColor3 = Color3.fromRGB(225, 228, 237)
    button.TextSize = 12
    button.Parent = frame

    addCorner(button, 8)
    local stroke = addStroke(button, Color3.fromRGB(48, 51, 64))
    addClickIndicator(button)

    return button, stroke
end

local auraButton, auraButtonStroke = createButton(
    "AuraToggle",
    "Enable Dev Aura",
    105
)

--==================================================
-- RAINBOW EXCLUSIVE LABEL
--==================================================

local function addExclusiveLabel(parent)
    local exclusive = Instance.new("TextLabel")
    exclusive.Name = "ExclusiveLabel"
    exclusive.AnchorPoint = Vector2.new(1, 0.5)
    exclusive.Position = UDim2.new(1, -8, 0.5, 0)
    exclusive.Size = UDim2.fromOffset(75, 18)
    exclusive.BackgroundTransparency = 1
    exclusive.Font = Enum.Font.GothamBlack
    exclusive.Text = "EXCLUSIVE"
    exclusive.TextSize = 8
    exclusive.TextColor3 = Color3.new(1, 1, 1)
    exclusive.TextStrokeColor3 = Color3.fromRGB(20, 20, 25)
    exclusive.TextStrokeTransparency = 0.35
    exclusive.TextXAlignment = Enum.TextXAlignment.Right
    exclusive.ZIndex = parent.ZIndex + 2
    exclusive.Parent = parent

    local gradient = Instance.new("UIGradient")
    gradient.Name = "ExclusiveRainbow"

    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 65, 65)),
        ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 170, 55)),
        ColorSequenceKeypoint.new(0.34, Color3.fromRGB(255, 245, 75)),
        ColorSequenceKeypoint.new(0.51, Color3.fromRGB(70, 255, 125)),
        ColorSequenceKeypoint.new(0.68, Color3.fromRGB(65, 190, 255)),
        ColorSequenceKeypoint.new(0.84, Color3.fromRGB(170, 90, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 65, 180)),
    })

    gradient.Parent = exclusive

    local rainbowTween = TweenService:Create(
        gradient,
        TweenInfo.new(
            3,
            Enum.EasingStyle.Linear,
            Enum.EasingDirection.InOut,
            -1,
            true
        ),
        {
            Offset = Vector2.new(1, 0)
        }
    )

    rainbowTween:Play()

    return exclusive
end

--==================================================
-- DROPDOWN BUILDER
--==================================================

local function createDropdown(name, titleText, y, options, initialValue, imageTable)
    local row = Instance.new("TextButton")
    row.Name = name .. "Dropdown"
    row.Position = UDim2.fromOffset(17, y)
    row.Size = UDim2.new(1, -34, 0, 38)
    row.BackgroundColor3 = Color3.fromRGB(29, 31, 41)
    row.BorderSizePixel = 0
    row.AutoButtonColor = false
    row.Text = ""
    row.Parent = frame

    addCorner(row, 8)
    addStroke(row, Color3.fromRGB(48, 51, 64))
    addClickIndicator(row)

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Position = UDim2.fromOffset(13, 0)
    label.Size = UDim2.new(1, -125, 1, 0)
    label.Font = Enum.Font.GothamSemibold
    label.Text = titleText
    label.TextColor3 = Color3.fromRGB(225, 228, 237)
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Name = "SelectedValue"
    valueLabel.BackgroundTransparency = 1
    valueLabel.Position = UDim2.new(1, -105, 0, 0)
    valueLabel.Size = UDim2.fromOffset(58, 38)
    valueLabel.Font = Enum.Font.Gotham
    valueLabel.Text = tostring(initialValue or "None")
    valueLabel.TextColor3 = Color3.fromRGB(155, 161, 178)
    valueLabel.TextSize = 11
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Parent = row

    local arrow = Instance.new("TextLabel")
    arrow.BackgroundTransparency = 1
    arrow.Position = UDim2.new(1, -38, 0, 0)
    arrow.Size = UDim2.fromOffset(25, 38)
    arrow.Font = Enum.Font.GothamBold
    arrow.Text = "›"
    arrow.TextColor3 = Color3.fromRGB(180, 185, 199)
    arrow.TextSize = 23
    arrow.Parent = row

    local optionsFrame = Instance.new("Frame")
    optionsFrame.Name = name .. "Options"
    optionsFrame.Position = UDim2.fromOffset(17, y + 44)
    optionsFrame.Size = UDim2.new(1, -34, 0, 0)
    optionsFrame.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
    optionsFrame.BorderSizePixel = 0
    optionsFrame.ClipsDescendants = true
    optionsFrame.Parent = frame

    addCorner(optionsFrame, 8)
    addStroke(optionsFrame, Color3.fromRGB(48, 51, 64))

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 2)
    layout.Parent = optionsFrame

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 5)
    padding.PaddingBottom = UDim.new(0, 5)
    padding.PaddingLeft = UDim.new(0, 5)
    padding.PaddingRight = UDim.new(0, 5)
    padding.Parent = optionsFrame

    local dropdown = {
        Row = row,
        ValueLabel = valueLabel,
        Arrow = arrow,
        OptionsFrame = optionsFrame,
        Open = false,
        OptionHeight = #options * 30 + 12,
        OnToggle = nil,
        OnSelect = nil,
    }

    for index, option in ipairs(options) do
        local optionButton = Instance.new("TextButton")
        optionButton.Name = name .. "Option_" .. option
        optionButton.Size = UDim2.new(1, 0, 0, 28)
        optionButton.BackgroundColor3 = Color3.fromRGB(31, 34, 44)
        optionButton.BorderSizePixel = 0
        optionButton.AutoButtonColor = false
        optionButton.Text = ""
        optionButton.LayoutOrder = index
        optionButton.Parent = optionsFrame

        addCorner(optionButton, 6)
        addClickIndicator(optionButton)

        local info = imageTable[option]

        if info then
            local optionImage = Instance.new("ImageLabel")
            optionImage.Name = "OptionImage"
            optionImage.BackgroundTransparency = 1
            optionImage.AnchorPoint = Vector2.new(0, 0.5)
            optionImage.Position = UDim2.new(0, 8, 0.5, 0)
            optionImage.Size = UDim2.fromOffset(23, 23)
            optionImage.Image = info.Image
            optionImage.ScaleType = Enum.ScaleType.Fit
            optionImage.ZIndex = optionButton.ZIndex + 1
            optionImage.Parent = optionButton

            preloadImage(optionImage)
        end

        local optionLabel = Instance.new("TextLabel")
        optionLabel.Name = "OptionText"
        optionLabel.BackgroundTransparency = 1
        optionLabel.Position = UDim2.fromScale(0, 0)
        optionLabel.Size = UDim2.fromScale(1, 1)
        optionLabel.Font = Enum.Font.GothamMedium
        optionLabel.Text = option
        optionLabel.TextColor3 = Color3.fromRGB(215, 219, 230)
        optionLabel.TextSize = 11
        optionLabel.TextXAlignment = Enum.TextXAlignment.Center
        optionLabel.TextYAlignment = Enum.TextYAlignment.Center
        optionLabel.ZIndex = optionButton.ZIndex + 1
        optionLabel.Parent = optionButton

        if option == "TeaVR" and info and info.Exclusive then
            addExclusiveLabel(optionButton)

            optionLabel.Size = UDim2.new(1, -82, 1, 0)
            optionLabel.Position = UDim2.fromOffset(30, 0)
        end

        optionButton.MouseEnter:Connect(function()
            TweenService:Create(optionButton, TweenInfo.new(0.12), {
                BackgroundColor3 = Color3.fromRGB(45, 49, 63)
            }):Play()
        end)

        optionButton.MouseLeave:Connect(function()
            TweenService:Create(optionButton, TweenInfo.new(0.12), {
                BackgroundColor3 = Color3.fromRGB(31, 34, 44)
            }):Play()
        end)

        optionButton.MouseButton1Click:Connect(function()
            dropdown.ValueLabel.Text = option

            if dropdown.OnSelect then
                dropdown.OnSelect(option)
            end
        end)
    end

    row.MouseButton1Click:Connect(function()
        if dropdown.OnToggle then
            dropdown.OnToggle()
        end
    end)

    return dropdown
end

--==================================================
-- BADGE / NAME TAG SELECTION
--==================================================

local function updateBadgeAttribute(value)
    selectedBadge = value

    -- Changing the badge affects ONLY the badge.
    -- The currently selected Name Tag stays active.

    if value == "None" then
        LocalPlayer:SetAttribute("NameBadge", nil)
    else
        LocalPlayer:SetAttribute("NameBadge", value)
    end

    updateOverheadBadge(getLocalCharacter())
end

local function updateNameTagSelection(value)
    -- Changing the Name Tag affects ONLY the Name Tag.
    -- The currently selected Name Badge stays active.

    selectedNameTag = value

    updateOverheadNameTag(getLocalCharacter())
end

local badgeDropdown = createDropdown(
    "NameBadge",
    "Name Badge",
    151,
    {"None", "vip", "admin", "dev"},
    selectedBadge,
    BADGE_IMAGES
)

local nameTagDropdown = createDropdown(
    "NameTag",
    "Name Tag",
    197,
    {"None", "Owner", "Developer", "Admin", "VIP", "TeaVR"},
    selectedNameTag,
    NAMETAG_IMAGES
)

--==================================================
-- OTHER BUTTONS
--==================================================

local button3 = createButton(
    "Button3",
    "Teleport To Tutorial",
    243
)

local ownerChatTitleButton, ownerChatTitleButtonStroke = createButton(
    "OwnerChatTitleToggle",
    "Enable Owner Chat Title",
    289
)

local menuKeybindButton, menuKeybindButtonStroke = createButton(
    "MenuKeybindButton",
    "Menu Keybind: Left Ctrl",
    335
)

--==================================================
-- DROPDOWN LAYOUT
--==================================================

local dropdownTweenInfo = TweenInfo.new(
    0.22,
    Enum.EasingStyle.Quart,
    Enum.EasingDirection.Out
)

local function updateDropdownLayout()
    local badgeOpen = badgeDropdown.Open
    local tagOpen = nameTagDropdown.Open

    local badgeOptionsHeight = badgeOpen and badgeDropdown.OptionHeight or 0

    local tagY = 197 + badgeOptionsHeight
    local tagOptionsY = tagY + 44
    local tagOptionsHeight = tagOpen and nameTagDropdown.OptionHeight or 0

    local button3Y = tagOptionsY + tagOptionsHeight + 8
    local ownerY = button3Y + 46
    local keyY = ownerY + 46
    local frameHeight = keyY + 53

    local function tweenPosition(object, y)
        TweenService:Create(object, dropdownTweenInfo, {
            Position = UDim2.fromOffset(17, y)
        }):Play()
    end

    tweenPosition(nameTagDropdown.Row, tagY)
    tweenPosition(nameTagDropdown.OptionsFrame, tagOptionsY)
    tweenPosition(button3, button3Y)
    tweenPosition(ownerChatTitleButton, ownerY)
    tweenPosition(menuKeybindButton, keyY)

    TweenService:Create(badgeDropdown.OptionsFrame, dropdownTweenInfo, {
        Size = UDim2.new(1, -34, 0, badgeOptionsHeight)
    }):Play()

    TweenService:Create(nameTagDropdown.OptionsFrame, dropdownTweenInfo, {
        Size = UDim2.new(1, -34, 0, tagOptionsHeight)
    }):Play()

    TweenService:Create(badgeDropdown.Arrow, dropdownTweenInfo, {
        Rotation = badgeOpen and 90 or 0
    }):Play()

    TweenService:Create(nameTagDropdown.Arrow, dropdownTweenInfo, {
        Rotation = tagOpen and 90 or 0
    }):Play()

    TweenService:Create(frame, dropdownTweenInfo, {
        Size = UDim2.fromOffset(330, frameHeight)
    }):Play()
end

badgeDropdown.OnToggle = function()
    badgeDropdown.Open = not badgeDropdown.Open
    updateDropdownLayout()
end

nameTagDropdown.OnToggle = function()
    nameTagDropdown.Open = not nameTagDropdown.Open
    updateDropdownLayout()
end

badgeDropdown.OnSelect = function(value)
    updateBadgeAttribute(value)
    badgeDropdown.ValueLabel.Text = value

    -- Do not reset the Name Tag dropdown.
    badgeDropdown.Open = false
    updateDropdownLayout()
end

nameTagDropdown.OnSelect = function(value)
    updateNameTagSelection(value)
    nameTagDropdown.ValueLabel.Text = value

    -- Do not reset the Name Badge dropdown.
    nameTagDropdown.Open = false
    updateDropdownLayout()
end

--==================================================
-- TUTORIAL BUTTON
--==================================================

button3.MouseButton1Click:Connect(function()
    local tutorialRemote = ReplicatedStorage
        :WaitForChild("Net")
        :WaitForChild("Lobby.Tutorial")

    local success, err = pcall(function()
        tutorialRemote:InvokeServer()
    end)

    if not success then
        warn("[Dev Control Panel] Tutorial teleport failed:", err)
    end
end)

--==================================================
-- AURA BUTTON STATUS
--==================================================

local function refreshAuraButton()
    if CONFIG.Enabled then
        auraButton.Text = "Disable Dev Aura"
        auraButton.BackgroundColor3 = Color3.fromRGB(28, 57, 43)
        auraButton.TextColor3 = Color3.fromRGB(190, 255, 215)
        auraButton.TextStrokeColor3 = Color3.fromRGB(80, 235, 145)
        auraButton.TextStrokeTransparency = 0.45
        auraButtonStroke.Color = Color3.fromRGB(65, 205, 120)

        status.Text = "●  DEV AURA: ENABLED"
        status.TextColor3 = Color3.fromRGB(100, 220, 145)
    else
        auraButton.Text = "Enable Dev Aura"
        auraButton.BackgroundColor3 = Color3.fromRGB(39, 41, 52)
        auraButton.TextColor3 = Color3.fromRGB(225, 228, 237)
        auraButton.TextStrokeTransparency = 1
        auraButtonStroke.Color = Color3.fromRGB(48, 51, 64)

        status.Text = "●  DEV AURA: DISABLED"
        status.TextColor3 = Color3.fromRGB(235, 170, 105)
    end
end

auraButton.MouseButton1Click:Connect(function()
    CONFIG.Enabled = not CONFIG.Enabled
    refreshAuraButton()
end)

refreshAuraButton()

--==================================================
-- OWNER CHAT TITLE BUTTON
--==================================================

local function refreshOwnerChatTitleButton()
    if ownerChatTitleEnabled then
        ownerChatTitleButton.Text = "Disable Owner Chat Title"
        ownerChatTitleButton.BackgroundColor3 = Color3.fromRGB(28, 57, 43)
        ownerChatTitleButton.TextColor3 = Color3.fromRGB(190, 255, 215)
        ownerChatTitleButton.TextStrokeColor3 = Color3.fromRGB(80, 235, 145)
        ownerChatTitleButton.TextStrokeTransparency = 0.45
        ownerChatTitleButtonStroke.Color = Color3.fromRGB(65, 205, 120)
    else
        ownerChatTitleButton.Text = "Enable Owner Chat Title"
        ownerChatTitleButton.BackgroundColor3 = Color3.fromRGB(39, 41, 52)
        ownerChatTitleButton.TextColor3 = Color3.fromRGB(225, 228, 237)
        ownerChatTitleButton.TextStrokeTransparency = 1
        ownerChatTitleButtonStroke.Color = Color3.fromRGB(48, 51, 64)
    end
end

ownerChatTitleButton.MouseButton1Click:Connect(function()
    setOwnerChatTitleEnabled(not ownerChatTitleEnabled)
    refreshOwnerChatTitleButton()
end)

refreshOwnerChatTitleButton()

--==================================================
-- MENU KEYBIND
--==================================================

local MENU_TOGGLE_KEY = Enum.KeyCode.LeftControl
local menuVisible = true
local listeningForMenuKey = false

local function getKeyDisplayName(key)
    return string.gsub(key.Name, "Control", "Ctrl")
end

local function refreshMenuKeybindButton()
    if listeningForMenuKey then
        menuKeybindButton.Text = "Press a key... (Esc to cancel)"
        menuKeybindButton.BackgroundColor3 = Color3.fromRGB(54, 48, 34)
        menuKeybindButton.TextColor3 = Color3.fromRGB(255, 220, 150)
        menuKeybindButtonStroke.Color = Color3.fromRGB(205, 160, 75)
    else
        menuKeybindButton.Text =
            "Menu Keybind: " .. getKeyDisplayName(MENU_TOGGLE_KEY)

        menuKeybindButton.BackgroundColor3 = Color3.fromRGB(39, 41, 52)
        menuKeybindButton.TextColor3 = Color3.fromRGB(225, 228, 237)
        menuKeybindButton.TextStrokeTransparency = 1
        menuKeybindButtonStroke.Color = Color3.fromRGB(48, 51, 64)
    end
end

menuKeybindButton.MouseButton1Click:Connect(function()
    listeningForMenuKey = true
    refreshMenuKeybindButton()
end)

refreshMenuKeybindButton()

--==================================================
-- INITIAL OVERHEAD STATE
--==================================================

-- Both selections are initialized independently.
-- A previously selected NameBadge does not disable a Name Tag.

updateOverheadBadge(getLocalCharacter())
updateOverheadNameTag(getLocalCharacter())

--==================================================
-- DRAGGABLE GUI
--==================================================

local dragging = false
local dragInput
local dragStart
local startPosition

topBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = frame.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

topBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart

        frame.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

--==================================================
-- MENU VISIBILITY + KEYBIND
--==================================================

_G.CustomMenuKeyConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    if input.KeyCode == Enum.KeyCode.Unknown then return end

    if listeningForMenuKey then
        if input.KeyCode == Enum.KeyCode.Escape then
            listeningForMenuKey = false
            refreshMenuKeybindButton()
            return
        end

        if UserInputService:GetFocusedTextBox() then return end

        MENU_TOGGLE_KEY = input.KeyCode
        listeningForMenuKey = false
        refreshMenuKeybindButton()

        print("[Dev Control Panel] Menu keybind changed to:", MENU_TOGGLE_KEY.Name)
        return
    end

    if gameProcessed then return end
    if UserInputService:GetFocusedTextBox() then return end

    if input.KeyCode == MENU_TOGGLE_KEY then
        menuVisible = not menuVisible
        screenGui.Enabled = menuVisible
    end
end)

--==================================================
-- MAIN LOOP
--==================================================

print("[Aura] Script started")
print("[Aura] Waiting for custom character...")

_G.CustomAuraConnection = RunService.Heartbeat:Connect(function(dt)
    local success, err = pcall(function()
        local character = getLocalCharacter()

        updateAura(dt, character)

        -- These update independently.
        -- Neither function clears or modifies the other display.
        updateOverheadBadge(character)
        updateOverheadNameTag(character)

        refreshBadgeAppearance()
        refreshNameTagAppearance()
    end)

    if not success then
        warn("[Aura] Update error:", err)
    end
end)

--==================================================
-- CHARACTER MODEL DETECTION
--==================================================

local function watchFolder(folder)
    badgeLog("Watching folder:", folder:GetFullName())

    folder.ChildAdded:Connect(function(child)
        if child:IsA("Model") then
            task.defer(function()
                local character = getLocalCharacter()
                updateOverheadBadge(character)
                updateOverheadNameTag(character)
            end)
        end
    end)

    folder.ChildRemoved:Connect(function(child)
        if child == currentCharacter then
            clearAura()
            currentCharacter = nil
        end

        if child == badgeCharacter then
            clearOverheadBadge("Custom character removed")
        end

        if child == nameTagCharacter then
            clearOverheadNameTag("Custom character removed")
        end
    end)
end

local existingFolder = workspace:FindFirstChild(CONFIG.CharacterFolder)

if existingFolder then
    watchFolder(existingFolder)
else
    badgeWarn("RemotePlayers folder does not exist yet.")
end

_G.CustomCharacterWatchConnection = workspace.ChildAdded:Connect(function(child)
    if child.Name == CONFIG.CharacterFolder then
        watchFolder(child)

        task.defer(function()
            local character = getLocalCharacter()
            updateOverheadBadge(character)
            updateOverheadNameTag(character)
        end)
    end
end)

--==================================================
-- MANUAL CONTROLS
--==================================================

-- BADGE:
-- _G.SetCustomBadgeVerticalOffset(0.5)
-- _G.SetCustomBadgeForwardOffset(0.3)
-- _G.SetCustomBadgeSize(1.2)
-- _G.RefreshCustomBadge()

-- NAME TAG:
-- _G.SetCustomNameTagVerticalOffset(0.5)
-- _G.SetCustomNameTagForwardOffset(0.3)
-- _G.SetCustomNameTagSize(1.2)
-- _G.RefreshCustomNameTag()

-- OWNER CHAT TITLE:
-- _G.CustomOwnerChatTitleDisable()

print("[Aura] Initialization complete")
