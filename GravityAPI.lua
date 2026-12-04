-- ❀ >---- ==[GravityAPI]== ----<❀ --
--- @class GravityObject
--- @field obj Modelpart
--- @field active boolean
--- @field gravity number
--- @field bounce number
--- @field Velocity Vector3
--- @field pos Vector3
--- @field _pos Vector3
--- @field hitFunc fun(self:GravityObject,Vel:Velocity)

local gravityAPI = {}
gravityAPI.__index = gravityAPI
---@type table<string, GravityObject>
local AppliedGravity = {}


-- ❀ >---- ==[Functions]== ----<❀ --

--- Registers an gravity object
--- @param obj ModelPart
--- @return GravityObject
function gravityAPI:registerObj(obj)
    obj:setParentType("WORLD")
    local Obj = setmetatable({
        obj = obj,
        active = true,
        gravity = 0.08,
        bounce = 0.7,
        Velocity = vec(0,0,0),
        pos = vec(0,0,0),
        _pos = vec(0,0,0),
        hitFunc = function() end,
    },gravityAPI)
    AppliedGravity[obj:getName()] = Obj
    return Obj
end

--- Sets the true position, Accepts a vector, a single number, or x,y,z
---@param ... number|Vector3
---@return GravityObject
function gravityAPI:setPos(...)
    local newPos = parseArgs(...)
    self.pos = newPos
    self._pos = newPos
    return self
end

--- Sets the velocity, Accepts a vector, a single number, or x,y,z
--- @param ... number|Vector3
--- @return GravityObject
function gravityAPI:setVelocity(...)
    self.Velocity = parseArgs(...)
    return self
end

--- Enabled or disables gravity for this obj.
--- @param bool boolean
--- @return GravityObject
function gravityAPI:setActive(bool)
    self.active = bool
    return self
end

--- Sets the bounce factor for this obj. Defaults to 0.7.
--- @param b? number
--- @return GravityObject
function gravityAPI:setBounce(b)
    b = b or 0.7
    self.bounce = b
    return self
end

--- Sets a function that is called when the obj bounces/hits smth.
--- @param func fun(self: GravityObj, Velocity: Vector3)
--- @return GravityObject
function gravityAPI:onHit(func)
    self.hitFunc = func
    return self
end

--- Removes/Unregisters the object.
function gravityAPI:remove()
    AppliedGravity[self.obj:getName()] = nil
    setmetatable(self,nil)
end

--- sets the gravity strength.
--- @param gravity number
--- @return GravityObject
function gravityAPI:setGravity(gravity)
    self.gravity = gravity
    return self
end

---@param obj ModelPart
---@return GravityObject?
function gravityAPI:isRegistered(obj)
    return AppliedGravity[obj:getName()]
end

---@return boolean
function gravityAPI:isActive()
    return self.active
end

---@return Vector3
function gravityAPI:getVelocity()
    return self.Velocity
end

-- ❀ >---- ==[Beginning of code]== ----<❀ --

local Sides = {
    up = function(v,b) v.y = -v.y  * b return v end,
    down = function(v,b) v.y = -v.y  * b return v end,
    north = function(v,b) v.z = -v.z  * b return v end,
    south = function(v,b) v.z = -v.z  * b return v end,
    east = function(v,b) v.x = -v.x  * b return v end,
    west = function(v,b) v.x = -v.x  * b return v end,
}

local function isColliding(pos)
    local flooredpos = pos:floor()
    local block = world.getBlockState(flooredpos)
    if not block or (block and not block:hasCollision()) then return end
    if block:isSolidBlock() then return true end
    for _,box in ipairs(block:getCollisionShape()) do
        local min,max = box[1]+flooredpos,box[2]+flooredpos
        return pos.x >= min.x and pos.x <= max.x
        and pos.y >= min.y and pos.y <= max.y
        and pos.z >= min.z and pos.z <= max.z
    end
end

-- ❀ >---- ==[GravityAPI:Tick]== ----<❀ --
function gravityAPI.tick()
    for i,self in pairs(AppliedGravity) do
        if self.active then
            self._pos = self.pos
            self.Velocity = self.Velocity - vec(0,self.gravity,0)

            local interblock = world.getBlockState(self.pos)
            if interblock then
                local tag = interblock:getFluidTags()[1]
                if tag == "minecraft:water" then
                    self.Velocity = self.Velocity * 0.7 + vec(0,self.gravity * 1.1,0)
                elseif interblock.id == "minecraft:cobweb" then
                    self.Velocity = self.Velocity * vec(0.25, 0.05, 0.25)
                end
            end
            local newPos = self.pos + self.Velocity

            if isColliding(newPos) then
                local block,hitPos,side = raycast:block(self.pos,newPos,"COLLIDER")
                if math.abs(self.Velocity.y) > self.gravity * 2 then
                    self.hitFunc(self,self.Velocity)
                end
                Sides[side](self.Velocity,self.bounce)
                newPos = hitPos
                if self.Velocity.y < 0.2 then
                    newPos = self._pos
                end
            end
            self.pos = newPos
        end
    end
end

-- ❀ >---- ==[GravityAPI:Render]== ----<❀ --
function gravityAPI.render(dt)
    if dt == 1 then return end
    for i,self in pairs(AppliedGravity) do
        self.obj:setPos(math.lerp(self._pos,self.pos,dt)*16)
    end
end

events.tick:register(gravityAPI.tick)
events.render:register(gravityAPI.render)

return gravityAPI