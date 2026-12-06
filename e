--==================================================
-- CUSTOM CHARACTER FIERY AURA + OVERHEAD BADGE
-- + OWNER CHAT TITLE TOGGLE
-- + CUSTOM MENU KEYBIND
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

    -- OVERHEAD BADGE SETTINGS
    BadgeHeight = 2.5,

    -- Positive = higher, negative = lower
    BadgeVerticalOffset = 0,

    -- Positive/negative = front/back
    BadgeForwardOffset = 0,

    -- Badge size
    BadgePixelHeight = 56,
    BadgeSizeMultiplier = 2.5,

    BadgeMaxDistance = 150,

    -- Debug output
    BadgeDebug = true,

    -- OWNER CHAT TITLE
    OwnerChatTitle = "OWNER|FF5A5A,FFB13B,FFF35C,5CFF7A,4DC3FF,B36BFF|0.25",
    HideOverheadCreatorTag = true,
}

local function badgeLog(...)
    if CONFIG.BadgeDebug then
        print("[BADGE DEBUG]", ...)
    end
end

local function badgeWarn(...)
    warn("[BADGE DEBUG]", ...)
end

--==================================================
-- CLEANUP PREVIOUS EXECUTION
--==================================================

if _G.CustomOwnerChatTitleDisable then
    pcall(_G.CustomOwnerChatTitleDisable)
    _G.CustomOwnerChatTitleDisable = nil
end

if _G.CustomMenuKeyConnection then
    _G.CustomMenuKeyConnection:Disconnect()
    _G.CustomMenuKeyConnection = nil
end

if _G.CustomAuraConnection then
    _G.CustomAuraConnection:Disconnect()
    _G.CustomAuraConnection = nil
end

if _G.CustomBadgeConnection then
    _G.CustomBadgeConnection:Disconnect()
    _G.CustomBadgeConnection = nil
end

if _G.CustomAuraFolder then
    _G.CustomAuraFolder:Destroy()
    _G.CustomAuraFolder = nil
end

if _G.CustomAuraGui then
    _G.CustomAuraGui:Destroy()
    _G.CustomAuraGui = nil
end

if _G.CustomBadgeGui then
    _G.CustomBadgeGui:Destroy()
    _G.CustomBadgeGui = nil
end

if _G.CustomBadgeAttachment then
    _G.CustomBadgeAttachment:Destroy()
    _G.CustomBadgeAttachment = nil
end

badgeLog("Previous execution cleaned up.")

--==================================================
-- OWNER CHAT TITLE CONTROLLER
--==================================================

local ownerChatTitleEnabled = false

local originalTitleAttribute = LocalPlayer:GetAttribute("Title")

local hiddenCreatorTags = {}

local ownerChatTitleConnection

local function hideCreatorTag(instance)
    if not CONFIG.HideOverheadCreatorTag then
        return
    end

    if not instance:IsA("TextLabel") then
        return
    end

    if instance.Name ~= "CreatorTag" then
        return
    end

    if hiddenCreatorTags[instance] ~= nil then
        return
    end

    hiddenCreatorTags[instance] = instance.Visible
    instance.Visible = false
end

local function restoreCreatorTags()
    for instance, originalVisibility in pairs(hiddenCreatorTags) do
        if instance and instance.Parent then
            instance.Visible = originalVisibility
        end
    end

    table.clear(hiddenCreatorTags)
end

local function enableOwnerChatTitle()
    if ownerChatTitleEnabled then
        return
    end

    ownerChatTitleEnabled = true

    LocalPlayer:SetAttribute("Title", CONFIG.OwnerChatTitle)

    if CONFIG.HideOverheadCreatorTag then
        for _, descendant in ipairs(game:GetDescendants()) do
            hideCreatorTag(descendant)
        end

        ownerChatTitleConnection = game.DescendantAdded:Connect(function(instance)
            hideCreatorTag(instance)
        end)
    end

    print("[Owner Chat Title] Enabled.")
