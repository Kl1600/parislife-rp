function GetSharedObject()
    local object = promise:new()
    local resolved = false

    if Config.Framework.type then
        if Config.Framework.type == 1 then
            xpcall(function()
                object:resolve(exports[Config.Framework['resourceName']]['getSharedObject']())

                resolved = true
            end, function()
                xpcall(function()
                    TriggerEvent(Config.Object, function(obj)
                        object:resolve(obj)
    
                        resolved = true
                    end, debug.traceback)
                end)
            end)
        end

        if Config.Framework.type == 2 then
            xpcall(function()
                object:resolve(exports[Config.Framework['resourceName']]['GetCoreObject']())

                resolved = true
            end, function()
                xpcall(function()
                    object:resolve(exports[Config.Framework['resourceName']]['GetSharedObject']())
    
                    resolved = true
                end, function()
                    xpcall(function()
                        TriggerEvent(Config.Object, function(obj)
                            object:resolve(obj)
        
                            resolved = true
                        end)
                    end, debug.traceback)
                end)
            end)
        end
    end

    return object
end