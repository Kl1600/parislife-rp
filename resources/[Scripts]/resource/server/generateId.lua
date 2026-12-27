local _revCounter = 0

function newRevId()
    _revCounter = _revCounter + 1
    return ("rev-%d-%d"):format(os.time(), _revCounter)
end