end

local function disableOwnerChatTitle()
    if not ownerChatTitleEnabled then
        return
    end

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
-- SEQUENCES
--==================================================

local function seq(points)
    local result = {}

    for _, point in ipairs(points) do
        table.insert(result, NumberSequenceKeypoint.new(
            point[1],
            point[2]
        ))
    end

    return NumberSequence.new(result)
end

local function colors(points)
    local result = {}

    for _, point in ipairs(points) do
        table.insert(result, ColorSequenceKeypoint.new(
            point[1],
            point[2]
        ))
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

    particle.Shape = Enum.ParticleEmitterShape.Cylinder
    particle.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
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

    feet.Size = Vector3.new(
        size * 0.62,
        size * 0.02,
        size * 0.62
    )

    feet.Parent = model

    local emitters = {}

    -- CLOUD
    table.insert(emitters, emitter(feet, "Cloud", {
        ShapePartial = 0.85,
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

    -- EMBERS
    table.insert(emitters, emitter(feet, "Embers", {
        ShapePartial = 0.85,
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

    -- FLAMES
    table.insert(emitters, emitter(feet, "Flames", {
        ShapePartial = 0.85,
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

    -- SPINNING PARTICLES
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

    -- GLOW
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
-- OVERHEAD BADGE IMAGES
--==================================================

local BADGE_IMAGES = {
    dev = {
        Image = "rbxassetid://8471464965859",
        AspectRatio = 0.9375,
    },

    vip = {
        Image = "rbxassetid://104485567026891",
        AspectRatio = 1,
    },

    admin = {
        Image = "rbxassetid://88419864358342",
        AspectRatio = 0.8727272727272727,
    },
}

local badgeAttachment
local badgeBillboard
local badgeCharacter
local currentBadgeKind

local lastHeadFailureCharacter
local lastBadgeSelection

--==================================================
-- BADGE POSITION HELPER
--==================================================

local function getBadgeLocalPosition(head)
    local totalHeight =
        CONFIG.BadgeHeight + CONFIG.BadgeVerticalOffset

    local worldVertical = Vector3.new(0, totalHeight, 0)

    local worldForward =
        head.CFrame.LookVector * CONFIG.BadgeForwardOffset

    local worldOffset = worldVertical + worldForward

    return head.CFrame:VectorToObjectSpace(worldOffset)
end

--==================================================
-- BADGE CLEANUP
--==================================================

local function clearOverheadBadge(reason)
    local hadBadge = badgeBillboard ~= nil or badgeAttachment ~= nil

    if badgeBillboard then
        badgeLog("Destroying BillboardGui:", badgeBillboard:GetFullName())

        local success, err = pcall(function()
            badgeBillboard:Destroy()
        end)

        if not success then
            badgeWarn("Failed to destroy BillboardGui:", err)
        end

        badgeBillboard = nil
    end

    if badgeAttachment then
        badgeLog("Destroying attachment:", badgeAttachment:GetFullName())

        local success, err = pcall(function()
            badgeAttachment:Destroy()
        end)

        if not success then
            badgeWarn("Failed to destroy attachment:", err)
        end

        badgeAttachment = nil
    end

    if hadBadge then
        badgeLog("Badge cleared. Reason:", reason or "No reason supplied")
    end

    badgeCharacter = nil
    currentBadgeKind = nil

    _G.CustomBadgeGui = nil
    _G.CustomBadgeAttachment = nil
end

--==================================================
-- FIND CUSTOM CHARACTER HEAD
--==================================================

local function getCustomHead(character)
    if not character then
        badgeWarn("Cannot find head because character is nil.")
        return nil
    end

    local head = character:FindFirstChild("Bip001 Head", true)

    if not head then
        if lastHeadFailureCharacter ~= character then
            badgeWarn("'Bip001 Head' was NOT found in:", character:GetFullName())
            badgeWarn("Available BaseParts:")

            for _, descendant in ipairs(character:GetDescendants()) do
                if descendant:IsA("BasePart") then
                    badgeWarn(
                        "Part:",
                        descendant.Name,
                        "|",
                        descendant:GetFullName()
                    )
                end
            end

            lastHeadFailureCharacter = character
        end

        return nil
    end

    if not head:IsA("BasePart") then
        badgeWarn("'Bip001 Head' is not a BasePart:", head.ClassName)
        return nil
    end

    lastHeadFailureCharacter = nil

    return head
end

--==================================================
-- BADGE IMAGE PRELOADING
--==================================================

local function preloadBadge(imageLabel, imageId)
    task.spawn(function()
        badgeLog("Starting image preload:", imageId)

        local success, err = pcall(function()
            ContentProvider:PreloadAsync({imageLabel}, function(assetId, status)
                badgeLog("Preload:", assetId, tostring(status))
            end)
        end)

        if success then
            badgeLog("PreloadAsync completed:", imageId)
        else
            badgeWarn("Image preload FAILED:", imageId, err)
        end

        if imageLabel and imageLabel.Parent then
            badgeLog(
                "Image loaded state:",
                tostring(imageLabel.IsLoaded),
                "| Asset:",
                imageLabel.Image
            )

            if not imageLabel.IsLoaded then
                badgeWarn("Image is not reporting as loaded:", imageId)
            end
        end
    end)
end

--==================================================
-- UPDATE OVERHEAD BADGE
--==================================================

local function updateOverheadBadge(character)
    local selected = LocalPlayer:GetAttribute("NameBadge")
    local normalized

    if type(selected) == "string" then
        normalized = string.lower(selected)
    end

    if selected ~= lastBadgeSelection then
        badgeLog("NameBadge attribute:", tostring(selected))
        lastBadgeSelection = selected
    end

    local info = normalized and BADGE_IMAGES[normalized]

    if not info then
        if badgeBillboard or badgeAttachment then
            clearOverheadBadge("Badge selection is None or invalid")
        end

        return
    end

    character = character or getLocalCharacter()

    if not character then
        if badgeBillboard or badgeAttachment then
            clearOverheadBadge("No selected custom character")
        end

        return
    end

    local head = getCustomHead(character)

    if not head then
        if badgeBillboard or badgeAttachment then
            clearOverheadBadge("Could not find Bip001 Head")
        end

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

    badgeLog("Creating badge:", normalized)

    clearOverheadBadge("Rebuilding badge")

    local attachment = Instance.new("Attachment")
    attachment.Name = "LocalBadgeAttachment"

    attachment.Position = getBadgeLocalPosition(head)
    attachment.Parent = head

    badgeLog(
        "Attachment created:",
        attachment:GetFullName(),
        "| Vertical:",
        CONFIG.BadgeHeight + CONFIG.BadgeVerticalOffset,
        "| Front/back:",
        CONFIG.BadgeForwardOffset
    )

    local imageHeight =
        CONFIG.BadgePixelHeight * CONFIG.BadgeSizeMultiplier

    local imageWidth = imageHeight * info.AspectRatio

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "LocalNameBadge"
    billboard.Adornee = attachment
    billboard.AlwaysOnTop = true
    billboard.LightInfluence = 0
    billboard.MaxDistance = CONFIG.BadgeMaxDistance
    billboard.Size = UDim2.fromOffset(imageWidth, imageHeight)
    billboard.StudsOffset = Vector3.zero
    billboard.Enabled = true
    billboard.Parent = playerGui

    badgeLog(
        "Billboard created:",
        "| Size:",
        imageWidth,
        "x",
        imageHeight,
        "| Distance:",
        CONFIG.BadgeMaxDistance
    )

    local image = Instance.new("ImageLabel")
    image.Name = "BadgeImage"
    image.BackgroundTransparency = 1
    image.Size = UDim2.fromScale(1, 1)
    image.Position = UDim2.fromScale(0, 0)
    image.Image = info.Image
    image.ScaleType = Enum.ScaleType.Fit
    image.Visible = true
    image.ImageTransparency = 0
    image.Parent = billboard

    badgeLog("ImageLabel created:", info.Image)

    badgeAttachment = attachment
    badgeBillboard = billboard
    badgeCharacter = character
    currentBadgeKind = normalized

    _G.CustomBadgeGui = billboard
    _G.CustomBadgeAttachment = attachment

    preloadBadge(image, info.Image)
end

--==================================================
-- LIVE BADGE ADJUSTMENT
--==================================================

local function refreshBadgeAppearance()
    if not badgeAttachment or not badgeBillboard then
        return
    end

    if not badgeAttachment.Parent then
        return
    end

    local head = badgeAttachment.Parent

    if not head:IsA("BasePart") then
        return
    end

    badgeAttachment.Position = getBadgeLocalPosition(head)

    local info = BADGE_IMAGES[currentBadgeKind]

    if info then
        local imageHeight =
            CONFIG.BadgePixelHeight * CONFIG.BadgeSizeMultiplier

        local imageWidth = imageHeight * info.AspectRatio

        badgeBillboard.Size = UDim2.fromOffset(
            imageWidth,
            imageHeight
        )
    end

    badgeLog(
        "Badge appearance refreshed.",
        "| Vertical:",
        CONFIG.BadgeHeight + CONFIG.BadgeVerticalOffset,
        "| Front/back:",
        CONFIG.BadgeForwardOffset,
        "| Size multiplier:",
        CONFIG.BadgeSizeMultiplier
    )
end

--==================================================
-- GLOBAL BADGE ADJUSTMENT FUNCTIONS
--==================================================

_G.SetCustomBadgeVerticalOffset = function(offset)
    CONFIG.BadgeVerticalOffset = tonumber(offset) or 0
    refreshBadgeAppearance()
end

_G.SetCustomBadgeForwardOffset = function(offset)
    CONFIG.BadgeForwardOffset = tonumber(offset) or 0
    refreshBadgeAppearance()
end

_G.SetCustomBadgeSize = function(multiplier)
    CONFIG.BadgeSizeMultiplier = math.max(
        0.1,
        tonumber(multiplier) or 1.1
    )

    refreshBadgeAppearance()
end

_G.RefreshCustomBadge = refreshBadgeAppearance

--==================================================
-- BADGE ATTRIBUTE CONNECTION
--==================================================

_G.CustomBadgeConnection =
    LocalPlayer:GetAttributeChangedSignal("NameBadge"):Connect(function()
        badgeLog("NameBadge attribute changed signal fired.")

        local success, err = pcall(function()
            updateOverheadBadge(getLocalCharacter())
        end)

        if not success then
            badgeWarn("Attribute update error:", err)
        end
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

local function clearAura()
    if auraModel then
        auraModel:Destroy()
        auraModel = nil
    end

    auraEmitters = {}
    currentHeight = 0
end

--==================================================
-- CREATE AURA
--==================================================

local function setupCharacter(character)
    if not character or not character:IsA("Model") then
        return
    end

    clearAura()
    currentCharacter = character

    local success, cf, size = pcall(function()
        return character:GetBoundingBox()
    end)

    if not success or size.Magnitude <= 0 then
        warn("[Aura] Could not calculate character bounding box")
        return
    end

    local height = size.Y * CONFIG.SizeMultiplier

    if height <= 0 then
        warn("[Aura] Invalid character height")
        return
    end

    local buildSuccess, model, emitters = pcall(function()
        return buildAura(height)
    end)

    if not buildSuccess then
        warn("[Aura] Build failed:", model)
        return
    end

    auraModel = model
    auraEmitters = emitters
    currentHeight = height

    auraStartTime = os.clock()

    model.Parent = auraFolder

    print("[Aura] Created aura for:", character.Name)
end

--==================================================
-- CONTINUOUS SWEEP
--==================================================

local function getSweepProgress()
    local duration = math.max(CONFIG.SweepDuration, 0.1)

    local progress = ((os.clock() - auraStartTime) % duration) / duration

    return (1 - math.cos(progress * math.pi * 2)) / 2
end

--==================================================
-- UPDATE AURA
--==================================================

local function updateAura(dt, character)
    if not CONFIG.Enabled then
        if auraModel then
            clearAura()
        end

        currentCharacter = nil
        return
    end

    if not character then
        if auraModel then
            clearAura()
        end

        currentCharacter = nil
        return
    end

    if character ~= currentCharacter
        or not auraModel
        or not auraModel.Parent then

        setupCharacter(character)
        return
    end

    local success, cf, size = pcall(function()
        return character:GetBoundingBox()
    end)

    if not success then
        return
    end

    local bottom = cf.Position.Y - size.Y / 2
    local top = cf.Position.Y + size.Y / 2

    local feet = auraModel:FindFirstChild("Feet")

    if not feet then
        return
    end

    local auraY

    if CONFIG.SweepEnabled then
        local progress = getSweepProgress()
        local bottomTarget = bottom + currentHeight * CONFIG.HeightOffset

        auraY = bottomTarget + (top - bottomTarget) * progress
    else
        auraY = bottom + currentHeight * CONFIG.HeightOffset
    end

    feet.CFrame = CFrame.new(
        cf.Position.X,
        auraY,
        cf.Position.Z
    )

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
-- DEV CONTROL PANEL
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
frame.Size = UDim2.fromOffset(330, 332)
frame.Position = UDim2.new(0.5, -165, 0.5, -166)
frame.BackgroundColor3 = Color3.fromRGB(17, 18, 24)
frame.BorderSizePixel = 0
frame.ClipsDescendants = true
frame.Parent = screenGui

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim.new(0, 12)
frameCorner.Parent = frame

local frameStroke = Instance.new("UIStroke")
frameStroke.Color = Color3.fromRGB(55, 58, 72)
frameStroke.Thickness = 1
frameStroke.Transparency = 0.15
frameStroke.Parent = frame

local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 64)
topBar.BackgroundColor3 = Color3.fromRGB(23, 24, 32)
topBar.BorderSizePixel = 0
topBar.Parent = frame

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 12)
topCorner.Parent = topBar

local topCover = Instance.new("Frame")
topCover.Size = UDim2.new(1, 0, 0, 14)
topCover.Position = UDim2.new(0, 0, 1, -14)
topCover.BackgroundColor3 = topBar.BackgroundColor3
topCover.BorderSizePixel = 0
topCover.Parent = topBar

local title = Instance.new("TextLabel")
title.Name = "Title"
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
subtitle.Name = "Subtitle"
subtitle.Position = UDim2.fromOffset(18, 34)
subtitle.Size = UDim2.new(1, -36, 0, 16)
subtitle.BackgroundTransparency = 1
subtitle.Font = Enum.Font.Gotham
subtitle.Text = "Dev Toggles  •  Badges"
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
-- GUI HELPERS
--==================================================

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

        local localX = input.Position.X - button.AbsolutePosition.X
        local localY = input.Position.Y - button.AbsolutePosition.Y

        local ripple = Instance.new("Frame")
        ripple.Name = "ClickIndicator"
        ripple.AnchorPoint = Vector2.new(0.5, 0.5)
        ripple.Position = UDim2.fromOffset(localX, localY)
        ripple.Size = UDim2.fromOffset(0, 0)
        ripple.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        ripple.BackgroundTransparency = 0.86
        ripple.BorderSizePixel = 0
        ripple.ZIndex = button.ZIndex + 1
        ripple.Parent = button

        addCorner(ripple, 999)

        local width = button.AbsoluteSize.X
        local height = button.AbsoluteSize.Y
        local diameter = math.sqrt(width * width + height * height) * 1.5

        local tween = TweenService:Create(
            ripple,
            TweenInfo.new(
                0.48,
                Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out
            ),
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
-- BUTTON CREATION
--==================================================

local function createButton(name, text, y, isPrimary)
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
    button.TextStrokeTransparency = 1
    button.Parent = frame

    addCorner(button, 8)

    local stroke = addStroke(button, Color3.fromRGB(48, 51, 64))

    if not isPrimary then
        button.TextColor3 = Color3.fromRGB(126, 130, 145)
        button.Active = false
        button.Selectable = false
    end

    return button, stroke
end

local auraButton, auraButtonStroke = createButton(
    "AuraToggle",
    "Enable Dev Aura",
    105,
    true
)

addClickIndicator(auraButton)

--==================================================
-- NAME BADGE DROPDOWN
--==================================================

local badgeRow = Instance.new("TextButton")
badgeRow.Name = "NameBadgeDropdown"
badgeRow.Position = UDim2.fromOffset(17, 151)
badgeRow.Size = UDim2.new(1, -34, 0, 38)
badgeRow.BackgroundColor3 = Color3.fromRGB(29, 31, 41)
badgeRow.BorderSizePixel = 0
badgeRow.AutoButtonColor = false
badgeRow.Text = ""
badgeRow.Parent = frame

addCorner(badgeRow, 8)
addStroke(badgeRow, Color3.fromRGB(48, 51, 64))
addClickIndicator(badgeRow)

local badgeTitle = Instance.new("TextLabel")
badgeTitle.BackgroundTransparency = 1
badgeTitle.Position = UDim2.fromOffset(13, 0)
badgeTitle.Size = UDim2.new(1, -62, 1, 0)
badgeTitle.Font = Enum.Font.GothamSemibold
badgeTitle.Text = "Name Badge"
badgeTitle.TextColor3 = Color3.fromRGB(225, 228, 237)
badgeTitle.TextSize = 12
badgeTitle.TextXAlignment = Enum.TextXAlignment.Left
badgeTitle.Parent = badgeRow

local badgeValueLabel = Instance.new("TextLabel")
badgeValueLabel.Name = "SelectedBadge"
badgeValueLabel.BackgroundTransparency = 1
badgeValueLabel.Position = UDim2.new(1, -105, 0, 0)
badgeValueLabel.Size = UDim2.fromOffset(58, 38)
badgeValueLabel.Font = Enum.Font.Gotham
badgeValueLabel.Text = tostring(LocalPlayer:GetAttribute("NameBadge") or "None")
badgeValueLabel.TextColor3 = Color3.fromRGB(155, 161, 178)
badgeValueLabel.TextSize = 11
badgeValueLabel.TextXAlignment = Enum.TextXAlignment.Right
badgeValueLabel.Parent = badgeRow

local arrow = Instance.new("TextLabel")
arrow.Name = "Arrow"
arrow.BackgroundTransparency = 1
arrow.Position = UDim2.new(1, -38, 0, 0)
arrow.Size = UDim2.fromOffset(25, 38)
arrow.Font = Enum.Font.GothamBold
arrow.Text = "›"
arrow.TextColor3 = Color3.fromRGB(180, 185, 199)
arrow.TextSize = 23
arrow.Rotation = 0
arrow.Parent = badgeRow

--==================================================
-- DROPDOWN OPTIONS
--==================================================

local optionsFrame = Instance.new("Frame")
optionsFrame.Name = "BadgeOptions"
optionsFrame.Position = UDim2.fromOffset(17, 195)
optionsFrame.Size = UDim2.new(1, -34, 0, 0)
optionsFrame.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
optionsFrame.BorderSizePixel = 0
optionsFrame.ClipsDescendants = true
optionsFrame.Parent = frame

addCorner(optionsFrame, 8)
addStroke(optionsFrame, Color3.fromRGB(48, 51, 64))

local optionsLayout = Instance.new("UIListLayout")
optionsLayout.SortOrder = Enum.SortOrder.LayoutOrder
optionsLayout.Padding = UDim.new(0, 2)
optionsLayout.Parent = optionsFrame

local optionsPadding = Instance.new("UIPadding")
optionsPadding.PaddingTop = UDim.new(0, 5)
optionsPadding.PaddingBottom = UDim.new(0, 5)
optionsPadding.PaddingLeft = UDim.new(0, 5)
optionsPadding.PaddingRight = UDim.new(0, 5)
optionsPadding.Parent = optionsFrame

local button3 = createButton(
    "Button3",
    "Teleport To Tutorial",
    197,
    true
)

addClickIndicator(button3)

local ownerChatTitleButton, ownerChatTitleButtonStroke = createButton(
    "OwnerChatTitleToggle",
    "Enable Owner Chat Title",
    243,
    true
)

addClickIndicator(ownerChatTitleButton)

--==================================================
-- MENU KEYBIND BUTTON
--==================================================

local MENU_TOGGLE_KEY = Enum.KeyCode.LeftControl
local menuVisible = true
local listeningForMenuKey = false

local menuKeybindButton, menuKeybindButtonStroke = createButton(
    "MenuKeybindButton",
    "Menu Keybind: Left Ctrl",
    289,
    true
)

addClickIndicator(menuKeybindButton)

local function getKeyDisplayName(key)
    local name = key.Name

    name = string.gsub(name, "Control", "Ctrl")

    return name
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
-- DROPDOWN STATE
--==================================================

local dropdownOpen = false
local selectedBadge = LocalPlayer:GetAttribute("NameBadge") or "None"

local dropdownTweenInfo = TweenInfo.new(
    0.22,
    Enum.EasingStyle.Quart,
    Enum.EasingDirection.Out
)

--==================================================
-- BADGE SELECTION
--==================================================

local function updateBadgeAttribute(value)
    selectedBadge = value
    badgeValueLabel.Text = value

    badgeLog("Dropdown selection:", value)

    if value == "None" then
        LocalPlayer:SetAttribute("NameBadge", nil)
    else
        LocalPlayer:SetAttribute("NameBadge", value)
    end

    updateOverheadBadge(getLocalCharacter())
end

--==================================================
-- DROPDOWN ANIMATION
--==================================================

local function setDropdownOpen(open)
    dropdownOpen = open

    TweenService:Create(arrow, dropdownTweenInfo, {
        Rotation = open and 90 or 0
    }):Play()

    TweenService:Create(optionsFrame, dropdownTweenInfo, {
        Size = UDim2.new(1, -34, 0, open and 132 or 0)
    }):Play()

    TweenService:Create(button3, dropdownTweenInfo, {
        Position = UDim2.fromOffset(17, open and 335 or 197)
    }):Play()

    TweenService:Create(ownerChatTitleButton, dropdownTweenInfo, {
        Position = UDim2.fromOffset(17, open and 381 or 243)
    }):Play()

    TweenService:Create(menuKeybindButton, dropdownTweenInfo, {
        Position = UDim2.fromOffset(17, open and 427 or 289)
    }):Play()

    TweenService:Create(frame, dropdownTweenInfo, {
        Size = UDim2.fromOffset(330, open and 470 or 332)
    }):Play()
end

--==================================================
-- CREATE BADGE OPTIONS
--==================================================

for index, option in ipairs({
    "None",
    "vip",
    "admin",
    "dev"
}) do

    local optionButton = Instance.new("TextButton")
    optionButton.Name = "BadgeOption_" .. option
    optionButton.Size = UDim2.new(1, 0, 0, 28)
    optionButton.BackgroundColor3 = Color3.fromRGB(31, 34, 44)
    optionButton.BorderSizePixel = 0
    optionButton.AutoButtonColor = false
    optionButton.Font = Enum.Font.GothamMedium
    optionButton.Text = option
    optionButton.TextColor3 = Color3.fromRGB(215, 219, 230)
    optionButton.TextSize = 11
    optionButton.LayoutOrder = index
    optionButton.Parent = optionsFrame

    addCorner(optionButton, 6)
    addClickIndicator(optionButton)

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
        updateBadgeAttribute(option)
        setDropdownOpen(false)
    end)
end

badgeRow.MouseButton1Click:Connect(function()
    setDropdownOpen(not dropdownOpen)
end)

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
-- OWNER CHAT TITLE BUTTON STATUS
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
-- INITIAL BADGE
--==================================================

badgeLog("Running initial badge update...")
updateOverheadBadge(getLocalCharacter())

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
-- MENU VISIBILITY + CUSTOM KEYBIND
--==================================================

_G.CustomMenuKeyConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)

    if input.UserInputType ~= Enum.UserInputType.Keyboard then
        return
    end

    if input.KeyCode == Enum.KeyCode.Unknown then
        return
    end

    -- Waiting for the user to select a new key.
    if listeningForMenuKey then

        -- Escape cancels key selection.
        if input.KeyCode == Enum.KeyCode.Escape then
            listeningForMenuKey = false
            refreshMenuKeybindButton()
            return
        end

        -- Don't capture a key while typing into a textbox.
        if UserInputService:GetFocusedTextBox() then
            return
        end

        -- Assign the newly pressed key.
        MENU_TOGGLE_KEY = input.KeyCode

        listeningForMenuKey = false

        refreshMenuKeybindButton()

        print(
            "[Dev Control Panel] Menu keybind changed to:",
            MENU_TOGGLE_KEY.Name
        )

        return
    end

    if gameProcessed then
        return
    end

    if UserInputService:GetFocusedTextBox() then
        return
    end

    -- Toggle menu visibility.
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
        updateOverheadBadge(character)
    end)

    if not success then
        warn("[Aura] Update error:", err)
        badgeWarn("Heartbeat update failed:", err)
    end
end)

print("[Aura] Initialization complete")

--==================================================
-- CHARACTER MODEL DETECTION
--==================================================

local function watchFolder(folder)
    badgeLog("Watching folder:", folder:GetFullName())

    folder.ChildAdded:Connect(function(child)
        if child:IsA("Model") then
            print("[Aura] Model detected:", child.Name)

            task.defer(function()
                local character = getLocalCharacter()
                updateOverheadBadge(character)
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
    end)
end

local existingFolder = workspace:FindFirstChild(CONFIG.CharacterFolder)

if existingFolder then
    watchFolder(existingFolder)
else
    badgeWarn("RemotePlayers folder does not exist yet.")
end

workspace.ChildAdded:Connect(function(child)
    if child.Name == CONFIG.CharacterFolder then
        watchFolder(child)

        task.defer(function()
            updateOverheadBadge(getLocalCharacter())
        end)
    end
end)

--==================================================
-- MANUAL CONTROLS
--==================================================

-- Move every badge higher:
-- _G.SetCustomBadgeVerticalOffset(0.5)

-- Move every badge lower:
-- _G.SetCustomBadgeVerticalOffset(-0.5)

-- Move every badge forward:
-- _G.SetCustomBadgeForwardOffset(0.3)

-- Move every badge backward:
-- _G.SetCustomBadgeForwardOffset(-0.3)

-- Make every badge bigger:
-- _G.SetCustomBadgeSize(1.2)

-- Make every badge smaller:
-- _G.SetCustomBadgeSize(0.9)

-- Refresh badge manually:
-- _G.RefreshCustomBadge()

-- Disable badge debug messages:
-- CONFIG.BadgeDebug = false

-- Disable aura:
-- CONFIG.Enabled = false

-- Enable Owner Chat Title manually:
-- _G.CustomOwnerChatTitleDisable() -- disables/restores it
