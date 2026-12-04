### GravityAPI **v1.0.0**

## Installation

   - Download ``GravityAPI.lua``
   - go to ``script.lua`` or any other script that automatically loads and input this snippit

   ```lua
   local gravityAPI = require("GravityAPI.lua")
   ```

### Documentation

## gravityAPI:registerObj(obj)
Creates a new gravityClass/gravityObject

- ``obj:`` |  ModelPart to apply gravity to

## gravityObject:setPos(pos)
Sets the position 
> [!NOTE]
> obj:setPos() doesn't work cuz of the variables.

- ``pos:`` | int | int,int,int | Vector3

## gravityObject:setVelocity(newVelocity)
Sets the velocity

-``newVelocity:`` int | int,int,int | Vector3

