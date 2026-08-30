--[[
    UI/Builder.lua
    A declarative UI factory to eliminate repetitive Instance.new boilerplate.
--]]

local Builder = {}

-- Main factory function
function Builder.Create(className, props, children)
    local inst = Instance.new(className)
    
    if props then
        for k, v in pairs(props) do
            if type(k) == "string" then
                inst[k] = v
            end
        end
    end
    
    if children then
        for _, child in ipairs(children) do
            if type(child) == "userdata" and typeof(child) == "Instance" then
                child.Parent = inst
            end
        end
    end
    
    return inst
end

-- Common modifiers
function Builder.Corner(radius)
    return Builder.Create("UICorner", { CornerRadius = UDim.new(0, radius) })
end

function Builder.Padding(top, bottom, left, right)
    return Builder.Create("UIPadding", {
        PaddingTop = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0)
    })
end

function Builder.Stroke(color, thickness, transparency)
    return Builder.Create("UIStroke", {
        Color = color or Color3.new(0, 0, 0),
        Thickness = thickness or 1,
        Transparency = transparency or 0
    })
end

function Builder.ListLayout(padding, fillDirection, sortOrder)
    local props = { Padding = UDim.new(0, padding or 0) }
    if fillDirection then props.FillDirection = fillDirection end
    if sortOrder then props.SortOrder = sortOrder end
    return Builder.Create("UIListLayout", props)
end

return Builder
