---@class gravityAPI.object
---@field obj ModelPart
---@field active boolean
---@field gravity integer
---@field bounce integer
---@field Velocity Vector3
---@field pos Vector3
---@field _pos Vector3
---@field hitFunc fun(self:gravityAPI.object, Velocity:Vector3)


---@param gravityAPI.anyArg Hello123


---@class gravityAPI
local gravityAPI = {}
gravityAPI.__index = gravityAPI
local AppliedGravity = {}

--- Applies gravity to given part (returns self for chaining)
---@param obj ModelPart
---@return gravityAPI.object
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

---@param ... number|Vector3
---@return Vector3
---@overload fun(nil: number): Vector3
---@overload fun(x : number, y:number, z:number):Vector3
---@overload fun(v: Vector3):Vector3
local function parseArgs(...)
    local Parsed = type(...):find("Vector") and ... or select("#",...) == 1 and vec(...,...,...) or vec(...)
    return Parsed
end

---Sets the position of the object (If an object is registered you can't use normal setPos)
---@param ... number|Vector3
---@return gravityAPI.object
---@overload fun(self: gravityAPI.object, all: number): gravityAPI.object
---@overload fun(self: gravityAPI.object, x:number, y:number, z:number): gravityAPI.object
---@overload fun(self: gravityAPI.object, v: Vector3): gravityAPI.object
function gravityAPI:setPos(...)
    local newPos = parseArgs(...)
    self.pos = newPos
    self._pos = newPos
    return self
end

--- Sets the velocity of the object
---@param ... number|Vector3
---@return gravityAPI.object
---@overload fun(self: gravityAPI.object, all: number): gravityAPI.object
---@overload fun(self: gravityAPI.object, x:number, y:number, z:number): gravityAPI.object
---@overload fun(self: gravityAPI.object, v: Vector3): gravityAPI.object
function gravityAPI:setVelocity(...)
    self.Velocity = parseArgs(...)
    return self
end

---@param bool boolean
---@return gravityAPI.object
function gravityAPI:setActive(bool)
    self.active = bool
    return self
end

--- Sets the bounce strength/mult for the object
---@param b? integer (default 20)
---@return gravityAPI.object
function gravityAPI:setBounce(b)
    b = b or 0.7
    self.bounce = b
    return self
end

---This runs whenever the object hits a wall/object
---@param func fun(self: gravityAPI.object, Velocity: Vector3)
---@return gravityAPI.object
function gravityAPI:onHit(func)
    self.hitFunc = func
    return self
end

--- Removes the given gravity object
function gravityAPI:remove()
    AppliedGravity[self.obj:getName()] = nil
    setmetatable(self,nil)
end

---Sets the gravity strength
---@param gravity integer
function gravityAPI:setGravity(gravity)
    self.gravity = gravity
    return self
end

---Checks if the object is registered
---@param obj ModelPart
---@return gravityAPI.object?
function gravityAPI:isRegistered(obj)
    return AppliedGravity[obj:getName()]
end

---If the object is active
---@return boolean
function gravityAPI:isActive()
    return self.active
end

---Returns the current Velocity of the object
---@return Vector3
function gravityAPI:getVelocity()
    return self.Velocity
end

---@type table<string, fun(v: Velocity, b: number): Velocity>
local Sides = {
    up = function(v,b) v.y = -v.y  * b return v end,
    down = function(v,b) v.y = -v.y  * b return v end,
    north = function(v,b) v.z = -v.z  * b return v end,
    south = function(v,b) v.z = -v.z  * b return v end,
    east = function(v,b) v.x = -v.x  * b return v end,
    west = function(v,b) v.x = -v.x  * b return v end,
}

---Checks if the object is colliding with a block
---@param pos Vector3
---@return boolean|nil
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

function events.tick()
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

function events.render(dt)
    if dt == 1 then return end
    for i,self in pairs(AppliedGravity) do
        self.obj:setPos(math.lerp(self._pos,self.pos,dt)*16)
    end
end

return gravityAPI
