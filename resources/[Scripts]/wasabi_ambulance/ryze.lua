local _AttachEntityToEntity = AttachEntityToEntity
local _DetachEntity = DetachEntity

exports('AttachEntityToEntity',
    function(entity1, entity2, boneIndex, xPos, yPos, zPos, xRot, yRot, zRot, p9, useSoftPinning, collision, isPed,
             vertexIndex, fixedRot)
        return _AttachEntityToEntity(entity1, entity2, boneIndex, xPos, yPos, zPos, xRot, yRot, zRot, p9, useSoftPinning,
            collision, isPed, vertexIndex, fixedRot)
    end)

exports('DetachEntity', function(entity, p1, p2)
    return _DetachEntity(entity, p1, p2)
end)
