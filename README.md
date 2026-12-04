# GravityAPI **v1.0.0**

# Installation

   - Download ``GravityAPI.lua``
   - go to ``script.lua`` or any other script that automatically loads and input this snippit

   ```lua
   local gravityAPI = require("GravityAPI.lua")
   ```

# Documentation

## gravityAPI:registerObj(obj)
Creates a new gravityClass/gravityObject

- ``obj:`` |  ModelPart to apply gravity to

## gravityObject:setPos(...)
Sets the position 
> [!NOTE]
> obj:setPos() doesn't work cuz of the variables.

- ``...:`` | int | int,int,int | Vector3

## gravityObject:setVelocity(...)
Sets the velocity

-``...:`` int | int,int,int | Vector3

## gravityObject:setActive(bool)
Sets if the object should be active or not

-``bool:`` boolean

## gravityObject:setBounce(bounce)
Sets the bounce mult for the object

-``bounce:`` integer

## gravityObject:onHit(func)
-``func:`` Function that get's called when the object bounces and hit it's desired velocity
- ``self:`` gravityObject | ``velocity:`` Velocity when function was called


## gravityObject:remove()
Removes the gravityObject/gravityClass

## gravityObject:setGravity(gravity)
Sets the gravity strength

- ``gravity:`` int

## gravityAPI:isRegistered(obj)
Checks if the given object is registered/has a data class

- ``obj:`` Modelpart

## gravityObject:asActive()
Checks if the object is currently active

## gravityObject:getVelocity()
Gets the current Velocity of the object

# Example

```lua
local gravityAPI = require("GravityAPI")

events.entity_init:register(function()
gravityAPI:registerObj(models.model.WorldTestPart)
:setBounce(0.5)
:onHit(function(self) sounds["entity.player.hurt"]:setPos(self.pos):play() end)
:setPos(player:getPos() + vec(0,player:getEyeHeight(),0))
:setVelocity(player:getLookDir())
end,"GravityAPI_Showcase)
```
